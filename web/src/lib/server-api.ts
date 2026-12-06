import 'server-only';

import demoCatalogue from '@/content/demo-catalogue.json';
import type { Locale } from '@/i18n/config';

/** Adresse de l'API, connue du serveur seulement. */
export function apiBaseUrl(): string {
  return (process.env.API_BASE_URL ?? 'http://127.0.0.1:8000/api/v1').replace(/\/$/, '');
}

/**
 * Site de démonstration, sans API (DEMO_CATALOGUE=1) : le catalogue vient d'une copie figée
 * (`src/content/demo-catalogue.json`, refaite par `pnpm demo:catalogue`) et la réservation est
 * fermée. Jamais sur le vrai site : les prix de la copie ne suivent pas le back-office.
 */
export function isDemo(): boolean {
  return process.env.DEMO_CATALOGUE === '1';
}

type DemoLocale = {
  categories: unknown;
  services: unknown;
  surcharges: unknown;
  details: Record<string, unknown>;
};

function demoRead<T>(path: string, locale: Locale): T | null {
  const data = (demoCatalogue as unknown as Record<string, DemoLocale>)[locale];
  if (!data) {
    return null;
  }
  const detail = path.match(/^\/catalogue\/services\/([^/?]+)$/);
  if (detail) {
    return (data.details[decodeURIComponent(detail[1] ?? "")] as T | undefined) ?? null;
  }
  switch (path) {
    case '/catalogue/categories':
      return data.categories as T;
    case '/catalogue/services':
      return data.services as T;
    case '/catalogue/surcharges':
      return data.surcharges as T;
    default:
      return null;
  }
}

/**
 * Lecture publique du catalogue, depuis le serveur. Renvoie `null` si l'API ne répond pas,
 * pour que la page s'affiche quand même avec un message.
 */
export async function fetchPublic<T>(path: string, locale: Locale): Promise<T | null> {
  if (isDemo()) {
    return demoRead<T>(path, locale);
  }

  try {
    const response = await fetch(`${apiBaseUrl()}${path}`, {
      headers: { Accept: 'application/json', 'Accept-Language': locale },
      // Le catalogue change peu : une minute de cache suffit.
      next: { revalidate: 60 },
    });
    if (!response.ok) {
      return null;
    }
    const json = (await response.json()) as { data: T };
    return json.data;
  } catch {
    return null;
  }
}
