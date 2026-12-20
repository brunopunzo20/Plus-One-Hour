import 'package:flutter/material.dart';

import '../clock/clock_painter.dart';
import '../clock/clock_skins.dart';
import '../core/fictional_time.dart';
import '../ui/skin_scope.dart';
import 'skin_store.dart';

/// Scelta dello stile del quadrante, con anteprime.
class SkinsScreen extends StatelessWidget {
  const SkinsScreen({super.key, required this.store});

  final SkinStore store;

  @override
  Widget build(BuildContext context) {
    final p = SkinScope.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.hand,
        title: Text('Stili', style: TextStyle(color: p.hand, letterSpacing: 2)),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final time = FictionalTime.fromRealDateTime(DateTime.now());
          return GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
            children: [
              for (final skin in ClockSkin.values)
                _SkinCard(
                  key: Key('skin-${skin.name}'),
                  skin: skin,
                  time: time,
                  selected: store.skin == skin,
                  onTap: () => store.select(skin),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({
    super.key,
    required this.skin,
    required this.time,
    required this.selected,
    required this.onTap,
  });

  final ClockSkin skin;
  final FictionalTime time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = SkinScope.of(context);
    final preview = ClockPalette.of(skin);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: preview.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? current.accent : current.subtleText.withValues(alpha: 0.2),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SizedBox.expand(
                child: CustomPaint(
                  painter: ClockPainter(time: time, palette: preview),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              skin.label,
              style: TextStyle(color: preview.hand, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
