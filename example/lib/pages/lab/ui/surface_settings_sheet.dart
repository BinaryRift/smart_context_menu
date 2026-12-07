import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

typedef SurfacePreviewSettings = ({
  SmartContextMenuGlassStyle glassStyle,
  double? glassEdgeHighlight,
  SmartContextMenuStandardStyle standardStyle,
});

const _defaultBlur = SmartContextMenuBlur(1);
const _defaultOpacity = 0.3;

final SurfacePreviewSettings defaultSurfacePreviewSettings = (
  glassStyle: SmartContextMenuGlassStyle(
    blur: _defaultBlur,
    color: _withOpacity(SmartContextMenuDefaults.glassTint, _defaultOpacity),
  ),
  // Keep the theme's automatic highlight until the slider is edited.
  glassEdgeHighlight: null,
  standardStyle: SmartContextMenuStandardStyle(
    blur: _defaultBlur,
    color: _withOpacity(SmartContextMenuDefaults.menuColor, _defaultOpacity),
  ),
);

Color _withOpacity(Color color, double alpha) => color is CupertinoDynamicColor
    ? CupertinoDynamicColor.withBrightness(
        color: color.color.withValues(alpha: alpha),
        darkColor: color.darkColor.withValues(alpha: alpha),
      )
    : color.withValues(alpha: alpha);

final class SurfaceSettingsSheet extends StatefulWidget {
  final SmartContextMenuSurface surface;
  final SurfacePreviewSettings settings;

  const SurfaceSettingsSheet({
    super.key,
    required this.surface,
    required this.settings,
  });

  static String titleFor(SmartContextMenuSurface surface) => switch (surface) {
    SmartContextMenuSurface.standard => 'Standard settings',
    SmartContextMenuSurface.glass => 'Glass settings',
  };

  @override
  State<SurfaceSettingsSheet> createState() => _SurfaceSettingsSheetState();
}

final class _SurfaceSettingsSheetState extends State<SurfaceSettingsSheet> {
  static const _rgbHexLength = 6;
  static const _hexRadix = 16;
  static const _rgbMask = 0xFFFFFF;
  static const _opaqueAlphaMask = 0xFF000000;
  static const _degreesPerHalfTurn = 180.0;

  late var _glassStyle = widget.settings.glassStyle;
  late var _glassEdgeHighlight = widget.settings.glassEdgeHighlight;
  late var _standardStyle = widget.settings.standardStyle;
  late final _colorInput = TextEditingController(text: _hexRgb(_resolvedColor));

  bool get _isGlass => widget.surface == SmartContextMenuSurface.glass;
  bool get _colorIsValid => _colorInput.text.length == _rgbHexLength;
  Color get _color => _isGlass ? _glassStyle.color : _standardStyle.color;

  Color get _resolvedColor => CupertinoDynamicColor.resolve(_color, context);

