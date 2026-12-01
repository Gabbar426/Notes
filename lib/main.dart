import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'database/database_service.dart';
import 'providers/notes_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/notes_repository.dart';
import 'services/theme_preferences.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyMateApp());
}

class StudyMateApp extends StatelessWidget {
  const StudyMateApp({super.key, this.notesRepository, this.themePreferences});

  final NotesRepository? notesRepository;
  final ThemePreferences? themePreferences;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (_) =>
              NotesProvider(repository: notesRepository ?? DatabaseService()),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ThemeProvider(
            preferences: themePreferences ?? SharedPreferencesTheme(),
          ),
        ),
      ],
      child: const _StudyMateMaterialApp(),
    );
  }
}

class _StudyMateMaterialApp extends StatelessWidget {
  const _StudyMateMaterialApp();

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, theme, _) => MaterialApp(
        title: 'StudyMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.themeMode,
        home: const HomeScreen(),
      ),
    );
  }
}
