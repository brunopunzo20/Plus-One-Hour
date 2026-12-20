import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/timer/timer_model.dart';

void main() {
  final t0 = DateTime(2026, 12, 19, 10);

  ActiveTimer hour({DateTime? startedAt, Duration elapsed = Duration.zero}) => ActiveTimer(
        id: 't',
        title: 'Studio',
        fictionalDuration: const Duration(hours: 1),
        elapsedReal: elapsed,
        startedAt: startedAt,
      );

  test('un\'ora fittizia dura 57:36 reali', () {
    expect(hour().realDuration, const Duration(minutes: 57, seconds: 36));
  });

  test('a inizio timer restano 60 minuti fittizi', () {
    final a = hour(startedAt: t0);
    expect(a.remainingFictionalAt(t0), const Duration(hours: 1));
  });

  test('dopo 28:48 reali (metà) restano 30 minuti fittizi', () {
    final a = hour(startedAt: t0);
    final now = t0.add(const Duration(minutes: 28, seconds: 48));
    expect(a.remainingFictionalAt(now), const Duration(minutes: 30));
  });

  test('alla fine reale il tempo fittizio rimasto è zero', () {
    final a = hour(startedAt: t0);
    final end = t0.add(const Duration(minutes: 57, seconds: 36));
    expect(a.isFinishedAt(end), isTrue);
    expect(a.remainingFictionalAt(end), Duration.zero);
    expect(a.isFinishedAt(t0), isFalse);
  });

  test('il tempo rimasto non va mai sotto zero', () {
    final a = hour(startedAt: t0);
    final late = t0.add(const Duration(hours: 3));
    expect(a.remainingRealAt(late), Duration.zero);
  });

  test('la fine è inizio più il tempo reale rimasto', () {
    final a = hour(startedAt: t0);
    expect(a.endsAt(t0), t0.add(const Duration(minutes: 57, seconds: 36)));
  });

  test('pausa congela il tempo e ripresa lo riprende', () {
    final a = hour(startedAt: t0);
    final paused = a.pause(t0.add(const Duration(minutes: 10)));
    expect(paused.running, isFalse);
    // Dopo 50 minuti di pausa il tempo rimasto non cambia.
    final later = t0.add(const Duration(minutes: 60));
    expect(paused.elapsedAt(later), const Duration(minutes: 10));
    final resumed = paused.resume(later);
    expect(resumed.running, isTrue);
    expect(resumed.elapsedAt(later.add(const Duration(minutes: 5))), const Duration(minutes: 15));
  });

  test('pausare un timer già in pausa non cambia nulla', () {
    final a = hour();
    expect(identical(a.pause(t0), a), isTrue);
  });

  test('il JSON di un timer fa il giro completo', () {
    final a = hour(startedAt: t0, elapsed: const Duration(minutes: 3));
    final back = ActiveTimer.fromJson(a.toJson());
    expect(back.title, a.title);
    expect(back.fictionalDuration, a.fictionalDuration);
    expect(back.elapsedReal, a.elapsedReal);
    expect(back.startedAt, a.startedAt);
  });

  test('un\'attività conosce la sua durata reale', () {
    const p = ActivityPreset(id: 'p', title: 'Lettura', fictionalMinutes: 60);
    expect(p.realDuration, const Duration(minutes: 57, seconds: 36));
    expect(ActivityPreset.fromJson(p.toJson()).fictionalMinutes, 60);
  });
}
