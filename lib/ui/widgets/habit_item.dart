import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit.dart';
import 'habit_edit_sheet.dart';

class HabitItem extends ConsumerWidget {
  final Habit habit;
  final bool isCompleted;
  final VoidCallback onTap;
  final bool large;
  final String dateKey;

  const HabitItem({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onTap,
    required this.dateKey,
    this.large = true,
  });

  String _getIntervalLabel(int mins) {
    if (mins == 120) return "2h";
    if (mins == 180) return "3h";
    return "${mins}m";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (!large) {
      // Small icon completion for Stabilizing section
      return Tooltip(
        message: habit.title,
        child: GestureDetector(
          onTap: onTap,
          onDoubleTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) =>
                  HabitEditSheet(dateKey: dateKey, habit: habit),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCompleted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCompleted
                    ? Colors.transparent
                    : theme.colorScheme.outline.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  habit.icon,
                  size: 20,
                  color: isCompleted
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
                if (habit.scheduledTime != null &&
                    habit.reminderType == ReminderType.exact) ...[
                  const SizedBox(height: 2),
                  Text(
                    habit.scheduledTime!.format(context),
                    style: TextStyle(
                      fontSize: 6,
                      color: isCompleted
                          ? theme.colorScheme.onPrimary.withValues(alpha: 0.8)
                          : theme.colorScheme.secondary,
                    ),
                  ),
                ],
                if (habit.reminderType == ReminderType.interval &&
                    habit.intervalMinutes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _getIntervalLabel(habit.intervalMinutes!),
                    style: TextStyle(
                      fontSize: 6,
                      color: isCompleted
                          ? theme.colorScheme.onPrimary.withValues(alpha: 0.8)
                          : theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Grid item for Today section
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => HabitEditSheet(dateKey: dateKey, habit: habit),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCompleted
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? theme.colorScheme.primary.withValues(alpha: 0.3)
                : theme.colorScheme.outline.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            SizedBox.expand(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    habit.icon,
                    size: 28,
                    color: isCompleted
                        ? theme.colorScheme.primary
                        : theme.colorScheme.secondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    habit.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                      color: isCompleted
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  if (habit.scheduledTime != null &&
                      habit.reminderType == ReminderType.exact)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "Today at ${habit.scheduledTime!.format(context)}",
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 8,
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                  if (habit.reminderType == ReminderType.interval &&
                      habit.intervalMinutes != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "Every ${_getIntervalLabel(habit.intervalMinutes!)}",
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 8,
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              top: -8,
              right: -8,
              child: IconButton(
                icon: const Icon(Icons.edit_outlined, size: 14),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) =>
                        HabitEditSheet(dateKey: dateKey, habit: habit),
                  );
                },
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
