import 'server-only';

import { headers as requestHeaders } from 'next/headers';
import { NextResponse, type NextRequest } from 'next/server';

import { apiBaseUrl } from './server-api';

/**
 * Garde contre les requêtes forgées depuis un autre site : nos appels portent un en-tête
 * qu'un formulaire ou une image d'un site tiers ne peut pas ajouter.
 */
export function hasSiteHeader(request: NextRequest): boolean {
  return request.headers.get('x-nadorcare-site') === '1';
}

export function forbidden(): NextResponse {
  return NextResponse.json({ code: 'forbidden', message: 'Forbidden' }, { status: 403 });
}

/** Langue demandée par la page, transmise à l'API qui traduit ses messages. */
export function languageOf(request: NextRequest): string {
  const value = request.headers.get('accept-language') ?? 'fr';
  return /^(fr|ar|en)$/.test(value) ? value : 'fr';
}

/**
 * Adresse du visiteur, pour que l'API règle ses limites par personne et non pour tout le site.
 * La dernière adresse de la liste est celle qu'ajoute l'hébergeur : les précédentes se falsifient.
 */
async function visitorHeaders(): Promise<Record<string, string>> {
  const key = process.env.SITE_RELAY_KEY?.trim();
  const ip = (await requestHeaders()).get('x-forwarded-for')?.split(',').at(-1)?.trim();
  return key && ip ? { 'X-Site-Relay-Key': key, 'X-Site-Visitor-Ip': ip } : {};
}

/** Appelle l'API et renvoie son corps JSON avec son code d'état. */
export async function callApi(
  path: string,
  init: { method: string; language: string; token?: string | null; body?: BodyInit | null; contentType?: string | null },
): Promise<{ status: number; json: Record<string, unknown> }> {
  const headers: Record<string, string> = {
    Accept: 'application/json',
    'Accept-Language': init.language,
    ...(await visitorHeaders()),
  };
  if (init.token) {
    headers.Authorization = `Bearer ${init.token}`;
  }
  if (init.contentType) {
    headers['Content-Type'] = init.contentType;
  }

  try {
    const response = await fetch(`${apiBaseUrl()}${path}`, {
      method: init.method,
      headers,
      body: init.body ?? undefined,
      cache: 'no-store',
    });
    const text = await response.text();
    let json: Record<string, unknown> = {};
    try {
      json = text ? (JSON.parse(text) as Record<string, unknown>) : {};
    } catch {
      json = { code: 'unknown', message: '' };
    }
    return { status: response.status, json };
  } catch {
    return { status: 503, json: { code: 'network', message: '' } };
  }
}
