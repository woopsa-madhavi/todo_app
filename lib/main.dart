
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/todo_repository.dart';
import 'state/todo_controller.dart';
import 'ui/add_todo_screen.dart';
import 'ui/home_screen.dart';
import 'ui/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = TodoRepository();
  await repo.init();

  runApp(ProviderScope(
    overrides: [
      todoRepositoryProvider.overrideWithValue(repo),
      todoListProvider.overrideWith((ref) => TodoController(repo)),
    ],
    child: const TodoApp(),
  ));
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo Flutter App',
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routes: {
        '/': (_) => const HomeScreen(),
        AddTodoScreen.routeName: (_) => const AddTodoScreen(),
      },
    );
  }
}
