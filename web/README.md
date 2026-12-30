# Site public Azul Santé

Site Next.js (lot 7 du découpage) : présentation de l'offre et réservation en ligne, en français, arabe (droite à gauche) et anglais.

## État

Livré le 2026-11-23, à titre de première version :

- socle (7.0, en partie) : Next.js 16, TypeScript, trois langues par préfixe d'adresse (`/fr`, `/ar`, `/en`) ;
- accueil, liste des soins, fiche d'un soin, page des tarifs avec recherche, filtre par catégorie et tarif de jour ou du soir, garde-malade, questions fréquentes (une partie de 7.1) ;
- réservation en ligne avec code par SMS (7.2), même parcours que l'application patient.

Référencement et moteurs de réponse (2026-11-24) : adresses canoniques, versions linguistiques, `robots.txt`, `sitemap.xml`, données structurées, résumé et questions sur chaque fiche de soin ; analyse et suite dans `docs/GEO-ANALYSIS.md`.

Pas encore faits : zones couvertes, tarifs, FAQ, à propos, contact, recrutement, blog, pages légales, suivi et annulation d'une réservation depuis le site, types générés depuis `docs/openapi.json`, tests automatisés, intégration continue.

## Lancer

L'API doit tourner (`php artisan serve` dans `/api`).

```powershell
pnpm install
Copy-Item .env.example .env.local
pnpm dev          # http://localhost:3000
pnpm build; pnpm start
pnpm typecheck
pnpm texts        # après toute modification d'un texte (voir plus bas)
```

En développement, le code de connexion est dans `api\storage\logs\laravel.log`, ligne « [SMS factice] ».

## Organisation

- `src/app/[locale]` : les pages. Le catalogue est lu côté serveur, pour le référencement.
- `src/app/api` : relais vers l'API Laravel. Le navigateur ne parle jamais à l'API directement.
- `src/components/BookingWizard.tsx` : le parcours de réservation.
- `src/i18n` : langues et textes.

## Règles

