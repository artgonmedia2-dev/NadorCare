import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

void main() {
  test('les dates en arabe s écrivent en chiffres latins', () async {
    await initializeDateFormatting('ar');
    useLatinDigitsInArabic();
    expect(longDate(DateTime(2026, 12, 8), 'ar'), allOf(contains('2026'), contains('8')));
  });

  test('un numéro marocain est espacé, un autre reste tel quel', () {
    expect(formatPhone('+212612345678'), '+212 6 12 34 56 78');
    expect(formatPhone('+33612345678'), '+33612345678');
  });

  test('aucun texte du thème n espace ses lettres', () {
    final theme = NcTheme.light().textTheme;
    for (final style in <TextStyle?>[theme.bodyLarge, theme.bodyMedium, theme.bodySmall, theme.titleMedium, theme.labelLarge]) {
      expect(style?.letterSpacing, 0);
    }
  });

  testWidgets('une adresse en lettres latines garde son sens dans un écran en arabe', (tester) async {
    late String rtl;
    late String ltr;
    Widget read(TextDirection direction, void Function(String) store) => Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) {
              store(ncIsolateLines(context, 'Maison\n12 rue Al Massira'));
              return const SizedBox.shrink();
            },
          ),
        );
    await tester.pumpWidget(read(TextDirection.rtl, (text) => rtl = text));
    await tester.pumpWidget(read(TextDirection.ltr, (text) => ltr = text));

    expect(rtl.runes.where((rune) => rune == 0x2068), hasLength(2), reason: 'un isolat par ligne');
    expect(ltr, 'Maison\n12 rue Al Massira');
  });
}
