import 'package:flutter/material.dart';

import '../clock/clock_skins.dart';
import '../ui/skin_scope.dart';
import '../core/fictional_time.dart';
import '../ui/number_stepper.dart';
import 'todo_model.dart';
import 'todo_store.dart';

/// Lista delle attività. Le scadenze si mostrano in ore fittizie.
class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key, required this.store});

  final TodoStore store;

  @override
  Widget build(BuildContext context) {
    final palette = SkinScope.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        foregroundColor: palette.hand,
        title: Text(
          'To-do',
          style: TextStyle(color: palette.hand, letterSpacing: 2),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-todo'),
        backgroundColor: palette.accent,
        foregroundColor: palette.background,
        onPressed: () => _openAddSheet(context, palette),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.items;
          if (items.isEmpty) {
            return Center(
              child: Text(
                'Nessuna attività.\nTocca + per aggiungerne una.',
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.subtleText, height: 1.5),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _TodoTile(
              key: ValueKey(items[i].id),
              item: items[i],
              palette: palette,
              onToggle: () => store.toggle(items[i].id),
              onDelete: () => store.remove(items[i].id),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddSheet(BuildContext context, ClockPalette palette) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.faceCenter,
      builder: (ctx) => _AddTodoSheet(store: store, palette: palette),
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    super.key,
    required this.item,
    required this.palette,
    required this.onToggle,
    required this.onDelete,
  });

  final TodoItem item;
  final ClockPalette palette;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final due = item.dueAt;
    return Dismissible(
      key: ValueKey('dismiss-${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: palette.accent),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: item.done ? 0.5 : 1,
        child: Material(
          color: palette.faceCenter,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.accent, width: 2),
                      color: item.done ? palette.accent : Colors.transparent,
                    ),
                    child: item.done
                        ? Icon(Icons.check, size: 16, color: palette.background)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: TextStyle(
                            color: palette.hand,
                            fontSize: 16,
                            decoration: item.done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: palette.hand,
                          ),
                          child: Text(item.title),
                        ),
                        if (due != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'entro ${_fictionalLabel(due)}',
                            style: TextStyle(
                              color: palette.subtleText,
                              fontSize: 12,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _PriorityDot(priority: item.priority, palette: palette),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _fictionalLabel(DateTime real) {
    final t = FictionalTime.fromRealDateTime(real);
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
}

class _PriorityDot extends StatelessWidget {
  const _PriorityDot({required this.priority, required this.palette});

  final Priority priority;
  final ClockPalette palette;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      Priority.high => palette.accent,
      Priority.medium => palette.hand.withValues(alpha: 0.6),
      Priority.low => palette.hand.withValues(alpha: 0.25),
    };
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _AddTodoSheet extends StatefulWidget {
  const _AddTodoSheet({required this.store, required this.palette});

  final TodoStore store;
  final ClockPalette palette;

  @override
  State<_AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<_AddTodoSheet> {
  final _controller = TextEditingController();
  Priority _priority = Priority.medium;
  bool _hasDue = false;
  int _hour = 12;
  int _minute = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final due = _hasDue
        ? FictionalTime.realInstantOnDay(
            DateTime.now(),
            FictionalTime.fromHourMinute(_hour, _minute),
          )
        : null;
    await widget.store.add(
      title: _controller.text,
      priority: _priority,
      dueAt: due,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('todo-title'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(color: p.hand),
            decoration: InputDecoration(
              hintText: 'Cosa devi fare?',
              hintStyle: TextStyle(color: p.subtleText),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: p.subtleText),
              ),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          SegmentedButton<Priority>(
            segments: const [
              ButtonSegment(value: Priority.low, label: Text('Bassa')),
              ButtonSegment(value: Priority.medium, label: Text('Media')),
              ButtonSegment(value: Priority.high, label: Text('Alta')),
            ],
            selected: {_priority},
            onSelectionChanged: (s) => setState(() => _priority = s.first),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Scadenza', style: TextStyle(color: p.hand)),
            value: _hasDue,
            activeThumbColor: p.accent,
            onChanged: (v) => setState(() => _hasDue = v),
          ),
          if (_hasDue)
            Row(
              children: [
                NumberStepper(
                  label: 'ore',
                  value: _hour,
                  max: FictionalTime.hoursPerDay - 1,
                  step: 1,
                  color: p.hand,
                  onChanged: (v) => setState(() => _hour = v),
                ),
                const SizedBox(width: 16),
                NumberStepper(
                  label: 'minuti',
                  value: _minute,
                  max: 55,
                  step: 5,
                  color: p.hand,
                  onChanged: (v) => setState(() => _minute = v),
                ),
              ],
            ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('todo-save'),
            style: FilledButton.styleFrom(
              backgroundColor: p.accent,
              foregroundColor: p.background,
            ),
            onPressed: _save,
            child: const Text('Aggiungi'),
          ),
        ],
      ),
    );
  }
}
