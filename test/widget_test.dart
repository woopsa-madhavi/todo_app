
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_flutter_app/state/todo_controller.dart';
import 'package:todo_flutter_app/data/todo_repository.dart';
import 'package:todo_flutter_app/models/todo.dart';

class _FakeRepo extends TodoRepository {
  final Map<String, Todo> store = {};
  @override
  List<Todo> getTodos() => store.values.toList();
  @override
  Future<void> addTodo(Todo todo) async { store[todo.id] = todo; }
  @override
  Future<void> toggleTodo(String id) async {
    final t = store[id];
    if (t != null) store[id] = t.copyWith(isDone: !t.isDone);
  }
  @override
  Future<void> deleteTodo(String id) async { store.remove(id); }
  @override
  List<Todo> filter({bool? isDone, String query = ''}) {
    final q = query.trim().toLowerCase();
    return store.values.where((t) {
      final matchesDone = isDone == null ? true : t.isDone == isDone;
      final matchesQuery = q.isEmpty ? true : t.title.toLowerCase().contains(q);
      return matchesDone && matchesQuery;
    }).toList();
  }
}

void main() {
  test('add/toggle/delete flow', () async {
    final repo = _FakeRepo();
    final controller = TodoController(repo);

    expect(controller.state.length, 0);

    await controller.add('Buy milk');
    expect(controller.state.length, 1);
    final id = controller.state.first.id;
    expect(controller.state.first.isDone, false);

    await controller.toggle(id);
    expect(controller.state.first.isDone, true);

    controller.filter(isDone: true);
    expect(controller.state.length, 1);

    await controller.remove(id);
    expect(controller.state.length, 0);
  });
}
