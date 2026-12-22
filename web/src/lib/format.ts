import type { Locale } from '@/i18n/config';

const intlLocale: Record<Locale, string> = { fr: 'fr-MA', ar: 'ar-MA', en: 'en-GB' };

/** Montant en centimes de dirham vers « 80 DH ». Chiffres latins dans les trois langues. */
export function formatDirhams(centimes: number, locale: Locale, unit: string): string {
  const amount = new Intl.NumberFormat(intlLocale[locale], {
    maximumFractionDigits: centimes % 100 === 0 ? 0 : 2,
    numberingSystem: 'latn',
  }).format(centimes / 100);
  return `${amount} ${unit}`;
}

/** Numéro marocain espacé : « +212 6 12 34 56 78 ». Tout autre numéro est rendu tel quel. */
export function formatPhone(phone: string): string {
  return phone.replace(/^\+212(\d)(\d{2})(\d{2})(\d{2})(\d{2})$/, '+212 $1 $2 $3 $4 $5');
}

/** Date `AAAA-MM-JJ` en toutes lettres. La date est celle de Nador, sans conversion de fuseau. */
export function longDate(isoDate: string, locale: Locale): string {
  const [year, month, day] = isoDate.slice(0, 10).split('-').map(Number);
  const date = new Date(Date.UTC(year ?? 1970, (month ?? 1) - 1, day ?? 1));
  return new Intl.DateTimeFormat(intlLocale[locale], {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
    numberingSystem: 'latn',
  }).format(date);
}

/** Jour `AAAA-MM-JJ` en abrégé pour une pastille : « mar. » et « 24 ». Date de Nador, chiffres latins. */
export function shortDay(isoDate: string, locale: Locale): { weekday: string; day: string } {
  const [year, month, day] = isoDate.slice(0, 10).split('-').map(Number);
  const date = new Date(Date.UTC(year ?? 1970, (month ?? 1) - 1, day ?? 1));
  return {
    weekday: new Intl.DateTimeFormat(intlLocale[locale], { weekday: 'short', timeZone: 'UTC' }).format(date),
    day: String(day ?? 1),
  };
}

/** Heure d'un créneau : celle que le serveur envoie, à l'heure de Nador. */
export function slotTime(iso: string): string {
  return iso.slice(11, 16);
}

/** Date du jour à Nador, au format `AAAA-MM-JJ`. */
export function todayInNador(offsetDays = 0): string {
  const now = new Date(Date.now() + offsetDays * 86_400_000);
  return new Intl.DateTimeFormat('en-CA', { timeZone: 'Africa/Casablanca' }).format(now);
}
