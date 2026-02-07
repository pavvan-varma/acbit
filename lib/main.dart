import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'data/repository.dart';
import 'logic/notification_service.dart';
import 'logic/settings_provider.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/notes_screen.dart';
import 'ui/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Services with Error Handling
  NotificationService? notifService;
  try {
    // Initialize Hive
    await HiveRepository().init();

    // Initialize Notifications
    notifService = NotificationService();
    await notifService.init();
  } catch (e) {
    debugPrint("Initialization error: $e");
    // We continue so the app at least boots, even if some features are limited
  }

  runApp(
    ProviderScope(
      overrides: [
        if (notifService != null)
          notificationServiceProvider.overrideWithValue(notifService),
      ],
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
      home: const SplashScreen(),
      routes: {'/home': (context) => const MainRootNavigator()},
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainRootNavigator extends StatefulWidget {
  const MainRootNavigator({super.key});

  @override
  State<MainRootNavigator> createState() => _MainRootNavigatorState();
}

class _MainRootNavigatorState extends State<MainRootNavigator> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        if (_pageController.page?.round() == 1) {
          _pageController.animateToPage(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        } else {
          // If already at index 0, we can't pop further back within main,
          // but we can allow the system to pop/exit if we wanted.
          // For now, we stay as requested.
        }
      },
      child: PageView(
        controller: _pageController,
        children: const [HomeScreen(), NotesScreen()],
      ),
    );
  }
}
