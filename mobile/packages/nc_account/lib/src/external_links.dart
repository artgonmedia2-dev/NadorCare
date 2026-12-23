import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouvre une adresse dans une autre application du téléphone (appel, carte). Remplacé dans les tests.
final uriOpenerProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Ouvre [uri] dans une autre application, et le dit si aucune ne convient.
Future<void> openExternal(BuildContext context, WidgetRef ref, Uri uri) async {
  var opened = false;
  try {
    opened = await ref.read(uriOpenerProvider)(uri);
  } on PlatformException {
    opened = false;
  }

  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.openExternalFailed)));
  }
}

/// Itinéraire vers un point. Seules les coordonnées partent vers la carte, jamais le nom du patient.
Uri directionsUri(double latitude, double longitude) => Uri.https('www.google.com', '/maps/dir/', <String, String>{
      'api': '1',
      'destination': '$latitude,$longitude',
    });

/// Rappel des urgences, avec les deux numéros à toucher : le téléphone s'ouvre, numéro déjà composé.
class EmergencyNotice extends ConsumerWidget {
  const EmergencyNotice({super.key});

  static const List<String> _numbers = <String>['141', '15'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return NcNotice(
      message: l10n.emergencyCallNow,
      kind: NcNoticeKind.warning,
      action: Wrap(
        spacing: NcSpacing.sm,
        runSpacing: NcSpacing.sm,
        children: <Widget>[
          for (final number in _numbers)
            Semantics(
              label: l10n.callNumber(number),
              button: true,
              excludeSemantics: true,
              onTap: () => openExternal(context, ref, Uri(scheme: 'tel', path: number)),
              child: OutlinedButton.icon(
                key: ValueKey<String>('call-$number'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: NcColors.warning,
                  side: const BorderSide(color: NcColors.warning),
                ),
                onPressed: () => openExternal(context, ref, Uri(scheme: 'tel', path: number)),
                icon: const Icon(Icons.phone_outlined, size: 20),
                label: Text(number),
              ),
            ),
        ],
      ),
    );
  }
}
