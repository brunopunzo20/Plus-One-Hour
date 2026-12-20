import '../core/fictional_time.dart';

/// Ricorrenza di un evento.
enum Recurrence { none, daily, weekly }

/// Evento del calendario.
/// [start] è l'istante reale della prima occorrenza; [duration] è una durata fittizia.
/// Un'occorrenza mantiene la stessa ora fittizia, quindi anche la stessa ora reale.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.duration,
    required this.colorValue,
    this.recurrence = Recurrence.none,
  });

  final String id;
  final String title;
  final DateTime start;
  final Duration duration;
  final int colorValue;
  final Recurrence recurrence;

  CalendarEvent copyWith({
    String? title,
    DateTime? start,
    Duration? duration,
    int? colorValue,
    Recurrence? recurrence,
  }) {
    return CalendarEvent(
      id: id,
      title: title ?? this.title,
      start: start ?? this.start,
      duration: duration ?? this.duration,
      colorValue: colorValue ?? this.colorValue,
      recurrence: recurrence ?? this.recurrence,
    );
  }

  /// Inizio dell'occorrenza nel giorno [day], o null se l'evento non cade quel giorno.
  DateTime? occurrenceStartOn(DateTime day) {
    final d = _dateOnly(day);
    final s = _dateOnly(start);
    if (d.isBefore(s)) return null;
    final occurs = switch (recurrence) {
      Recurrence.none => d == s,
      Recurrence.daily => true,
      Recurrence.weekly => d.weekday == s.weekday,
    };
    if (!occurs) return null;
    return FictionalTime.realInstantOnDay(
      d,
      FictionalTime.fromRealDateTime(start),
    );
  }

  /// Fine reale di un'occorrenza che inizia in [occurrenceStart].
  DateTime endFrom(DateTime occurrenceStart) =>
      occurrenceStart.add(FictionalTime.toRealDuration(duration));

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toUtc().toIso8601String(),
        'durationMs': duration.inMilliseconds,
        'color': colorValue,
        'recurrence': recurrence.name,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      start: DateTime.parse(json['start'] as String).toLocal(),
      duration: Duration(milliseconds: json['durationMs'] as int),
      colorValue: json['color'] as int,
      recurrence: Recurrence.values.byName(json['recurrence'] as String),
    );
  }
}

/// Un'occorrenza di un evento in un giorno preciso.
class Occurrence {
  const Occurrence({required this.event, required this.start, required this.end});

  final CalendarEvent event;
  final DateTime start;
  final DateTime end;
}

/// Occorrenze che cadono in [day], in ordine di inizio.
List<Occurrence> occurrencesOn(Iterable<CalendarEvent> events, DateTime day) {
  final result = <Occurrence>[];
  for (final e in events) {
    final start = e.occurrenceStartOn(day);
    if (start != null) {
      result.add(Occurrence(event: e, start: start, end: e.endFrom(start)));
    }
  }
  result.sort((a, b) => a.start.compareTo(b.start));
  return result;
}
