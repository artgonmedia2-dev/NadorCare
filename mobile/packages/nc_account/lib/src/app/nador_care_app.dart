import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_state.dart';
import '../providers.dart';
import '../screens/language_screen.dart';
import '../screens/login_flow.dart';
import '../screens/onboarding_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/unlock_screen.dart';
import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';

/// Chemins communs aux deux applications.
abstract final class NcRoutes {
  static const String splash = '/';
  static const String language = '/language';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String unlock = '/unlock';
  static const String home = '/home';
  static const String settings = '/settings';
}

/// Enveloppe commune aux applications patient et professionnel : langue, sens de lecture,
/// taille du texte, thème, et parcours d'entrée (langue, connexion, verrouillage).
///
/// Chaque application fournit seulement son écran d'accueil et, plus tard, ses propres routes.
class NadorCareApp extends ConsumerStatefulWidget {
  const NadorCareApp({required this.homeBuilder, this.extraRoutes = const <RouteBase>[], super.key});

  final WidgetBuilder homeBuilder;

  /// Routes propres à l'application, accessibles une fois connecté.
  final List<RouteBase> extraRoutes;

  @override
  ConsumerState<NadorCareApp> createState() => _NadorCareAppState();
}

class _NadorCareAppState extends ConsumerState<NadorCareApp> {
  final ValueNotifier<int> _refresh = ValueNotifier<int>(0);
  late final GoRouter _router;

  /// Langue touchée sur l'écran de choix, avant validation.
  String? _previewLanguage;

  @override
  void initState() {
    super.initState();
    useLatinDigitsInArabic();

    _router = GoRouter(
      initialLocation: NcRoutes.splash,
      refreshListenable: _refresh,
      redirect: _redirect,
      routes: <RouteBase>[
        GoRoute(path: NcRoutes.splash, builder: (context, state) => const _SplashScreen()),
        GoRoute(
          path: NcRoutes.language,
          builder: (context, state) => LanguageScreen(
            onPreview: (code) => setState(() => _previewLanguage = code),
          ),
        ),
        GoRoute(path: NcRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
        GoRoute(path: NcRoutes.login, builder: (context, state) => const LoginFlow()),
        GoRoute(path: NcRoutes.unlock, builder: (context, state) => const UnlockScreen()),
        GoRoute(path: NcRoutes.home, builder: (context, state) => widget.homeBuilder(context)),
        GoRoute(path: NcRoutes.settings, builder: (context, state) => const SettingsScreen()),
        ...widget.extraRoutes,
      ],
    );

    ref.listenManual(authControllerProvider, (previous, next) => _refresh.value++);
    ref.listenManual(settingsControllerProvider, (previous, next) => _refresh.value++);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).bootstrap();
    });
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  /// Une seule règle décide de l'écran affiché selon l'état de la session.
  String? _redirect(BuildContext context, GoRouterState state) {
    final settings = ref.read(settingsControllerProvider);
    final auth = ref.read(authControllerProvider);
    final location = state.matchedLocation;

    final target = switch (auth) {
      _ when settings.languageCode == null => NcRoutes.language,
      AuthInitializing() => NcRoutes.splash,
      // Premier lancement : la présentation, une seule fois, avant la connexion. Un compte déjà
      // connecté (mise à jour de l'application) ne la voit pas.
      AuthSignedOut() when !settings.onboardingSeen => NcRoutes.onboarding,
      AuthSignedOut() => NcRoutes.login,
      AuthLocked() => NcRoutes.unlock,
      AuthSignedIn() => null,
    };

    if (target != null) {
      return location == target ? null : target;
    }

    // Connecté : les écrans d'entrée renvoient à l'accueil.
    const entryScreens = <String>[NcRoutes.splash, NcRoutes.language, NcRoutes.onboarding, NcRoutes.login, NcRoutes.unlock];
    return entryScreens.contains(location) ? NcRoutes.home : null;
  }

  @override
  Widget build(BuildContext context) {
    final AppSettings settings = ref.watch(settingsControllerProvider);
    final clientApp = ref.watch(appConfigProvider).clientApp;
    final languageCode = settings.languageCode ?? _previewLanguage;

    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) =>
          clientApp == ClientApp.patient ? context.l10n.appNamePatient : context.l10n.appNamePro,
      theme: NcTheme.light(),
      locale: languageCode == null ? null : Locale(languageCode),
      supportedLocales: <Locale>[for (final code in supportedLanguageCodes) Locale(code)],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        NcLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Langue du téléphone si elle est prise en charge, sinon français.
      localeResolutionCallback: (deviceLocale, supported) {
        return supported.firstWhere(
          (locale) => locale.languageCode == deviceLocale?.languageCode,
          orElse: () => const Locale(defaultLanguageCode),
        );
      },
      builder: (context, child) {
        // La taille choisie dans les réglages s'ajoute à celle du système.
        final media = MediaQuery.of(context);
        // Barres du système claires dès le premier écran, y compris pendant le démarrage.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: NcTheme.overlayStyle(Theme.of(context).colorScheme),
          child: MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(media.textScaler.scale(1) * settings.textSize.factor),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

class _SplashScreen extends ConsumerWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(appConfigProvider).clientApp == ClientApp.patient;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            NcLogo(name: patient ? context.l10n.appNamePatient : context.l10n.appNamePro, pro: !patient),
            const SizedBox(height: NcSpacing.xl),
            const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
          ],
        ),
      ),
    );
  }
}
