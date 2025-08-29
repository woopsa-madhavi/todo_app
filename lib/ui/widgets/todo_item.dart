import 'package:flutter/material.dart';
import '../../models/todo.dart';

class TodoItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TodoItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  Color _bestOn(Color bg) {
    final brightness = ThemeData.estimateBrightnessForColor(bg);
    return brightness == Brightness.dark ? Colors.white : Colors.black87;
  }

  @override
  Widget build(BuildContext context) {
    final bg =
    todo.bgColor != null ? Color(todo.bgColor!) : Theme.of(context).cardColor;
    final onBg = _bestOn(bg);

    return Dismissible(
      key: Key('dismiss-${todo.id}'),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.green,
        child: const Icon(Icons.check_circle, color: Colors.white),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onToggle(); // swipe right toggles
          return false;
        }
        return true; // swipe left deletes
      },
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          iconColor: onBg,
          textColor: onBg,
          leading: InkWell(
            onTap: onToggle,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: todo.isDone
                  ? const Icon(Icons.check_circle, key: ValueKey('checked'))
                  : const Icon(Icons.radio_button_unchecked,
                  key: ValueKey('unchecked')),
            ),
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              decoration: todo.isDone ? TextDecoration.lineThrough : null,
              color: onBg,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: (todo.description == null &&
              (todo.group == null || todo.group!.isEmpty))
              ? null
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (todo.description != null)
                Text(todo.description!,
                    style: TextStyle(color: onBg.withOpacity(0.85))),
              if (todo.group != null)
                Text(todo.group!,
                    style: TextStyle(
                        color: onBg.withOpacity(0.65), fontSize: 12)),
            ],
          ),
          trailing: IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
          onTap: onToggle,
        ),
      ),
    );
  }
}
