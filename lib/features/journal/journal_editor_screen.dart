import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../models/journal_entry.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/activity_tag_chips.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/section_header.dart';

/// Create or edit a standalone journal entry. Multiple entries per day are
/// allowed; only the body is required.
class JournalEditorScreen extends StatefulWidget {
  const JournalEditorScreen({super.key, this.existing});

  final JournalEntry? existing;

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late DateTime _date;
  bool _saving = false;
  bool _dirty = false;
  String? _validationError;
  late final Set<String> _activityTags;

  bool get _isEditing => widget.existing != null;

  /// Extracts activity tags from a title string (format: "#tag1 #tag2 Title").
  static Set<String> parseTagsFromTitle(String title) {
    final tags = <String>{};
    for (final word in title.split(RegExp(r'\s+'))) {
      if (word.startsWith('#') && word.length > 1) {
        tags.add(word.substring(1).toLowerCase());
      }
    }
    return tags;
  }

  /// Removes activity tags from a title string.
  static String stripTagsFromTitle(String title) {
    return title
        .split(RegExp(r'\s+'))
        .where((w) => !w.startsWith('#'))
        .join(' ')
        .trim();
  }

  /// Builds the full title with activity tags prepended.
  String buildTitleWithTags() {
    final cleanTitle = stripTagsFromTitle(_titleController.text);
    final tags = {
      ..._activityTags,
      ...parseTagsFromTitle(_titleController.text),
    };
    if (tags.isEmpty) return cleanTitle;
    final tagStr = tags.toList().map((t) => '#$t').join(' ');
    return '$tagStr $cleanTitle'.trim();
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final existingTitle = existing?.title ?? '';
    _activityTags = parseTagsFromTitle(existingTitle);
    _titleController = TextEditingController(text: existingTitle);
    _bodyController = TextEditingController(text: existing?.body ?? '');
    _date = AppDates.dateOnly(existing?.date ?? DateTime.now());
    _titleController.addListener(() => _dirty = true);
    _bodyController.addListener(() => _dirty = true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Your edits will not be saved.',
      confirmLabel: 'Discard',
      destructive: true,
    );
  }

  Future<void> _cancel() async {
    if (await _confirmDiscard() && mounted) Navigator.of(context).pop(false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = AppDates.dateOnly(picked));
  }

  Future<void> _save() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _validationError = 'Write something before saving.');
      return;
    }
    setState(() {
      _saving = true;
      _validationError = null;
    });
    try {
      final repository = AppServices.of(context).journalRepository;
      final title = buildTitleWithTags();
      if (_isEditing) {
        await repository.update(
          widget.existing!.copyWith(
            date: _date,
            title: title,
            clearTitle: title.isEmpty,
            body: body,
          ),
        );
      } else {
        await repository.insert(
          JournalEntry(date: _date, title: title, body: body),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is DatabaseException || e is ArgumentError
          ? 'Could not save your entry. Your text is still here — please try again.'
          : 'Something went wrong. Your text is still here — please try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _cancel,
          ),
          title: Text(_isEditing ? 'Edit entry' : 'New entry'),
        ),
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: _saving,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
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
                      Icons.edit_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _isEditing ? 'Edit your entry' : 'Write your thoughts',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Capture what is on your mind. Your journal is private and stored on this device.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _titleController,
                  hintText: 'Title (optional)',
                  style: theme.textTheme.titleLarge,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      hintText: 'Date',
                      prefixIcon: Icon(Icons.event_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                    ),
                    child: Text(
                      DateFormat('EEEE, MMMM d, y').format(_date),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Activity tags'),
                Text(
                  'Tag this entry with activities or themes',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                ActivityTagChips(selectedTags: _activityTags),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Your entry'),
                AppTextField(
                  controller: _bodyController,
                  hintText: 'What is on your mind?',
                  maxLines: 12,
                  minLines: 6,
                  onChanged: (_) => setState(() {}),
                ),
                if (_validationError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _validationError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_isEditing ? 'Save changes' : 'Save entry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
