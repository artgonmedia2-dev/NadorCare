import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_state.dart';
import '../failure_message.dart';
import '../providers.dart';
import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';
import 'language_choice.dart';

/// Réglages du compte : nom, langue, taille du texte, verrouillage biométrique, déconnexion, suppression.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({this.embedded = false, super.key});

  /// Affiché dans un onglet de l'accueil : pas de barre de titre (elle resterait vide, sans retour).
  final bool embedded;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _savingName = false;
  bool _deleting = false;
  String? _nameError;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    if (auth is AuthSignedIn) {
      _nameController.text = auth.user.name ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = context.l10n.nameTooShort);
      return;
    }

    setState(() {
      _savingName = true;
      _nameError = null;
      _error = null;
      _info = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).updateProfile(name: name);
      if (mounted) {
        setState(() => _info = context.l10n.profileSaved);
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _nameError = failure.firstErrorFor('name');
          _error = _nameError == null ? failureMessage(context, failure) : null;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _savingName = false);
      }
    }
  }

  Future<void> _changeLanguage(String code) async {
    await ref.read(settingsControllerProvider.notifier).setLanguage(code);
    try {
      // La langue du compte sert aux SMS et aux notifications envoyés par le serveur.
      await ref.read(authControllerProvider.notifier).updateProfile(locale: code);
    } on ApiFailure {
      // Hors ligne : la langue de l'appareil est déjà changée, celle du compte suivra.
    }
  }

  Future<void> _toggleBiometric(bool enable) async {
    final l10n = context.l10n;
    final biometric = ref.read(biometricServiceProvider);
    setState(() {
      _error = null;
      _info = null;
    });

    if (enable) {
      if (!await biometric.isAvailable()) {
        if (mounted) {
          setState(() => _error = l10n.biometricUnavailable);
        }
        return;
      }
      // On vérifie que le capteur reconnaît bien la personne avant de verrouiller l'application.
      if (!await biometric.authenticate(l10n.biometricReason)) {
        return;
      }
    }

    await ref.read(settingsControllerProvider.notifier).setBiometricEnabled(enable);
  }

  Future<void> _confirmLogout() async {
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmBody),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.logout)),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    // Pris avant la suppression : cet écran disparaît avec la session.
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.accountDeleteTitle),
        content: Text(l10n.accountDeleteBody),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(dialogContext).colorScheme.error),
            child: Text(l10n.accountDeleteConfirm),
          ),
        ],
      ),
    );

    if (!(confirmed ?? false) || !mounted) {
      return;
    }

    setState(() {
      _deleting = true;
      _error = null;
      _info = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _error = failureMessage(context, failure));
        ncRevealFirstError(context);
      }
    } finally {
      if (mounted) {
        setState(() => _deleting = false);
      }
    }
  }

  String _textSizeLabel(NcLocalizations l10n, NcTextSize size) {
    return switch (size) {
      NcTextSize.normal => l10n.textSizeNormal,
      NcTextSize.large => l10n.textSizeLarge,
      NcTextSize.extraLarge => l10n.textSizeExtraLarge,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return NcPage(
      appBar: widget.embedded ? null : AppBar(),
      title: l10n.settingsTitle,
      children: <Widget>[
        if (_info != null) ...<Widget>[NcNotice(message: _info!), const SizedBox(height: NcSpacing.md)],
        if (_error != null) ...<Widget>[
          NcNotice(message: _error!, kind: NcNoticeKind.error),
          const SizedBox(height: NcSpacing.md),
        ],
        // Le nom s'enregistre avec son bouton, dans sa propre carte ; les autres réglages
        // s'appliquent tout de suite, et la phrase qui suit le dit.
        NcSection(
          title: l10n.nameLabel,
          icon: Icons.person_outline,
          children: <Widget>[
            TextField(
              key: const ValueKey<String>('name-field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              autofillHints: const <String>[AutofillHints.name],
              decoration: InputDecoration(hintText: l10n.nameHint, errorText: _nameError),
            ),
            const SizedBox(height: NcSpacing.sm),
            NcSecondaryButton(label: l10n.save, onPressed: _savingName ? null : _saveName),
            const SizedBox(height: NcSpacing.xs),
          ],
        ),
        Text(
          l10n.settingsAppliedNow,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: NcSpacing.lg),
        NcSectionTitle(l10n.languageLabel),
        LanguageChoice(selected: settings.languageCode, onSelected: _changeLanguage),
        const SizedBox(height: NcSpacing.lg),
        NcSectionTitle(l10n.textSizeLabel),
        // Même présentation que le choix de la langue : une grande ligne par option.
        NcChoiceList<String>(
          keyPrefix: 'text-size',
          selected: settings.textSize.name,
          onSelected: (name) => ref
              .read(settingsControllerProvider.notifier)
              .setTextSize(NcTextSize.values.firstWhere((size) => size.name == name)),
          choices: <NcChoice<String>>[
            for (final size in NcTextSize.values) NcChoice<String>(value: size.name, label: _textSizeLabel(l10n, size)),
          ],
        ),
        const SizedBox(height: NcSpacing.lg),
        NcSurface(
          padding: const EdgeInsetsDirectional.fromSTEB(NcSpacing.md, NcSpacing.xs, NcSpacing.sm, NcSpacing.xs),
          child: SwitchListTile(
            key: const ValueKey<String>('biometric-switch'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.fingerprint),
            value: settings.biometricEnabled,
            onChanged: _toggleBiometric,
            title: Text(l10n.biometricLabel, style: textTheme.titleMedium),
            subtitle: Text(l10n.biometricSubtitle),
          ),
        ),
        const SizedBox(height: NcSpacing.xl),
        NcSecondaryButton(label: l10n.logout, icon: Icons.logout, onPressed: _deleting ? null : _confirmLogout),
        // Le compte d'un soignant est tenu par l'agence : il ne se supprime pas ici.
        if (ref.watch(appConfigProvider).clientApp == ClientApp.patient) ...<Widget>[
          const SizedBox(height: NcSpacing.md),
          TextButton(
            key: const ValueKey<String>('delete-account'),
            onPressed: _deleting ? null : _confirmDeleteAccount,
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: Text(l10n.accountDelete),
          ),
        ],
      ],
    );
  }
}
