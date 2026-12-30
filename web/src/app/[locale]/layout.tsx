import { AdsTag } from '@/components/AdsTag';
import { legalPages, legalSlugs } from '@/content/legal';
import { contact, googleProfileUrl, openingHours, servedTowns } from '@/content/agency';
import type { Metadata, Viewport } from 'next';
import { Figtree, Noto_Sans } from 'next/font/google';
import localFont from 'next/font/local';
import Link from 'next/link';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';

import { BrandMark, ChatIcon, PhoneIcon, WarningIcon } from '@/components/icons';
import { ContactBar } from '@/components/ContactBar';
import { HeaderCta } from '@/components/HeaderCta';
import { JsonLd } from '@/components/JsonLd';
import { MobileMenu } from '@/components/MobileMenu';
import { LanguageSwitch } from '@/components/LanguageSwitch';
import { direction, isLocale, locales } from '@/i18n/config';
import { getDictionary } from '@/i18n/dictionary';
import { formatPhone } from '@/lib/format';
import { absoluteUrl, organizationId, siteUrl, websiteId } from '@/lib/seo';
import { fetchPublic } from '@/lib/server-api';
import type { CareCategory } from '@/lib/types';

import '../globals.css';
import '../sections.css';
import '../home.css';

// Polices servies par le site lui-même (aucun appel à un serveur tiers pour le visiteur).
const heading = Figtree({ subsets: ['latin'], weight: ['600', '700', '800'], variable: '--font-heading', display: 'swap' });
const body = Noto_Sans({ subsets: ['latin'], weight: ['400', '600', '700'], variable: '--font-body', display: 'swap' });
// Police arabe réduite aux lettres utiles (50 Ko au lieu de 166) et jamais préchargée : cette mise en
// page sert aussi le français et l'anglais, qui n'en ont pas besoin. Commande dans web/README.md.
const arabic = localFont({
  src: [
    { path: '../../fonts/NotoSansArabic-Regular.woff', weight: '400' },
    { path: '../../fonts/NotoSansArabic-SemiBold.woff', weight: '600' },
    { path: '../../fonts/NotoSansArabic-Bold.woff', weight: '700' },
  ],
  variable: '--font-arabic',
  display: 'swap',
  preload: false,
  // Sans Arial de secours : il prendrait les chiffres et le latin avant Noto Sans.
  adjustFontFallback: false,
});

type Props = { children: ReactNode; params: Promise<{ locale: string }> };

export function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) {
    return {};
  }
  const t = getDictionary(locale);

  // Adresse canonique et versions linguistiques : propres à chaque page (pageMetadata).
  return {
    metadataBase: new URL(siteUrl()),
    title: { default: `${t.siteName} — ${t.heroTitle}`, template: `%s — ${t.siteName}` },
    description: t.metaDescription,
  };
}

export const viewport: Viewport = { width: 'device-width', initialScale: 1, themeColor: '#083f3b' };

