import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/core/fictional_time.dart';

FictionalTime at(int h, int m, [int s = 0, int ms = 0]) =>
    FictionalTime.fromRealDateTime(DateTime(2026, 12, 19, h, m, s, ms));

void main() {
  group('Conversione ora reale → fittizia', () {
    test('mezzanotte reale è mezzanotte fittizia', () {
      final t = at(0, 0);
      expect(t.format(), '00:00:00');
      expect(t.dayFraction, 0.0);
    });

    test('mezzogiorno reale è 12:30 fittizie (12 h × 25/24 = 12,5 h)', () {
      final t = at(12, 0);
      expect(t.hour, 12);
      expect(t.minute, 30);
      expect(t.second, 0);
      expect(t.format(), '12:30:00');
    });

    test('a metà giorno reale la frazione fittizia è 0,5', () {
      expect(at(12, 0).dayFraction, 0.5);
    });

    test('23:30 reali cadono nell\'ora +1 (slot 24)', () {
      final t = at(23, 30);
      expect(t.hour, 24);
      expect(t.isPlusOneHour, isTrue);
    });

    test('prima dell\'ora +1 non si è nello slot 24', () {
      expect(at(12, 0).isPlusOneHour, isFalse);
      expect(at(22, 0).isPlusOneHour, isFalse);
    });

    test('l\'ultimo istante reale resta dentro il giorno fittizio', () {
      final t = at(23, 59, 59, 999);
      expect(t.hour, 24);
      expect(t.dayFraction, lessThan(1.0));
      expect(t.dayFraction, greaterThan(0.99));
    });
  });

  group('Durate', () {
    test('60 minuti fittizi sono 57 minuti e 36 secondi reali', () {
      expect(
        FictionalTime.toRealDuration(const Duration(hours: 1)),
        const Duration(minutes: 57, seconds: 36),
      );
    });

    test('57 minuti e 36 secondi reali sono 60 minuti fittizi', () {
      expect(
        FictionalTime.toFictionalDuration(
          const Duration(minutes: 57, seconds: 36),
        ),
        const Duration(hours: 1),
      );
    });

    test('la conversione reale → fittizio → reale è stabile per durate esatte', () {
      const d = Duration(minutes: 25);
      final back = FictionalTime.toRealDuration(
        FictionalTime.toFictionalDuration(d),
      );
      expect(back, d);
    });

    test('un\'ora fittizia è più corta di un\'ora reale', () {
      expect(
        FictionalTime.toRealDuration(const Duration(hours: 1)) <
            const Duration(hours: 1),
        isTrue,
      );
    });
  });

  group('Istante reale da ora fittizia', () {
    test('12:30 fittizie del 19/12 sono 12:00 reali del 19/12', () {
      expect(
        FictionalTime.realInstantOnDay(
          DateTime(2026, 12, 19),
          FictionalTime.fromHourMinute(12, 30),
        ),
        DateTime(2026, 12, 19, 12, 0),
      );
    });

    test('il ritorno fittizio → reale → fittizio è stabile', () {
      final t = FictionalTime.fromHourMinute(24, 30);
      final real = FictionalTime.realInstantOnDay(DateTime(2026, 12, 19), t);
      expect(FictionalTime.fromRealDateTime(real), t);
    });
  });

  group('Formato e uguaglianza', () {
    test('format usa due cifre per ogni campo', () {
      expect(at(9, 5, 7).format().length, 8);
    });

    test('due istanti uguali sono uguali', () {
      expect(at(10, 0), equals(at(10, 0)));
    });

    test('fromFictionalMicros riporta valori fuori dal giorno dentro il giorno', () {
      final t = FictionalTime.fromFictionalMicros(
        FictionalTime.fictionalDayMicros + 1000000,
      );
      expect(t.format(), '00:00:01');
    });
  });
}
