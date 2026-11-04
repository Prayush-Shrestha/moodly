import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Activity tags that users can attach to journal entries.
class ActivityTagChips extends StatefulWidget {
  const ActivityTagChips({super.key, required this.selectedTags});

  final Set<String> selectedTags;

  @override
  State<ActivityTagChips> createState() => _ActivityTagChipsState();
}

class _ActivityTagChipsState extends State<ActivityTagChips> {
  static const List<String> _allTags = [
    'Work',
    'Health',
    'Relationships',
    'Nature',
    'Creativity',
    'Learning',
    'Rest',
    'Gratitude',
  ];

  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.selectedTags);
  }

  void _toggle(String tag) {
    setState(() {
      if (_selected.contains(tag)) {
        _selected.remove(tag);
      } else {
        _selected.add(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in _allTags)
          FilterChip(
            selected: _selected.contains(tag),
            onSelected: (_) => _toggle(tag),
            label: Text(
              tag,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: _selected.contains(tag)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: _selected.contains(tag)
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            selectedColor: AppColors.primary,
            checkmarkColor: Colors.white,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            side: BorderSide(
              color: _selected.contains(tag)
                  ? AppColors.primary
                  : theme.colorScheme.outlineVariant,
              width: _selected.contains(tag) ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            labelPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }

  Set<String> get selectedTags => _selected;
}
