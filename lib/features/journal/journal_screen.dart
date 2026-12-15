import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/journal_entry.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/journal_entry_card.dart';
import '../../widgets/status_views.dart';
import 'journal_editor_screen.dart';
import 'journal_reflection_screen.dart';

/// Daily reflection questions that rotate based on the current day.
class DailyReflectionQuestion extends StatelessWidget {
  const DailyReflectionQuestion({super.key, required this.date});

  final DateTime date;

  static const List<String> _questions = [
    'What are you grateful for today?',
    'What moment made you smile today?',
    'What challenged you, and how did you respond?',
    'What is one thing you learned about yourself?',
    'Who or what brought you peace today?',
    'What would you like to remember about today?',
    'How did you take care of yourself today?',
    'What are you looking forward to tomorrow?',
  ];

  String get _question {
    final dayIndex = date.difference(DateTime(date.year, 1, 1)).inDays;
    return _questions[dayIndex % _questions.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.psychology_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily reflection',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _question,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Journal tab: searchable list of standalone entries with create/edit/delete.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => JournalScreenState();
}

class JournalScreenState extends State<JournalScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<JournalEntry> _entries = const [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Called by the shell when this tab is (re)selected.
  Future<void> refresh() => _load();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final entries = await AppServices.of(context).journalRepository
          .getAll(query: _query);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your journal.';
      });
    }
  }

  Future<void> _openEditor({JournalEntry? entry}) async {
    final saved = await Navigator.of(context).push<bool>(
      _MoodlyRoute(builder: (_) => JournalEditorScreen(existing: entry)),
    );
    if (saved == true && mounted) _load();
  }

  Future<void> _openDetail(JournalEntry entry) async {
    final changed = await Navigator.of(context).push<bool>(
      _MoodlyRoute(builder: (_) => JournalDetailScreen(entry: entry)),
    );
    if (changed == true && mounted) _load();
  }

  Future<void> _delete(JournalEntry entry) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete entry?',
      message: '"${entry.displayTitle}" will be permanently removed.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await AppServices.of(context).journalRepository.delete(entry.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Entry deleted.')));
      _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete the entry. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.edit_rounded, size: 20),
              label: const Text('New entry'),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your journal',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.20),
                            width: 1,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Capture your thoughts and reflections',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DailyReflectionQuestion(date: DateTime.now()),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: AppTextField(
                controller: _searchController,
                hintText: 'Search your entries…',
                prefixIcon: const Icon(Icons.search_rounded),
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  _query = value;
                  _load();
                },
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _query = '';
                          _load();
                        },
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(child: _buildBody(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) return const LoadingState(label: 'Loading entries…');
    if (_error != null) return ErrorState(message: _error!, onRetry: _load);

    if (_entries.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: _query.isEmpty ? 'Your journal is empty' : 'No matches',
          message: _query.isEmpty
              ? 'Write freely about your day — journal entries are private and stored on this device.'
              : 'Nothing matches "$_query". Try a different search.',
          actionLabel: _query.isEmpty ? 'Write your first entry' : null,
          onAction: _query.isEmpty ? () => _openEditor() : null,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemCount: _entries.length,
        itemBuilder: (context, index) {
          final entry = _entries[index];
          return Dismissible(
            key: ValueKey('journal-${entry.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
            ),
            confirmDismiss: (_) async {
              await _delete(entry);
              return false; // handled manually so the list can reload
            },
            child: JournalEntryCard(
              entry: entry,
              onTap: () => _openDetail(entry),
              onDelete: () => _delete(entry),
            ),
          );
        },
      ),
    );
  }
}

/// Read-only view of one journal entry with edit and delete actions.
class JournalDetailScreen extends StatelessWidget {
  const JournalDetailScreen({super.key, required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entry'),
        actions: [
          IconButton(
            tooltip: 'Reflect on this entry',
            icon: const Icon(Icons.psychology_rounded),
            onPressed: () async {
              final navigated = await Navigator.of(context).push<bool>(
                _MoodlyRoute(
                  builder: (_) => JournalReflectionScreen(entry: entry),
                ),
              );
              if (navigated == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final saved = await Navigator.of(context).push<bool>(
                _MoodlyRoute(
                  builder: (_) => JournalEditorScreen(existing: entry),
                ),
              );
              if (saved == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: 'Delete entry?',
                message: '"${entry.displayTitle}" will be permanently removed.',
                confirmLabel: 'Delete',
                destructive: true,
              );
              if (!confirmed || !context.mounted) return;
              try {
                await AppServices.of(context).journalRepository
                    .delete(entry.id!);
                if (context.mounted) Navigator.of(context).pop(true);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Could not delete the entry. Please try again.',
                      ),
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.20),
                  width: 1,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              entry.displayTitle,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Formatters.fullDate(entry.date),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!entry.createdAt.isAtSameMomentAs(entry.updatedAt)) ...[
              const SizedBox(height: 4),
              Text(
                'Edited ${Formatters.dateTime(entry.updatedAt)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              entry.body,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fade transition shared by Moodly's in-app navigations.
class _MoodlyRoute<T> extends PageRouteBuilder<T> {
  _MoodlyRoute({required WidgetBuilder builder})
    : super(
        pageBuilder: (context, animation, _) => builder(context),
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      );
}
