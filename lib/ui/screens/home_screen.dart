import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/habit_provider.dart';
import '../../logic/record_provider.dart';
import '../../logic/calendar_provider.dart';
import '../widgets/habit_item.dart';
import '../widgets/alarm_widget.dart';
import '../widgets/calendar_sheet.dart';
import '../../logic/settings_provider.dart';
import 'settings_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final dayRecord = ref.watch(dayRecordProvider);
    final theme = Theme.of(context);
    final provider = ref.watch(habitsProvider.notifier);
    final settings = ref.watch(settingsProvider);

    final todayHabits = habits.where((h) => !h.isBackground).toList();
    final stabilizingHabits = habits.where((h) => h.isBackground).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: SvgPicture.asset(
            settings.themeMode == ThemeMode.dark ||
                    (settings.themeMode == ThemeMode.system &&
                        MediaQuery.platformBrightnessOf(context) ==
                            Brightness.dark)
                ? 'assets/acbit_logo_dark.svg'
                : 'assets/acbit_logo.svg',
            width: 24,
            height: 24,
          ),
        ),
        centerTitle: true,
        title: InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const CalendarSheet(),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Day ${provider.daysSinceInstall} · ${provider.currentPhase}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: theme.colorScheme.secondary,
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // 7-Day Progress Graph (Visual Accumulation)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(child: _WeeklyProgressGraph()),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          // Alarms Section
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  AlarmWidget(
                    label: "Wake-up",
                    time: settings.wakeTime,
                    icon: Icons.wb_sunny_outlined,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: settings.wakeTime,
                      );
                      if (picked != null) {
                        ref.read(settingsProvider.notifier).setWakeTime(picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  AlarmWidget(
                    label: "Wind-down",
                    time: settings.sleepTime,
                    icon: Icons.bedtime_outlined,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: settings.sleepTime,
                      );
                      if (picked != null) {
                        ref
                            .read(settingsProvider.notifier)
                            .setSleepTime(picked);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),

          // Daily Nudge
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Text(
                _getDailyNudge(provider.daysSinceInstall),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 48)),

          // Today Section
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final habit = todayHabits[index];
                final isCompleted = dayRecord.completedHabitIds.contains(
                  habit.id,
                );
                return HabitItem(
                  habit: habit,
                  isCompleted: isCompleted,
                  dateKey: dayRecord.dateKey,
                  onTap: () => ref
                      .read(dayRecordProvider.notifier)
                      .toggleHabit(habit.id),
                  large: true,
                );
              }, childCount: todayHabits.length),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 48)),

          // Progress Circle Section
          SliverToBoxAdapter(
            child: _CompletionProgressCircle(
              total: todayHabits.length,
              completed: todayHabits
                  .where((h) => dayRecord.completedHabitIds.contains(h.id))
                  .length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          if (stabilizingHabits.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Stabilizing",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: stabilizingHabits.map((habit) {
                        final isCompleted = dayRecord.completedHabitIds
                            .contains(habit.id);
                        return HabitItem(
                          habit: habit,
                          isCompleted: isCompleted,
                          dateKey: dayRecord.dateKey,
                          onTap: () => ref
                              .read(dayRecordProvider.notifier)
                              .toggleHabit(habit.id),
                          large: false,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 64)),
        ],
      ),
    );
  }

  String _getDailyNudge(int day) {
    final nudges = [
      "Environment is the invisible hand that shapes human behavior.",
      "Every action you take is a vote for the type of person you wish to become.",
      "You do not rise to the level of your goals. You fall to the level of your systems.",
      "Be the designer of your world and not merely the consumer of it.",
      "Mastery requires patience.",
      "Small changes, remarkable results.",
      "Focus on who you wish to be, not what you want to achieve.",
    ];
    return nudges[day % nudges.length];
  }
}

class _WeeklyProgressGraph extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final calendarLogic = ref.watch(calendarProvider);
    final now = DateTime.now();

    // Last 7 days including today
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        // index 0 = 6 days ago, index 6 = today
        // Wait, let's make index 0 = today, index 6 = 6 days ago?
        // Reading left to right -> Past to Present is standard.
        // So index 0 = 6 days ago.
        final date = now.subtract(Duration(days: 6 - index));
        final statusMap = calendarLogic.getMonthStatus(date.year, date.month);
        final status = statusMap[date.day] ?? DayStatus.future;

        // Visual representation
        return _buildDayMarker(status, theme, index == 6);
      }),
    );
  }

  Widget _buildDayMarker(DayStatus status, ThemeData theme, bool isToday) {
    IconData icon;
    Color color;

    switch (status) {
      case DayStatus.completed:
        icon = Icons.circle;
        color = theme.colorScheme.primary;
        break;
      case DayStatus.partial:
        icon = Icons.radio_button_checked;
        color = theme.colorScheme.secondary;
        break;
      case DayStatus.missed:
        icon = Icons.remove; // Subtle dash for missed
        color = theme.colorScheme.outline.withValues(alpha: 0.5);
        break;
      case DayStatus.future:
        icon = Icons.circle_outlined;
        color = theme.colorScheme.outline.withValues(alpha: 0.2);
        break;
      case DayStatus.none:
        icon = Icons.circle;
        color = Colors.transparent; // Invisible
        break;
    }

    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        if (isToday) ...[
          const SizedBox(height: 4),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}

class _CompletionProgressCircle extends StatelessWidget {
  final int total;
  final int completed;

  const _CompletionProgressCircle({
    required this.total,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = total > 0 ? completed / total : 0.0;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 8,
              backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.1),
              strokeCap: StrokeCap.round,
              color: theme.colorScheme.primary,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${(percent * 100).toInt()}%",
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
