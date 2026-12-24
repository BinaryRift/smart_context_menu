#include <flutter/runtime_effect.glsl>

precision highp float;

// Liquid glass backdrop filter for smart_context_menu.
//
// The material combines rounded-edge refraction, center magnification,
// a translucent tint and directional reflections. Geometry is evaluated
// in local logical pixels; the backdrop is sampled in texture space.
//
// Integration: use ImageFilter.shader() with an external rounded-rectangle
// clip. The coordinate mapping supports positive axis-aligned scale and
// translation.
//
// Float slots 0-1 and sampler slot 0 are supplied by Flutter Engine.
// The remaining float slots must be populated by the host before rendering.
uniform vec2 u_backdropSize; // 0-1: input texture dimensions in pixels.
uniform vec2 u_origin;       // 2-3: surface origin in backdrop pixel coordinates.
uniform vec2 u_scale;        // 4-5: backdrop pixels per local logical pixel (XY).
uniform vec2 u_size;         // 6-7: surface dimensions in logical pixels.
// 8-11: circular corner radii in logical pixels, ordered TL, TR, BR, BL.
// Convert elliptical radii to min(x, y) on the host and clamp each radius
// to half the shorter side. Use the same geometry for the external clip.
uniform vec4 u_radii;
uniform float u_opacity;     // 12: overall surface opacity in [0, 1].
uniform vec4 u_tint;         // 13-16: unpremultiplied RGBA tint in [0, 1].
uniform float u_refraction;  // 17: refraction and magnification multiplier.
uniform float u_edgeHighlight; // 18: edge reflection multiplier.
uniform float u_rimWidth;    // 19: rim reflection width in logical pixels.
uniform float u_bevelWidth;  // 20: maximum bevel width in logical pixels.
uniform vec2 u_lightDirection; // 21-22: normalized direction in screen space.
uniform sampler2D u_backdrop; // Sampler 0: input backdrop texture.

out vec4 fragColor;

// Optical parameters. Distances are expressed in local logical pixels.
const float kTravelDepth = 24.0;
const float kIOR = 1.28;
const float kMagnification = 1.03;

// Keep rays on their own side of the center of a rounded corner.
const float kMaxTravelToBevel = 0.97;

// Rim lighting: ambient edge reflection and two opposing directional lobes.
const float kRimBaseLight = 0.10;
const float kRimBaseDark = 0.035;
const float kRimStrengthLight = 0.78;
const float kRimStrengthDark = 0.45;
const float kRimDarkTint = 0.20;
const float kSecondaryArc = 0.42;
const vec3 kLuma = vec3(0.2126, 0.7152, 0.0722);

// Fresnel-weighted reflection shoulder within the optical bevel.
const float kShoulderWidth = 4.0;
const float kShoulderLight = 0.075;
const float kShoulderDark = 0.045;

// Reflection samples cover the space from just outside the rim to this limit.
const float kReflectionReach = 21.0;
const vec3 kFarWeights = vec3(0.95, 0.80, 0.65);

// Uses the same texture orientation for refraction and reflected color.
vec2 backdropUV(vec2 pixel, float flipY) {
  vec2 uv = pixel / u_backdropSize;
  uv.y = mix(uv.y, 1.0 - uv.y, flipY);
  return uv;
}

vec3 reflectedBackdrop(vec2 pixel, float flipY) {
  vec2 uv = backdropUV(pixel, flipY);
  if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
    return vec3(0.0);
  }
  return texture(u_backdrop, uv).rgb;
}

float colorRange(vec3 color) {
  return max(max(color.r, color.g), color.b) - min(min(color.r, color.g), color.b);
}

vec4 weightedReflectionSample(vec2 pixel, vec2 spread, float flipY) {
  vec3 left = reflectedBackdrop(pixel - spread, flipY);
  vec3 right = reflectedBackdrop(pixel + spread, flipY);
  vec3 color = 0.5 * (left + right);
  // A thin stripe may hit only one pair. Fill in the tangent samples at
  // color boundaries to avoid a flat half-and-half band between hues.
  if (any(greaterThan(abs(left - right), vec3(0.04)))) {
    vec3 middle = reflectedBackdrop(pixel, flipY);
    vec3 sides = reflectedBackdrop(pixel - 0.5 * spread, flipY)
               + reflectedBackdrop(pixel + 0.5 * spread, flipY);
    color = (color + sides + middle) * 0.25;
  }
  // Neutral samples should barely dilute a narrow stripe on a white backdrop.
  float chroma = colorRange(color);
  float weight = 0.003 + chroma * chroma;
  return vec4(color * weight, weight);
}

