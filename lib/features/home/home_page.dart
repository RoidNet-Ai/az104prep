import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_flow.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/inline_ad_card.dart';
import '../../core/billing/billing.dart';
import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../quiz/session.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const Map<String, IconData> _icons = {
    'school': Icons.school,
    'air': Icons.air,
    'link': Icons.link,
    'checklist': Icons.checklist,
    'inventory_2': Icons.inventory_2,
    'warning': Icons.warning_amber,
    'oil_barrel': Icons.oil_barrel,
    'alt_route': Icons.alt_route,
    'airline_seat_recline_normal': Icons.airline_seat_recline_normal,
    'directions_bus': Icons.directions_bus,
    'flight': Icons.flight,
    'tune': Icons.tune,
    'speed': Icons.speed,
    'design_services': Icons.design_services,
    'health_and_safety': Icons.health_and_safety,
    'format_list_numbered': Icons.format_list_numbered,
    'pets': Icons.pets,
    'child_care': Icons.child_care,
    'record_voice_over': Icons.record_voice_over,
    'visibility': Icons.visibility,
    'emoji_events': Icons.emoji_events,
    'warning_amber': Icons.warning_amber,
    'menu_book': Icons.menu_book,
    'calculate': Icons.calculate,
    'straighten': Icons.straighten,
    'monitor_heart': Icons.monitor_heart,
    'science': Icons.science,
    'spellcheck': Icons.spellcheck,
    'edit_note': Icons.edit_note,
    'query_stats': Icons.query_stats,
    'functions': Icons.functions,
    'shield': Icons.shield,
    'computer': Icons.computer,
    'lan': Icons.lan,
    'quiz': Icons.quiz,
    'fact_check': Icons.fact_check,
    'security': Icons.security,
    'storage': Icons.storage,
    'badge': Icons.badge_outlined,
    'admin_panel_settings': Icons.admin_panel_settings_outlined,
    'policy': Icons.policy_outlined,
    'cloud_sync': Icons.cloud_sync_outlined,
    'folder': Icons.folder_outlined,
    'folder_shared': Icons.folder_shared_outlined,
    'apps': Icons.apps,
    'description': Icons.description_outlined,
    'dns': Icons.dns_outlined,
    'backup': Icons.backup_outlined,
    'monitoring': Icons.monitor_heart_outlined,
    'group': Icons.group_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final allAsync = ref.watch(allQuestionsProvider);
    final total = allAsync.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            key: const Key('open_calc'),
            icon: const Icon(Icons.calculate),
            onPressed: () => context.push('/calc'),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/stats'),
          ),
        ],
      ),
      bottomNavigationBar: const BannerAdBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('homeGreeting'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.tr('homeReadiness'),
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Text(
                        total == 0
                            ? '0%'
                            : '${(progress.answeredCount / total * 100).round()}%',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : progress.answeredCount / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('homeOfBank',
                      {'done': '${progress.answeredCount}', 'total': '$total'})),
                  const SizedBox(height: 8),
                  _PracticeAccuracy(progress: progress, total: total),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    children: [
                      Text(context.tr('homeDailyProgress', {
                        'done': '${progress.todayCount}',
                        'goal': '${progress.dailyGoal}'
                      })),
                      Text(context.tr('homeStreak', {'n': '${progress.streak}'})),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.timer_outlined,
                  label: context.tr('homeQuickExam'),
                  onTap: () => context.push('/exam'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.replay_outlined,
                  label: context.tr('homeQuickMissed'),
                  onTap: () => context.push('/review'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.wb_sunny_outlined,
                  label: context.tr('homeQuickDaily'),
                  onTap: () {
                    final all = allAsync.value ?? const <Question>[];
                    if (all.isEmpty) return;
                    // Same question all day: index from the calendar date.
                    final now = DateTime.now();
                    final day = DateTime(now.year, now.month, now.day)
                            .millisecondsSinceEpoch ~/
                        86400000;
                    final q = all[(day * 7919) % all.length];
                    context.push('/quiz',
                        extra: QuizConfig(
                          title: context.tr('homeQuickDaily'),
                          questions: [q],
                          mode: QuizMode.practice,
                          categoryId: 'daily',
                        ));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.tr('homeCategories'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final d in ref.watch(domainsProvider).value ?? const <Domain>[])
            ...[
              _DomainHeader(domain: d),
              if (d.id == 'storage') const InlineAdCard(),
              for (final l in ref
                      .watch(domainLessonsProvider(d.id))
                      .value ??
                  const <Lesson>[])
                _CategoryTile(category: l, icons: _icons),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

/// One exam domain: its name, its published weight, and the lessons under it.
class _DomainHeader extends StatelessWidget {
  const _DomainHeader({required this.domain});
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10nTitle(domain.title, domain.titleAr),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (domain.weight.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${domain.weight}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.icons});
  final QuizCategory category;
  final Map<String, IconData> icons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(categoryQuestionsProvider(category.id)).value ??
        const <Question>[];
    final pro = ref.watch(billingProvider).pro;
    final free = QuestionRepository.freeLimit(all.length);
    final rewarded = ref.watch(rewardedUnlocksProvider).contains(category.id);
    final open = pro || rewarded || all.length <= free;
    final questions = open ? all : all.take(free).toList();
    final progress = ref.watch(progressProvider);
    final answered =
        questions.where((q) => progress.attempts.containsKey(q.id)).length;
    final empty = questions.isEmpty;

    return Card(
      child: ListTile(
        leading: Icon(icons[category.icon] ?? Icons.school,
            color: empty
                ? Theme.of(context).disabledColor
                : Theme.of(context).colorScheme.primary),
        title: Row(
          children: [
            Flexible(
                child:
                    Text(context.l10nTitle(category.title, category.titleAr))),
          ],
        ),
        subtitle: Text(empty
            ? context.tr('comingSoon')
            : context.tr('questionsCount', {'n': '${all.length}'}) +
                (open
                    ? ''
                    : '  ·  ${context.tr('freeShareNote', {'free': '$free', 'total': '${all.length}'})}') +
                (answered > 0
                    ? '  ·  ${context.tr('doneN', {'n': '$answered'})}'
                    : '')),
        trailing: empty
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!open)
                    IconButton(
                      tooltip: context.tr('unlockWithAd'),
                      icon: const Icon(Icons.lock_open),
                      onPressed: () async {
                        final earned = await AdFlow.rewarded();
                        if (!earned || !context.mounted) return;
                        ref
                            .read(rewardedUnlocksProvider.notifier)
                            .update((s) => {...s, category.id});
                      },
                    ),
                  _AccuracyBadge(questions: questions, progress: progress),
                ],
              ),
        onTap: empty
            ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.tr('emptyCategoryBody'))))
            : () {
                ref
                    .read(progressProvider.notifier)
                    .setLastLesson(category.id);
                context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: context.l10nTitle(category.title, category.titleAr),
                    questions: List.of(questions)..shuffle(),
                    mode: QuizMode.practice,
                    categoryId: category.id,
                  ),
                );
              },
      ),
    );
  }
}

