import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nc_account/nc_account.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

/// Onglet « Compte » du soignant vérifié (2026-11-24) : son profil (nom, métier, téléphone,
/// dossier vérifié), son travail tel que l'agence l'a fixé (zones, semaine type), puis les
/// raccourcis vers le dossier, le planning et les réglages.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({required this.file, required this.onOpenTab, super.key});

  final ProfessionalFile file;

  /// Ouvre un autre onglet de l'accueil (1 : planning, 2 : dossier).
  final ValueChanged<int> onOpenTab;

  static const int _tabPlanning = 1;
  static const int _tabFile = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final user = auth is AuthSignedIn ? auth.user : null;
    final workingDays = file.availabilities.map((slot) => slot.weekday).toSet().length;
    final zones = file.zones.map((zone) => zone.name).join(', ');
    final license = file.licenseNumber;

    // Flèche directionnelle : elle s'inverse en arabe.
    final chevron = Icon(
      Icons.chevron_right,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      textDirection: Directionality.of(context),
    );

    return NcPage(
      title: l10n.accountTitle,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          NcHomeHeader(greeting: l10n.accountTitle),
          NcProfileHeader(
            key: const ValueKey<String>('profile-header'),
            name: user?.name,
            caption: file.categoryName,
            phone: user?.phone,
            deep: true,
            tags: <NcProfileTag>[NcProfileTag(label: l10n.profileVerified, icon: Icons.verified_user_outlined)],
          ),
        ],
      ),
      children: <Widget>[
        NcSection(
          title: l10n.profileWorkTitle,
          icon: Icons.work_outline,
          children: <Widget>[
            NcInfoRow(
              key: const ValueKey<String>('profile-zones'),
              icon: Icons.place_outlined,
              label: l10n.profileZonesLabel,
              value: zones.isEmpty ? l10n.proZonesCount(0) : zones,
            ),
            NcInfoRow(
              key: const ValueKey<String>('profile-week'),
              icon: Icons.calendar_month_outlined,
              label: l10n.profileWeekLabel,
              value: l10n.proScheduleCount(workingDays),
            ),
            if (license != null && license.isNotEmpty)
              NcInfoRow(icon: Icons.badge_outlined, label: l10n.licenseNumberLabel, value: license),
          ],
        ),
        NcSectionTitle(l10n.profileShortcuts),
        NcFeedRow(
          key: const ValueKey<String>('profile-file'),
          icon: Icons.folder_outlined,
          title: l10n.proFileTitle,
          trailing: chevron,
          onTap: () => onOpenTab(_tabFile),
        ),
        NcFeedRow(
          key: const ValueKey<String>('profile-planning'),
          icon: Icons.calendar_month_outlined,
          tone: NcBadgeTone.info,
          title: l10n.proPlanningTitle,
          subtitle: '${l10n.proScheduleCount(workingDays)} · ${l10n.proZonesCount(file.zones.length)}',
          trailing: chevron,
          onTap: () => onOpenTab(_tabPlanning),
        ),
        NcFeedRow(
          key: const ValueKey<String>('profile-settings'),
          icon: Icons.settings_outlined,
          tone: NcBadgeTone.neutral,
          title: l10n.settingsTitle,
          subtitle: l10n.profileSettingsSubtitle,
          trailing: chevron,
          onTap: () => context.push(NcRoutes.settings),
        ),
      ],
    );
  }
}
