/// Conversione tra tempo reale e tempo fittizio di Plus One Hour.
///
/// Un giorno fittizio dura 25 ore segnate, ma scorre in 24 ore reali:
///   fittizio = reale × 25 / 24
///   reale    = fittizio × 24 / 25
///
/// Nessuna dipendenza da Flutter: questa logica è testabile da sola.
/// Tutti i calcoli sono interi in microsecondi, per evitare errori di arrotondamento.
class FictionalTime {
  FictionalTime._(this._micros);

  /// Ore fittizie per giorno (slot 0..24).
  static const int hoursPerDay = 25;

  /// Ore reali per giorno.
  static const int realHoursPerDay = 24;

  static const int _microsPerSecond = 1000000;
  static const int _microsPerHour = 3600 * _microsPerSecond;

  /// Lunghezza del giorno fittizio in microsecondi (25 h).
  static const int fictionalDayMicros = hoursPerDay * _microsPerHour;

  /// Microsecondi fittizi trascorsi dalla mezzanotte fittizia, in [0, fictionalDayMicros).
  final int _micros;

  /// Ora fittizia da una data reale locale.
  factory FictionalTime.fromRealDateTime(DateTime dateTime) {
    final realMicros = _realMicrosOfDay(dateTime);
    return FictionalTime.fromFictionalMicros(
      realMicros * hoursPerDay ~/ realHoursPerDay,
    );
  }

  /// Ora fittizia da microsecondi fittizi dalla mezzanotte.
  /// Il valore viene riportato nel giorno fittizio [0, 25 h).
  factory FictionalTime.fromFictionalMicros(int micros) {
    final wrapped = ((micros % fictionalDayMicros) + fictionalDayMicros) %
        fictionalDayMicros;
    return FictionalTime._(wrapped);
  }

  /// Ora fittizia da ore e minuti fittizi (es. 14, 30).
  factory FictionalTime.fromHourMinute(int hour, int minute) {
    return FictionalTime.fromFictionalMicros(
      hour * _microsPerHour + minute * 60 * _microsPerSecond,
    );
  }

  /// Istante reale locale corrispondente a quest'ora fittizia nel giorno di [day].
  /// Esempio: 12:30 fittizie del 19/12 → 12:00 reali del 19/12.
  static DateTime realInstantOnDay(DateTime day, FictionalTime time) {
    final midnight = DateTime(day.year, day.month, day.day);
    return midnight.add(
      Duration(microseconds: time._micros * realHoursPerDay ~/ hoursPerDay),
    );
  }

  /// Microsecondi fittizi dalla mezzanotte fittizia.
  int get fictionalMicros => _micros;

  /// Ora fittizia, 0..24. Lo slot 24 è l'"ora +1".
  int get hour => _micros ~/ _microsPerHour;

  /// Minuto dentro l'ora fittizia, 0..59.
  int get minute => (_micros % _microsPerHour) ~/ (60 * _microsPerSecond);

  /// Secondo dentro il minuto, 0..59.
  int get second => (_micros % (60 * _microsPerSecond)) ~/ _microsPerSecond;

  /// Frazione del giorno fittizio trascorsa, in [0, 1).
  double get dayFraction => _micros / fictionalDayMicros;

  /// Vero nello slot "+1" (ultima ora del giorno fittizio).
  bool get isPlusOneHour => hour == hoursPerDay - 1;

  /// Testo "HH:MM:SS" fittizio.
  String format() {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(hour)}:${two(minute)}:${two(second)}';
  }

  /// Durata fittizia → durata reale che la copre.
  /// Esempio: 60 minuti fittizi → 57 minuti e 36 secondi reali.
  static Duration toRealDuration(Duration fictional) {
    return Duration(
      microseconds: fictional.inMicroseconds * realHoursPerDay ~/ hoursPerDay,
    );
  }

  /// Durata reale → durata fittizia che corrisponde.
  /// Esempio: 57 minuti e 36 secondi reali → 60 minuti fittizi.
  static Duration toFictionalDuration(Duration real) {
    return Duration(
      microseconds: real.inMicroseconds * hoursPerDay ~/ realHoursPerDay,
    );
  }

  static int _realMicrosOfDay(DateTime d) {
    return ((d.hour * 60 + d.minute) * 60 + d.second) * _microsPerSecond +
        d.millisecond * 1000 +
        d.microsecond;
  }

  @override
  bool operator ==(Object other) =>
      other is FictionalTime && other._micros == _micros;

  @override
  int get hashCode => _micros.hashCode;
}
