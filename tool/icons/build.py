"""Rebuild assets/fonts/SmartContextMenuIcons.ttf with fonttools==4.69.1."""

from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import SVGPath

SOURCE = Path(__file__).resolve().parent
FAMILY = "SmartContextMenuIcons"
# Keep these code points in sync with SmartContextMenuDefaults.
ICONS = {0xE001: "submenu", 0xE002: "back", 0xE003: "error", 0xE004: "retry", 0xE005: "empty"}


def glyph(name):
    # Map the 24 x 24 SVG square to one em, flipping the vertical axis.
    back = name == "back"
    source = "chevron" if name in ("submenu", "back") else name
    transform = (-50, 0, 0, -50, 1200, 960) if back else (50, 0, 0, -50, 0, 960)
    pen = TTGlyphPen(None)
    SVGPath(SOURCE / f"{source}.svg", transform=transform).draw(
        Cu2QuPen(pen, max_err=0.5, reverse_direction=back)
    )
    return pen.glyph()


font = FontBuilder(1200, isTTF=True)
# Fixed OpenType timestamps keep repeated builds byte-identical.
font.updateHead(created=3850070400, modified=3850070400)
glyphs = {".notdef": TTGlyphPen(None).glyph()}
glyphs.update({name: glyph(name) for name in ICONS.values()})
font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap(ICONS)
font.setupGlyf(glyphs)
font.setupHorizontalMetrics({name: (1200, g.xMin) for name, g in glyphs.items()})
font.setupHorizontalHeader(ascent=960, descent=-240)
font.setupNameTable({
    "familyName": FAMILY,
    "styleName": "Regular",
    "psName": FAMILY + "-Regular",
    "fullName": FAMILY,
    "version": "Version 1.0",
    "uniqueFontIdentifier": FAMILY + "-1.0",
    "copyright": "Copyright (c) 2026 BinaryRift",
    "licenseDescription": "MIT License",
})
font.setupOS2(sTypoAscender=960, sTypoDescender=-240, usWinAscent=960, usWinDescent=240)
font.setupPost(keepGlyphNames=False)
font.save(SOURCE.parents[1] / "assets" / "fonts" / f"{FAMILY}.ttf")
