import 'package:intl/intl.dart' show DateFormat, NumberFormat;

/// Montant en dirhams à partir de centimes : « 150 », « 80,5 ». Les chiffres restent
/// latins en arabe, comme c'est l'usage au Maroc.
String formatDirhams(int centimes, String languageCode) {
  final locale = languageCode == 'ar' ? 'ar_MA' : languageCode;
  return NumberFormat('#,##0.##', locale).format(centimes / 100);
}

/// Chiffres latins dans les dates en arabe, comme pour les montants et les heures : c'est l'usage au
/// Maroc. À appeler au démarrage ; vaut pour toute l'application, calendrier compris.
void useLatinDigitsInArabic() => DateFormat.useNativeDigitsByDefaultFor('ar', false);

/// Numéro marocain espacé : « +212 6 12 34 56 78 ». Tout autre numéro est rendu tel quel.
String formatPhone(String phone) {
  // Numéro local tel qu'il a été saisi : 06 12 34 56 78.
  if (RegExp(r'^0\d{9}$').hasMatch(phone)) {
    return <String>[for (var i = 0; i < 10; i += 2) phone.substring(i, i + 2)].join(' ');
  }
  final match = RegExp(r'^\+212(\d)(\d{2})(\d{2})(\d{2})(\d{2})$').firstMatch(phone);
  return match == null ? phone : '+212 ${match.groups(<int>[1, 2, 3, 4, 5]).join(' ')}';
}

/// Jour écrit en toutes lettres dans la langue de l'écran : « mardi 8 décembre 2026 ».
String longDate(DateTime day, String languageCode) => DateFormat.yMMMMEEEEd(languageCode).format(day);

/// Jour au format de l'API : `AAAA-MM-JJ`.
String apiDate(DateTime day) {
  return '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}

/// Distance lisible : « 850 m », « 2,4 km ».
String formatDistance(int meters, String languageCode) {
  if (meters < 1000) {
    return '$meters m';
  }
  final locale = languageCode == 'ar' ? 'ar_MA' : languageCode;
  return '${NumberFormat('#,##0.#', locale).format(meters / 1000)} km';
}
