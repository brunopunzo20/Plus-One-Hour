import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/calendar/event_model.dart';
import 'package:plus_one_hour/core/fictional_time.dart';

// Evento alle 12:30 fittizie del 19/12/2026 (= 12:00 reali), durata 60 min fittizi.
CalendarEvent event({Recurrence r = Recurrence.none}) => CalendarEvent(
      id: 'e1',
      title: 'Riunione',
      start: FictionalTime.realInstantOnDay(
        DateTime(2026, 12, 19),
        FictionalTime.fromHourMinute(12, 30),
      ),
      duration: const Duration(hours: 1),
      colorValue: 0xFFFFB547,
      recurrence: r,
    );

void main() {
  group('Occorrenze', () {
    test('un evento singolo cade solo nel suo giorno', () {
      final e = event();
      expect(e.occurrenceStartOn(DateTime(2026, 12, 19)), isNotNull);
      expect(e.occurrenceStartOn(DateTime(2026, 12, 20)), isNull);
      expect(e.occurrenceStartOn(DateTime(2026, 12, 18)), isNull);
    });

    test('un evento giornaliero cade ogni giorno dal primo in poi', () {
      final e = event(r: Recurrence.daily);
      expect(e.occurrenceStartOn(DateTime(2026, 12, 19)), isNotNull);
      expect(e.occurrenceStartOn(DateTime(2027, 1, 15)), isNotNull);
      expect(e.occurrenceStartOn(DateTime(2026, 12, 18)), isNull);
    });

    test('un evento settimanale cade solo lo stesso giorno della settimana', () {
      final e = event(r: Recurrence.weekly); // 19/12/2026 è sabato
      expect(e.occurrenceStartOn(DateTime(2026, 12, 26)), isNotNull);
      expect(e.occurrenceStartOn(DateTime(2026, 12, 20)), isNull);
    });

    test('ogni occorrenza mantiene la stessa ora fittizia', () {
      final e = event(r: Recurrence.daily);
      final start = e.occurrenceStartOn(DateTime(2027, 3, 3))!;
      expect(FictionalTime.fromRealDateTime(start).format(), '12:30:00');
    });

    test('la fine è inizio più la durata reale (60 fittizi = 57:36 reali)', () {
      final e = event();
      final start = e.occurrenceStartOn(DateTime(2026, 12, 19))!;
      expect(e.endFrom(start).difference(start), const Duration(minutes: 57, seconds: 36));
    });
  });

  group('occurrencesOn', () {
    test('restituisce le occorrenze del giorno in ordine di inizio', () {
      final late = CalendarEvent(
        id: 'b',
        title: 'Tardi',
        start: FictionalTime.realInstantOnDay(
          DateTime(2026, 12, 19),
          FictionalTime.fromHourMinute(18, 0),
        ),
        duration: const Duration(minutes: 30),
        colorValue: 0xFF4FD1C5,
      );
      final list = occurrencesOn([late, event()], DateTime(2026, 12, 19));
      expect(list.map((o) => o.event.title), ['Riunione', 'Tardi']);
    });

    test('un giorno senza eventi è vuoto', () {
      expect(occurrencesOn([event()], DateTime(2026, 12, 25)), isEmpty);
    });
  });

  test('il JSON di un evento fa il giro completo', () {
    final e = event(r: Recurrence.weekly);
    final back = CalendarEvent.fromJson(e.toJson());
    expect(back.id, e.id);
    expect(back.title, e.title);
    expect(back.start, e.start);
    expect(back.duration, e.duration);
    expect(back.colorValue, e.colorValue);
    expect(back.recurrence, e.recurrence);
  });
}
