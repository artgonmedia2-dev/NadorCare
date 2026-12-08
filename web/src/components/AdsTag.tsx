'use client';

import { useEffect, useState } from 'react';

/**
 * Balise Google Ads et mesure des contacts (clic sur WhatsApp, clic sur le bouton d'appel).
 *
 * Rien ne se charge sans identifiant (`NEXT_PUBLIC_GOOGLE_ADS_ID`) ni sans l'accord du
 * visiteur : la balise dépose des cookies publicitaires. Le choix est gardé sur l'appareil ;
 * un refus n'est pas redemandé.
 */
const ADS_ID = process.env.NEXT_PUBLIC_GOOGLE_ADS_ID?.trim();
// Libellés de conversion, au format « AW-123456789/AbCdEf » donné par Google Ads.
const CONVERSION_WHATSAPP = process.env.NEXT_PUBLIC_ADS_CONVERSION_WHATSAPP?.trim();
const CONVERSION_CALL = process.env.NEXT_PUBLIC_ADS_CONVERSION_CALL?.trim();

const STORAGE_KEY = 'azul-ads-consent';

type Gtag = (...args: unknown[]) => void;

function readChoice(): string | null {
  try {
    return window.localStorage.getItem(STORAGE_KEY);
  } catch {
    // Navigation privée ou stockage bloqué : on redemandera, sans rien charger.
    return null;
  }
}

function loadTag(id: string): void {
  const page = window as unknown as { dataLayer?: unknown[]; gtag?: Gtag };
  if (page.gtag) {
    return;
  }
  page.dataLayer = page.dataLayer ?? [];
  page.gtag = function gtag() {
    // La bibliothèque de Google lit l'objet `arguments` tel quel.
    // eslint-disable-next-line prefer-rest-params
    page.dataLayer!.push(arguments);
  };
  page.gtag('js', new Date());
  page.gtag('config', id);

  const script = document.createElement('script');
  script.async = true;
  script.src = `https://www.googletagmanager.com/gtag/js?id=${encodeURIComponent(id)}`;
  document.head.appendChild(script);
}

export function AdsTag({ text, accept, refuse }: { text: string; accept: string; refuse: string }) {
  const [choice, setChoice] = useState<string | null>('pending');

  useEffect(() => {
    setChoice(readChoice());
  }, []);

  useEffect(() => {
    if (!ADS_ID || choice !== 'granted') {
      return;
    }
    loadTag(ADS_ID);

    // Un contact = un clic sur un lien WhatsApp ou sur un numéro de téléphone, où qu'il soit.
    const onClick = (event: MouseEvent) => {
      const link = (event.target as Element | null)?.closest?.('a[href]');
      const href = link?.getAttribute('href') ?? '';
      const sendTo = href.startsWith('https://wa.me/') ? CONVERSION_WHATSAPP : href.startsWith('tel:') ? CONVERSION_CALL : undefined;
      if (sendTo) {
        (window as unknown as { gtag?: Gtag }).gtag?.('event', 'conversion', { send_to: sendTo });
      }
    };
    document.addEventListener('click', onClick);
    return () => document.removeEventListener('click', onClick);
  }, [choice]);

  if (!ADS_ID || choice !== null) {
    return null;
  }

  const decide = (value: 'granted' | 'denied') => {
    try {
      window.localStorage.setItem(STORAGE_KEY, value);
    } catch {
      // Sans stockage, le choix vaut pour cette page seulement.
    }
    setChoice(value);
  };

  return (
    <div className="consent" role="region" aria-label={text}>
      <p>{text}</p>
      <div className="consent-actions">
        <button type="button" className="button button-secondary" onClick={() => decide('denied')}>
          {refuse}
        </button>
        <button type="button" className="button button-primary" onClick={() => decide('granted')}>
          {accept}
        </button>
      </div>
    </div>
  );
}