- **Jeton** : il vit dans un cookie `httpOnly` posé par `/api/auth/otp/verify`. Il n'est jamais envoyé à la page ni rangé dans le stockage du navigateur.
- **Relais** : `/api/account/...` n'ouvre que les ressources de la liste `ALLOWED`. Toute nouvelle ressource s'y ajoute explicitement. Les appels portent l'en-tête `x-nadorcare-site`, qu'un site tiers ne peut pas ajouter. L'adresse IP du visiteur est transmise à l'API avec `SITE_RELAY_KEY` (même valeur des deux côtés).
- **Textes** : aucun texte en dur. Les textes communs avec l'application viennent des fichiers ARB de `mobile/packages/nc_l10n` (liste `sharedKeys` de `scripts/sync-texts.mjs`) ; ceux du site sont dans `src/i18n/web-texts.json`, dans les trois langues. `pnpm texts` régénère `src/i18n/generated`, qui est commité.
- **Design** : style « Accessible & Ethical » (contraste élevé, texte de 17 px, cibles tactiles de 44 px et plus, focus visible). Couleurs et rayons en variables dans `src/app/globals.css`, sur le vert sarcelle de l'application. Polices Figtree (titres), Noto Sans (texte) et Noto Sans Arabic, téléchargées à la compilation par `next/font` puis servies par le site. Logo : piste C « Maison-pouls » (2026-11-24), `BrandMark` dans `components/icons.tsx`, icônes `src/app/icon.svg` et `apple-icon.png` ; source dans `docs/marque/`.
- **Police arabe** : `src/fonts`, réduite aux lettres arabes courantes à partir des polices de l'application, sans préchargement, pour ne pas alourdir les pages en français et en anglais. Pour la refaire (chaque graisse) : `python -m fontTools.subset ../mobile/packages/nc_design_system/fonts/NotoSansArabic-Regular.ttf --unicodes="U+0600-0671,U+067E,U+0686,U+06A4,U+06AD,U+06AF,U+06CC,U+200C-200F,U+2066-2069" --layout-features='*' --flavor=woff --output-file=src/fonts/NotoSansArabic-Regular.woff`.
- **Mise en page** (seconde refonte du 2026-11-24, après une revue visuelle) : trois fonds seulement (sable de l'accroche, gris clair `#F1F4F4` des pages comme dans les applications, teal profond du pied de page) ; boutons en pilule et cartes sans bordure, comme les applications ; un seul ornement, le tracé de pouls du logo sur la lisière de l'accroche (dessiné une fois, immobile si le visiteur réduit les animations). À éviter, relevé à la revue : surtitre au-dessus des titres, flèche sur les boutons, chiffres sans valeur de preuve, faux champs, bordure colorée sur un côté, une carte par question. Les listes de soins se présentent en lignes (comme la page des tarifs), avec l'icône de la catégorie (`CategoryIcon`).
- **Réservation en ligne fermée** (`DEMO_CATALOGUE=1`) : les textes qui la promettent sont remplacés par ceux de `src/content/phone-booking-texts.ts` (WhatsApp ou téléphone). Tout nouveau texte qui parle de réserver en ligne ou de l'application y reçoit sa variante, dans les trois langues.
- **Boutons d'appel flottants** (`components/ContactBar.tsx`) : ils se retirent quand la page montre déjà les siens (attribut `data-contact-actions`) ; sur grand écran il ne reste que WhatsApp, le numéro étant dans l'en-tête. Un numéro affiché passe par `formatPhone`.
- **Pas de témoignage ni de chiffre inventé** : la section « Pourquoi choisir Azul Santé » ne cite que des engagements réels du service.
- **Photos** : `public/images`, en WebP à 640 et 1200 px, affichées par `components/Picture.tsx`. Ce sont des illustrations générées avec Higgsfield (modèle `z_image`) le 2026-11-23, sans personne réelle ; à remplacer par de vraies photos quand il y en aura.
- **Prix** : lus dans l'API, jamais recopiés. La majoration du soir vient de `/catalogue/surcharges`. Seule exception, provisoire : la garde-malade, dans `src/content/home-guard.ts` (question 26 de `docs/03-questions-ouvertes.md`).
- **Sens de lecture** : marges et alignements en propriétés logiques (`margin-inline`, `inset-inline-start`). Numéros, codes et heures portent la classe `ltr` ; montants et durées la classe `amount`, qui garde le sens de la langue (« 500 درهم »).
- **Heures** : celles de Nador, telles que le serveur les envoie, sans conversion vers le fuseau du visiteur.
- **Référencement** : chaque page publique déclare ses métadonnées par `pageMetadata(locale, chemin, …)` (`src/lib/seo.ts`) : adresse canonique, trois versions linguistiques et `x-default`, aperçu de partage. Toute nouvelle page publique s'ajoute aussi à `src/app/sitemap.ts`. Pages de ville (`/zones/…`, contenu dans `src/content/zones.ts`) : un sujet et des faits propres à chaque ville, jamais le même texte avec un autre nom ; Nador a l'accueil pour page. Pages légales (`src/content/legal.ts`, rendues par `src/app/[locale]/[page]`) : n'y écrire que ce que le site et l'API font vraiment, et les mettre à jour quand cela change (Google Ads, ouverture de la réservation, suppression du compte : `DeleteAccount` dans l'API, prestataire SMS, frais d'annulation). Les données structurées (`components/JsonLd.tsx`) ne disent que des faits établis : pas d'adresse, d'horaire, de note ni de date inventés. Pas de `llms.txt` ni de balisage `FAQPage` (voir `docs/GEO-ANALYSIS.md`). L'adresse publique vient de `NEXT_PUBLIC_SITE_URL`, à renseigner à la mise en ligne.
- **Téléphone** (en dessous de 900 px) : en-tête sur une ligne (nom, « Réserver », bouton du menu) ; le menu (`components/MobileMenu.tsx`) porte les liens, le téléphone et la langue, se ferme avec Échap, au toucher du fond ou au changement de page, et bloque le défilement tant qu'il est ouvert. Les filtres de catégories défilent sur une ligne ; la fiche d'un soin garde son prix et « Réserver ce soin » dans une barre en bas de l'écran (`mobile-book-bar`). Vérifier le rendu dans un vrai affichage mobile (outils du navigateur) : Edge sans fenêtre ne descend pas sous 500 px et coupe la page.
- **Coordonnées** : le bouton WhatsApp et le numéro d'appel s'affichent quand `NEXT_PUBLIC_WHATSAPP_NUMBER` et `NEXT_PUBLIC_CONTACT_PHONE` sont renseignés.
- **Position d'une adresse** : l'API l'exige ; le site la demande au navigateur (HTTPS obligatoire hors `localhost`).