// Interpolates bevel width between the tangency points of a straight edge.
// The distance to adjacent outer sides bounds the width to limit refraction
// near transitions between closest-edge normals.
float edgeBevel(float position, float halfExtent,
                float startRadius, float endRadius) {
  float span = 2.0 * halfExtent - startRadius - endRadius;
  float startBevel = min(u_bevelWidth, startRadius);
  float endBevel = min(u_bevelWidth, endRadius);
  // Under the half-side radius constraint, a collapsed segment has equal
  // endpoint radii. The epsilon prevents division by zero.
  float t = clamp((position + halfExtent - startRadius) /
                  max(span, 1e-5), 0.0, 1.0);
  t = t * t * (3.0 - 2.0 * t);
  return min(mix(startBevel, endBevel, t),
             max(halfExtent - abs(position), 0.0));
}

float opticalBevel(vec2 p, vec2 halfSize, vec4 radii,
                   float radius, vec2 corner, vec2 normal) {
  float bevel = min(u_bevelWidth, radius);
  // Equal radii use a constant bevel without edge interpolation.
  if (all(equal(radii, vec4(radii.x)))) return bevel;

  // In circular corners, the bevel is bounded by the corner radius.
  if (corner.x > 0.0 && corner.y > 0.0) return bevel;

  // Select the straight edge from its normal and interpolate between its
  // adjacent corner radii.
  if (abs(normal.y) > abs(normal.x)) {
    return p.y < 0.0
        ? edgeBevel(p.x, halfSize.x, radii.x, radii.y)
        : edgeBevel(p.x, halfSize.x, radii.w, radii.z);
  }
  return p.x < 0.0
      ? edgeBevel(p.y, halfSize.y, radii.x, radii.w)
      : edgeBevel(p.y, halfSize.y, radii.y, radii.z);
}