export default async function LocaleLayout({ children, params }: Props) {
  const { locale } = await params;
  if (!isLocale(locale)) {
    notFound();
  }
  const t = getDictionary(locale);
  const categories = (await fetchPublic<CareCategory[]>('/catalogue/categories', locale)) ?? [];

  // Coordonnées : affichées seulement une fois fixées dans l'environnement.
  const { phone, whatsapp } = contact();

  const alternateNames = [...new Set(locales.map((other) => getDictionary(other).siteName))].filter(
    (name) => name !== t.siteName,
  );

  // L'agence et le site, décrits pour les moteurs de recherche et les assistants. Seuls des faits
  // établis : pas d'adresse postale ni de note tant qu'elles n'existent pas.
  const organization: Record<string, unknown> = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'MedicalBusiness',
        '@id': organizationId(),
        name: t.siteName,
        // La marque a deux écritures (« Azul Santé », « أزول للصحة ») : la même entité.
        ...(alternateNames.length > 0 ? { alternateName: alternateNames } : {}),
        url: absoluteUrl(`/${locale}`),
        description: t.metaDescription,
        image: absoluteUrl('/images/hero-1200.webp'),
        areaServed: servedTowns.map((town) => ({
          '@type': 'City',
          name: town[locale],
          containedInPlace: { '@type': 'Country', name: 'MA' },
        })),
        openingHoursSpecification: {
          '@type': 'OpeningHoursSpecification',
          dayOfWeek: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
          ...openingHours,
        },
        availableLanguage: [...locales],
        sameAs: [googleProfileUrl],
        paymentAccepted: 'Cash',
        currenciesAccepted: 'MAD',
        ...(phone ? { telephone: phone } : {}),
      },
      {
        '@type': 'WebSite',
        '@id': websiteId(),
        name: t.siteName,
        url: siteUrl(),
        inLanguage: locale,
        publisher: { '@id': organizationId() },
      },
    ],
  };

  return (
    <html
      lang={locale}
      dir={direction(locale)}
      className={`${heading.variable} ${body.variable} ${arabic.variable}`}
    >
      <body>
        <JsonLd data={organization} />
        <a className="skip-link" href="#contenu">
          {t.skipToContent}
        </a>

        <header className="site-header">
          <div className="container">
            <Link className="brand" href={`/${locale}`}>
              <BrandMark />
              <span>{t.siteName}</span>
            </Link>
            {/* Grand écran : la navigation en ligne. Téléphone : le menu (MobileMenu), plus bas. */}
            <nav className="site-nav" aria-label={t.mainNav}>
              <Link className="nav-link" href={`/${locale}/soins`}>
                {t.homeCatalogue}
              </Link>
              <Link className="nav-link" href={`/${locale}/tarifs`}>
                {t.navPrices}
              </Link>
              {phone && (
                <a className="nav-link ltr" href={`tel:${phone}`}>
                  <PhoneIcon />
                  {formatPhone(phone)}
                </a>
              )}
              <LanguageSwitch current={locale} label={t.languageLabel} />
            </nav>
            <HeaderCta href={`/${locale}/soins`} label={t.headerCta} />
            <MobileMenu
              locale={locale}
              links={[
                { href: `/${locale}`, label: t.navHome },
                { href: `/${locale}/soins`, label: t.homeCatalogue },
                { href: `/${locale}/tarifs`, label: t.navPrices },
              ]}
              phone={phone || undefined}
              texts={{ open: t.menuOpen, close: t.menuClose, nav: t.mainNav, language: t.languageLabel }}
            />
          </div>
        </header>

        <main id="contenu">{children}</main>

        <footer className="site-footer">
          <div className="container footer-grid">
            <div className="stack" style={{ ['--gap' as string]: '0.75rem' }}>
              <p className="brand">
                <BrandMark size={28} />
                <span>{t.siteName}</span>
              </p>
              <p>{t.footerTagline}</p>
            </div>

            {categories.length > 0 && (
              <nav aria-labelledby="pied-soins">
                <h2 id="pied-soins">{t.footerCare}</h2>
                <ul>
                  {categories.map((category) => (
                    <li key={category.slug}>
                      <Link href={`/${locale}/soins#${category.slug}`}>{category.name}</Link>
                    </li>
                  ))}
                </ul>
              </nav>
            )}

            <nav aria-labelledby="pied-site">
              <h2 id="pied-site">{t.footerSite}</h2>
              <ul>
                <li>
                  <Link href={`/${locale}`}>{t.navHome}</Link>
                </li>
                <li>
                  <Link href={`/${locale}/soins`}>{t.allServices}</Link>
                </li>
                <li>
                  <Link href={`/${locale}/tarifs`}>{t.navPrices}</Link>
                </li>
                <li>
                  <Link href={`/${locale}/zones`}>{t.zonesNav}</Link>
                </li>
                <li>
                  <a href={googleProfileUrl} rel="noopener noreferrer" target="_blank">
                    {t.googleProfile}
                  </a>
                </li>
              </ul>
            </nav>

            <div>
              <h2>{t.footerEmergency}</h2>
              <div className="notice notice-warning" role="note">
                <WarningIcon />
                <p>{t.emergencyNotice}</p>
              </div>
            </div>
          </div>
          <nav className="container footer-legal" aria-label={t.legalNav}>
            <ul>
              {legalSlugs.map((slug) => (
                <li key={slug}>
                  <Link href={`/${locale}/${slug}`}>{legalPages[locale][slug].title}</Link>
                </li>
              ))}
            </ul>
          </nav>
        </footer>

        {(phone || whatsapp) && (
          <ContactBar>
            {whatsapp && (
              <a className="button button-primary" href={`https://wa.me/${whatsapp}`} rel="noopener noreferrer">
                <ChatIcon />
                {t.whatsapp}
              </a>
            )}
            {phone && (
              <a className="button button-secondary" style={{ background: 'var(--card)' }} href={`tel:${phone}`}>
                <PhoneIcon />
                {t.callUs}
              </a>
            )}
          </ContactBar>
        )}
        <AdsTag text={t.consentText} accept={t.consentAccept} refuse={t.consentRefuse} />
      </body>
    </html>
  );
}
