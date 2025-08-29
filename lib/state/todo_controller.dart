import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/todo_repository.dart';
import '../models/todo.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepository();
});

final todoListProvider =
StateNotifierProvider<TodoController, List<Todo>>((ref) {
  throw UnimplementedError(
      'todoListProvider must be overridden in main after repo.init');
});

class TodoController extends StateNotifier<List<Todo>> {
  final TodoRepository repo;

  String currentGroup = 'All';
  String currentQuery = '';
  bool? currentDoneFilter;

  TodoController(this.repo) : super(const []) {
    state = repo.getTodos();
  }

  void reload() {
    state = _applyFilters();
  }

  Future<void> add(
      String title, {
        String? group,
        String? description,
        int? bgColor,
      }) async {
    if (title.trim().isEmpty) return;
    final id =
        '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 31)}';
    final todo = Todo(
      id: id,
      title: title.trim(),
      group: group,
      description: description,
      bgColor: bgColor,
    );
    await repo.addTodo(todo);
    reload();
  }

  Future<void> toggle(String id) async {
    await repo.toggleTodo(id);
    reload();
  }

  Future<void> remove(String id) async {
    await repo.deleteTodo(id);
    reload();
  }

  /// Live search / filter hook.
  void filter({bool? isDone, String? query}) {
    if (query != null) currentQuery = query;
    currentDoneFilter = isDone;
    reload();
  }

  void setGroup(String group) {
    currentGroup = group;
    reload();
  }

  List<Todo> _applyFilters() {
    final filtered =
    repo.filter(isDone: currentDoneFilter, query: currentQuery);
    if (currentGroup == 'All') return filtered;
    return filtered
        .where((t) => (t.group ?? 'All') == currentGroup)
        .toList(growable: false);
  }
}