void main() {
  vec2 fragment = FlutterFragCoord().xy;
  vec2 halfSize = u_size * 0.5;
  vec2 p = (fragment - u_origin) / u_scale - halfSize;

  // Evaluate the per-corner rounded-rectangle signed distance field (SDF).
  // The half-side constraint keeps quadrant selection valid. The host clip
  // must use the same effective radii.
  vec4 radii = clamp(u_radii, 0.0, min(halfSize.x, halfSize.y));
  vec2 rightBottom = step(vec2(0.0), p);
  float radius = mix(mix(radii.x, radii.y, rightBottom.x),
                     mix(radii.w, radii.z, rightBottom.x), rightBottom.y);
  vec2 q = abs(p) - halfSize + radius;
  vec2 corner = max(q, 0.0);
  float cornerLength = length(corner);
  float distance = cornerLength + min(max(q.x, q.y), 0.0) - radius;
  float depth = max(-distance, 0.0);

  // Outward SDF normal with deterministic handling of axis and tie cases.
  vec2 direction = mix(vec2(-1.0), vec2(1.0), step(vec2(0.0), p));
  vec2 normal = cornerLength > 1e-5
      ? direction * (corner / cornerLength)
      : (q.x > q.y ? vec2(direction.x, 0.0) : vec2(0.0, direction.y));

  // Match a one-pixel antialiased boundary under scale and translation.
  float halfPixel = 0.5 * dot(abs(normal) / u_scale, vec2(1.0));
  float coverage = 1.0 - smoothstep(-halfPixel, halfPixel, distance);
  float flipY = 0.0;
#if !defined(IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED)
#if defined(IMPELLER_TARGET_OPENGLES)
  flipY = 1.0;
#elif defined(IMPELLER_GRAPHICS_BACKEND)
  if (dFdy(fragment.y) < 0.0) flipY = 1.0;
#endif
#endif

  // Refraction is confined to the optical bevel. Zero-width bevels leave
  // only magnification, tint and rim lighting.
  float bevel = opticalBevel(p, halfSize, radii, radius, corner, normal);
  vec2 refractionShift = vec2(0.0);
  float h = 1.0;

  if (bevel > 1e-4 && depth < bevel) {
    h = clamp(depth / bevel, 0.0, 1.0);

    // Sample depth = depth + travel * (1 - h)^4.5. Near the rim the
    // displacement falls faster than depth grows, mirroring the backdrop
    // across the first third of the bevel. The two images join smoothly.
    float reach = min(kTravelDepth, bevel);
    float travel = reach * min(u_refraction, kMaxTravelToBevel * bevel / reach);
    refractionShift = -normal * travel * pow(1.0 - h, 4.5);
  }

  // Combine local optical offsets and convert to backdrop texture coordinates.
  float magnification = 1.0 + (kMagnification - 1.0) * u_refraction;
  vec2 magnificationShift = p / magnification - p;
  vec2 samplePosition = fragment + (magnificationShift + refractionShift) * u_scale;
  vec2 uv = backdropUV(samplePosition, flipY);

  // Clamp sampling to texel centers at the texture boundary.
  vec2 halfTexel = 0.5 / u_backdropSize;
  vec3 backdrop = texture(u_backdrop, clamp(uv, halfTexel, 1.0 - halfTexel)).rgb;
  vec3 glass = mix(backdrop, u_tint.rgb, u_tint.a);

  // Fifth-power rim falloff and directional lighting in backdrop space.
  float rim = 0.0;
  if (u_rimWidth > 0.0) {
    float rimWidth = max(u_rimWidth, 1e-4);
    rim = pow(clamp(1.0 + (distance + 0.35) / rimWidth, 0.0, 1.0), 5.0);
  }
  vec2 surfaceDirection = normal / u_scale;
  surfaceDirection /= max(length(surfaceDirection), 1e-5);
  float facing = dot(surfaceDirection, u_lightDirection);
  float arc = facing * facing * (facing < 0.0 ? kSecondaryArc : 1.0);
  // Estimate material darkness from tint luminance and alpha. The alpha
  // gate prevents a nearly transparent tint from strongly suppressing light.
  float tintLuma = dot(u_tint.rgb, kLuma);
  float darkMaterial = (1.0 - smoothstep(0.10, 0.50, tintLuma))
                       * smoothstep(0.15, 0.65, u_tint.a);

  // Dark materials attenuate ambient rim lighting more than directional light.
  float baseReflection = mix(kRimBaseLight, kRimBaseDark, darkMaterial);
  float directionalReflection = mix(kRimStrengthLight, kRimStrengthDark, darkMaterial);
  float highlight = rim * (baseReflection + directionalReflection * arc);

  // Add a Schlick Fresnel-weighted shoulder inside the bevel.
  if (bevel > 1e-4 && depth < bevel) {
    float shoulderStrength = mix(kShoulderLight, kShoulderDark, darkMaterial);
    float f0 = (kIOR - 1.0) / (kIOR + 1.0);
    f0 *= f0;
    float fresnel = f0 + (1.0 - f0) * pow(1.0 - h, 5.0);
    float shoulder = 1.0 - smoothstep(0.0, min(kShoulderWidth, bevel), depth);
    highlight += shoulderStrength * shoulder * arc * (0.35 + 0.65 * fresnel);
  }

  // Let reflections inherit part of the dark material's tint.
  vec3 reflectionColor = mix(vec3(1.0), u_tint.rgb, darkMaterial * kRimDarkTint);
  float highlightWeight = clamp(highlight * u_edgeHighlight, 0.0, 1.0);
  glass = mix(glass, reflectionColor, highlightWeight);
  if (highlightWeight > 0.0) {
    // Sample the full reach, giving nearby colors more influence. Stagger
    // the pairs along the tangent to soften transitions.
    vec2 outward = normal * u_scale;
    vec2 tangent = vec2(-normal.y, normal.x) * u_scale;
    vec2 edge = fragment - distance * outward;
    vec2 firstSample = edge + outward;
    vec2 stepOutwards = outward * ((kReflectionReach - 1.0) / 5.0);
    vec4 nearSamples =
        1.65 * weightedReflectionSample(firstSample, 2.2 * tangent, flipY) +
        1.35 * weightedReflectionSample(firstSample + stepOutwards, 0.6 * tangent, flipY) +
        1.15 * weightedReflectionSample(firstSample + 2.0 * stepOutwards, 1.5 * tangent, flipY);
    // Rays diverge around a corner. Widen the existing sample pairs there
    // so the last glimpse of a distant object fades over several pixels.
    float turn = smoothstep(0.0, 0.35, abs(normal.x * normal.y));
    float fan = turn * smoothstep(0.0, 0.55, facing);
    vec3 widths = vec3(0.25, 1.1, 1.8) + 2.5 * fan;
    vec4 farSamples =
        kFarWeights.x * weightedReflectionSample(firstSample + 3.0 * stepOutwards, widths.x * tangent, flipY) +
        kFarWeights.y * weightedReflectionSample(firstSample + 4.0 * stepOutwards, widths.y * tangent, flipY) +
        kFarWeights.z * weightedReflectionSample(firstSample + 5.0 * stepOutwards, widths.z * tangent, flipY);
    // A colored object touching the panel obscures more distant stripes.
    float nearby = smoothstep(0.02, 0.22, colorRange(nearSamples.rgb / nearSamples.a));
    vec4 reflectedSamples = nearSamples + (1.0 - nearby) * farSamples;
    vec3 reflected = reflectedSamples.rgb / reflectedSamples.a;
    // Let objects just under the glass catch the rim when the outside is
    // neutral. Keep a distinct outside reflection free of interior colors.
    float outsideChroma = colorRange(reflected);
    float outside = smoothstep(0.02, 0.18, outsideChroma);
    if (outside < 1.0) {
      vec4 inside = weightedReflectionSample(edge - 3.0 * outward, 1.5 * tangent, flipY)
                  + weightedReflectionSample(edge - 8.5 * outward, 0.6 * tangent, flipY);
      reflected = mix(inside.rgb / inside.a, reflected, outside);
    }
    float brightest = max(max(reflected.r, reflected.g), reflected.b);
    float colorWeight = mix(0.65, 0.85, outside) * smoothstep(0.02, 0.20, colorRange(reflected));
    // Lift the brightness of the colored glint and keep its hue saturated.
    vec3 hue = reflected / max(brightest, 1e-5);
    vec3 chroma = hue - vec3(dot(hue, kLuma));
    // Let bright sources retain more light so yellows stay luminous on dark glass.
    float sourceBrightness = smoothstep(0.60, 0.85, dot(reflected, kLuma));
    float chromaGain = 1.65 + 3.80 * darkMaterial + 0.20 * sourceBrightness;
    float brightnessLift = 0.40 + 1.15 * darkMaterial + 0.44 * sourceBrightness;
    float reflectedWeight = highlightWeight * colorWeight;
    // Soften the gain for saturated sources so a bright glint retains
    // room for luminance as well as color.
    vec3 colorShift = chromaGain * chroma * reflectedWeight;
    float saturation = colorRange(colorShift) / mix(1.0, 0.60, darkMaterial);
    colorShift *= inversesqrt(1.0 + saturation * saturation);
    colorShift += vec3(brightnessLift * reflectedWeight);
    // Retain luminance, but keep the refracted backdrop and tint from
    // shifting the hue even on the less strongly lit edges.
    float hueWeight = smoothstep(0.0, 0.075, reflectedWeight);
    vec3 neutralGlass = vec3(dot(glass, kLuma));
    vec3 colored = mix(glass, neutralGlass, hueWeight) + colorShift;
    // Fit the color by shifting all channels together. A highlight near
    // white can then gain chroma even when the brightest channel is full.
    float floorValue = min(min(colored.r, colored.g), colored.b);
    vec3 spread = colored - floorValue;
    float range = max(max(spread.r, spread.g), spread.b);
    vec3 glint = spread / max(1.0, range) +
                 vec3(clamp(floorValue, 0.0, max(1.0 - range, 0.0)));

    // A single saturated sample can carry the full hue as a distant object
    // leaves the rim. Use the accumulated chroma before normalization to
    // fade its contribution on the directly lit edge.
    float fullWeight = dot(kFarWeights, vec3(1.0)) * max(0.02, outsideChroma);
    float extent = smoothstep(0.0, fullWeight, farSamples.a);
    // Keep the color closer to the outer edge without narrowing the white
    // highlight or changing reflections from under the glass.
    float direct = smoothstep(0.45, 0.8, facing);
    float focus = mix(0.50, 0.78, rim);
    float strength = mix(1.0, focus, direct) * mix(1.0, extent, fan);
    float distant = outside * (1.0 - nearby);
    glass = mix(glass, glint, mix(1.0, strength, distant));
  }

  // The external clip defines coverage. Scale both RGB and alpha.
  fragColor = vec4(glass, 1.0) * u_opacity;
}
