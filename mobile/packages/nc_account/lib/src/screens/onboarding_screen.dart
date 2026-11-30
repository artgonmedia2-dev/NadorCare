import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import '../providers.dart';
import '../settings/settings_controller.dart';

/// Une page de la présentation.
class _Slide {
  const _Slide({required this.title, required this.body, required this.icon, this.satellites = const <IconData>[]});

  final String title;
  final String body;
  final IconData icon;
  final List<IconData> satellites;
}

/// Présentation du premier lancement (2026-11-24) : trois pages propres à chaque application,
/// après le choix de la langue et avant la connexion. « Passer » ou « Commencer » la referment
/// pour de bon sur cet appareil.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Slide> _slides(NcLocalizations l10n, bool patient) {
    if (patient) {
      return <_Slide>[
        _Slide(
          title: l10n.onboardingPatient1Title,
          body: l10n.onboardingPatient1Body,
          icon: Icons.home_outlined,
          satellites: const <IconData>[Icons.favorite_outline, Icons.medical_services_outlined, Icons.place_outlined],
        ),
        _Slide(
          title: l10n.onboardingPatient2Title,
          body: l10n.onboardingPatient2Body,
          icon: Icons.event_available_outlined,
          satellites: const <IconData>[Icons.schedule, Icons.payments_outlined, Icons.check_circle_outline],
        ),
        _Slide(
          title: l10n.onboardingPatient3Title,
          body: l10n.onboardingPatient3Body,
          icon: Icons.route_outlined,
          satellites: const <IconData>[Icons.verified_outlined, Icons.directions_car_outlined, Icons.description_outlined],
        ),
      ];
    }

    return <_Slide>[
      _Slide(
        title: l10n.onboardingPro1Title,
        body: l10n.onboardingPro1Body,
        icon: Icons.groups_outlined,
        satellites: const <IconData>[Icons.favorite_outline, Icons.calendar_month_outlined, Icons.folder_outlined],
      ),
      _Slide(
        title: l10n.onboardingPro2Title,
        body: l10n.onboardingPro2Body,
        icon: Icons.assignment_turned_in_outlined,
        satellites: const <IconData>[Icons.timer_outlined, Icons.notifications_none, Icons.check_circle_outline],
      ),
      _Slide(
        title: l10n.onboardingPro3Title,
        body: l10n.onboardingPro3Body,
        icon: Icons.insights_outlined,
        satellites: const <IconData>[Icons.directions_car_outlined, Icons.edit_note, Icons.payments_outlined],
      ),
    ];
  }

  Future<void> _finish() => ref.read(settingsControllerProvider.notifier).markOnboardingSeen();

  void _next(int count) {
    if (_page >= count - 1) {
      _finish();
      return;
    }
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _controller.jumpToPage(_page + 1);
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final patient = ref.watch(appConfigProvider).clientApp == ClientApp.patient;
    final slides = _slides(l10n, patient);
    final last = _page == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(NcSpacing.lg, NcSpacing.sm, NcSpacing.sm, 0),
              child: Row(
                children: <Widget>[
                  NcLogo(name: patient ? l10n.appNamePatient : l10n.appNamePro, pro: !patient, size: 36),
                  const Spacer(),
                  // Toujours à la même place : la dernière page garde la mise en page, sans le lien.
                  Visibility.maintain(
                    visible: !last,
                    child: TextButton(
                      key: const ValueKey<String>('onboarding-skip'),
                      onPressed: last ? null : _finish,
                      child: Text(l10n.onboardingSkip),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                key: const ValueKey<String>('onboarding-pages'),
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, index) {
                  final slide = slides[index];

                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: NcSpacing.lg),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            NcIllustration(
                              icon: slide.icon,
                              satellites: slide.satellites,
                              size: constraints.maxHeight < 520 ? 180 : 240,
                            ),
                            const SizedBox(height: NcSpacing.xl),
                            Semantics(
                              header: true,
                              child: Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
                              ),
                            ),
                            const SizedBox(height: NcSpacing.md),
                            Text(
                              slide.body,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: NcSpacing.lg),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(NcSpacing.lg, NcSpacing.sm, NcSpacing.lg, NcSpacing.lg),
              child: Column(
                children: <Widget>[
                  Semantics(
                    label: l10n.onboardingPage(_page + 1, slides.length),
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (var i = 0; i < slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _page ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NcSpacing.lg),
                  NcPrimaryButton(
                    key: const ValueKey<String>('onboarding-next'),
                    label: last ? l10n.onboardingStart : l10n.onboardingNext,
                    onPressed: () => _next(slides.length),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
