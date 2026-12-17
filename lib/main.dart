import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/settings/app_settings.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Keep the launcher shell on screen even if a build error occurs.
  ErrorWidget.builder = (details) {
    return Material(
      color: const Color(0xFFB7C9A8),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Error\n${details.exceptionAsString()}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: Color(0xFF1F2A1C),
            ),
          ),
        ),
      ),
    );
  };

  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'ph.mpop.ipodlauncher.audio',
      androidNotificationChannelName: 'RetroPod Audio',
      androidNotificationOngoing: false,
      androidStopForegroundOnPause: true,
    );
  } catch (_) {
    // Keep app usable even if background audio init fails on device.
  }

  // Full-screen launcher experience: hide system status bar and navigation bar.
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (_) {}

  try {
    final prefs = await SharedPreferences.getInstance();
    final settings = AppSettings(prefs);
    runApp(RetroPodApp(settings: settings));
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFFB7C9A8),
          body: Center(
            child: Text('Startup error: $e', textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}

class RetroPodApp extends StatelessWidget {
  const RetroPodApp({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      notifier: settings,
      child: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          return MaterialApp(
            title: 'RetroPod',
            debugShowCheckedModeBanner: false,
            theme: settings.theme,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
