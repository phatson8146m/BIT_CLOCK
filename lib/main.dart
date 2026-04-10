import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/retro_theme.dart';
import 'providers/project_provider.dart';
import 'screens/home_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/projects_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Make system UI overlay style match the retro theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: RetroColors.background,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: RetroColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final provider = ProjectProvider();
  await provider.loadProjects();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const BitClockApp(),
    ),
  );
}

class BitClockApp extends StatelessWidget {
  const BitClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BIT CLOCK',
      debugShowCheckedModeBanner: false,
      theme: RetroTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/editor': (context) => const EditorScreen(),
        '/projects': (context) => const ProjectsScreen(),
      },
    );
  }
}
