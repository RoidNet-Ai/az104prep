import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';

/// Three short steps: welcome with the language switch, the domain to start
/// with, and a daily goal with a plan preview. The disclaimer follows, then the
/// first paywall.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  String _domain = '';
  int _goal = AppConfig.defaultDailyGoal;

  static const _steps = 3;

  Future<void> _finish() async {
    final n = ref.read(progressProvider.notifier);
    final domains = await ref.read(questionRepositoryProvider).domains();
    final chosen = _domain.isNotEmpty
        ? _domain
        : (domains.isEmpty ? '' : domains.first.id);
    await n.completeOnboarding(chosen, _goal);
    if (mounted) context.go('/disclaimer');
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (_step) {
      0 => _welcome(context),
      1 => _domainStep(context),
      _ => _goalStep(context),
    };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: LinearProgressIndicator(value: (_step + 1) / _steps),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [body],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: Text(context.tr('back')),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (_step < _steps - 1) {
                        setState(() => _step++);
                      } else {
                        _finish();
                      }
                    },
                    child: Text(_step < _steps - 1
                        ? context.tr('continue')
                        : context.tr('onboardingDone')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ref.watch(progressProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Icon(Icons.cloud_queue, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(context.tr('welcomeTitle'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(context.tr('welcomeSub'), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final k in ['welcomeB1', 'welcomeB2', 'welcomeB3'])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(Icons.check_circle,
                  size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(context.tr(k))),
            ]),
          ),
        const SizedBox(height: 20),
        Text(context.tr('settingsLanguage'),
            style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in const {
              'system': 'langSystem',
              'en': 'langEn',
              'ar': 'langAr',
            }.entries)
              ChoiceChip(
                label: Text(context.tr(entry.value)),
                selected: progress.localeCode == entry.key,
                onSelected: (_) => ref
                    .read(progressProvider.notifier)
                    .setLocale(entry.key),
              ),
          ],
        ),
      ],
    );
  }

  Widget _domainStep(BuildContext context) {
    final theme = Theme.of(context);
    final domains = ref.watch(domainsProvider).value ?? const <Domain>[];
    final selected = _domain.isNotEmpty
        ? _domain
        : (domains.isEmpty ? '' : domains.first.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('pickDomainTitle'),
            style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(context.tr('pickDomainSub'), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final d in domains)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: d.id == selected
                  ? theme.colorScheme.primaryContainer
                  : null,
              child: ListTile(
                leading: Icon(_icon(d.icon),
                    color: d.id == selected
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.primary),
                title: Text(context.l10nTitle(d.title, d.titleAr)),
                subtitle: Text(context.l10nTitle(d.subtitle, d.subtitleAr)),
                trailing: d.weight.isEmpty
                    ? null
                    : Text(
                        context.tr('domainWeightNote', {'w': d.weight}),
                        style: theme.textTheme.labelSmall,
                      ),
                onTap: () => setState(() => _domain = d.id),
              ),
            ),
          ),
      ],
    );
  }

  Widget _goalStep(BuildContext context) {
    final theme = Theme.of(context);
    final total = ref.watch(allQuestionsProvider).value?.length ?? 0;
    final days = _goal == 0 ? 0 : (total / _goal).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('goalTitle'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(context.tr('goalSub'), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final n in AppConfig.dailyGoalOptions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: n == _goal ? theme.colorScheme.primaryContainer : null,
              child: ListTile(
                leading: Icon(Icons.flag_outlined,
                    color: n == _goal
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.primary),
                title: Text('$n'),
                trailing: n == _goal ? const Icon(Icons.check) : null,
                onTap: () => setState(() => _goal = n),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          context.tr('goalPlan',
              {'n': '$_goal', 'total': '$total', 'days': '$days'}),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  static IconData _icon(String name) {
    switch (name) {
      case 'badge':
        return Icons.badge_outlined;
      case 'storage':
        return Icons.storage;
      case 'computer':
        return Icons.computer;
      case 'lan':
        return Icons.lan_outlined;
      case 'monitor_heart':
        return Icons.monitor_heart_outlined;
      default:
        return Icons.school_outlined;
    }
  }
}
