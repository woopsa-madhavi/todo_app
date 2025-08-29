import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/todo_controller.dart';

class AddTodoScreen extends ConsumerStatefulWidget {
  static const routeName = '/add';
  const AddTodoScreen({super.key});

  @override
  ConsumerState<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends ConsumerState<AddTodoScreen> {
  String? _group;
  final _controller = TextEditingController();
  final _descController = TextEditingController();
  int? _pickedColor;

  double _opacity = 0;
  Offset _offset = const Offset(0, 12);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _opacity = 1;
        _offset = Offset.zero;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller.text.trim().isEmpty) return;
    await ref.read(todoListProvider.notifier).add(
      _controller.text,
      group: _group,
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      bgColor: _pickedColor,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Todo')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _opacity,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            offset: _offset,
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _group,
                    hint: const Text('Choose list (optional)'),
                    items: const [
                      DropdownMenuItem(value: 'Home', child: Text('Home')),
                      DropdownMenuItem(value: 'Work', child: Text('Work')),
                      DropdownMenuItem(value: 'School', child: Text('School')),
                    ],
                    onChanged: (v) => setState(() => _group = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ColorPalette(
                    onPick: (c) => setState(() => _pickedColor = c.value),
                    selected: _pickedColor,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: const Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorPalette extends StatelessWidget {
  final void Function(Color) onPick;
  final int? selected;
  const _ColorPalette({required this.onPick, this.selected});

  static const _choices = <Color>[
    Color(0xFF1F2937), // slate
    Color(0xFF0EA5E9), // sky
    Color(0xFF8B5CF6), // violet
    Color(0xFF10B981), // emerald
    Color(0xFFF59E0B), // amber
    Color(0xFFEF4444), // red
    Color(0xFF22D3EE), // cyan
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _choices.map((c) {
        final isSel = selected == c.value;
        return GestureDetector(
          onTap: () => onPick(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSel ? Colors.white : Colors.white24,
                width: isSel ? 3 : 1,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
