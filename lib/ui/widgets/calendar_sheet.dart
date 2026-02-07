import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../logic/calendar_provider.dart';
import '../../logic/habit_provider.dart';
import '../../logic/notes_provider.dart';
import 'habit_item.dart';

class CalendarSheet extends ConsumerStatefulWidget {
  const CalendarSheet({super.key});

  @override
  ConsumerState<CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends ConsumerState<CalendarSheet> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calendarLogic = ref.watch(calendarProvider);
    final statusMap = calendarLogic.getMonthStatus(
      _currentMonth.year,
      _currentMonth.month,
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(
                        _currentMonth.year,
                        _currentMonth.month - 1,
                      );
                      _selectedDate = null;
                    });
                  },
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_currentMonth),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed:
                      _currentMonth.month == DateTime.now().month &&
                          _currentMonth.year == DateTime.now().year
                      ? null
                      : () {
                          setState(() {
                            _currentMonth = DateTime(
                              _currentMonth.year,
                              _currentMonth.month + 1,
                            );
                            _selectedDate = null;
                          });
                        },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Calendar Grid
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: DateTime(
                    _currentMonth.year,
                    _currentMonth.month + 1,
                    0,
                  ).day,
                  itemBuilder: (context, index) {
                    final day = index + 1;
                    final date = DateTime(
                      _currentMonth.year,
                      _currentMonth.month,
                      day,
                    );
                    final status = statusMap[day] ?? DayStatus.future;
                    final isSelected =
                        _selectedDate != null &&
                        _selectedDate!.day == day &&
                        _selectedDate!.month == _currentMonth.month;

                    return GestureDetector(
                      onTap: () {
                        if (status != DayStatus.future &&
                            status != DayStatus.none) {
                          setState(() => _selectedDate = date);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary.withValues(alpha: 0.1)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: theme.colorScheme.primary,
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              _buildDayIcon(status, day, theme),
                              // Note indicator
                              if (_hasNotes(ref, date))
                                Positioned(
                                  bottom: 0,
                                  child: Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.tertiary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                if (_selectedDate != null) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    DateFormat('EEEE, MMM d').format(_selectedDate!),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  _HistoryList(date: _selectedDate!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayIcon(DayStatus status, int day, ThemeData theme) {
    switch (status) {
      case DayStatus.completed:
        return Icon(
          Icons.check_circle,
          size: 20,
          color: theme.colorScheme.primary,
        );
      case DayStatus.partial:
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.tertiary, width: 2),
          ),
        );
      case DayStatus.missed:
        // Display day number for missed/empty
        return Text(
          "$day",
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        );
      case DayStatus.future:
      case DayStatus.none:
        return Text(
          "$day",
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
        );
    }
  }

  bool _hasNotes(WidgetRef ref, DateTime date) {
    final dateKey =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    return ref.watch(notesProvider.notifier).hasNotesForDate(dateKey);
  }
}

class _HistoryList extends ConsumerWidget {
  final DateTime date;

  const _HistoryList({required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repositoryProvider);
    final record = repo.getRecord(date);

    // We need the habits that were unlocked ON THAT DATE.
    // Re-use logic from habit_provider but for a specific date?
    // Simplify: Just show ALL habits that are unlocked NOW, but check status against that record.
    // Issue: If I unlock a habit tomorrow, it shouldn't show up in last year's history.
    // Correct approach: unlocked check against `date`.

    final installDate = repo.installDate ?? DateTime.now();
    final d1 = DateTime(installDate.year, installDate.month, installDate.day);
    final d2 = DateTime(date.year, date.month, date.day);
    final daysSince = d2.difference(d1).inDays; // Align with logic index

    final allHabits = repo.habitsBox.values.toList();
    final unlockedAtDate = allHabits
        .where((h) => daysSince >= h.daysToUnlock)
        .toList();

    if (unlockedAtDate.isEmpty) {
      return const Center(child: Text("No habits recorded."));
    }

    return Column(
      children: unlockedAtDate.map((habit) {
        final isCompleted = record.completedHabitIds.contains(habit.id);
        final dateKey =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        return AbsorbPointer(
          child: HabitItem(
            habit: habit,
            isCompleted: isCompleted,
            dateKey: dateKey,
            onTap: () {},
            large: false, // Use compact view for history
          ),
        );
      }).toList(),
    );
  }
}
