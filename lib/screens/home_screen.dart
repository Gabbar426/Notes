import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../screens/note_detail_screen.dart';
import '../screens/note_editor_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/category_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  int? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
    );
  }

  void _openNote(Note note) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<NotesProvider>();
    final visibleNotes = provider.findNotes(
      query: _searchController.text,
      categoryId: _selectedCategoryId,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 20,
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'StudyMate',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: provider.isLoading && provider.notes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null && provider.notes.isEmpty
          ? _LoadError(message: provider.errorMessage!, onRetry: provider.load)
          : RefreshIndicator(
              onRefresh: provider.load,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth = constraints.maxWidth > 980
                      ? 940.0
                      : constraints.maxWidth;
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
                    children: [
                      Center(
                        child: SizedBox(
                          width: contentWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your study space',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'A little progress every day adds up.',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _NotesSummary(count: provider.notes.length),
                              const SizedBox(height: 22),
                              TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: 'Search your notes',
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  suffixIcon: _searchController.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Clear search',
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Subjects',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        showAddCategoryDialog(context),
                                    icon: const Icon(Icons.add, size: 18),
                                    label: const Text('Add'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 42,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    _SubjectChip(
                                      label: 'All',
                                      selected: _selectedCategoryId == null,
                                      onSelected: () => setState(
                                        () => _selectedCategoryId = null,
                                      ),
                                    ),
                                    ...provider.categories.map(
                                      (category) => _SubjectChip(
                                        label: category.name,
                                        selected:
                                            _selectedCategoryId == category.id,
                                        onSelected: () => setState(
                                          () =>
                                              _selectedCategoryId = category.id,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 26),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _searchController.text.isEmpty &&
                                              _selectedCategoryId == null
                                          ? 'Recent notes'
                                          : 'Notes',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  PopupMenuButton<NoteSortOrder>(
                                    tooltip: 'Sort notes',
                                    initialValue: provider.sortOrder,
                                    onSelected: provider.setSortOrder,
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: NoteSortOrder.newestFirst,
                                        child: Text('Latest first'),
                                      ),
                                      PopupMenuItem(
                                        value: NoteSortOrder.oldestFirst,
                                        child: Text('Oldest first'),
                                      ),
                                    ],
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.swap_vert_rounded,
                                            size: 19,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            provider.sortOrder ==
                                                    NoteSortOrder.newestFirst
                                                ? 'Latest'
                                                : 'Oldest',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (visibleNotes.isEmpty)
                                EmptyState(
                                  icon: provider.notes.isEmpty
                                      ? Icons.note_add_outlined
                                      : Icons.search_off_rounded,
                                  title: provider.notes.isEmpty
                                      ? 'Your notes start here'
                                      : 'No notes found',
                                  message: provider.notes.isEmpty
                                      ? 'Capture a class idea, reminder, or useful detail.'
                                      : 'Try another search or choose a different subject.',
                                  action: provider.notes.isEmpty
                                      ? FilledButton.icon(
                                          onPressed: _openEditor,
                                          icon: const Icon(Icons.add),
                                          label: const Text('Create a note'),
                                        )
                                      : null,
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, innerConstraints) {
                                    final columns =
                                        innerConstraints.maxWidth >= 680
                                        ? 2
                                        : 1;
                                    final cardWidth = columns == 1
                                        ? innerConstraints.maxWidth
                                        : (innerConstraints.maxWidth - 14) / 2;
                                    return Wrap(
                                      spacing: 14,
                                      runSpacing: 14,
                                      children: visibleNotes
                                          .map(
                                            (note) => SizedBox(
                                              width: cardWidth,
                                              child: NoteCard(
                                                note: note,
                                                onTap: () => _openNote(note),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
    );
  }
}

class _NotesSummary extends StatelessWidget {
  const _NotesSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            Color.lerp(
              theme.colorScheme.primary,
              const Color(0xFF9A72D5),
              .55,
            )!,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count ${count == 1 ? 'note' : 'notes'} saved',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Keep your learning close at hand',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.auto_awesome_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  const _SubjectChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
