// Copie figée du catalogue, pour le site de démonstration (DEMO_CATALOGUE=1) qui n'a pas d'API.
// Lit l'API locale dans les trois langues et écrit src/content/demo-catalogue.json.
//
//   pnpm demo:catalogue            (l'API doit tourner ; API_BASE_URL si elle est ailleurs)
//
// Les prix de cette copie ne se mettent pas à jour seuls : la refaire après tout changement de
// tarif, et ne jamais activer DEMO_CATALOGUE sur le vrai site.
import { writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const base = (process.env.API_BASE_URL ?? 'http://127.0.0.1:8000/api/v1').replace(/\/$/, '');
const locales = ['fr', 'ar', 'en'];

async function read(path, locale) {
  const response = await fetch(`${base}${path}`, {
    headers: { Accept: 'application/json', 'Accept-Language': locale },
  });
  if (!response.ok) {
    throw new Error(`${path} (${locale}) : ${response.status}`);
  }
  return (await response.json()).data;
}

const snapshot = { generated_at: new Date().toISOString().slice(0, 10) };

for (const locale of locales) {
  const [categories, services, surcharges] = await Promise.all([
    read('/catalogue/categories', locale),
    read('/catalogue/services', locale),
    read('/catalogue/surcharges', locale),
  ]);
  // La fiche d'un soin porte plus de détails que la liste : on la lit aussi.
  const details = {};
  for (const service of services) {
    details[service.slug] = await read(`/catalogue/services/${encodeURIComponent(service.slug)}`, locale);
  }
  snapshot[locale] = { categories, services, surcharges, details };
}

const target = join(root, 'src', 'content', 'demo-catalogue.json');
writeFileSync(target, `${JSON.stringify(snapshot, null, 2)}\n`);
console.log(`Catalogue figé : ${snapshot.fr.services.length} soins, ${snapshot.fr.categories.length} catégories → ${target}`);
