import 'client_app.dart';

/// Configuration fournie à la compilation par `--dart-define`. Aucun secret ici :
/// l'adresse de l'API et les empreintes de certificat sont publiques par nature.
class AppConfig {
  const AppConfig({
    required this.clientApp,
    required this.apiBaseUrl,
    this.pinnedCertificateSha256 = const <String>[],
    this.contactPhone = '',
    this.mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    this.mapUserAgent = 'home-care-app-dev',
  });

  /// Lit `API_BASE_URL` et `API_CERT_SHA256` (empreintes séparées par des virgules).
  /// Par défaut : l'API locale vue depuis un émulateur Android.
  factory AppConfig.fromEnvironment(ClientApp clientApp) {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api/v1',
    );
    const pins = String.fromEnvironment('API_CERT_SHA256');
    const tileUrl = String.fromEnvironment(
      'MAP_TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );

    return AppConfig(
      clientApp: clientApp,
      apiBaseUrl: baseUrl,
      contactPhone: const String.fromEnvironment('CONTACT_PHONE'),
      mapTileUrl: tileUrl,
      mapUserAgent: const String.fromEnvironment('MAP_USER_AGENT', defaultValue: 'home-care-app-dev'),
      pinnedCertificateSha256: pins
          .split(',')
          .map((pin) => pin.trim().toLowerCase().replaceAll(':', ''))
          .where((pin) => pin.isNotEmpty)
          .toList(growable: false),
    );
  }

  final ClientApp clientApp;
  final String apiBaseUrl;

  /// Empreintes SHA-256 des certificats acceptés. Vide en développement :
  /// l'épinglage s'active dès qu'au moins une empreinte est fournie.
  final List<String> pinnedCertificateSha256;

  /// Numéro de l'agence, au format international. Vide : le bouton d'appel ne s'affiche pas.
  final String contactPhone;

  /// Fond de carte. OpenStreetMap par défaut, à titre provisoire : le cahier des charges
  /// prévoit Google Maps, dont la clé n'est pas encore fournie. Vide : pas de fond (tests).
  final String mapTileUrl;

  /// Nom donné au serveur de cartes. À remplacer à la publication par le nom de l'application
  /// et un contact, exigés par les règles d'OpenStreetMap.
  final String mapUserAgent;
}