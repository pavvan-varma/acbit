import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../logic/habit_provider.dart';
import '../../logic/record_provider.dart';
import '../../data/models/habit.dart';
import '../widgets/habit_item.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final dayRecord = ref.watch(dayRecordProvider);
    final theme = Theme.of(context);

    // Split habits into active and background
    final activeHabits = habits.where((h) => !h.isBackground).toList();
    final backgroundHabits = habits.where((h) => h.isBackground).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          DateFormat('EEEE, MMM d').format(DateTime.now()),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.secondary,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const SizedBox(height: 16),

          // Quote or Greeting (Optional, kept minimal as per request "No fluff")
          if (activeHabits.isEmpty && backgroundHabits.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text("Loading habits...")),
            ),

          // Active Habits
          ...activeHabits.map((habit) {
            final isCompleted = dayRecord.completedHabitIds.contains(habit.id);
            return HabitItem(
              habit: habit,
              isCompleted: isCompleted,
              onTap: () =>
                  ref.read(dayRecordProvider.notifier).toggleHabit(habit.id),
            );
          }),

          const SizedBox(height: 24),

          // Water Section (Special case)
          // Actually, water is just a habit in the list?
          // User said "Drink enough water (system reminders)".
          // If water is in the habit list, we treat it as a boolean completion?
          // Or a counter? The habit definition has `HabitType.water`.
          // If we want a counter, we should render a specialized card for it.
          // Let's check if 'water' is in active habits and render a specialized tile.
          // But for now, simple toggle is safer for "No fluff".
          // User said "One-tap completion per task".
          // I will stick to simple toggle for Water for now, but maybe with a (0/8) text if I implemented the counter.
          // I'll stick to simple toggle for version 1.
          if (backgroundHabits.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: theme.colorScheme.outlineVariant),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Background Expectations",
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
            ...backgroundHabits.map((habit) {
              final isCompleted = dayRecord.completedHabitIds.contains(
                habit.id,
              );
              return HabitItem(
                habit: habit,
                isCompleted: isCompleted,
                onTap: () =>
                    ref.read(dayRecordProvider.notifier).toggleHabit(habit.id),
              );
            }),
          ],

          const SizedBox(height: 40),

          // Health Tip
          _HealthTipCard(),
        ],
      ),
    );
  }
}

class _HealthTipCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Simple rotation of tips based on day of year
    final dayOfYear = int.parse(DateFormat('D').format(DateTime.now()));
    final tips = [
      "Drink a glass of water before every meal.",
      "Take a deep breath. Hold. Exhale slowly.",
      "Stand up and stretch for 2 minutes.",
      "Look at something 20 feet away for 20 seconds.",
      "Eat a fruit or vegetable today.",
      "Go to bed 15 minutes earlier tonight.",
      "Walk for 10 minutes in fresh air.",
    ];
    final tip = tips[dayOfYear % tips.length];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
