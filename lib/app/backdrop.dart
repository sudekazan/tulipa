import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The colours behind the tiles. They change as the player gets further.
class Backdrop {
  const Backdrop({
    required this.background,
    required this.tray,
    required this.traySlot,
  });

  factory Backdrop.forLevel(int level) =>
      _all[(level - 1) ~/ levelsEach % _all.length];

  /// The background changes after this many levels.
  static const levelsEach = 10;

  static const blue = Backdrop(
    background: AppColors.background,
    tray: AppColors.tray,
    traySlot: AppColors.traySlot,
  );

  static const _all = [
    blue,
    // Green
    Backdrop(
      background: Color(0xFF1F5C4A),
      tray: Color(0xFF144236),
      traySlot: Color(0xFF2A5649),
    ),
    // Plum
    Backdrop(
      background: Color(0xFF5A3354),
      tray: Color(0xFF41233C),
      traySlot: Color(0xFF553A50),
    ),
    // Indigo
    Backdrop(
      background: Color(0xFF2F4478),
      tray: Color(0xFF202F56),
      traySlot: Color(0xFF374669),
    ),
    // Brown
    Backdrop(
      background: Color(0xFF6A4A2C),
      tray: Color(0xFF4D3520),
      traySlot: Color(0xFF614A36),
    ),
  ];

  final Color background;
  final Color tray;
  final Color traySlot;

  static Backdrop of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BackdropScope>()?.backdrop ??
      blue;
}

class BackdropScope extends InheritedWidget {
  const BackdropScope({
    super.key,
    required this.backdrop,
    required super.child,
  });

  final Backdrop backdrop;

  @override
  bool updateShouldNotify(BackdropScope oldWidget) =>
      oldWidget.backdrop != backdrop;
}
