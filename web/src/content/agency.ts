import type { Locale } from '@/i18n/config';

/**
 * Faits sur l'agence donnés par le client le 2026-12-07 : villes desservies et horaires. Ils
 * s'affichent sur le site et dans les données structurées lues par les moteurs de recherche :
 * les garder vrais, et identiques à la fiche Google Business.
 */
export const servedTowns: (Record<Locale, string> & { slug: string })[] = [
  { slug: 'nador', fr: 'Nador', ar: 'الناظور', en: 'Nador' },
  { slug: 'beni-ensar', fr: 'Beni Ensar', ar: 'بني انصار', en: 'Beni Ensar' },
  { slug: 'selouane', fr: 'Selouane', ar: 'سلوان', en: 'Selouane' },
  { slug: 'zeghanghane', fr: 'Zeghanghane', ar: 'أزغنغان', en: 'Zeghanghane' },
  { slug: 'al-aroui', fr: 'Al Aroui', ar: 'العروي', en: 'Al Aroui' },
  { slug: 'zaio', fr: 'Zaio', ar: 'زايو', en: 'Zaio' },
  { slug: 'driouch', fr: 'Driouch', ar: 'الدريوش', en: 'Driouch' },
  { slug: 'midar', fr: 'Midar', ar: 'ميضار', en: 'Midar' },
];

/** Page d'une ville. Nador n'en a pas d'autre que l'accueil : deux pages viseraient la même recherche. */
export function townPath(locale: Locale, slug: string): string {
  return slug === 'nador' ? `/${locale}` : `/${locale}/zones/${slug}`;
}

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
