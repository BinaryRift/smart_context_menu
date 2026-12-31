import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() {
  test('has English defaults', () {
    const labels = SmartContextMenuLabels();

    expect(labels.showMenuHint, 'Show menu');
    expect(labels.menu, 'Context menu');
    expect(labels.submenu, 'Submenu');
    expect(labels.preview, 'Preview');
    expect(labels.barrierDismissLabel, 'Dismiss');
    expect(labels.destructiveHint, 'Destructive action');
    expect(labels.submenuHint, 'Opens submenu');
    expect(labels.back, 'Back');
    expect(labels.retry, 'Try again');
    expect(labels.loading, 'Loading…');
    expect(labels.error, 'Could not load');
    expect(labels.empty, 'No items');
    expect(labels.rowLoading, 'Loading…');
    expect(labels.rowError, 'Error');
    expect(labels.rowRetry, 'Retry');
    expect(labels.rowEmpty, 'No items');
  });

  test('a partial translation keeps the other labels', () {
    const original = SmartContextMenuLabels(
      showMenuHint: 'Show actions',
      menu: 'Actions',
      submenu: 'More',
      preview: 'Open',
      barrierDismissLabel: 'Close',
      destructiveHint: 'Danger',
      submenuHint: 'More options',
      back: 'A',
      retry: 'B',
      loading: 'C',
      error: 'D',
      empty: 'E',
      rowLoading: 'F',
      rowError: 'G',
      rowRetry: 'H',
      rowEmpty: 'I',
    );
    final copy = original.copyWith(back: 'Return');
    expect(copy.showMenuHint, 'Show actions');
    expect(copy.menu, 'Actions');
    expect(copy.submenu, 'More');
    expect(copy.preview, 'Open');
    expect(copy.barrierDismissLabel, 'Close');
    expect(copy.destructiveHint, 'Danger');
    expect(copy.submenuHint, 'More options');
    expect(copy.back, 'Return');
    expect(copy.retry, 'B');
    expect(copy.loading, 'C');
    expect(copy.error, 'D');
    expect(copy.empty, 'E');
    expect(copy.rowLoading, 'F');
    expect(copy.rowError, 'G');
    expect(copy.rowRetry, 'H');
    expect(copy.rowEmpty, 'I');
    expect(original.back, 'A');

    final translated = copy.copyWith(
      showMenuHint: 'Mostrar menú',
      menu: 'Menú',
      submenu: 'Submenú',
      preview: 'Vista previa',
      barrierDismissLabel: 'Cerrar',
      destructiveHint: 'Acción destructiva',
      submenuHint: 'Abre un submenú',
    );
    expect(translated.showMenuHint, 'Mostrar menú');
    expect(translated.menu, 'Menú');
    expect(translated.submenu, 'Submenú');
    expect(translated.preview, 'Vista previa');
    expect(translated.barrierDismissLabel, 'Cerrar');
    expect(translated.destructiveHint, 'Acción destructiva');
    expect(translated.submenuHint, 'Abre un submenú');
    expect(translated.back, 'Return');
  });
}
