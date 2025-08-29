import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/todo_controller.dart';
import '../data/todo_repository.dart';
import 'add_todo_screen.dart';
import 'widgets/todo_item.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(todoListProvider);
    final controller = ref.read(todoListProvider.notifier);
    final repo = ref.read(todoRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (ctx) {
          return IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          );
        }),
        title: const Text('All Task'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => controller.filter(query: v),
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
      drawer: _SideDrawer(onSelect: (g) {
        controller.setGroup(g);
        Navigator.pop(context);
      }),
      body: todos.isEmpty
          ? const _EmptyView()
          : ListView.separated(
        padding: const EdgeInsets.only(bottom: 100, top: 8),
        itemBuilder: (context, i) {
          final todo = todos[i];
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 12),
                child: child,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TodoItem(
                key: ValueKey(todo.id),
                todo: todo,
                onToggle: () => controller.toggle(todo.id),
                onDelete: () => controller.remove(todo.id),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemCount: todos.length,
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addTodoHero',
        onPressed: () => Navigator.pushNamed(context, AddTodoScreen.routeName),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _SideDrawer extends ConsumerWidget {
  final void Function(String group) onSelect;
  const _SideDrawer({required this.onSelect});

  Color _dot(String g) {
    switch (g) {
      case 'Home':
        return const Color(0xFFEAB308);
      case 'Work':
        return const Color(0xFF22C55E);
      case 'School':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF737373);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(todoRepositoryProvider);
    final counts = repo.groupCounts();
    final groups = repo.groups(); // includes 'All'

    // 👇 Force a non-nullable int accumulator.
    final total = counts.values.fold<int>(0, (sum, n) => sum + n);

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.all_inbox_rounded),
                  SizedBox(width: 12),
                  Text('All task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text('LIST', style: TextStyle(letterSpacing: 2, color: Colors.grey)),
            ),
            const SizedBox(height: 12),

            ...groups.map((g) {
              final count = (g == 'All') ? total : (counts[g] ?? 0);
              return ListTile(
                onTap: () => onSelect(g),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: CircleAvatar(radius: 6, backgroundColor: _dot(g)),
                title: Text(g),
                trailing: Text('$count'),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }


// @override
  // Widget build(BuildContext context, WidgetRef ref) {
  //   final repo = ref.read(todoRepositoryProvider);
  //   final counts = repo.groupCounts();
  //   final groups = repo.groups(); // includes 'All'
  //
  //   return Drawer(
  //     child: SafeArea(
  //       child: ListView(
  //         padding: const EdgeInsets.all(16),
  //         children: [
  //           Container(
  //             padding:
  //             const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //             decoration: BoxDecoration(
  //               color: Theme.of(context).colorScheme.surfaceVariant,
  //               borderRadius: BorderRadius.circular(16),
  //             ),
  //             child: Row(
  //               children: const [
  //                 Icon(Icons.all_inbox_rounded),
  //                 SizedBox(width: 12),
  //                 Text('All task',
  //                     style:
  //                     TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(height: 24),
  //           const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 6),
  //             child: Text('LIST',
  //                 style: TextStyle(letterSpacing: 2, color: Colors.grey)),
  //           ),
  //           const SizedBox(height: 12),
  //           ...groups.map((g) {
  //             final count = counts[g] ??
  //                 (g == 'All'
  //                     ? counts.values.fold(0, (a, b) => a + b)
  //                     : 0);
  //             return ListTile(
  //               onTap: () => onSelect(g),
  //               contentPadding:
  //               const EdgeInsets.symmetric(horizontal: 8),
  //               leading: CircleAvatar(
  //                   radius: 6, backgroundColor: _dot(g)),
  //               title: Text(g),
  //               trailing: Text('$count'),
  //             );
  //           }),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.inbox_rounded, size: 84, color: Colors.grey),
            SizedBox(height: 16),
            Text('There is no list.',
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text('Press + to add the List.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
