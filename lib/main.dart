import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'data/repository.dart';
import 'logic/notification_service.dart';
import 'logic/settings_provider.dart';
import 'ui/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await HiveRepository().init();

  // Initialize Notifications
  final notifService = NotificationService();
  await notifService.init();

  runApp(
    ProviderScope(
      overrides: [notificationServiceProvider.overrideWithValue(notifService)],
      child: const AcbitApp(),
    ),
  );
}

class AcbitApp extends ConsumerWidget {
  const AcbitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Acbit',
      theme: AcbitTheme.light(),
      darkTheme: AcbitTheme.dark(),
      themeMode: settings.themeMode,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