/// Own practice accuracy, scaled down until at least half of the bank has
/// been tried. It describes past practice only and never predicts a result.
class _PracticeAccuracy extends StatelessWidget {
  const _PracticeAccuracy({required this.progress, required this.total});
  final ProgressData progress;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (progress.answeredCount < 20 || total == 0) {
      return Text(context.tr('homePassChanceNeed'),
          style: Theme.of(context).textTheme.bodyMedium);
    }
    final coverage = math.min(1.0, progress.answeredCount / (total * 0.5));
    final pct = (progress.accuracy * coverage * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(context.tr('homePassChance'),
                  style: Theme.of(context).textTheme.titleSmall),
            ),
            Text('$pct%', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 2),
        Text(context.tr('homePassChanceNote'),
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Per-category accuracy chip: icon + percent, so colour is never the only
/// signal. Hidden until at least one question was answered.
class _AccuracyBadge extends StatelessWidget {
  const _AccuracyBadge({required this.questions, required this.progress});
  final List<Question> questions;
  final ProgressData progress;

  @override
  Widget build(BuildContext context) {
    var attempts = 0;
    var correct = 0;
    for (final q in questions) {
      attempts += progress.attempts[q.id] ?? 0;
      correct += progress.correct[q.id] ?? 0;
    }
    if (attempts == 0) return const Icon(Icons.chevron_right);
    final pct = (correct / attempts * 100).round();
    final Color color;
    final IconData icon;
    if (pct >= 90) {
      color = AppColors.correct(context);
      icon = Icons.check_circle;
    } else if (pct >= 70) {
      color = AppColors.warning(context);
      icon = Icons.timelapse;
    } else {
      color = AppColors.wrong(context);
      icon = Icons.error_outline;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text('$pct%',
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}
