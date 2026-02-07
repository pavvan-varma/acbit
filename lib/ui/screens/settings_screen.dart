import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/settings_provider.dart';
import '../../core/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: 'Appearance'),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('Dark Mode'),
            trailing: Switch(
              value: settings.themeMode == ThemeMode.dark,
              onChanged: (value) {
                notifier.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(title: 'Daily Schedule'),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('Wake Up Time'),
            subtitle: Text(settings.wakeTime.format(context)),
            iconColor: theme.colorScheme.primary,
            leading: const Icon(Icons.wb_sunny_outlined),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: settings.wakeTime,
              );
              if (time != null) {
                notifier.setWakeTime(time);
              }
            },
          ),
          ListTile(
            title: const Text('Sleep Time'),
            subtitle: Text(settings.sleepTime.format(context)),
            iconColor: theme.colorScheme.tertiary,
            leading: const Icon(Icons.nights_stay_outlined),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: settings.sleepTime,
              );
              if (time != null) {
                notifier.setSleepTime(time);
              }
            },
          ),

          const SizedBox(height: 24),
          _SectionHeader(title: 'Notifications'),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('Allow Reminders'),
            trailing: Switch(
              value: settings.notificationsEnabled,
              onChanged: (value) {
                notifier.toggleNotifications(value);
              },
            ),
          ),
          if (settings.notificationsEnabled)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Reminders are scheduled based on your wake and sleep times.",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}
