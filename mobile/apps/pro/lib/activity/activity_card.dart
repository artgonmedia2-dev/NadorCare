import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:nc_account/nc_account.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import '../pro_providers.dart';

/// Activité du soignant, sur l'accueil des missions : missions et heures du mois, missions par
/// semaine en barres, puis les espèces et la rémunération tenues par la comptabilité.
/// Aucune donnée de patient ; aucun calcul : tout vient de l'agence (`/pro/activity`).
class ActivityCard extends ConsumerWidget {
  const ActivityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activity = ref.watch(activityProvider);

    return NcSection(
      key: const ValueKey<String>('home-activity'),
      title: l10n.activityTitle,
      icon: Icons.insights_outlined,
      children: <Widget>[
        // Pendant un rechargement, les chiffres déjà affichés restent en place.
        if (activity.value case final ProActivity value)
          _ActivityBody(activity: value)
        else if (activity.hasError)
          Text(
            failureMessage(context, activity.error!),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
          )
        else
          const Padding(
            padding: EdgeInsets.all(NcSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

class _ActivityBody extends StatelessWidget {
  const _ActivityBody({required this.activity});

  final ProActivity activity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final month = DateTime.tryParse('${activity.period}-01') ?? DateTime.now();
    final monthName = DateFormat.MMMM(language).format(month);
    final hours = NumberFormat('0.#', language).format(activity.minutes / 60);
    String dirhams(int amount) => l10n.priceDirhams(formatDirhams(amount, language));

    final weekLabel = DateFormat('d/M', language);
    final weekDay = DateFormat.MMMd(language);
    final bars = <NcBar>[
      for (var i = 0; i < activity.weeks.length; i++)
        NcBar(
          label: weekLabel.format(activity.weeks[i].weekStart),
          value: activity.weeks[i].missions,
          highlighted: i == activity.weeks.length - 1,
        ),
    ];
    final spoken = <String>[
      for (final week in activity.weeks) l10n.activityWeekItem(weekDay.format(week.weekStart), week.missions),
    ].join(' ; ');

    final remuneration = activity.remuneration;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: NcFigure(
                key: const ValueKey<String>('activity-missions'),
                value: '${activity.missions}',
                label: l10n.activityMonthMissions(monthName),
              ),
            ),
            const SizedBox(width: NcSpacing.md),
            Expanded(
              child: NcFigure(
                key: const ValueKey<String>('activity-hours'),
                value: l10n.activityHoursValue(hours),
                label: l10n.activityMonthHours(monthName),
              ),
            ),
          ],
        ),
        const SizedBox(height: NcSpacing.lg),
        Text(
          l10n.activityWeeksTitle,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: muted),
        ),
        const SizedBox(height: NcSpacing.sm),
        NcBarChart(
          key: const ValueKey<String>('activity-chart'),
          bars: bars,
          emptyMessage: l10n.activityWeeksEmpty,
          semanticLabel: '${l10n.activityWeeksTitle} : $spoken',
        ),
        const SizedBox(height: NcSpacing.lg),
        Text(
          l10n.activityMoneyTitle,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: muted),
        ),
        NcAmountRow(
          key: const ValueKey<String>('activity-cash-collected'),
          icon: Icons.payments_outlined,
          label: l10n.activityCashCollected,
          value: dirhams(activity.cashCollected),
        ),
        NcAmountRow(
          key: const ValueKey<String>('activity-cash-to-hand-over'),
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.activityCashToHandOver,
          value: dirhams(activity.cashToHandOver),
          emphasis: activity.cashToHandOver > 0,
        ),
        NcAmountRow(
          key: const ValueKey<String>('activity-remuneration'),
          icon: Icons.savings_outlined,
          label: l10n.activityRemuneration,
          value: remuneration == null ? l10n.activityRemunerationPending : dirhams(remuneration),
          muted: remuneration == null,
        ),
        const SizedBox(height: NcSpacing.xs),
        Text(l10n.activityMoneyNote, style: textTheme.bodySmall?.copyWith(color: muted, fontSize: 13)),
      ],
    );
  }
}
