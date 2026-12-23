import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:nc_account/nc_account.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import 'bookings/bookings_providers.dart';
import 'bookings/bookings_screen.dart';
import 'catalogue/catalogue_providers.dart';
import 'catalogue/catalogue_screen.dart';
import 'catalogue/service_card.dart';
import 'patients/patient_texts.dart';
import 'patients/patients_providers.dart';

/// Accueil de l'application patient, à onglets (refonte du 2026-11-24) : l'accueil, les soins,
/// les rendez-vous et le compte. Seul l'onglet affiché est construit.
class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return NcTabScaffold(
      index: _tab,
      onSelected: _open,
      tabs: <NcTab>[
        NcTab(
          key: const ValueKey<String>('tab-home'),
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: l10n.navHome,
        ),
        NcTab(
          key: const ValueKey<String>('tab-care'),
          icon: Icons.medical_services_outlined,
          selectedIcon: Icons.medical_services,
          label: l10n.navCare,
        ),
        NcTab(
          key: const ValueKey<String>('tab-bookings'),
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note,
          label: l10n.navBookings,
        ),
        NcTab(
          key: const ValueKey<String>('tab-account'),
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: l10n.navAccount,
        ),
      ],
      body: switch (_tab) {
        1 => const CatalogueScreen(embedded: true),
        2 => const BookingsScreen(embedded: true),
        3 => const _AccountTab(),
        _ => _HomeTab(onOpenTab: _open),
      },
    );
  }
}

const int _tabCare = 1;
const int _tabBookings = 2;

/// Onglet d'accueil : salutation, réserver un soin ou appeler, les prochains soins,
/// les catégories de soins, l'accès rapide et les numéros d'urgence.
class _HomeTab extends ConsumerWidget {
  const _HomeTab({required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  /// Nombre de soins à venir montrés sur l'accueil ; les autres sont dans l'onglet Rendez-vous.
  static const int _upcomingShown = 3;

  /// Nombre de catégories montrées ; « Tout voir » ouvre l'onglet Soins.
  static const int _categoriesShown = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final name = auth is AuthSignedIn ? auth.user.name : null;
    final contactPhone = ref.watch(appConfigProvider).contactPhone;
    final greeting = (name == null || name.isEmpty) ? l10n.homeGreetingAnonymous : l10n.homeGreeting(name);

    return NcPage(
      title: greeting,
      header: NcHomeHeader(
        greeting: greeting,
        caption: l10n.homePatientIntro,
        trailing: <Widget>[
          NcRoundIconButton(
            icon: Icons.settings_outlined,
            tooltip: l10n.settingsOpen,
            onPressed: () => context.push(NcRoutes.settings),
          ),
        ],
      ),
      onRefresh: () async {
        ref
          ..invalidate(bookingsListProvider(false))
          ..invalidate(homeCategoriesProvider);
      },
      children: <Widget>[
        // Réserver un soin est la raison d'être de l'application : le bandeau, en tête.
        NcHeroCard(
          eyebrow: l10n.homeHeroEyebrow,
          title: l10n.homeHeroTitle,
          body: l10n.homeHeroBody,
          points: <String>[l10n.homeProofTeam, l10n.homeProofPrice, l10n.homeProofCash],
          action: NcPrimaryButton(
            key: const ValueKey<String>('home-catalogue'),
            label: l10n.homeHeroAction,
            icon: Icons.add_circle_outline,
            onPressed: () => context.push(routeCatalogue),
          ),
        ),
        // Celui qui est pressé préfère souvent la voix : l'appel suit la réservation.
        if (contactPhone.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: NcSpacing.lg),
            child: NcSecondaryButton(
              key: const ValueKey<String>('home-call-team'),
              label: l10n.callTeam,
              icon: Icons.phone_outlined,
              onPressed: () => openExternal(context, ref, Uri(scheme: 'tel', path: contactPhone)),
            ),
          ),
        ..._upcoming(context, ref),
        ..._categories(context, ref),
        NcSectionTitle(l10n.homeQuickActions),
        NcTileGrid(
          columns: 3,
          children: <Widget>[
            NcActionTile(
              key: const ValueKey<String>('home-bookings'),
              icon: Icons.event_note_outlined,
              label: l10n.navBookings,
              onTap: () => context.push(routeBookings),
            ),
            NcActionTile(
              key: const ValueKey<String>('home-profiles'),
              icon: Icons.people_outline,
              label: l10n.homeProfiles,
              onTap: () => context.push(routeProfiles),
            ),
            NcActionTile(
              key: const ValueKey<String>('home-addresses'),
              icon: Icons.home_outlined,
              label: l10n.homeAddresses,
              onTap: () => context.push(routeAddresses),
            ),
          ],
        ),
        const SizedBox(height: NcSpacing.sm),
        const EmergencyNotice(),
      ],
    );
  }

