import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/app_card.dart';

/// Wellness Corner: guided breathing exercises, daily affirmations,
/// gratitude journal, and mindfulness activities.
class WellnessCornerScreen extends StatefulWidget {
  const WellnessCornerScreen({super.key});

  @override
  State<WellnessCornerScreen> createState() => WellnessCornerScreenState();
}

class WellnessCornerScreenState extends State<WellnessCornerScreen> {
  static const List<String> _affirmations = [
    'You are doing your best, and that is enough.',
    'Every breath you take is a new beginning.',
    'You deserve peace, joy, and compassion.',
    'Your feelings are valid, and they will pass.',
    'You have overcome every difficult day so far.',
    'It is okay to rest and take care of yourself.',
    'You are stronger than you know.',
    'Today is a new opportunity to be kind to yourself.',
  ];

  int _affirmationIndex = 0;
  Timer? _affirmationTimer;

  // Breathing animation state
  double _breathScale = 1.0;
  bool _isInhaling = false;
  Timer? _breathTimer;

  @override
  void initState() {
    super.initState();
    _startAffirmationTimer();
    _startBreathing();
  }

  @override
  void dispose() {
    _affirmationTimer?.cancel();
    _breathTimer?.cancel();
    super.dispose();
  }

  void refresh() {
    setState(() {
      _affirmationIndex = (_affirmationIndex + 1) % _affirmations.length;
    });
  }

  void _startAffirmationTimer() {
    _affirmationTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      setState(() {
        _affirmationIndex = (_affirmationIndex + 1) % _affirmations.length;
      });
    });
  }

  void _startBreathing() {
    _breathTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      setState(() {
        _isInhaling = !_isInhaling;
        _breathScale = _isInhaling ? 1.3 : 1.0;
      });
    });
  }

  String get _currentAffirmation => _affirmations[_affirmationIndex];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Wellness Corner')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            // Daily affirmation
            _buildAffirmationCard(theme),
            const SizedBox(height: 24),

            // Guided breathing
            _buildBreathingCard(theme),
            const SizedBox(height: 24),

            // Relaxation sessions
            _buildSectionHeader(theme, 'Relaxation Sessions'),
            const SizedBox(height: 12),
            _buildSessionItem(
              theme,
              icon: Icons.spa_rounded,
              title: 'Body Scan Meditation',
              subtitle: '10 minutes · Release tension from head to toe',
              color: AppColors.moodCalm,
            ),
            const SizedBox(height: 12),
            _buildSessionItem(
              theme,
              icon: Icons.nature_people_rounded,
              title: 'Forest Walk Visualization',
              subtitle: '8 minutes · Immerse in nature sounds',
              color: AppColors.moodHappy,
            ),
            const SizedBox(height: 12),
            _buildSessionItem(
              theme,
              icon: Icons.psychology_rounded,
              title: 'Grounding Exercise',
              subtitle: '5 minutes · Return to the present moment',
              color: AppColors.moodNeutral,
            ),
            const SizedBox(height: 24),

            // Gratitude journal
            _buildSectionHeader(theme, 'Gratitude Journal'),
            const SizedBox(height: 12),
            _buildGratitudeItem(theme),
            const SizedBox(height: 12),
            _buildGratitudeItem(theme),
            const SizedBox(height: 24),

            // Mindfulness activities
            _buildSectionHeader(theme, 'Mindfulness Activities'),
            const SizedBox(height: 12),
            _buildMindfulnessItem(
              theme,
              icon: Icons.accessibility_new_rounded,
              title: 'Mindful Breathing',
              subtitle: '2 minutes · Focus on your breath',
            ),
            const SizedBox(height: 12),
            _buildMindfulnessItem(
              theme,
              icon: Icons.favorite_rounded,
              title: 'Loving-Kindness Meditation',
              subtitle: '5 minutes · Cultivate compassion',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAffirmationCard(ThemeData theme) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Daily Affirmation',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
              child: Text(
                _currentAffirmation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathingCard(ThemeData theme) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.air_rounded,
                      color: AppColors.accent,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Guided Breathing',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: AnimatedContainer(
                duration: const Duration(seconds: 4),
                curve: Curves.easeInOut,
                width: 160 * _breathScale,
                height: 160 * _breathScale,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isInhaling ? 'Breathe in' : 'Breathe out',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${4 ~/ (_isInhaling ? 1 : 1)}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Inhale slowly through your nose, then exhale slowly through your mouth. Let your body relax with each breath.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionItem(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return AppCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Icon(icon, color: color, size: 20)),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildGratitudeItem(ThemeData theme) {
    return AppCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.mint.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(
              Icons.favorite_rounded,
              color: AppColors.mint,
              size: 20,
            ),
          ),
        ),
        title: Text(
          'I am grateful for a quiet morning with a warm cup of tea.',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          Formatters.mediumDate(DateTime.now()),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildMindfulnessItem(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return AppCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Icon(icon, color: AppColors.secondary, size: 20),
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.play_arrow_rounded,
          color: AppColors.secondary,
          size: 20,
        ),
      ),
    );
  }
}
