import 'package:flutter/material.dart';

import 'nc_colors.dart';
import 'nc_spacing.dart';

/// Une barre de [NcBarChart].
class NcBar {
  const NcBar({required this.label, required this.value, this.highlighted = false});

  /// Libellé court sous la barre (« 30/11 »).
  final String label;
  final int value;

  /// Barre mise en avant (la semaine en cours) : teal plein, les autres en teal clair.
  final bool highlighted;
}

/// Histogramme simple : une barre par période, sa valeur au-dessus, son libellé dessous.
///
/// Sans bibliothèque de graphiques : quelques barres suffisent, et le dessin suit le thème et
/// le sens de lecture (en arabe, la plus récente est à gauche). Les barres montent une seule
/// fois, à l'affichage, sauf si le téléphone demande de réduire les animations. Les lecteurs
/// d'écran lisent [semanticLabel], qui doit dire chaque valeur.
class NcBarChart extends StatelessWidget {
  const NcBarChart({required this.bars, required this.semanticLabel, this.height = 132, this.emptyMessage, super.key});

  final List<NcBar> bars;
  final String semanticLabel;

  /// Phrase posée sur le graphique quand toutes les valeurs sont nulles, pour qu'une zone vide
  /// ne passe pas pour un chargement.
  final String? emptyMessage;

  /// Hauteur de la zone des barres, valeurs comprises, sans les libellés.
  final double height;

  static const double _valueSpace = 22;
  static const double _stub = 4;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final max = bars.fold<int>(0, (value, bar) => bar.value > value ? bar.value : value);
    final animate = !MediaQuery.of(context).disableAnimations;
    final barSpace = height - _valueSpace;

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: height,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (final bar in bars)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: animate ? 0 : 1, end: 1),
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              builder: (context, progress, _) {
                                final target = max == 0 || bar.value == 0 ? _stub : _stub + (barSpace - _stub) * bar.value / max;

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[
                                    if (bar.value > 0)
                                      Opacity(
                                        opacity: progress,
                                        child: Text(
                                          '${bar.value}',
                                          maxLines: 1,
                                          style: textTheme.labelMedium?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: bar.highlighted ? NcColors.primaryStrong : NcColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: NcSpacing.xs),
                                    Container(
                                      height: _stub + (target - _stub) * progress,
                                      constraints: const BoxConstraints(maxWidth: 30),
                                      decoration: BoxDecoration(
                                        color: bar.value == 0
                                            ? NcColors.muted
                                            : (bar.highlighted ? NcColors.primary : NcColors.primaryMid),
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (max == 0 && emptyMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: NcSpacing.md),
                      child: Text(
                        emptyMessage!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(color: NcColors.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: NcColors.border),
          const SizedBox(height: NcSpacing.xs + 2),
          Row(
            children: <Widget>[
              for (var i = 0; i < bars.length; i++)
                Expanded(
                  child: (bars.length > 5 && (bars.length - 1 - i).isOdd)
                      ? const SizedBox.shrink()
                      : _label(textTheme, bars[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Au-delà de cinq barres, une sur deux porte sa date (la dernière toujours) : elles ne
  /// tiendraient pas toutes côte à côte. Le libellé peut déborder sur la place des voisines.
  Widget _label(TextTheme textTheme, NcBar bar) {
    // Hauteur fixée : dans une ligne, la boîte de débordement prendrait sinon une hauteur infinie.
    return SizedBox(
      height: 18,
      child: OverflowBox(
        maxWidth: 64,
        child: Text(
          bar.label,
          maxLines: 1,
          style: textTheme.labelSmall?.copyWith(
            fontSize: 12,
            fontWeight: bar.highlighted ? FontWeight.w800 : FontWeight.w500,
            color: bar.highlighted ? NcColors.primaryStrong : NcColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Un chiffre en grand et son libellé, sans carte : pour les chiffres posés dans une section.
class NcFigure extends StatelessWidget {
  const NcFigure({required this.value, required this.label, super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(value, style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.1)),
          const SizedBox(height: 2),
          Text(label, style: textTheme.bodyMedium?.copyWith(color: NcColors.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

/// Une ligne de chiffre : libellé à gauche, montant à droite, dans le ton voulu.
class NcAmountRow extends StatelessWidget {
  const NcAmountRow({required this.label, required this.value, this.icon, this.emphasis = false, this.muted = false, super.key});

  final String label;
  final String value;
  final IconData? icon;

  /// Montant qui demande une action (espèces à remettre) : en orange.
  final bool emphasis;

  /// Valeur absente (« pas encore saisie ») : en gris, plus petite.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NcSpacing.sm),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20, color: emphasis ? NcColors.accent : NcColors.primaryStrong),
              const SizedBox(width: NcSpacing.sm + 2),
            ],
            Expanded(child: Text(label, style: textTheme.bodyMedium?.copyWith(color: NcColors.textMuted, fontSize: 15))),
            const SizedBox(width: NcSpacing.sm),
            // Un montant tient sur une ligne et laisse la largeur au libellé ; une mention
            // (« Pas encore saisie ») peut, elle, passer à la ligne.
            if (muted)
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: textTheme.bodyMedium?.copyWith(color: NcColors.textMuted, fontStyle: FontStyle.italic),
                ),
              )
            else
              Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.end,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: emphasis ? NcColors.accent : NcColors.text,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
