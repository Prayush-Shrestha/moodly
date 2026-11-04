import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../models/journal_entry.dart';
import 'app_card.dart';
import 'app_buttons.dart';

/// Reusable journal list card: title, date and preview.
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
                    entry.displayTitle,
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
            const SizedBox(height: 2),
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
