import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Rotating daily motivational messages shown on the home dashboard.
///
/// Messages change each day so the user sees fresh encouragement without
/// feeling repetitive. All messages are nature-inspired and emotionally
/// welcoming — never prescriptive or medical.
class MotivationalMessage extends StatelessWidget {
  const MotivationalMessage({super.key, required this.date});

  final DateTime date;

  static const List<String> _messages = [
    'Every small step forward is still progress.',
    'Your feelings are valid — today is a new beginning.',
    'Take a deep breath. You are doing your best.',
    'Nature grows at its own pace, and so do you.',
    'A single check-in can shift your whole perspective.',
    'Be gentle with yourself today.',
    'You have overcome 100% of your hardest days.',
    'Rest is productive too. Honor your energy.',
    'Small moments of calm add up to big change.',
    'Your mood matters. Listen to it.',
  ];

  /// Deterministically selects a message based on the day so it stays
  /// consistent throughout the day but changes daily.
  String get _message {
    final dayIndex = date.difference(DateTime(date.year, 1, 1)).inDays;
    return _messages[dayIndex % _messages.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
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
                Icons.auto_awesome_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s reflection',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _message,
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
