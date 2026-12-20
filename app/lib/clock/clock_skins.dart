import 'package:flutter/material.dart';

/// Stili disponibili per il quadrante.
enum ClockSkin { night, paper, neon, minimal }

extension ClockSkinLabel on ClockSkin {
  String get label => switch (this) {
        ClockSkin.night => 'Notturno',
        ClockSkin.paper => 'Carta',
        ClockSkin.neon => 'Neon',
        ClockSkin.minimal => 'Minimal',
      };
}

/// Colori di uno stile. Tutti i colori dell'orologio e delle schermate passano da qui.
class ClockPalette {
  const ClockPalette({
    required this.faceCenter,
    required this.faceEdge,
    required this.tick,
    required this.numeral,
    required this.hand,
    required this.accent,
    required this.background,
    required this.subtleText,
  });

  final Color faceCenter;
  final Color faceEdge;
  final Color tick;
  final Color numeral;
  final Color hand;
  final Color accent;
  final Color background;
  final Color subtleText;

  static ClockPalette of(ClockSkin skin) {
    switch (skin) {
      case ClockSkin.night:
        return const ClockPalette(
          faceCenter: Color(0xFF221A44),
          faceEdge: Color(0xFF0A0817),
          tick: Color(0xFFF4ECD8),
          numeral: Color(0x8CF4ECD8),
          hand: Color(0xFFF4ECD8),
          accent: Color(0xFFFFB547),
          background: Color(0xFF07070F),
          subtleText: Color(0x80F4ECD8),
        );
      case ClockSkin.paper:
        return const ClockPalette(
          faceCenter: Color(0xFFFBF5E6),
          faceEdge: Color(0xFFEFE4C8),
          tick: Color(0xFF3B2F24),
          numeral: Color(0x993B2F24),
          hand: Color(0xFF3B2F24),
          accent: Color(0xFFB5462B),
          background: Color(0xFFF3EBD6),
          subtleText: Color(0x803B2F24),
        );
      case ClockSkin.neon:
        return const ClockPalette(
          faceCenter: Color(0xFF12001F),
          faceEdge: Color(0xFF000000),
          tick: Color(0xFF3CF2FF),
          numeral: Color(0x993CF2FF),
          hand: Color(0xFFFFFFFF),
          accent: Color(0xFFFF2BD6),
          background: Color(0xFF000000),
          subtleText: Color(0x803CF2FF),
        );
      case ClockSkin.minimal:
        return const ClockPalette(
          faceCenter: Color(0xFFFFFFFF),
          faceEdge: Color(0xFFF2F2F2),
          tick: Color(0xFF222222),
          numeral: Color(0x99222222),
          hand: Color(0xFF222222),
          accent: Color(0xFFE5484D),
          background: Color(0xFFFAFAFA),
          subtleText: Color(0x80222222),
        );
    }
  }
}
