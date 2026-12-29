import { contact } from '@/content/agency';
import type { Dictionary } from '@/i18n/dictionary';

import { ChatIcon, ClockIcon, PhoneIcon } from './icons';

/** Horaires, appel, WhatsApp et rappel des urgences, en tête de l'accueil et des pages de ville. */
export function ContactActions({ t }: { t: Dictionary }) {
  const { phone, whatsapp } = contact();
  if (!phone && !whatsapp) {
    return null;
  }
  return (
    <div className="hero-urgent">
      <p className="hero-hours">
        <ClockIcon size={18} />
        {t.heroAvailability}
      </p>
      <div className="hero-actions" data-contact-actions>
        {phone && (
          <a className="button button-primary button-large" href={`tel:${phone}`}>
            <PhoneIcon />
            {t.heroCall}
          </a>
        )}
        {whatsapp && (
          <a className="button button-secondary button-large" href={`https://wa.me/${whatsapp}`} rel="noopener noreferrer">
            <ChatIcon />
            {t.heroWhatsapp}
          </a>
        )}
      </div>
      <p className="hero-emergency" role="note">
        {t.heroEmergency}
      </p>
    </div>
  );
}
