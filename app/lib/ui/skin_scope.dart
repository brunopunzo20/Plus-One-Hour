import 'package:flutter/widgets.dart';

import '../clock/clock_skins.dart';

/// Rende lo stile corrente disponibile a tutte le schermate.
/// Quando lo stile cambia, l'albero sotto viene ricostruito.
class SkinScope extends InheritedWidget {
  const SkinScope({super.key, required this.skin, required super.child});

  final ClockSkin skin;

  static ClockSkin skinOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SkinScope>();
    return scope?.skin ?? ClockSkin.night;
  }

  /// Palette dello stile corrente.
  static ClockPalette of(BuildContext context) => ClockPalette.of(skinOf(context));

  @override
  bool updateShouldNotify(SkinScope old) => old.skin != skin;
}
