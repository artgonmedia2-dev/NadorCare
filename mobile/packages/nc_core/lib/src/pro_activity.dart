/// Activité du soignant (route `/pro/activity`) : missions réalisées par semaine et chiffres
/// du mois en cours. Montants en centimes de dirham. Aucune donnée de patient.
class ProActivity {
  const ProActivity({
    required this.weeks,
    required this.period,
    required this.missions,
    required this.minutes,
    required this.cashCollected,
    required this.cashHandedOver,
    required this.cashToHandOver,
    this.remuneration,
  });

  factory ProActivity.fromJson(Map<String, dynamic> json) {
    final month = (json['month'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final weeks = json['weeks'];

    return ProActivity(
      weeks: weeks is List
          ? weeks.whereType<Map<String, dynamic>>().map(ActivityWeek.fromJson).toList()
          : const <ActivityWeek>[],
      period: (month['period'] as String?) ?? '',
      missions: (month['missions'] as num?)?.toInt() ?? 0,
      minutes: (month['minutes'] as num?)?.toInt() ?? 0,
      cashCollected: (month['cash_collected'] as num?)?.toInt() ?? 0,
      cashHandedOver: (month['cash_handed_over'] as num?)?.toInt() ?? 0,
      remuneration: (month['remuneration'] as num?)?.toInt(),
      cashToHandOver: (json['cash_to_hand_over'] as num?)?.toInt() ?? 0,
    );
  }

  /// Les huit dernières semaines, de la plus ancienne à la semaine en cours.
  final List<ActivityWeek> weeks;

  /// Mois en cours, `AAAA-MM`.
  final String period;
  final int missions;
  final int minutes;
  final int cashCollected;
  final int cashHandedOver;

  /// Rémunération due saisie par le comptable ; `null` tant qu'elle ne l'est pas.
  final int? remuneration;

  /// Espèces encore détenues pour l'agence, tous mois confondus.
  final int cashToHandOver;
}

class ActivityWeek {
  const ActivityWeek({required this.weekStart, required this.missions, required this.minutes});

  factory ActivityWeek.fromJson(Map<String, dynamic> json) {
    return ActivityWeek(
      weekStart: DateTime.tryParse((json['week_start'] as String?) ?? '') ?? DateTime(2000),
      missions: (json['missions'] as num?)?.toInt() ?? 0,
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
    );
  }

  /// Lundi de la semaine, heure de Nador.
  final DateTime weekStart;
  final int missions;
  final int minutes;
}
