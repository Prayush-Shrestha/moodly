import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../models/journal_entry.dart';
import 'app_card.dart';
import 'app_buttons.dart';

/// Extracts activity tags (#tag) from a journal entry title.
Set<String> parseTagsFromTitle(String title) {
  final tags = <String>{};
  for (final word in title.split(RegExp(r'\s+'))) {
    if (word.startsWith('#') && word.length > 1) {
      tags.add(word.substring(1).toLowerCase());
    }
  }
  return tags;
}

/// Strips activity tags from a journal entry title.
String stripTagsFromTitle(String title) {
  return title
      .split(RegExp(r'\s+'))
      .where((w) => !w.startsWith('#'))
      .join(' ')
      .trim();
}

/// Reusable journal list card: title, activity tags, date and preview.
///
/// Used by the journal list so list, search and empty states share one
/// consistent card design.
class JournalEntryCard extends StatelessWidget {
  const JournalEntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onDelete,
  });

  final JournalEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tags = parseTagsFromTitle(entry.displayTitle);
    final cleanTitle = stripTagsFromTitle(entry.displayTitle);
    return AppCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    cleanTitle.isNotEmpty ? cleanTitle : entry.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (onDelete != null)
                  GhostButton(
                    onPressed: onDelete,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tag in tags.toList()..sort())
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.30),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.label_outlined,
                            size: 12,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              Formatters.mediumDate(entry.date),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              entry.preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
