import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'Make it yours',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'A few small touches for your study space.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: SwitchListTile(
              value: provider.isDarkMode,
              onChanged: (value) => _setTheme(context, value),
              title: const Text('Dark mode'),
              subtitle: const Text('A little easier on the eyes at night'),
              secondary: Icon(
                provider.isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          if (provider.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              provider.errorMessage!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.info_outline_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text('About StudyMate'),
              subtitle: const Text('Your personal space for class notes'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'StudyMate',
                applicationVersion: '1.0.0',
                applicationIcon: Icon(
                  Icons.auto_stories_rounded,
                  color: theme.colorScheme.primary,
                  size: 34,
                ),
                children: const [
                  Text(
                    'A simple, private place to capture class notes, ideas, '
                    'and reminders. Your notes stay on this device.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setTheme(BuildContext context, bool value) async {
    try {
      await context.read<ThemeProvider>().setDarkMode(value);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save theme preference: $error')),
        );
      }
    }
  }
}
