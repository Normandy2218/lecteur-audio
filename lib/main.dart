import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:melodia/theme/app_theme.dart';
import 'package:melodia/providers/audio_provider.dart';
import 'package:melodia/providers/library_provider.dart';
import 'package:melodia/screens/main_screen.dart';

/// Entry point for the Melodia music player app.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MelodiaApp());
}

class MelodiaApp extends StatelessWidget {
  const MelodiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
      ],
      child: MaterialApp(
        title: 'Melodia',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const MainScreen(),
      ),
    );
  }
}
