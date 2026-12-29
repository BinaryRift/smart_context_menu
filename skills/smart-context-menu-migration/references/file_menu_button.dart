// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

enum FileAction { share, rename }

class FileMenuButton extends StatefulWidget {
  const FileMenuButton({
    super.key,
    required this.moreLabel,
    required this.shareLabel,
    required this.renameLabel,
    required this.canRename,
    required this.onSelected,
    this.onCanceled,
    this.enabled = true,
  });

  final String moreLabel;
  final String shareLabel;
  final String renameLabel;
  final bool canRename;
  final ValueChanged<FileAction> onSelected;
  final VoidCallback? onCanceled;
  final bool enabled;

  @override
  State<FileMenuButton> createState() => _FileMenuButtonState();
}

class _FileMenuButtonState extends State<FileMenuButton> {
  final _menu = SmartContextMenuController();
  bool _pending = false;
  FileAction? _choice;

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  Future<void> _select(FileAction value) async {
    if (_choice != null) return;
    _choice = value;
    await _menu.close();
  }

  Future<FileAction?> _pick() async {
    _choice = null;
    await _menu.open();
    return _choice;
  }

  Future<void> _show() async {
    if (_pending) return;
    _pending = true;
    final onSelected = widget.onSelected;
    final onCanceled = widget.onCanceled;
    try {
      final result = await _pick();
      if (!mounted) return;
      if (result == null) {
        onCanceled?.call();
      } else {
        onSelected(result);
      }
    } finally {
      _pending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SmartContextMenu(
      controller: _menu,
      config: SmartContextMenuTheme.of(context).config.copyWith(
        activationMode: SmartContextMenuActivationMode.manual,
        barrierDismissible: true,
      ),
      items: [
        SmartContextMenuItem.simple(
          title: widget.shareLabel,
          closeOnTap: false,
          onTap: () => _select(FileAction.share),
        ),
        SmartContextMenuItem.simple(
          title: widget.renameLabel,
          isDisabled: !widget.canRename,
          closeOnTap: false,
          onTap: () => _select(FileAction.rename),
        ),
      ],
      // Isolate the button's press repaint from the preview capture.
      child: RepaintBoundary(
        child: IconButton(
          tooltip: widget.moreLabel,
          onPressed: widget.enabled ? _show : null,
          icon: const Icon(Icons.more_vert),
        ),
      ),
    );
  }
}