  static String _hexRgb(Color color) => (color.toARGB32() & _rgbMask)
      .toRadixString(_hexRadix)
      .padLeft(_rgbHexLength, '0')
      .toUpperCase();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_color is CupertinoDynamicColor && _colorIsValid) {
      final rgb = _hexRgb(_resolvedColor);
      if (rgb != _colorInput.text) _colorInput.text = rgb;
    }
  }

  @override
  void dispose() {
    _colorInput.dispose();
    super.dispose();
  }

  void _apply() {
    Navigator.of(context).pop<SurfacePreviewSettings>((
      glassStyle: _glassStyle,
      glassEdgeHighlight: _glassEdgeHighlight,
      standardStyle: _standardStyle,
    ));
  }

  void _reset() {
    setState(() {
      if (_isGlass) {
        _glassStyle = defaultSurfacePreviewSettings.glassStyle;
        _glassEdgeHighlight = defaultSurfacePreviewSettings.glassEdgeHighlight;
      } else {
        _standardStyle = defaultSurfacePreviewSettings.standardStyle;
      }
      _colorInput.text = _hexRgb(_resolvedColor);
    });
  }

  void _setColorRgb(String value) {
    setState(() {
      if (value.length == _rgbHexLength) {
        final rgb = int.parse(value, radix: _hexRadix);
        final color = Color(_opaqueAlphaMask | rgb);
        _setColor(color.withValues(alpha: _resolvedColor.a));
      }
    });
  }

  void _setColorOpacity(double alpha) {
    setState(() => _setColor(_withOpacity(_color, alpha)));
  }

  void _setColor(Color color) {
    if (_isGlass) {
      _glassStyle = _glassStyle.copyWith(color: color);
    } else {
      _standardStyle = _standardStyle.copyWith(color: color);
    }
  }

  void _setBlur(double value) {
    final blur = SmartContextMenuBlur(value);
    setState(() {
      if (_isGlass) {
        _glassStyle = _glassStyle.copyWith(blur: blur);
      } else {
        _standardStyle = _standardStyle.copyWith(blur: blur);
      }
    });
  }

  void _setLightDirection(double degrees) {
    final light = Offset.fromDirection(degrees * math.pi / _degreesPerHalfTurn);
    setState(() {
      if (_isGlass) {
        _glassStyle = _glassStyle.copyWith(lightDirection: light);
      } else {
        _standardStyle = _standardStyle.copyWith(lightDirection: light);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const maxSheetWidth = 520.0;
    const maxHeightFraction = 0.8;
    const sheetBorderRadius = BorderRadius.vertical(top: Radius.circular(12));

    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final availableHeight =
        media.size.height - media.viewPadding.top - keyboardInset;
    final maxHeight = math.min(
      media.size.height * maxHeightFraction,
      math.max(0.0, availableHeight),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxSheetWidth,
          maxHeight: maxHeight,
        ),
        child: ClipRRect(
          borderRadius: sheetBorderRadius,
          child: ColoredBox(
            color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  Flexible(child: _buildOptions()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    const headerPadding = EdgeInsets.fromLTRB(8, 8, 8, 0);

    return Padding(
      padding: headerPadding,
      child: Row(
        children: [
          CupertinoButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          Expanded(
            child: Text(
              SurfaceSettingsSheet.titleFor(widget.surface),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
            ),
          ),
          CupertinoButton(
            onPressed: _colorIsValid ? _apply : null,
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Widget _buildOptions() {
    return ListView(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        _buildOpticsSection(),
        _buildColorSection(),
        CupertinoButton(onPressed: _reset, child: const Text('Reset')),
      ],
    );
  }

  Widget _buildOpticsSection() {
    return CupertinoListSection.insetGrouped(
      header: const Text('Optics'),
      children: [
        _buildBlurSlider(),
        if (_isGlass) ..._buildGlassOptics() else _buildStandardEdgeHighlight(),
        _buildLightDirectionSlider(),
      ],
    );
  }

  Widget _buildBlurSlider() {
    const maxBlur = 12.0;
    const blurDivisions = 120;
    const blurFractionDigits = 1;

    final blur = _isGlass ? _glassStyle.blur : _standardStyle.blur;
    final sigma = (blur ?? SmartContextMenuBlur.none).sigmaX;
    return _slider(
      'Local blur',
      value: sigma,
      max: maxBlur,
      divisions: blurDivisions,
      display: sigma.toStringAsFixed(blurFractionDigits),
      onChanged: _setBlur,
    );
  }

  List<Widget> _buildGlassOptics() {
    const maxRefraction = 3.0;
    const refractionDivisions = 60;
    const maxHighlight = 3.0;
    const highlightDivisions = 60;
    const darkModeHighlight = 0.45;
    const maxRimWidth = 16.0;
    const rimWidthDivisions = 160;
    const maxBevelWidth = 48.0;
    const bevelWidthDivisions = 48;
    const multiplierFractionDigits = 2;
    const rimWidthFractionDigits = 1;
    const bevelWidthFractionDigits = 0;

    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    // The public getter exposes the light default.
    final highlight =
        _glassEdgeHighlight ??
        (dark ? darkModeHighlight : _glassStyle.edgeHighlight);

    return [
      _slider(
        'Refraction',
        value: _glassStyle.refraction,
        max: maxRefraction,
        divisions: refractionDivisions,
        display:
            '${_glassStyle.refraction.toStringAsFixed(multiplierFractionDigits)}×',
        onChanged: (value) => setState(
          () => _glassStyle = _glassStyle.copyWith(refraction: value),
        ),
      ),
      _slider(
        'Edge highlight',
        value: highlight,
        max: maxHighlight,
        divisions: highlightDivisions,
        display: '${highlight.toStringAsFixed(multiplierFractionDigits)}×',
        onChanged: (value) => setState(() => _glassEdgeHighlight = value),
      ),
      _slider(
        'Rim width',
        value: _glassStyle.rimWidth,
        max: maxRimWidth,
        divisions: rimWidthDivisions,
        display:
            '${_glassStyle.rimWidth.toStringAsFixed(rimWidthFractionDigits)} px',
        onChanged: (value) =>
            setState(() => _glassStyle = _glassStyle.copyWith(rimWidth: value)),
      ),
      _slider(
        'Bevel width',
        value: _glassStyle.bevelWidth,
        max: maxBevelWidth,
        divisions: bevelWidthDivisions,
        display:
            '${_glassStyle.bevelWidth.toStringAsFixed(bevelWidthFractionDigits)} px',
        onChanged: (value) => setState(
          () => _glassStyle = _glassStyle.copyWith(bevelWidth: value),
        ),
      ),
    ];
  }

  Widget _buildStandardEdgeHighlight() {
    return CupertinoListTile(
      title: const Text('Edge highlight'),
      trailing: CupertinoSwitch(
        value: _standardStyle.showEdgeHighlight,
        onChanged: (value) => setState(
          () => _standardStyle = _standardStyle.copyWith(
            showEdgeHighlight: value,
          ),
        ),
      ),
    );
  }

  Widget _buildLightDirectionSlider() {
    const directionDivisions = 360;

    final light = _isGlass
        ? _glassStyle.lightDirection
        : _standardStyle.lightDirection;
    final direction = light.direction * _degreesPerHalfTurn / math.pi;
    final canEdit = _isGlass || _standardStyle.showEdgeHighlight;
    return _slider(
      'Light direction',
      value: direction,
      min: -_degreesPerHalfTurn,
      max: _degreesPerHalfTurn,
      divisions: directionDivisions,
      display: '${direction.round()}°',
      onChanged: canEdit ? _setLightDirection : null,
    );
  }

  Widget _buildColorSection() {
    const fullOpacity = 1.0;
    const percentScale = 100;

    final label = _isGlass ? 'Tint' : 'Fill';
    final opacity = _resolvedColor.a;
    return CupertinoListSection.insetGrouped(
      header: Text(label),
      children: [
        _buildColorField(label),
        _slider(
          '$label opacity',
          value: opacity,
          max: fullOpacity,
          divisions: percentScale,
          display: '${(opacity * percentScale).round()}%',
          onChanged: _setColorOpacity,
        ),
      ],
    );
  }

  Widget _buildColorField(String label) {
    const fieldWidth = 116.0;
    const prefixPadding = EdgeInsetsDirectional.only(start: 8);

    return CupertinoListTile(
      title: Text('$label color'),
      subtitle: _colorIsValid ? null : const Text('Enter six hex digits'),
      trailing: SizedBox(
        width: fieldWidth,
        child: CupertinoTextField(
          controller: _colorInput,
          prefix: const Padding(padding: prefixPadding, child: Text('#')),
          maxLength: _rgbHexLength,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
          ],
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          onChanged: _setColorRgb,
        ),
      ),
    );
  }

  Widget _slider(
    String title, {
    required double value,
    double min = 0,
    required double max,
    required int divisions,
    required String display,
    required ValueChanged<double>? onChanged,
  }) {
    const sliderPadding = EdgeInsets.fromLTRB(16, 10, 16, 0);

    return Padding(
      padding: sliderPadding,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title)),
              Text(
                display,
                style: TextStyle(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: Semantics(
              label: title,
              child: CupertinoSlider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
