import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit.dart';
import '../../logic/habit_provider.dart';
import '../../logic/notes_provider.dart';
import '../../logic/settings_provider.dart';

class HabitEditSheet extends ConsumerStatefulWidget {
  final String dateKey;
  final Habit habit;

  const HabitEditSheet({super.key, required this.dateKey, required this.habit});

  @override
  ConsumerState<HabitEditSheet> createState() => _HabitEditSheetState();
}

class _HabitEditSheetState extends ConsumerState<HabitEditSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = ref.watch(habitsProvider);
    final habit = habits.firstWhere(
      (h) => h.id == widget.habit.id,
      orElse: () => widget.habit,
    );

    final notesNotifier = ref.watch(notesProvider.notifier);
    final existingNotes = notesNotifier.getNotesForHabit(
      widget.dateKey,
      habit.id,
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            widget.habit.icon,
                            size: 24,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      if (widget.habit.clarifier != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.habit.clarifier!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary.withValues(
                              alpha: 0.8,
                            ),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Trigger Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose Reminder Type',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _TriggerChip(
                              label: 'Today at',
                              isSelected:
                                  habit.reminderType == ReminderType.exact,
                              onTap: () async {
                                // Snappy switch: prompt for time immediately
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime:
                                      habit.scheduledTime ??
                                      const TimeOfDay(hour: 9, minute: 0),
                                );
                                if (picked != null) {
                                  await ref
                                      .read(habitsProvider.notifier)
                                      .updateHabitTrigger(
                                        habitId: habit.id,
                                        type: ReminderType.exact,
                                        time: picked,
                                      );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Interval Option - Rule: Allowed only for Wake-phase habits
                          Expanded(
                            child: (habit.type == HabitType.sleep)
                                ? Opacity(
                                    opacity: 0.3,
                                    child: _TriggerChip(
                                      label: 'Interval',
                                      isSelected: false,
                                      onTap: () {}, // Disabled for sleep
                                    ),
                                  )
                                : _TriggerChip(
                                    label: 'Interval',
                                    isSelected:
                                        habit.reminderType ==
                                        ReminderType.interval,
                                    onTap: () async {
                                      // Switch to interval mode immediately
                                      await ref
                                          .read(habitsProvider.notifier)
                                          .updateHabitTrigger(
                                            habitId: habit.id,
                                            type: ReminderType.interval,
                                            intervalMinutes:
                                                habit.intervalMinutes ?? 60,
                                          );
                                    },
                                  ),
                          ),
                        ],
                      ),
                      if (habit.reminderType == ReminderType.exact) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.05,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.notifications_active_outlined,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "Today at ${habit.scheduledTime?.format(context) ?? 'Not set'}",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (habit.reminderType == ReminderType.interval) ...[
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            // Options: 30m, 45m, 60m, 90m, 2h (120m), 3h (180m)
                            children: [30, 45, 60, 90, 120, 180].map((mins) {
                              final isSel = habit.intervalMinutes == mins;
                              String label;
                              if (mins == 120) {
                                label = "2h";
                              } else if (mins == 180) {
                                label = "3h";
                              } else {
                                label = "${mins}m";
                              }

                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(label),
                                  selected: isSel,
                                  onSelected: (selected) {
                                    if (selected) {
                                      ref
                                          .read(habitsProvider.notifier)
                                          .updateHabitTrigger(
                                            habitId: habit.id,
                                            type: ReminderType.interval,
                                            intervalMinutes: mins,
                                          );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Reminders sent every ${habit.intervalMinutes ?? 60}m between your wake-up (${ref.watch(settingsProvider).wakeTime.format(context)}) and sleep time.",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Notes Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Notes',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Add a note...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send, size: 20),
                        onPressed: () async {
                          if (_controller.text.trim().isNotEmpty) {
                            await notesNotifier.addNote(
                              dateKey: widget.dateKey,
                              habitId: widget.habit.id,
                              content: _controller.text,
                            );
                            _controller.clear();
                            _focusNode.unfocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: existingNotes.length,
                  itemBuilder: (context, index) {
                    final note = existingNotes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                note.content,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: theme.colorScheme.error,
                              ),
                              onPressed: () async {
                                await notesNotifier.deleteNote(note.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TriggerChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TriggerChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
