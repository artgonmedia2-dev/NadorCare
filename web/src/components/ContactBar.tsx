'use client';

import { usePathname } from 'next/navigation';
import { useEffect, useState, type ReactNode } from 'react';

/**
 * Boutons d'appel flottants. Ils se retirent tant que la page montre déjà les siens
 * (`data-contact-actions`), pour ne pas doubler les mêmes boutons ni couvrir la page.
 */
export function ContactBar({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const [doubled, setDoubled] = useState(false);

  useEffect(() => {
    const actions = document.querySelector('[data-contact-actions]');
    if (!actions) {
      setDoubled(false);
      return;
    }
    const observer = new IntersectionObserver(([entry]) => setDoubled(entry?.isIntersecting ?? false));
    observer.observe(actions);
    return () => observer.disconnect();
  }, [pathname]);

  return <div className={doubled ? 'contact-bar is-doubled' : 'contact-bar'}>{children}</div>;
}
