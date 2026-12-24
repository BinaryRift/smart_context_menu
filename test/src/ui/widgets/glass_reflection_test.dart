import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const size = 96;
  const panel = ui.Rect.fromLTRB(28, 28, 68, 68);
  const background = ui.Color(0xFF202020);
  late ui.FragmentProgram program;
  setUpAll(() async {
    program = await ui.FragmentProgram.fromAsset(
      'lib/src/ui/shaders/smart_context_menu_glass.frag',
    );
  });

  Future<ByteData> render(
    ui.Color source, {
    ui.Rect sourceRect = const ui.Rect.fromLTRB(28, 2, 68, 24),
    ui.Offset lightDirection = const ui.Offset(0, -1),
    double? rimWidth,
    double radius = 8,
    double refraction = 0,
    double bevelWidth = 24,
    double edgeHighlight = 0.8,
    bool hasYellowInset = false,
    ui.Color? underGlass,
    ui.Color? adjacentColor,
    ui.Color backdropColor = background,
    ui.Color tint = const ui.Color.from(
      alpha: 0.5,
      red: 0.1,
      green: 0.1,
      blue: 0.1,
    ),
  }) async {
    final backdropRecorder = ui.PictureRecorder();
    final backdropCanvas = ui.Canvas(backdropRecorder)
      ..drawColor(backdropColor, ui.BlendMode.src)
      ..drawRect(sourceRect, ui.Paint()..color = source);
    if (underGlass != null) {
      backdropCanvas.drawRect(panel, ui.Paint()..color = underGlass);
    }
    if (adjacentColor != null) {
      backdropCanvas.drawRect(
        const ui.Rect.fromLTRB(28, 68, 68, 71),
        ui.Paint()..color = adjacentColor,
      );
    }
    if (hasYellowInset) {
      backdropCanvas.drawRect(
        const ui.Rect.fromLTRB(53, 4, 60, 24),
        ui.Paint()..color = const ui.Color(0xFFFFDA31),
      );
    }
    final backdropPicture = backdropRecorder.endRecording();
    final backdrop = await backdropPicture.toImage(size, size);
    final shader = program.fragmentShader();
    final uniforms = <double>[
      size.toDouble(), size.toDouble(), // Backdrop size.
      panel.left, panel.top, 1, 1, // Panel origin and scale.
      panel.width, panel.height, radius, radius, radius, radius,
      1, tint.r, tint.g, tint.b, tint.a, // Surface opacity and tint.
      refraction,
      edgeHighlight,
      rimWidth ?? const SmartContextMenuGlassStyle().rimWidth,
      bevelWidth,
      lightDirection.dx, lightDirection.dy,
    ];
    for (var index = 0; index < uniforms.length; index++) {
      shader.setFloat(index, uniforms[index]);
    }
    shader.setImageSampler(0, backdrop);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      const ui.Rect.fromLTWH(0, 0, size * 1.0, size * 1.0),
      ui.Paint()..shader = shader,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(size, size);
    try {
      return (await image.toByteData())!;
    } finally {
      image.dispose();
      picture.dispose();
      shader.dispose();
      backdrop.dispose();
      backdropPicture.dispose();
    }
  }

  List<int> pixel(ByteData data, int y, {int x = size ~/ 2}) => List.generate(
    4,
    (channel) => data.getUint8((y * size + x) * 4 + channel),
  );

  Future<ByteData> stripe(
    ui.Rect rect, {
    double refraction = 1,
    double bevelWidth = 24,
  }) => render(
    const ui.Color(0xFFFFFFFF),
    sourceRect: rect,
    tint: const ui.Color(0x00000000),
    radius: 20,
    refraction: refraction,
    bevelWidth: bevelWidth,
    edgeHighlight: 0,
  );

  test(
    'a moving stripe and its inner reflection travel in opposite directions',
    () async {
      final near = await stripe(const ui.Rect.fromLTRB(28, 41, 68, 43));
      final far = await stripe(const ui.Rect.fromLTRB(28, 43, 68, 45));

      // Sample from the top edge toward the center. The reversed copy
      // moves toward the rim as the original moves away.
      expect(pixel(near, 30).first, greaterThan(200));
      expect(pixel(far, 30).first, lessThan(80));
      expect(pixel(near, 29).first, lessThan(80));
      expect(pixel(far, 29).first, greaterThan(200));
      for (final image in [near, far]) {
        expect(pixel(image, 35).first, lessThan(80));
        expect(pixel(image, 48).first, lessThan(80));
      }
      expect(pixel(near, 41).first, greaterThan(200));
      expect(pixel(far, 41).first, lessThan(80));
      expect(pixel(near, 43).first, lessThan(80));
      expect(pixel(far, 43).first, greaterThan(200));
    },
  );

  test(
    'the inner reflection follows the edge normal and needs refraction',
    () async {
      const vertical = ui.Rect.fromLTRB(53, 28, 55, 68);
      final right = await stripe(vertical);
      expect(pixel(right, 48, x: 65).first, greaterThan(200));
      expect(pixel(right, 48, x: 60).first, lessThan(80));
      expect(pixel(right, 48, x: 54).first, greaterThan(200));
      for (final image in [
        await stripe(vertical, refraction: 0),
        await stripe(vertical, bevelWidth: 0),
        await stripe(vertical, bevelWidth: 8),
      ]) {
        expect(pixel(image, 48, x: 65).first, lessThan(80));
        expect(pixel(image, 48, x: 54).first, greaterThan(200));
      }
    },
  );

  test(
    'a bright outside glint fades into the glass and around the corner',
    () async {
      for (final dark in [true, false]) {
        final menu = await render(
          const ui.Color(0xFF007AFF),
          sourceRect: const ui.Rect.fromLTRB(0, 0, 96, 16),
          radius: 16,
          lightDirection: const ui.Offset(-0.6, -0.8),
          edgeHighlight: dark ? 0.45 : 1,
          backdropColor: dark ? background : const ui.Color(0xFFF9F9F9),
          tint: dark ? const ui.Color(0x862C2D30) : const ui.Color(0x85F7FAFF),
        );
        int blue(int x, int y) {
          final rgb = pixel(menu, y, x: x);
          return rgb[2] - rgb[0];
        }

        // The blue source ends 12 logical pixels above the panel. Keep a
        // distinct glint at the edge, with much less color one pixel inside.
        final edge = blue(48, 28);
        expect(edge, greaterThan(60));
        expect(blue(48, 29), lessThan(edge * 0.40));

        // Follow the lit upper-left arc as the source leaves the reflection.
        final middle = blue(37, 30);
        final tail = blue(35, 31);
        expect(middle, inExclusiveRange(20, edge));
        expect(tail, inExclusiveRange(10, middle));
        expect(blue(33, 32), lessThan(tail / 2));
      }
    },
  );

  test('the rim reflects nearby colors on either side of the edge', () async {
    double luma(List<int> pixel) =>
        0.2126 * pixel[0] + 0.7152 * pixel[1] + 0.0722 * pixel[2];

    final neutral = await render(background);
    final purple = await render(const ui.Color(0xFF9953F0));
    final green = await render(const ui.Color(0xFF30D062));
    final neutralRim = pixel(neutral, 28);
    final purpleRim = pixel(purple, 28);
    final greenRim = pixel(green, 28);
    expect(neutralRim[1], neutralRim[2]);
    expect(purpleRim[2] - purpleRim[1], greaterThan(50));
    expect(greenRim[1] - greenRim[2], greaterThan(35));
    expect(luma(purpleRim), greaterThan(luma(neutralRim) + 15));
    expect(luma(greenRim), greaterThan(luma(neutralRim) + 15));
    expect(pixel(purple, 67), pixel(neutral, 67));
    expect(pixel(purple, 48), pixel(neutral, 48));

    const lightBackdrop = ui.Color(0xFFF9F9F9);
    const lightTint = ui.Color(0x85F7FAFF);
    final lightNeutral = await render(
      lightBackdrop,
      backdropColor: lightBackdrop,
      tint: lightTint,
      edgeHighlight: 1,
    );
    final lightPurple = await render(
      const ui.Color(0xFFBC91E1),
      backdropColor: lightBackdrop,
      tint: lightTint,
      edgeHighlight: 1,
    );
    final lightRim = pixel(lightPurple, 28);
    expect(lightRim[2] - lightRim[1], greaterThan(25));
    expect(lightRim[2], greaterThan(245));
    expect(pixel(lightPurple, 48), pixel(lightNeutral, 48));

    final purpleOnWarmGlass = await render(
      const ui.Color(0xFFBC91E1),
      backdropColor: lightBackdrop,
      tint: const ui.Color(0xA0FFD386),
      edgeHighlight: 1,
    );
    final warmRim = pixel(purpleOnWarmGlass, 28);
    final hueRatio = (warmRim[0] - warmRim[1]) / (warmRim[2] - warmRim[1]);
    expect(warmRim[2] - warmRim[1], greaterThan(25));
    expect(hueRatio, closeTo((188 - 145) / (225 - 145), 0.07));

    // Lab's pinned reactions have a weaker lower rim. The refracted blue
    // stripe under the panel must not turn the purple reflection blue.
    const labPurple = ui.Color(0xFFBC91E1);
    const labBlue = ui.Color(0xFF88A5F1);
    const darkTint = ui.Color(0x862C2D30);
    const direction = ui.Offset(-0.6, -0.8);
    for (final dark in [false, true]) {
      final lab = await render(
        labPurple,
        sourceRect: const ui.Rect.fromLTRB(28, 74, 68, 79),
        underGlass: labBlue,
        backdropColor: dark ? background : lightBackdrop,
        tint: dark ? darkTint : lightTint,
        edgeHighlight: dark ? 0.45 : 1,
        lightDirection: direction,
      );
      final rim = pixel(lab, 67);
      final range = rim[2] - rim[1];
      expect(range, greaterThan(20));
      expect((rim[0] - rim[1]) / range, closeTo(43 / 80, 0.07));
    }

    final competing = await render(
      const ui.Color(0xFFFFDA31),
      sourceRect: const ui.Rect.fromLTRB(28, 87, 68, 92),
      adjacentColor: labBlue,
      lightDirection: direction,
    );
    final nearRim = pixel(competing, 67);
    expect(nearRim[2] - nearRim[1], greaterThan(15));
    expect(nearRim[1], greaterThan(nearRim[0]));

    final inside = await render(
      labPurple,
      sourceRect: const ui.Rect.fromLTRB(28, 56, 68, 61),
      tint: darkTint,
      edgeHighlight: 0.45,
      lightDirection: direction,
    );
    final insideRim = pixel(inside, 67);
    expect(insideRim[2] - insideRim[1], greaterThan(12));
    final deeper = await render(
      labPurple,
      sourceRect: const ui.Rect.fromLTRB(28, 50, 68, 55),
    );
    expect(pixel(deeper, 67), pixel(neutral, 67));

    final mixed = await render(
      const ui.Color(0xFF9953F0),
      hasYellowInset: true,
    );
    final yellowRim = pixel(mixed, 28, x: 56);
    expect(yellowRim[0], greaterThan(185));
    expect(yellowRim[0], greaterThan(yellowRim[1]));
    expect(yellowRim[1] - yellowRim[2], greaterThan(65));
    expect(luma(yellowRim), greaterThan(luma(purpleRim) + 25));
    expect(pixel(mixed, 28, x: 44), pixel(purple, 28, x: 44));
    expect(pixel(mixed, 28, x: 64), pixel(purple, 28, x: 64));
    for (final x in [52, 53, 59, 60]) {
      final transition = pixel(mixed, 28, x: x);
      expect(transition, isNot(yellowRim));
      expect(transition, isNot(purpleRim));
    }

    final narrowStripe = await render(
      const ui.Color(0xFFBC91E1),
      sourceRect: const ui.Rect.fromLTRB(28, 16, 68, 20),
      lightDirection: const ui.Offset(-0.6, -0.8),
      edgeHighlight: 0.45,
    );
    final narrowRim = pixel(narrowStripe, 28);
    expect(narrowRim[2] - narrowRim[1], greaterThan(8));

    final adjacentStripe = await render(
      const ui.Color(0xFF9953F0),
      sourceRect: const ui.Rect.fromLTRB(28, 24, 68, 28),
    );
    final adjacentRim = pixel(adjacentStripe, 28);
    expect(adjacentRim[2] - adjacentRim[1], greaterThan(12));

    final distantStripe = await render(
      const ui.Color(0xFF9953F0),
      sourceRect: const ui.Rect.fromLTRB(28, 1, 68, 5),
    );
    expect(pixel(distantStripe, 28), neutralRim);

    final atReach = await render(
      labPurple,
      sourceRect: const ui.Rect.fromLTRB(4, 28, 8, 68),
      lightDirection: direction,
      edgeHighlight: 0.45,
      tint: darkTint,
    );
    final leftRim = pixel(atReach, 48, x: 28);
    expect(leftRim[2] - leftRim[1], greaterThan(20));

    final wideNeutral = await render(background, rimWidth: 5.8);
    final widePurple = await render(const ui.Color(0xFF9953F0), rimWidth: 5.8);
    expect(luma(neutralRim), closeTo(luma(pixel(wideNeutral, 28)), 6));
    expect(luma(purpleRim), closeTo(luma(pixel(widePurple, 28)), 6));
    expect(luma(pixel(neutral, 30)), lessThan(luma(pixel(wideNeutral, 30))));
    expect(luma(pixel(purple, 30)), lessThan(luma(pixel(widePurple, 30))));

    const right = ui.Offset(1, 0);
    final neutralSide = await render(background, lightDirection: right);
    final greenSide = await render(
      const ui.Color(0xFF30D062),
      sourceRect: const ui.Rect.fromLTRB(72, 28, 94, 68),
      lightDirection: right,
    );
    final rightRim = pixel(greenSide, 48, x: 67);
    expect(rightRim[1] - rightRim[2], greaterThan(8));
    expect(
      luma(rightRim),
      greaterThan(luma(pixel(neutralSide, 48, x: 67)) + 15),
    );
  });
}
