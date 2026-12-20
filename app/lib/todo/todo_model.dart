/// Priorità di un'attività.
enum Priority { low, medium, high }

/// Attività della to-do list.
/// La scadenza è salvata come istante reale; la UI la mostra in ore fittizie.
class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.createdAt,
    this.dueAt,
    this.done = false,
  });

  final String id;
  final String title;
  final Priority priority;
  final DateTime createdAt;
  final DateTime? dueAt;
  final bool done;

  TodoItem copyWith({
    String? title,
    Priority? priority,
    DateTime? dueAt,
    bool clearDue = false,
    bool? done,
  }) {
    return TodoItem(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      dueAt: clearDue ? null : (dueAt ?? this.dueAt),
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'dueAt': dueAt?.toUtc().toIso8601String(),
        'done': done,
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    final due = json['dueAt'] as String?;
    return TodoItem(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.values.byName(json['priority'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueAt: due == null ? null : DateTime.parse(due),
      done: json['done'] as bool,
    );
  }
}
