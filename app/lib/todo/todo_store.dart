import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'todo_model.dart';

/// Persistenza delle attività. Interfaccia separata per poterla sostituire nei test.
abstract class TodoStorage {
  Future<List<TodoItem>> load();
  Future<void> save(List<TodoItem> items);
}

/// Salvataggio locale in SharedPreferences, come lista JSON.
class SharedPrefsTodoStorage implements TodoStorage {
  static const _key = 'todos.v1';

  @override
  Future<List<TodoItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<TodoItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}

/// Stato della to-do list. Ordina: non completate prima, poi per scadenza, poi per priorità.
class TodoStore extends ChangeNotifier {
  TodoStore(this._storage, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final TodoStorage _storage;
  final DateTime Function() _clock;
  List<TodoItem> _items = [];
  int _seq = 0;

  /// Attività in ordine di visualizzazione.
  List<TodoItem> get items {
    final copy = [..._items];
    copy.sort(_compare);
    return List.unmodifiable(copy);
  }

  Future<void> load() async {
    _items = await _storage.load();
    notifyListeners();
  }

  /// Aggiunge un'attività. Un titolo vuoto (dopo il trim) viene ignorato.
  Future<void> add({
    required String title,
    Priority priority = Priority.medium,
    DateTime? dueAt,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final now = _clock();
    _items = [
      ..._items,
      TodoItem(
        id: '${now.microsecondsSinceEpoch}-${_seq++}',
        title: clean,
        priority: priority,
        createdAt: now,
        dueAt: dueAt,
      ),
    ];
    await _persist();
  }

  Future<void> toggle(String id) async {
    _items = [
      for (final t in _items)
        if (t.id == id) t.copyWith(done: !t.done) else t,
    ];
    await _persist();
  }

  Future<void> remove(String id) async {
    _items = _items.where((t) => t.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage.save(_items);
    notifyListeners();
  }

  static int _compare(TodoItem a, TodoItem b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    final da = a.dueAt, db = b.dueAt;
    if (da != null && db != null) {
      final c = da.compareTo(db);
      if (c != 0) return c;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    final p = b.priority.index.compareTo(a.priority.index);
    if (p != 0) return p;
    return a.createdAt.compareTo(b.createdAt);
  }
}
