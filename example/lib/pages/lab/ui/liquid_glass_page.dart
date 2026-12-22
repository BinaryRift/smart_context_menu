import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../settings/ui/widgets/settings_button.dart';
import 'glass_shader_page.dart';
import 'surface_settings_sheet.dart';

/// Compares the same menu and background in the real overlay.
final class LiquidGlassPage extends StatefulWidget {
  const LiquidGlassPage({super.key});

  @override
  State<LiquidGlassPage> createState() => _LiquidGlassPageState();
}

final class _LiquidGlassPageState extends State<LiquidGlassPage>
    with SingleTickerProviderStateMixin {
  static const _webExperiment = kIsWeb && bool.fromEnvironment('SCM_WEB_GLASS');
  static const _standardDimming = SmartContextMenuDefaults.backgroundColor;
  static final _halfDimming = CupertinoDynamicColor.withBrightness(
    color: _standardDimming.color.withValues(
      alpha: _standardDimming.color.a / 2,
    ),
    darkColor: _standardDimming.darkColor.withValues(
      alpha: _standardDimming.darkColor.a / 2,
    ),
  );

  var _surface = SmartContextMenuSurface.glass;
  bool _useSoftBackground = false;
  AnimationController? _motion;
  var _settings = defaultSurfacePreviewSettings;

  void _animateStripes(bool enabled) {
    final controller = _motion ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    );
    setState(() {
      if (enabled) {
        controller.repeat(reverse: true);
      } else {
        controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _motion?.dispose();
    super.dispose();
  }

  SmartContextMenuSurface get _settingsSurface =>
      kIsWeb && !_webExperiment ? SmartContextMenuSurface.standard : _surface;

  Future<void> _editSurface() async {
    final surface = _settingsSurface;
    final settings = await showCupertinoModalPopup<SurfacePreviewSettings>(
      context: context,
      builder: (_) =>
          SurfaceSettingsSheet(surface: surface, settings: _settings),
    );
    if (mounted && settings != null) {
      setState(() => _settings = settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Liquid Glass'),
        trailing: SettingsButton(),
      ),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildOptions()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Preview',
                          style: CupertinoTheme.of(
                            context,
                          ).textTheme.navTitleTextStyle,
                        ),
                      ),
                    ),
                    if (kIsWeb || ui.ImageFilter.isShaderFilterSupported)
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.of(context).push<void>(
                          CupertinoPageRoute<void>(
                            builder: (_) => const GlassShaderPage(
                              pattern: _ContrastPattern(),
                            ),
                          ),
                        ),
                        child: const Text('Shader test'),
                      ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildPreview(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomPaint(
          painter: _ContrastPattern(motion: _motion),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 320),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: _buildMenu(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptions() {
    return CupertinoListSection.insetGrouped(
      header: const Text('Options'),
      footer: _webExperiment
          ? const Text(
              'Use Open menu to compare the moving stripes inside and outside '
              'the glass. Shader test uses a fixed image.',
            )
          : kIsWeb
          ? const Text(
              'Web menus use Standard. '
              'Shader test uses a fixed image.',
            )
          : null,
      children: [
        CupertinoListTile.notched(
          title: const Text('Surface'),
          trailing: CupertinoSlidingSegmentedControl<SmartContextMenuSurface>(
            groupValue: _surface,
            onValueChanged: (value) {
              if (value != null) setState(() => _surface = value);
            },
            children: const {
              SmartContextMenuSurface.standard: Text('Standard'),
              SmartContextMenuSurface.glass: Text('Glass'),
            },
          ),
        ),
        CupertinoListTile.notched(
          title: Text(SurfaceSettingsSheet.titleFor(_settingsSurface)),
          trailing: const CupertinoListTileChevron(),
          onTap: _editSurface,
        ),
        CupertinoListTile.notched(
          title: const Text('Half dimming + blur'),
          trailing: CupertinoSwitch(
            value: _useSoftBackground,
            onChanged: (value) => setState(() => _useSoftBackground = value),
          ),
        ),
        if (_webExperiment)
          CupertinoListTile.notched(
            title: const Text('Animate stripes'),
            trailing: CupertinoSwitch(
              value: _motion?.isAnimating ?? false,
              onChanged: _animateStripes,
            ),
          ),
      ],
    );
  }

  Widget _buildMenu(BuildContext context) {
    final theme = SmartContextMenuTheme.of(context);
    return SmartContextMenu(
      config: theme.copyWith(
        style: SmartContextMenuStyle(
          surface: _surface,
          glassStyle: _settings.glassStyle.copyWith(
            edgeHighlight: _settings.glassEdgeHighlight,
          ),
          standardStyle: _settings.standardStyle,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          backgroundColor: _useSoftBackground ? _halfDimming : _standardDimming,
          backgroundBlur: _useSoftBackground
              ? const SmartContextMenuBlur(1.15)
              : null,
        ),
      ),
      items: [
        _command('Copy', CupertinoIcons.doc_on_doc),
        _command('Duplicate', CupertinoIcons.plus_square_on_square),
        SmartContextMenuItem.submenu(
          title: 'Move to',
          leading: const Icon(CupertinoIcons.folder),
          children: [
            _command('Recents', CupertinoIcons.clock),
            _command('Projects', CupertinoIcons.folder),
            _command('Shared', CupertinoIcons.person_2),
            _command('Archive', CupertinoIcons.archivebox),
            _command('Downloads', CupertinoIcons.arrow_down_circle),
          ],
        ),
        SmartContextMenuItem.submenu(
          title: 'Browse folders',
          leading: const Icon(CupertinoIcons.folder_open),
          children: [
            for (var i = 1; i <= 18; i++)
              _command('Project $i', CupertinoIcons.folder),
          ],
        ),
      ],
      child: Builder(
        builder: (context) => CupertinoButton.filled(
          onPressed: () => SmartContextMenu.of(context).open(),
          child: const Text('Open menu'),
        ),
      ),
    );
  }

  SmartContextMenuItem _command(String title, IconData icon) =>
      SmartContextMenuItem.simple(title: title, leading: Icon(icon));
}

/// The diagonal stripes make small edge displacements easy to see. Different
/// colors and grid marks above and below the menu expose a flipped texture.
final class _ContrastPattern extends CustomPainter {
  final Animation<double>? motion;

  const _ContrastPattern({this.motion}) : super(repaint: motion);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDF3F7), Color(0xFF499AB1), Color(0xFF232149)],
        ).createShader(bounds),
    );

    const bands = [
      Color(0xFFF2C35D),
      Color(0xFF1A434D),
      Color(0xFFE88C73),
      Color(0xFF5B4EC0),
      Color(0xFF8AD8CF),
    ];
    final stripe = Paint()..strokeWidth = 23;
    for (var i = 0; i < bands.length; i++) {
      final y = size.height * (0.24 + i * 0.145) - 96 * (motion?.value ?? 0);
      canvas.drawLine(
        Offset(0, y + size.width * 0.25),
        Offset(size.width, y),
        stripe..color = bands[i],
      );
    }

    final grid = Paint()
      ..color = const Color(0x8CEEF8FC)
      ..strokeWidth = 1;
    for (var x = 20.0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 20.0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(_ContrastPattern oldDelegate) =>
      oldDelegate.motion != motion;
}
