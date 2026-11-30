import 'package:flutter/material.dart';

import 'nc_colors.dart';
import 'nc_spacing.dart';
import 'nc_surface.dart';

/// Bandeau d'accueil : un surtitre, un titre, un texte, une action, puis quelques engagements
/// cochés. Fond teal dégradé, traversé d'un tracé de pouls discret (refonte du 2026-11-24).
class NcHeroCard extends StatelessWidget {
  const NcHeroCard({
    required this.title,
    required this.action,
    this.eyebrow,
    this.body,
    this.points = const <String>[],
    super.key,
  });

  /// Lieu ou contexte, dans une pastille au-dessus du titre.
  final String? eyebrow;
  final String title;
  final String? body;

  /// L'action principale du bandeau (un `NcPrimaryButton`, en général) : elle passe en blanc.
  final Widget action;

  /// Engagements affichés sous l'action, chacun précédé d'une coche.
  final List<String> points;

  static const double _radius = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    const onHero = NcColors.card;

    // Sur le fond teal, le bouton principal s'inverse : blanc, texte teal.
    final invertedButtons = theme.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.copyWith(
          backgroundColor: const WidgetStatePropertyAll<Color>(onHero),
          foregroundColor: const WidgetStatePropertyAll<Color>(NcColors.primaryStrong),
          overlayColor: WidgetStatePropertyAll<Color>(NcColors.primary.withValues(alpha: 0.08)),
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: NcSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[NcColors.primary, NcColors.primaryDeep],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(color: NcColors.primary.withValues(alpha: 0.28), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _PulsePainter()))),
            Padding(
              padding: const EdgeInsets.all(NcSpacing.lg - 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (eyebrow != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: NcSpacing.sm + 4, vertical: NcSpacing.xs + 2),
                      decoration: BoxDecoration(
                        color: onHero.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.place_outlined, size: 16, color: onHero),
                          const SizedBox(width: NcSpacing.xs + 2),
                          Flexible(
                            child: Text(
                              eyebrow!,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: onHero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: NcSpacing.md),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.15, color: onHero),
                    ),
                  ),
                  if (body != null) ...<Widget>[
                    const SizedBox(height: NcSpacing.sm),
                    Text(body!, style: textTheme.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.9))),
                  ],
                  const SizedBox(height: NcSpacing.md + 4),
                  Theme(data: invertedButtons, child: action),
                  if (points.isNotEmpty) ...<Widget>[
                    const SizedBox(height: NcSpacing.md),
                    Wrap(
                      spacing: NcSpacing.md,
                      runSpacing: NcSpacing.xs + 2,
                      children: <Widget>[
                        for (final point in points)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(Icons.check_circle, size: 18, color: onHero),
                              const SizedBox(width: NcSpacing.xs + 2),
                              Text(
                                point,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: onHero,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tracé de pouls, très pâle, dans le haut du bandeau.
class _PulsePainter extends CustomPainter {
  const _PulsePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = NcColors.card.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Au pied du bandeau, sous les engagements : il ne traverse aucun texte.
    final y = size.height - 16;
    final w = size.width;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(w * 0.62, y)
      ..lineTo(w * 0.66, y - 8)
      ..lineTo(w * 0.70, y + 8)
      ..lineTo(w * 0.75, y - 22)
      ..lineTo(w * 0.79, y + 6)
      ..lineTo(w * 0.82, y)
      ..lineTo(w, y);
    canvas.drawPath(path, paint);

    // Deux cercles très clairs, pour donner du relief au coin.
    final glow = Paint()..color = NcColors.card.withValues(alpha: 0.06);
    canvas
      ..drawCircle(Offset(w * 0.95, size.height * 0.95), size.width * 0.32, glow)
      ..drawCircle(Offset(w * 0.98, size.height * 0.98), size.width * 0.18, glow);
  }

  @override
  bool shouldRepaint(covariant _PulsePainter oldDelegate) => false;
}

/// Une étiquette du [NcProfileHeader] : icône et texte blancs, sur une pastille translucide.
class NcProfileTag {
  const NcProfileTag({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// En-tête d'un profil : fond teal dégradé, grand avatar cerclé de blanc, nom, ligne discrète,
/// numéro de téléphone (toujours de gauche à droite) et quelques étiquettes.
class NcProfileHeader extends StatelessWidget {
  const NcProfileHeader({
    required this.name,
    this.caption,
    this.phone,
    this.tags = const <NcProfileTag>[],
    this.deep = false,
    super.key,
  });

  final String? name;

  /// Rôle ou métier (« Médecin généraliste »).
  final String? caption;

  /// Numéro déjà mis en forme ; affiché de gauche à droite, y compris en arabe.
  final String? phone;
  final List<NcProfileTag> tags;

  /// Teal profond, pour l'application soignant (comme son icône).
  final bool deep;

  static const double _radius = 24;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const onHero = NcColors.card;
    final trimmed = (name ?? '').trim();
    final initial = trimmed.isEmpty ? '' : trimmed.characters.first.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: NcSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: deep
              ? const <Color>[NcColors.primaryStrong, NcColors.primaryDeep]
              : const <Color>[NcColors.primary, NcColors.primaryDeep],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(color: NcColors.primary.withValues(alpha: 0.24), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _PulsePainter()))),
            Padding(
              padding: const EdgeInsets.fromLTRB(NcSpacing.lg - 4, NcSpacing.lg, NcSpacing.lg - 4, NcSpacing.lg + 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Container(
                          width: 76,
                          height: 76,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onHero.withValues(alpha: 0.16),
                            border: Border.all(color: onHero, width: 3),
                          ),
                          child: initial.isEmpty
                              ? const Icon(Icons.person_outline, color: onHero, size: 36)
                              : Text(
                                  initial,
                                  style: textTheme.headlineMedium?.copyWith(color: onHero, fontWeight: FontWeight.w800),
                                ),
                        ),
                      ),
                      const SizedBox(width: NcSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (trimmed.isNotEmpty)
                              Semantics(
                                header: true,
                                child: Text(
                                  trimmed,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: onHero,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            if (caption != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(caption!, style: textTheme.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.88))),
                            ],
                            if (phone != null) ...<Widget>[
                              const SizedBox(height: NcSpacing.xs + 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(Icons.phone_outlined, size: 16, color: onHero.withValues(alpha: 0.88)),
                                  const SizedBox(width: NcSpacing.xs + 2),
                                  Flexible(
                                    child: Text(
                                      phone!,
                                      textDirection: TextDirection.ltr,
                                      style: textTheme.bodyMedium?.copyWith(color: onHero, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (tags.isNotEmpty) ...<Widget>[
                    const SizedBox(height: NcSpacing.md),
                    Wrap(
                      spacing: NcSpacing.sm,
                      runSpacing: NcSpacing.sm,
                      children: <Widget>[
                        for (final tag in tags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: NcSpacing.sm + 4, vertical: NcSpacing.xs + 2),
                            decoration: BoxDecoration(
                              color: onHero.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(tag.icon, size: 16, color: onHero),
                                const SizedBox(width: NcSpacing.xs + 2),
                                Flexible(
                                  child: Text(
                                    tag.label,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: onHero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Illustration d'une page de présentation : une grande icône dans des cercles teal, entourée de
/// petites pastilles. Décorative : le titre et le texte de la page portent le sens.
class NcIllustration extends StatelessWidget {
  const NcIllustration({required this.icon, this.satellites = const <IconData>[], this.center, this.size = 240, super.key});

  final IconData icon;

  /// Jusqu'à trois petites icônes autour du cercle.
  final List<IconData> satellites;

  /// Remplace l'icône centrale (le logo, par exemple).
  final Widget? center;
  final double size;

  @override
  Widget build(BuildContext context) {
    const positions = <AlignmentDirectional>[
      AlignmentDirectional(0.92, -0.78),
      AlignmentDirectional(-0.98, 0.18),
      AlignmentDirectional(0.78, 0.86),
    ];
    const tones = <(Color, Color)>[
      (NcColors.accentSoft, NcColors.accent),
      (NcColors.card, NcColors.primaryStrong),
      (NcColors.infoSoft, NcColors.info),
    ];

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: const BoxDecoration(color: NcColors.primarySoft, shape: BoxShape.circle),
            ),
            Container(
              width: size * 0.62,
              height: size * 0.62,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: NcColors.card,
                boxShadow: <BoxShadow>[
                  BoxShadow(color: NcColors.primary.withValues(alpha: 0.18), blurRadius: 28, offset: const Offset(0, 12)),
                ],
              ),
              child: center ?? Icon(icon, size: size * 0.27, color: NcColors.primary),
            ),
            for (var i = 0; i < satellites.length && i < positions.length; i++)
              Align(
                alignment: positions[i],
                child: Container(
                  width: size * 0.2,
                  height: size * 0.2,
                  decoration: BoxDecoration(color: tones[i].$1, shape: BoxShape.circle, boxShadow: ncCardShadow),
                  child: Icon(satellites[i], size: size * 0.1, color: tones[i].$2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
