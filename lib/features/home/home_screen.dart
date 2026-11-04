import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';

import 'package:sqflite/sqflite.dart';

import '../../models/insight_card.dart';
import '../../models/mood_entry.dart';
import '../../services/insight_generation_service.dart';
import '../../services/mood_analytics_service.dart';
import '../../services/mood_pattern_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/logo_mark.dart';
import '../../widgets/mood_display.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_views.dart';
import '../ai_insights/ai_insights_screen.dart';
import '../check_in/mood_check_in_screen.dart';

/// Home dashboard: greeting, today's check-in status, a weekly summary,
/// daily motivation, recent history and quick navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  /// Switches to another bottom-nav tab (index matches the shell order).
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<MoodEntry> _recent = const [];
  List<MoodEntry> _week = const [];
  MoodEntry? _todayEntry;
  int _streak = 0;
  InsightCard? _homeInsight;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  /// Called by the shell when this tab is (re)selected.
  Future<void> refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = AppServices.of(context).moodRepository;
      final all = await repository.getAll();
      final now = DateTime.now();
      final weekStart = AppDates.startOfWeek(now);
      final analytics = MoodAnalyticsService().analyzeAll(all);
      final patterns = MoodPatternService().detectPatterns(analytics, all);
      final insights = InsightGenerationService().generateInsights(
        analytics,
        patterns,
      );
      if (!mounted) return;
      setState(() {
        _recent = all.take(5).toList();
        _week = all.where((e) => !e.date.isBefore(weekStart)).toList();
        _todayEntry = all.cast<MoodEntry?>().firstWhere(
          (e) => AppDates.isSameDay(e!.date, now),
          orElse: () => null,
        );
        _streak = analytics.currentStreak();
        _homeInsight = insights.isNotEmpty ? insights.first : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e is DatabaseException
            ? 'Could not read your saved moods.'
            : 'Unexpected error.';
      });
    }
  }

  Future<void> _openCheckIn({MoodEntry? existing, DateTime? date}) async {
    final saved = await Navigator.of(context).push<bool>(
      _MoodlyRoute(
        builder: (_) => MoodCheckInScreen(existing: existing, date: date),
      ),
    );
    if (saved == true && mounted) refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: _loading
              ? const LoadingState(label: 'Opening your journal…')
              : _error != null
              ? ErrorState(message: _error.toString(), onRetry: refresh)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    _buildHeader(theme),
                    const SizedBox(height: 24),
                    AnimatedSection(child: _buildTodayCard(theme)),
                    const SizedBox(height: 20),
                    AnimatedSection(child: _buildWeekSummary(theme)),
                    const SizedBox(height: 24),
                    if (_homeInsight != null) ...[
                      SectionHeader(title: 'Your insight'),
                      AnimatedSection(
                        child: MoodInsightCard(
                          icon: _insightIcon(_homeInsight!.type),
                          title: _homeInsight!.title,
                          description: _homeInsight!.description,
                          color: _homeInsight!.typeColor,
                          evidence: _homeInsight!.evidence,
                          onTap: () => Navigator.of(context).push(
                            _MoodlyRoute(
                              builder: (_) => const AiInsightsScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    SectionHeader(
                      title: 'Recent check-ins',
                      actionLabel: 'Calendar',
                      onAction: () => widget.onOpenTab(1),
                    ),
                    AnimatedSection(child: _buildRecent(theme)),
                    const SizedBox(height: 24),
                    SectionHeader(title: 'Explore'),
                    AnimatedSection(child: _buildQuickLinks(theme)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final now = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppDates.greeting(now),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                Formatters.longDate(now),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: const Center(child: LogoMark(size: 34, withShadow: false)),
        ),
      ],
    );
  }

  Widget _buildTodayCard(ThemeData theme) {
    final entry = _todayEntry;
    if (entry == null) {
      return AppCard(
        onTap: () => _openCheckIn(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.20),
                      width: 1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_reaction_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How are you feeling today?',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take a moment to check in with yourself.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: () => _openCheckIn(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_reaction_rounded, size: 18),
                    SizedBox(width: 10),
                    Text('Check in'),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      onTap: () => _openCheckIn(existing: entry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Today's mood", style: theme.textTheme.bodySmall),
              const Spacer(),
              GhostButton(
                onPressed: () => _openCheckIn(existing: entry),
                child: const Text('Edit'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MoodEntryCard(entry: entry, showDate: false),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: entry.mood.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(entry.mood.icon, color: entry.mood.color, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${entry.mood.label} · Energy ${entry.energy}/5',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: entry.mood.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSummary(ThemeData theme) {
    final days = AppDates.daysInRange(
      AppDates.startOfWeek(DateTime.now()),
      DateTime.now(),
    );
    final byDay = <String, MoodEntry>{
      for (final e in _week) AppDates.dateKey(e.date): e,
    };
    final scores = _week.map((e) => e.mood.score);
    final avgScore = _week.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / _week.length;
    final avgEnergy = _week.isEmpty
        ? null
        : _week.map((e) => e.energy).reduce((a, b) => a + b) / _week.length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('This week', style: theme.textTheme.titleLarge),
              const Spacer(),
              Text(
                '${_week.length} ${_week.length == 1 ? 'check-in' : 'check-ins'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                for (var i = 0; i < days.length; i++) ...[
                  _DayDot(
                    date: days[i],
                    entry: byDay[AppDates.dateKey(days[i])],
                  ),
                  if (i < days.length - 1) const SizedBox(width: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              _MiniStat(
                label: 'Avg mood',
                value: avgScore == null
                    ? '—'
                    : '${avgScore.toStringAsFixed(1)} / 5',
                icon: Icons.mood_rounded,
              ),
              _MiniStat(
                label: 'Avg energy',
                value: avgEnergy == null
                    ? '—'
                    : '${avgEnergy.toStringAsFixed(1)} / 5',
                icon: Icons.bolt_rounded,
              ),
              _MiniStat(
                label: 'Streak',
                value: '$_streak',
                caption: 'days',
                icon: Icons.local_fire_department_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecent(ThemeData theme) {
    if (_recent.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.history_rounded,
          title: 'No check-ins yet',
          message:
              'Your recent moods will appear here after your first check-in.',
          actionLabel: 'Check in now',
          onAction: () => _openCheckIn(),
        ),
      );
    }
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < _recent.length; i++) ...[
            MoodEntryCard(
              entry: _recent[i],
              onTap: () => _openCheckIn(existing: _recent[i]),
            ),
            if (i < _recent.length - 1)
              Divider(
                indent: 0,
                endIndent: 0,
                color: theme.colorScheme.outlineVariant,
                height: 1,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickLinks(ThemeData theme) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _QuickLink(
          icon: Icons.calendar_month_outlined,
          label: 'Calendar',
          color: theme.colorScheme.primary,
          onTap: () => widget.onOpenTab(1),
        ),
        _QuickLink(
          icon: Icons.menu_book_outlined,
          label: 'Journal',
          color: theme.colorScheme.primary,
          onTap: () => widget.onOpenTab(2),
        ),
        _QuickLink(
          icon: Icons.insights_rounded,
          label: 'Insights',
          color: theme.colorScheme.primary,
          onTap: () => widget.onOpenTab(3),
        ),
        _QuickLink(
          icon: Icons.settings_rounded,
          label: 'Profile',
          color: theme.colorScheme.primary,
          onTap: () => widget.onOpenTab(4),
        ),
      ],
    );
  }
}

IconData _insightIcon(InsightType type) {
  switch (type) {
    case InsightType.mood:
      return Icons.mood_rounded;
    case InsightType.energy:
      return Icons.bolt_rounded;
    case InsightType.emotion:
      return Icons.favorite_rounded;
    case InsightType.consistency:
      return Icons.repeat_rounded;
    case InsightType.journal:
      return Icons.menu_book_rounded;
  }
}

/// Small colored dot for one day of the current week.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.date, required this.entry});

  final DateTime date;
  final MoodEntry? entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = entry?.mood;
    return Semantics(
      label: mood == null
          ? 'No check-in on ${Formatters.mediumDate(date)}'
          : '${Formatters.mediumDate(date)}: ${mood.label}',
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: mood == null
              ? theme.colorScheme.surfaceContainerHighest
              : mood.tint,
          border: mood == null
              ? null
              : Border.all(color: mood.color.withValues(alpha: 0.5), width: 1),
        ),
        child: mood == null
            ? null
            : Center(child: Icon(mood.icon, size: 20, color: mood.color)),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.caption,
    this.icon,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
            ],
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodySmall),
        if (caption != null) ...[
          const SizedBox(height: 2),
          Text(caption!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: color.withValues(alpha: 0.20),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fade transition shared by Moodly's in-app navigations. Subtle and quick so
/// it never delays interaction.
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
