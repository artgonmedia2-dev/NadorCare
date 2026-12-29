import type { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';

import { ContactActions } from '@/components/ContactActions';
import { ArrowIcon } from '@/components/icons';
import { servedTowns, townPath } from '@/content/agency';
import { zones } from '@/content/zones';
import { isLocale } from '@/i18n/config';
import { fill, getDictionary } from '@/i18n/dictionary';
import { pageMetadata } from '@/lib/seo';

type Props = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) {
    return {};
  }
  const t = getDictionary(locale);
  return pageMetadata(locale, '/zones', { title: t.zonesPageTitle, description: t.zonesPageIntro });
}

/** Villes desservies : le sommaire des pages de ville. Nador mène à l'accueil, qui est sa page. */
export default async function ZonesPage({ params }: Props) {
  const { locale } = await params;
  if (!isLocale(locale)) {
    notFound();
  }
  const t = getDictionary(locale);

  return (
    <>
      <section className="page-head">
        <div className="container stack" style={{ ['--gap' as string]: '1rem' }}>
          <h1>{t.zonesPageTitle}</h1>
          <p className="lead">{t.zonesPageIntro}</p>
          <ContactActions t={t} />
        </div>
      </section>
      <section className="section">
        <div className="container">
          <ul className="price-list">
            {servedTowns.map((town) => {
              const zone = zones.find((item) => item.slug === town.slug);
              return (
                <li key={town.slug}>
                  <Link className="service-row" href={townPath(locale, town.slug)}>
                    <span className="price-row-main">
                      <span className="price-row-name">{town[locale]}</span>
                      <span className="price-row-meta">
                        {zone
                          ? `${zone.text[locale].contextTitle} · ${fill(t.zoneDistance, { km: zone.km })}`
                          : t.metaHomeTitle}
                      </span>
                    </span>
                    <ArrowIcon size={18} />
                  </Link>
                </li>
              );
            })}
          </ul>
        </div>
      </section>
    </>
  );
}
