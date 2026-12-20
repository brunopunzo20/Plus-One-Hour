import '../core/fictional_time.dart';

/// Attività salvata nel pianificatore, con durata fittizia.
class ActivityPreset {
  const ActivityPreset({required this.id, required this.title, required this.fictionalMinutes});

  final String id;
  final String title;
  final int fictionalMinutes;

  Duration get fictionalDuration => Duration(minutes: fictionalMinutes);

  /// Durata reale che l'attività occupa (60 min fittizi = 57:36 reali).
  Duration get realDuration => FictionalTime.toRealDuration(fictionalDuration);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'minutes': fictionalMinutes};

  factory ActivityPreset.fromJson(Map<String, dynamic> json) => ActivityPreset(
        id: json['id'] as String,
        title: json['title'] as String,
        fictionalMinutes: json['minutes'] as int,
      );
}

/// Timer in corso. Conta il tempo reale, ma mostra la durata fittizia.
/// Se [startedAt] è null il timer è in pausa; [elapsedReal] è il tempo già trascorso.
class ActiveTimer {
  const ActiveTimer({
    required this.id,
    required this.title,
    required this.fictionalDuration,
    required this.elapsedReal,
    this.startedAt,
  });

  final String id;
  final String title;
  final Duration fictionalDuration;
  final Duration elapsedReal;
  final DateTime? startedAt;

  bool get running => startedAt != null;

  Duration get realDuration => FictionalTime.toRealDuration(fictionalDuration);

  Duration elapsedAt(DateTime now) =>
      running ? elapsedReal + now.difference(startedAt!) : elapsedReal;

  /// Tempo reale rimasto, mai negativo.
  Duration remainingRealAt(DateTime now) {
    final r = realDuration - elapsedAt(now);
    return r.isNegative ? Duration.zero : r;
  }

  /// Tempo fittizio rimasto: è quello che l'orologio mostra.
  Duration remainingFictionalAt(DateTime now) =>
      FictionalTime.toFictionalDuration(remainingRealAt(now));

  bool isFinishedAt(DateTime now) => remainingRealAt(now) == Duration.zero;

  /// Istante reale di fine, se il timer sta girando.
  DateTime? endsAt(DateTime now) => running ? now.add(remainingRealAt(now)) : null;

  ActiveTimer pause(DateTime now) {
    if (!running) return this;
    return ActiveTimer(
      id: id,
      title: title,
      fictionalDuration: fictionalDuration,
      elapsedReal: elapsedAt(now),
    );
  }

  ActiveTimer resume(DateTime now) {
    if (running) return this;
    return ActiveTimer(
      id: id,
      title: title,
      fictionalDuration: fictionalDuration,
      elapsedReal: elapsedReal,
      startedAt: now,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fictionalMs': fictionalDuration.inMilliseconds,
        'elapsedMs': elapsedReal.inMilliseconds,
        'startedAt': startedAt?.toUtc().toIso8601String(),
      };

  factory ActiveTimer.fromJson(Map<String, dynamic> json) {
    final s = json['startedAt'] as String?;
    return ActiveTimer(
      id: json['id'] as String,
      title: json['title'] as String,
      fictionalDuration: Duration(milliseconds: json['fictionalMs'] as int),
      elapsedReal: Duration(milliseconds: json['elapsedMs'] as int),
      startedAt: s == null ? null : DateTime.parse(s).toLocal(),
    );
  }
}
