// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

/// The toolbar opens the menu for the article card in the page body.
class ArticlePage extends StatefulWidget {
  const ArticlePage({
    super.key,
    required this.card,
    required this.items,
    required this.moreLabel,
  });

  final Widget card;
  final List<SmartContextMenuItem> items;
  final String moreLabel;

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  final _menu = SmartContextMenuController();

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (widget.items.isNotEmpty)
            TextButton(onPressed: _menu.open, child: Text(widget.moreLabel)),
        ],
      ),
      body: Center(
        child: SmartContextMenu(
          controller: _menu,
          items: widget.items,
          child: widget.card,
        ),
      ),
    );
  }
}
