import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:latlong2/latlong.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import 'external_links.dart';
import 'location_service.dart';
import 'providers.dart';

LatLng _latLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

/// Aperçu du domicile et, pendant le trajet, du soignant. Il reste immobile pour laisser défiler
/// la page ; le toucher ouvre la carte entière. Aucun nom n'est écrit sur la carte.
class LocationMapPreview extends ConsumerWidget {
  const LocationMapPreview({required this.home, required this.caregiver, this.locateMe = false, super.key});

  final GeoPoint home;
  final ProviderListenable<GeoPoint?> caregiver;

  /// Montre aussi la position de ce téléphone sur la carte entière (application soignant).
  final bool locateMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open() => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => LocationMapScreen(home: home, caregiver: caregiver, locateMe: locateMe),
          ),
        );

    return Semantics(
      label: context.l10n.mapOpen,
      button: true,
      excludeSemantics: true,
      onTap: open,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ncRadius),
        child: SizedBox(
          height: 200,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: _HomeMap(home: home, caregiver: ref.watch(caregiver), interactive: false),
              ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(key: const ValueKey<String>('map-open'), onTap: open),
                ),
              ),
              const PositionedDirectional(
                top: NcSpacing.sm,
                end: NcSpacing.sm,
                child: IgnorePointer(
                  child: CircleAvatar(
                    backgroundColor: NcColors.card,
                    foregroundColor: NcColors.primaryStrong,
                    child: Icon(Icons.open_in_full, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte entière : déplacement, zoom, recentrage, et l'itinéraire dans l'application de carte du téléphone.
class LocationMapScreen extends ConsumerStatefulWidget {
  const LocationMapScreen({required this.home, required this.caregiver, required this.locateMe, super.key});

  final GeoPoint home;
  final ProviderListenable<GeoPoint?> caregiver;
  final bool locateMe;

  @override
  ConsumerState<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends ConsumerState<LocationMapScreen> {
  final GlobalKey<_HomeMapState> _map = GlobalKey<_HomeMapState>();
  GeoPoint? _me;

  @override
  void initState() {
    super.initState();
    if (widget.locateMe) {
      _locate();
    }
  }

  /// La position lue ici reste dans le téléphone : seul le suivi du trajet l'envoie au serveur.
  Future<void> _locate() async {
    try {
      final position = await ref.read(locationServiceProvider).currentPosition();
      if (mounted) {
        setState(() => _me = position);
        WidgetsBinding.instance.addPostFrameCallback((_) => _map.currentState?.fit());
      }
    } on LocationFailure {
      // Sans position, la carte montre toujours le domicile.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapTitle)),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey<String>('map-recenter'),
        tooltip: l10n.mapRecenter,
        backgroundColor: NcColors.card,
        foregroundColor: NcColors.primaryStrong,
        onPressed: () => _map.currentState?.fit(),
        child: const Icon(Icons.center_focus_strong_outlined),
      ),
      bottomNavigationBar: widget.locateMe
          ? SafeArea(
              minimum: const EdgeInsets.all(NcSpacing.md),
              child: NcPrimaryButton(
                key: const ValueKey<String>('map-directions'),
                label: l10n.missionDirections,
                icon: Icons.directions_outlined,
                onPressed: () =>
                    openExternal(context, ref, directionsUri(widget.home.latitude, widget.home.longitude)),
              ),
            )
          : null,
      body: _HomeMap(
        key: _map,
        home: widget.home,
        caregiver: ref.watch(widget.caregiver) ?? _me,
        interactive: true,
      ),
    );
  }
}

class _HomeMap extends ConsumerStatefulWidget {
  const _HomeMap({required this.home, required this.caregiver, required this.interactive, super.key});

  final GeoPoint home;
  final GeoPoint? caregiver;
  final bool interactive;

  @override
  ConsumerState<_HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends ConsumerState<_HomeMap> {
  final MapController _controller = MapController();

  /// Hors ligne, la carte garde ses repères sur un fond uni.
  late final TileProvider _tiles = NetworkTileProvider(
    headers: <String, String>{'User-Agent': ref.read(appConfigProvider).mapUserAgent},
    silenceExceptions: true,
  );
  bool _ready = false;

  /// Le domicile seul, vu de près ; ou le domicile et le soignant ensemble.
  CameraFit get _fit => CameraFit.coordinates(
        coordinates: <LatLng>[_latLng(widget.home), if (widget.caregiver != null) _latLng(widget.caregiver!)],
        padding: const EdgeInsets.all(48),
        maxZoom: 16,
      );

  void fit() {
    if (_ready) {
      _controller.fitCamera(_fit);
    }
  }

  @override
  void didUpdateWidget(_HomeMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sur la carte entière, la vue choisie par la personne n'est pas dérangée.
    if (!widget.interactive && oldWidget.caregiver != widget.caregiver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          fit();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caregiver = widget.caregiver;
    final tileUrl = ref.watch(appConfigProvider).mapTileUrl;

    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCameraFit: _fit,
        maxZoom: 19,
        backgroundColor: NcColors.muted,
        onMapReady: () => _ready = true,
        interactionOptions: InteractionOptions(
          flags: widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
        ),
      ),
      children: <Widget>[
        if (tileUrl.isNotEmpty) TileLayer(urlTemplate: tileUrl, tileProvider: _tiles),
        MarkerLayer(
          markers: <Marker>[
            _marker(widget.home, Icons.home, NcColors.primaryStrong, l10n.mapHome),
            if (caregiver != null)
              _marker(caregiver, Icons.directions_car, NcColors.accent, l10n.mapCaregiver),
          ],
        ),
        // Mention exigée par le fournisseur de la carte, toujours visible.
        Align(
          alignment: Alignment.bottomLeft,
          child: Container(
            color: NcColors.card.withValues(alpha: 0.85),
            padding: const EdgeInsets.symmetric(horizontal: NcSpacing.xs),
            child: GestureDetector(
              onTap: () => openExternal(context, ref, Uri.https('www.openstreetmap.org', '/copyright')),
              child: const Text(
                '© OpenStreetMap contributors',
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 12, color: NcColors.text),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Marker _marker(GeoPoint point, IconData icon, Color color, String label) => Marker(
        point: _latLng(point),
        width: 44,
        height: 44,
        child: Tooltip(
          message: label,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: NcColors.card, width: 3),
            ),
            child: Icon(icon, color: NcColors.card, size: 22),
          ),
        ),
      );
}
