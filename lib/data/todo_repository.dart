import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/todo.dart';

class TodoRepository {
  static const String todosBoxName = 'todos_box';

  Future<void> init() async {
    await Hive.initFlutter();
    // Safe to try-register; ignore if already registered in hot restart.
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TodoAdapter());
    }
    await Hive.openBox<Todo>(todosBoxName);
  }

  Box<Todo> get _box => Hive.box<Todo>(todosBoxName);

  List<Todo> getTodos() {
    return _box.values.toList(growable: false);
  }

  ValueListenable<Box<Todo>> listenable() => _box.listenable();

  Future<void> addTodo(Todo todo) async {
    await _box.put(todo.id, todo);
  }

  Future<void> toggleTodo(String id) async {
    final todo = _box.get(id);
    if (todo != null) {
      await _box.put(id, todo.copyWith(isDone: !todo.isDone));
    }
  }

  Future<void> deleteTodo(String id) async {
    await _box.delete(id);
  }

  List<Todo> filter({bool? isDone, String query = ''}) {
    final q = query.trim().toLowerCase();
    return getTodos().where((t) {
      final matchesDone = isDone == null ? true : t.isDone == isDone;
      final matchesQuery = q.isEmpty ? true : t.title.toLowerCase().contains(q);
      return matchesDone && matchesQuery;
    }).toList(growable: false);
  }

  Map<String, int> groupCounts() {
    final map = <String, int>{};
    for (final t in getTodos()) {
      final key = (t.group ?? 'All');
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  List<String> groups({bool includeEmpty = true}) {
    final set = <String>{};
    for (final t in getTodos()) {
      final g = t.group?.trim();
      if (g != null && g.isNotEmpty) set.add(g);
    }
    final list = set.toList()..sort();
    if (includeEmpty) list.insert(0, 'All');
    return list;
  }

  List<Todo> byGroup(String group) {
    if (group == 'All') return getTodos();
    return getTodos()
        .where((t) => (t.group ?? 'All') == group)
        .toList(growable: false);
  }
}
