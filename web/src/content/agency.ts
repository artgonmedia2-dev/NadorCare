import type { Locale } from '@/i18n/config';

/**
 * Faits sur l'agence donnés par le client le 2026-12-07 : villes desservies et horaires. Ils
 * s'affichent sur le site et dans les données structurées lues par les moteurs de recherche :
 * les garder vrais, et identiques à la fiche Google Business.
 */
export const servedTowns: Record<Locale, string>[] = [
  { fr: 'Nador', ar: 'الناظور', en: 'Nador' },
  { fr: 'Beni Ensar', ar: 'بني انصار', en: 'Beni Ensar' },
  { fr: 'Selouane', ar: 'سلوان', en: 'Selouane' },
  { fr: 'Zeghanghane', ar: 'أزغنغان', en: 'Zeghanghane' },
  { fr: 'Al Aroui', ar: 'العروي', en: 'Al Aroui' },
  { fr: 'Zaio', ar: 'زايو', en: 'Zaio' },
  { fr: 'Driouch', ar: 'الدريوش', en: 'Driouch' },
  { fr: 'Midar', ar: 'ميضار', en: 'Midar' },
];

/** Tous les jours, de 8 h à 22 h (heure de Nador). */
export const openingHours = { opens: '08:00', closes: '22:00' } as const;

/** Coordonnées : affichées seulement une fois fixées dans l'environnement. */
export function contact(): { phone?: string; whatsapp?: string } {
  return {
    phone: process.env.NEXT_PUBLIC_CONTACT_PHONE?.trim() || undefined,
    whatsapp: process.env.NEXT_PUBLIC_WHATSAPP_NUMBER?.trim().replace(/\D/g, '') || undefined,
  };
}

/**
 * Fiche Google Business de l'agence (lien de partage donné par le client le 2026-12-07) :
 * affichée en pied de page et déclarée dans `sameAs`, pour que Google relie la fiche au site.
 */
export const googleProfileUrl = 'https://share.google/3msUd4tD8L9Kx2l4j';
