import type { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';

import { ContactActions } from '@/components/ContactActions';
import { JsonLd } from '@/components/JsonLd';
import { ServiceRow } from '@/components/ServiceCard';
import { servedTowns, townPath } from '@/content/agency';
import { zones } from '@/content/zones';
import { isLocale } from '@/i18n/config';
import { fill, getDictionary } from '@/i18n/dictionary';
import { absoluteUrl, organizationId, pageMetadata } from '@/lib/seo';
import { fetchPublic } from '@/lib/server-api';
import type { CareService } from '@/lib/types';

type Props = { params: Promise<{ locale: string; slug: string }> };

function findZone(slug: string) {
  const zone = zones.find((item) => item.slug === slug);
  const town = servedTowns.find((item) => item.slug === slug);
  return zone && town ? { zone, town } : null;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale, slug } = await params;
  const found = findZone(slug);
  if (!isLocale(locale) || !found) {
    return {};
  }
  const t = getDictionary(locale);
  return pageMetadata(locale, `/zones/${slug}`, {
    title: fill(t.zoneTitle, { town: found.town[locale] }),
    description: found.zone.text[locale].intro,
  });
}

/** Page d'une ville desservie : son sujet, les soins qui s'y rapportent, ses questions. */
export default async function ZonePage({ params }: Props) {
  const { locale, slug } = await params;
  const found = findZone(slug);
  if (!isLocale(locale) || !found) {
    notFound();
  }
  const t = getDictionary(locale);
  const { zone } = found;
  const town = found.town[locale];
  const text = zone.text[locale];
  const title = fill(t.zoneTitle, { town });
  const pageUrl = absoluteUrl(`/${locale}/zones/${slug}`);

  const services = (await fetchPublic<CareService[]>('/catalogue/services', locale)) ?? [];
  const care = zone.care.flatMap((careSlug) => services.filter((service) => service.slug === careSlug));

  // Une zone desservie, pas un établissement : aucune adresse ni fiche d'agence locale ici.
  const structured = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'Service',
        '@id': `${pageUrl}#service`,
        name: title,
        description: text.intro,
        url: pageUrl,
        provider: { '@id': organizationId() },
        areaServed: {
          '@type': 'City',
          name: town,
          containedInPlace: { '@type': 'AdministrativeArea', name: t[zone.province] },
        },
      },
      {
        '@type': 'BreadcrumbList',
        itemListElement: [
          { '@type': 'ListItem', position: 1, name: t.zonesNav, item: absoluteUrl(`/${locale}/zones`) },
          { '@type': 'ListItem', position: 2, name: town, item: pageUrl },
        ],
      },
    ],
  };

  const questions = [...text.faq, { q: fill(t.zonePriceQ, { town }), a: fill(t.zonePriceA, { town }) }];

  return (
    <>
      <JsonLd data={structured} />
      <section className="page-head">
        <div className="container stack" style={{ ['--gap' as string]: '1rem' }}>
          <nav className="breadcrumb" aria-label={t.breadcrumbLabel}>
            <Link href={`/${locale}/zones`}>{t.zonesNav}</Link>
            <span aria-hidden="true">/</span>
            <span aria-current="page">{town}</span>
          </nav>
          <h1>{title}</h1>
          <p className="lead">{text.intro}</p>
          <ContactActions t={t} />
        </div>
      </section>

      <section className="section">
        <div className="container stack" style={{ ['--gap' as string]: '1rem' }}>
          <h2>{text.contextTitle}</h2>
          <p className="lead">{text.context}</p>
          <p className="muted">
            {t[zone.province]} · {fill(t.zoneDistance, { km: zone.km })}
          </p>
        </div>

        {care.length > 0 && (
          <div className="container service-faq stack" style={{ ['--gap' as string]: '1rem' }}>
            <h2>{fill(t.zoneCareTitle, { town })}</h2>
            <ul className="price-list">
              {care.map((service) => (
                <ServiceRow key={service.slug} service={service} locale={locale} t={t} />
              ))}
            </ul>
            <p>
              <Link className="text-link" href={`/${locale}/soins`}>
                {t.allServices}
              </Link>
            </p>
          </div>
        )}

        <div className="container service-faq stack" style={{ ['--gap' as string]: '1rem' }}>
          <h2>{fill(t.zoneFaqTitle, { town })}</h2>
          <div className="service-faq-list">
            {questions.map((item) => (
              <div key={item.q} className="service-faq-item">
                <h3>{item.q}</h3>
                <p>{item.a}</p>
              </div>
            ))}
          </div>
        </div>

        <div className="container service-faq stack" style={{ ['--gap' as string]: '1rem' }}>
          <h2 id="titre-autres-villes">{t.zoneOthersTitle}</h2>
          <ul className="chips" aria-labelledby="titre-autres-villes">
            {servedTowns
              .filter((other) => other.slug !== slug)
              .map((other) => (
                <li key={other.slug}>
                  <Link className="chip" href={townPath(locale, other.slug)}>
                    {other[locale]}
                  </Link>
                </li>
              ))}
          </ul>
        </div>
      </section>
    </>
  );
}