  /// Les prochains soins. Rien tant que la liste n'est pas chargée, ni si elle échoue :
  /// l'onglet Rendez-vous dit ce qu'il en est.
  List<Widget> _upcoming(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final bookings = ref.watch(bookingsListProvider(false)).value;

    if (bookings == null) {
      return const <Widget>[];
    }

    return <Widget>[
      NcSectionTitle(
        l10n.homeUpcomingTitle,
        actionLabel: bookings.isEmpty ? null : l10n.seeAll,
        actionKey: const ValueKey<String>('home-upcoming-all'),
        onAction: bookings.isEmpty ? null : () => onOpenTab(_tabBookings),
      ),
      if (bookings.isEmpty)
        NcEmptyState(message: l10n.homeUpcomingEmpty, icon: Icons.event_available_outlined)
      else
        for (final booking in bookings.take(_upcomingShown))
          _UpcomingRow(booking: booking, language: language),
      const SizedBox(height: NcSpacing.md),
    ];
  }

  /// Les catégories de soins, en grille.
  List<Widget> _categories(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(homeCategoriesProvider).value;

    if (categories == null || categories.isEmpty) {
      return const <Widget>[];
    }

    return <Widget>[
      const SizedBox(height: NcSpacing.sm),
      NcSectionTitle(
        l10n.homeCatalogue,
        actionLabel: l10n.seeAll,
        actionKey: const ValueKey<String>('home-care-all'),
        onAction: () => onOpenTab(_tabCare),
      ),
      NcTileGrid(
        children: <Widget>[
          for (final category in categories.take(_categoriesShown))
            NcActionTile(
              key: ValueKey<String>('home-category-${category.slug}'),
              icon: categoryIcon(category.slug),
              label: category.name,
              caption: l10n.servicesCount(category.servicesCount),
              onTap: () => context.push(routeCategory(category.slug)),
            ),
        ],
      ),
      const SizedBox(height: NcSpacing.sm),
    ];
  }
}

/// Un soin à venir : son nom, son état et sa date, en une ligne compacte.
class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.booking, required this.language});

  final Booking booking;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = bookingStatusBadge(l10n, booking.status);
    final day = DateFormat.MMMEd(language).format(booking.scheduledDate);

    final overdue = bookingIsOverdue(booking, DateTime.now());

    return NcFeedRow(
      key: ValueKey<String>('home-upcoming-${booking.id}'),
      icon: overdue ? Icons.schedule : status.icon,
      tone: overdue ? NcBadgeTone.danger : status.tone,
      title: booking.serviceName,
      subtitle:
          '${overdue ? l10n.bookingOverdue : bookingStatusLabel(l10n, booking.status)} · ${l10n.dateAtTime(day, booking.scheduledTime)}',
      onTap: () => context.push(routeBooking(booking.id)),
    );
  }
}

/// Onglet du compte (2026-11-24) : le profil (nom, téléphone), puis les patients et les adresses
/// avec leur nombre, et les réglages.
class _AccountTab extends ConsumerWidget {
  const _AccountTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final user = auth is AuthSignedIn ? auth.user : null;
    final profiles = ref.watch(profilesControllerProvider).value;
    final addresses = ref.watch(addressesControllerProvider).value;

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
            caption: l10n.profilePatientCaption,
            phone: user == null ? null : formatPhone(user.phone),
          ),
        ],
      ),
      children: <Widget>[
        NcFeedRow(
          key: const ValueKey<String>('account-profiles'),
          icon: Icons.people_outline,
          title: l10n.homeProfiles,
          // Le nombre dès qu'il est connu ; avant, ce que la rubrique contient.
          subtitle: profiles == null ? l10n.homeProfilesSubtitle : l10n.profileProfilesCount(profiles.length),
          trailing: chevron,
          onTap: () => context.push(routeProfiles),
        ),
        NcFeedRow(
          key: const ValueKey<String>('account-addresses'),
          icon: Icons.home_outlined,
          title: l10n.homeAddresses,
          subtitle: addresses == null ? l10n.homeAddressesSubtitle : l10n.profileAddressesCount(addresses.length),
          trailing: chevron,
          onTap: () => context.push(routeAddresses),
        ),
        NcFeedRow(
          key: const ValueKey<String>('account-settings'),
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
