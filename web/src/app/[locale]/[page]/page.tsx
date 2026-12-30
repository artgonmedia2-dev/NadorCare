import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { contact } from '@/content/agency';
import { legalEmail, legalPages, legalSlugs, legalUpdated, type LegalSlug } from '@/content/legal';
import { isLocale } from '@/i18n/config';
import { getDictionary } from '@/i18n/dictionary';
import { pageMetadata } from '@/lib/seo';

type Props = { params: Promise<{ locale: string; page: string }> };

function isLegalSlug(value: string): value is LegalSlug {
  return (legalSlugs as readonly string[]).includes(value);
}

export function generateStaticParams() {
  return legalSlugs.map((page) => ({ page }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale, page } = await params;
  if (!isLocale(locale) || !isLegalSlug(page)) {
    return {};
  }
  const { title, intro } = legalPages[locale][page];
  return pageMetadata(locale, `/${page}`, { title, description: intro });
}

/** Mentions légales, confidentialité, conditions et suppression du compte : même mise en page, textes dans `content/legal.ts`. */
export default async function LegalPage({ params }: Props) {
  const { locale, page } = await params;
  if (!isLocale(locale) || !isLegalSlug(page)) {
    notFound();
  }
  const t = getDictionary(locale);
  const { title, intro, sections } = legalPages[locale][page];
  const { phone } = contact();

  return (
    <article className="legal container">
      <h1>{title}</h1>
      <p className="lead">{intro}</p>
      <p className="muted small">{legalUpdated[locale]}</p>

      {sections.map((section) => (
        <section key={section.title}>
          <h2>{section.title}</h2>
          {section.body?.map((paragraph) => <p key={paragraph}>{paragraph}</p>)}
          {section.rows && (
            <dl>
              {section.rows.map(([label, value]) => (
                <div key={label}>
                  <dt>{label}</dt>
                  {/* `auto` : une adresse en français garde son sens dans la page en arabe. */}
                  <dd dir="auto">{value}</dd>
                </div>
              ))}
            </dl>
          )}
          {section.list && (
            <ul>
              {section.list.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          )}
        </section>
      ))}

      <section>
        <h2>{t.legalContact}</h2>
        <p>
          <a className="text-link" dir="ltr" href={`mailto:${legalEmail}?subject=${encodeURIComponent(title)}`}>
            {legalEmail}
          </a>
        </p>
        {phone && (
          <p>
            <a className="text-link" dir="ltr" href={`tel:${phone}`}>
              {phone}
            </a>
          </p>
        )}
      </section>
    </article>
  );
}
