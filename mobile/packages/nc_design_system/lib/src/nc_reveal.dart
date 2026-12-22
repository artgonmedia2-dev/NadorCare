import 'package:flutter/material.dart';

import 'nc_notice.dart';

/// Erreur affichée sous un choix ou un bouton, qui n'ont pas de `errorText` comme les champs.
class NcFieldError extends StatelessWidget {
  const NcFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      liveRegion: true,
      child: Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
    );
  }
}

/// Amène à l'écran la première erreur affichée sous [context], celui de l'écran.
///
/// Le bouton d'envoi reste collé en bas : sans cela, une erreur placée plus haut passe inaperçue
/// et le bouton semble ne rien faire. À appeler après le `setState` qui affiche l'erreur.
void ncRevealFirstError(BuildContext context) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) {
      return;
    }

    Element? found;
    void visit(Element element) {
      if (found != null) {
        return;
      }
      final isError = switch (element.widget) {
        NcNotice(:final kind) => kind == NcNoticeKind.error,
        NcFieldError() => true,
        InputDecorator(:final decoration) => decoration.errorText != null,
        _ => false,
      };
      if (isError) {
        found = element;
      } else {
        element.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);

    if (found case final error?) {
      Scrollable.ensureVisible(
        error,
        // Un peu sous le haut de l'écran, pour que le libellé du champ reste visible.
        alignment: 0.2,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  });
}
