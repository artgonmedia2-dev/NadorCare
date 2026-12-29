# Référencement et moteurs de réponse (GEO) — site public Azul Santé

Analyse du 2026-11-24, sur le code du site (`/web`, Next.js 16). Le site n'est pas encore en ligne
et n'a pas de nom de domaine : rien n'a pu être mesuré sur Google, ChatGPT ou Perplexity. Les notes
ci-dessous sont des estimations, pas des mesures ni des signaux internes de Google.

## Principe retenu

Google l'écrit dans son guide d'optimisation pour l'IA (Search Central,
`developers.google.com/search/docs/fundamentals/ai-optimization-guide`) : optimiser pour les réponses
générées (AI Overviews, AI Mode), c'est faire du référencement. Une page doit être indexée et
pouvoir être citée ; il n'existe pas d'« index IA » séparé. Le guide écarte explicitement le fichier
`llms.txt`, le découpage du texte « pour l'IA », la réécriture en tournures supposées plaire aux
modèles et la course aux mentions artificielles. Nos choix suivent ce principe.

Le site parle de santé (catégorie « YMYL » chez Google) : la question « qui soigne, et avec quelles
compétences » pèse plus qu'ailleurs.

## Note de préparation : environ 60/100 (estimée ~40 avant les changements du jour)

| Critère | Poids | Estimation | Commentaire |
| --- | --- | --- | --- |
| Passages citables | 25 | 17 | Définition claire de l'agence dès l'accueil ; FAQ en réponses autonomes ; chaque fiche a désormais un résumé en une phrase et trois questions tirées des données. Pas de donnée originale ni de date de mise à jour. |
| Structure | 20 | 16 | Titres H1 → H2 → H3 propres, questions en titres, listes, grille des tarifs. |
| Médias | 15 | 6 | Illustrations générées (sans personne réelle), aucune vraie photo ni vidéo. |
| Autorité et marque | 20 | 4 | Pas de responsable médical nommé, pas d'adresse, pas de date, aucune présence hors du site (pas encore en ligne). |
| Accès technique | 20 | 17 | Rendu côté serveur, robots.txt, plan du site, adresses canoniques, versions linguistiques, données structurées. Manque : domaine et mise en ligne. |

## Ce qui a été fait le 2026-11-24

1. **Adresses canoniques et versions linguistiques corrigées.** Le gabarit annonçait les versions de
   l'accueil (`/fr`, `/ar`, `/en`) pour toutes les pages : une fiche de soin déclarait l'accueil comme
   traduction. Chaque page porte maintenant sa propre adresse canonique et ses trois versions, plus
   `x-default` (français) — `web/src/lib/seo.ts`, `pageMetadata()`.
2. **`/robots.txt`** (`web/src/app/robots.ts`) : tout le site ouvert, sauf le relais `/api/`. Le
   parcours de réservation reste ouvert mais porte `noindex`, pour que les robots puissent lire
   cette consigne.
3. **`/sitemap.xml`** (`web/src/app/sitemap.ts`) : accueil, soins, tarifs et chaque fiche de soin à
   domicile, dans les trois langues, avec leurs traductions (72 adresses avec le catalogue du
   2026-11-23). Pas de date de modification : l'API n'en fournit pas, et une date inventée est
   justement ce que Google sanctionne.
4. **Données structurées** (schema.org, JSON-LD rendu côté serveur, `web/src/components/JsonLd.tsx`) :
   - toutes les pages : `MedicalBusiness` (zone desservie Nador, langues, paiement en espèces, en
     dirhams, téléphone s'il est renseigné) et `WebSite` ;
   - fiche d'un soin : `Service` avec son offre (tarif de jour, en MAD) et `BreadcrumbList` ;
   - tarifs : `OfferCatalog` de tous les soins à domicile avec leur prix.
   Seuls des faits établis : pas d'adresse postale, d'horaires ni de note tant qu'ils n'existent pas.
   Pas de balisage `FAQPage` : Google le réserve aux sites officiels et de santé publique.
5. **Passages citables sur chaque fiche** : un résumé en une phrase (« Injection … à domicile, à
   Nador et dans sa région. Durée : environ 20 minutes. Tarif de jour : 345 DH, déplacement à Nador
   compris, réglé en espèces au soignant. ») et trois questions visibles sans clic (prix, qui réalise
   le soin, ordonnance), toutes tirées du catalogue : rien n'est écrit en dur, rien n'est inventé.
6. **Descriptions et aperçus de partage** : description propre à la page des soins, Open Graph sur
   toutes les pages (titre, description, langue `fr_MA` / `ar_MA` / `en_US`, image).

## Accès des robots d'IA (état de `robots.txt`)

Recherche et citation (à ouvrir, c'est le cas) :

| Robot | Ce qu'il décide | État |
| --- | --- | --- |
| `Googlebot` | Google Search, AI Overviews, AI Mode | autorisé (règle générale) |
| `OAI-SearchBot` | Citations dans ChatGPT Search | autorisé (nommé) |
| `Claude-SearchBot` | Citations dans la recherche de Claude | autorisé (nommé) |
| `PerplexityBot` | Réponses de Perplexity | autorisé (nommé) |
| `Applebot` | Siri, Spotlight, Safari | autorisé (règle générale) |

Entraînement des modèles (sans effet sur la présence dans les moteurs) :

| Robot | Usage | État |
| --- | --- | --- |
| `GPTBot` | Entraînement OpenAI | autorisé (règle générale) |
| `ClaudeBot` | Entraînement Anthropic | autorisé (règle générale) |
| `Google-Extended` | Entraînement et ancrage de Gemini / Vertex (pas Google Search) | autorisé (règle générale) |
| `CCBot` | Common Crawl | autorisé (règle générale) |
| `Applebot-Extended` | Entraînement d'Apple Intelligence | autorisé (règle générale) |

**Décision à prendre par l'agence** : laisser ou non ses pages servir à l'entraînement des modèles.
Les pages publiques ne contiennent aucune donnée de patient. Bloquer ces robots ne retire le site
d'aucun moteur de recherche. Il suffira d'ajouter leurs noms avec `disallow: '/'` dans `robots.ts`.

## `llms.txt`

Absent, volontairement. Google indique qu'il n'en tient pas compte (ni aide ni pénalité) et aucun
grand moteur de réponse n'a confirmé l'utiliser. À reconsidérer seulement si cela change.

## Présence de la marque hors du site

Rien n'existe encore (site hors ligne). Les assistants citent surtout des sources tierces : annuaires,
réseaux, vidéos, forums. Pour une agence de soins à domicile locale, dans l'ordre :

1. **Fiche d'établissement Google** (Google Business Profile) : c'est elle qui répond à « soins à
   domicile Nador » sur la carte et dans les réponses locales. Elle demande une adresse ou une zone
   desservie et un téléphone.
2. **Pages Facebook et Instagram, WhatsApp Business** : très utilisés au Maroc, et sources de mentions.
3. **Courtes vidéos** (YouTube, Shorts) : « comment se passe une injection à domicile », par un
   soignant de l'équipe, avec son accord.
4. Une fois ces comptes ouverts : les ajouter en `sameAs` dans les données `MedicalBusiness`.

Pas de faux avis ni de mentions achetées : c'est contraire aux règles de Google et au sérieux d'un
service de santé.

## Les 5 changements les plus utiles maintenant

1. **Mettre en ligne avec un domaine**, renseigner `NEXT_PUBLIC_SITE_URL`, puis déclarer le site et
   son plan dans Google Search Console et Bing Webmaster Tools (Bing alimente Copilot et une partie de
   ChatGPT). Dans Search Console, laisser le réglage « Search generative AI » sur « inclure ».
2. **Page « Notre équipe » ou « À propos »** : le responsable médical nommé, les métiers de l'équipe,
   le contrôle des diplômes et des autorisations d'exercer, les assurances. C'est le « qui » de Google
   pour un site de santé. Il faut les informations du client.
3. **Coordonnées réelles** : téléphone et WhatsApp (`NEXT_PUBLIC_CONTACT_PHONE`,
   `NEXT_PUBLIC_WHATSAPP_NUMBER`), puis adresse ou zone desservie pour la fiche Google.
4. **Vraies photos** de l'équipe et du matériel, à la place des illustrations générées (avec
   l'accord des personnes photographiées).
5. **Pages légales** (étape 6, après le juriste) : mentions, confidentialité et données de santé
   (loi 09-08). Elles comptent dans l'évaluation de confiance d'un site de santé.

## Textes à enrichir, quand le client les fournit

- **Descriptions des soins** : plusieurs sont d'une ligne (« Injection réalisée à domicile par un
  infirmier »). Deux ou trois phrases de première main suffisent : déroulé, matériel apporté,
  préparation demandée au patient. C'est le contenu « non banal » que Google demande.
- **Zones desservies** : une liste réelle des quartiers et communes (Beni Ensar, Selouane, Zeghanghane…)
  si l'agence s'y déplace effectivement.
- **Dates** : afficher « Tarifs en vigueur depuis le … » quand le back-office saura le dire. Jamais de
  date de mise à jour automatique.

## Pour vérifier après la mise en ligne

- Test des résultats enrichis de Google et validateur schema.org, sur une fiche de soin et sur les tarifs.
- Search Console : couverture du plan du site, versions linguistiques, requêtes « soins à domicile Nador ».
- Demander à ChatGPT, Perplexity et Gemini « soins infirmiers à domicile à Nador » et noter si
  Nador Care est cité, une fois par mois.

## Revue du 2026-12-06

Refaite sur le site construit et servi en local (`pnpm start`), au commit `561c3dc`. Toujours
sans domaine : aucune mesure sur Google, ChatGPT, Perplexity ou Claude. La note reste une
estimation, **environ 60/100**, inchangée : rien de ce qui la limite (autorité, médias, mise en
ligne) n'a bougé.

### Vérifié aujourd'hui

- **Rendu côté serveur.** Tout le contenu est dans le HTML reçu sans JavaScript : titres, FAQ,
  tarifs. Pages pré-rendues, 14 Ko compressés pour l'accueil.
- **Données structurées de l'accueil** : `MedicalBusiness`, `WebSite`, `City`, `Country`. Le
  téléphone n'y entre que s'il est configuré ; pas d'adresse, pas de `sameAs`.
- **`/sitemap.xml`** : 72 adresses, chacune avec ses trois versions linguistiques.
- **Adresses canoniques et `hreflang`** : propres à chaque page, `x-default` en français.
- **`/llms.txt`** : absent (404). Sans effet sur Google, qui l'ignore ; rien à faire.

### Accès des robots, un par un (`robots.txt` servi)

Recherche et citation :

| Robot | Ce qu'il gouverne | État |
| --- | --- | --- |
| `Googlebot` | Recherche Google, AI Overviews, AI Mode | Autorisé (règle générale) |
| `OAI-SearchBot` | Citation dans ChatGPT Search | Autorisé, nommé |
| `Claude-SearchBot` | Citation dans la recherche de Claude | Autorisé, nommé |
| `PerplexityBot` | Recherche Perplexity | Autorisé, nommé |
| `Applebot` | Siri, Spotlight, Safari | Autorisé (règle générale) |

Entraînement des modèles (sans effet sur la visibilité dans la recherche) :

| Robot | État |
| --- | --- |
| `GPTBot` (OpenAI) | Autorisé par défaut |
| `ClaudeBot` (Anthropic) | Autorisé par défaut |
| `Google-Extended` (Gemini, Vertex) | Autorisé par défaut |
| `CCBot` (Common Crawl) | Autorisé par défaut |
| `Applebot-Extended` (Apple Intelligence) | Autorisé par défaut |

L'entraînement n'a jamais été tranché : c'est une décision du client (licence), pas un réglage
de visibilité.

### Ce que change le nom « Azul Santé »

Le site, ses titres et ses données structurées portent le nouveau nom dans les trois langues
(« أزول للصحة » en arabe). Deux conséquences pour les moteurs de réponse :

1. **« Azul » est un mot très partagé** (une compagnie aérienne, des marques, la couleur en
   espagnol). Un moteur ne reliera « Azul Santé » à l'agence que si le nom apparaît toujours
   entier, avec « Nador » et « soins à domicile » à côté : sur le site, la fiche Google Business,
   les réseaux sociaux. Ne jamais abréger en « Azul » dans un titre ou une fiche.
2. **Le domaine doit porter le nom** (par exemple `azulsante.ma`), et le site a deux noms selon
   la langue. Ajouter `alternateName` (« أزول للصحة ») aux données structurées pour que les deux
   écritures désignent la même entité.

### Les 5 changements les plus utiles maintenant

1. **Fixer le domaine et mettre en ligne.** Tant que `NEXT_PUBLIC_SITE_URL` vaut
   `http://localhost:3000`, canoniques, plan du site et image de partage pointent sur le poste
   de développement. Puis déclarer le site dans Google Search Console et Bing Webmaster Tools.
2. **Créer la fiche Google Business Profile** d'Azul Santé à Nador, avec le même nom, le même
   téléphone et la même adresse que le site. Pour une agence locale de santé, c'est le signal
   qui pèse le plus.
3. **Compléter l'entité dans les données structurées** : adresse, téléphone, horaires, zone
   desservie (Nador, Driouch…), `alternateName`, `sameAs` vers les comptes officiels dès qu'ils
   existent.
4. **Nommer qui soigne.** Un responsable médical avec son titre et son numéro d'inscription à
   l'Ordre, sur une page « Notre équipe ». Sur un sujet de santé, c'est la principale faiblesse
   du site (autorité : 4 sur 20).
5. **Dater le contenu.** Une date de mise à jour visible sur les fiches de soins et la grille des
   tarifs, alimentée par l'API (`updated_at`), reprise dans le plan du site (`lastmod`).

Non mesuré, à faire après la mise en ligne : Lighthouse et données de terrain, requêtes réelles
dans ChatGPT, Perplexity et Google, mentions de la marque.

## Site vitrine et présence locale — 2026-12-07

Le site est en ligne sur `https://azulsante.com` (Vercel), en mode vitrine : catalogue figé
(`DEMO_CATALOGUE=1`), pas de réservation en ligne tant que l'API n'est pas hébergée.

Fait ce jour, d'après les réponses du client :

- **Zones desservies** : Nador, Beni Ensar, Selouane, Zeghanghane, Al Aroui, Zaio, Driouch, Midar
  (`web/src/content/agency.ts`). Affichées sur l'accueil (« Où nous intervenons »), dans la
  description des pages et dans les données structurées (`areaServed`, une ville par entrée).
- **Horaires** : tous les jours de 8 h à 22 h, affichés et déclarés (`openingHoursSpecification`).
- **Prise de rendez-vous** : chaque soin mène à « Réserver par WhatsApp » (message déjà écrit avec
  le nom du soin) et à un bouton d'appel, dès que les numéros sont renseignés.
- Pas de page par ville : huit pages au contenu presque identique seraient des « pages
  satellites », que Google déclasse. Une page par ville ne vaudra que avec un contenu propre
  (soignants sur place, délais, quartiers).

Reste à faire, dans l'ordre d'effet :

1. Renseigner les numéros (`NEXT_PUBLIC_CONTACT_PHONE`, `NEXT_PUBLIC_WHATSAPP_NUMBER`), puis
   vider `SITE_NOINDEX` : le site devient visible dans Google.
2. Fiche **Google Business Profile** en « établissement de services de proximité » (sans adresse
   publique si l'agence ne reçoit pas) : mêmes nom, téléphone, horaires et villes que le site.
   C'est le premier levier pour « soins à domicile Nador » et la carte Google.
3. Déclarer `azulsante.com` dans Google Search Console et Bing Webmaster Tools, et y envoyer
   `/sitemap.xml`.
4. Avis de patients sur la fiche Google, demandés après chaque soin.
5. Pages Facebook et Instagram au même nom, reliées au site par `sameAs`.
6. Nommer le responsable médical sur le site (autorité, sujet de santé).

## Mots-clés du marché local — 2026-12-07

**Aucun volume mesuré.** L'outil de mots-clés disponible (Ahrefs) a refusé la requête
(abonnement insuffisant). La carte ci-dessous est construite sur les formulations logiques du
marché, à valider dans Google Search Console dès que le site aura quelques semaines de données.

| Groupe | Requêtes visées (fr / ar) | Où elles sont portées |
| --- | --- | --- |
| Cœur | soins à domicile Nador · العلاج في المنزل الناظور | Titre et H1 de l'accueil, description |
| Métiers | infirmier / infirmière à domicile Nador, médecin à domicile Nador, sage-femme, kiné à domicile · ممرض في المنزل، طبيب في المنزل، قابلة، ترويض طبي | Titres de l'accueil et de « Nos soins », catégories, FAQ |
| Actes | injection, perfusion (« sérum »), pansement, escarres, pied diabétique, sonde urinaire, sonde gastrique, constantes · حقن، سيروم، ضمادات، قسطرة | Titre de chaque fiche (« … à domicile à Nador »), titre des tarifs, FAQ |
| Prix | tarif / prix infirmier à domicile Nador, prix injection à domicile | Page des tarifs, résumé de chaque fiche (durée et prix) |
| Villes | les mêmes requêtes avec Beni Ensar, Selouane, Zeghanghane, Al Aroui, Zaio, Driouch, Midar | Section « Où nous intervenons », FAQ, description, `areaServed` |
| Proches à l'étranger | soins pour mes parents à Nador, infirmier pour ma mère au Maroc | FAQ (« Je vis à l'étranger… »), version anglaise |
| Horaires | infirmier à domicile dimanche, le soir | Horaires affichés et déclarés, FAQ |

Fait ce jour : titres des quatre types de pages réécrits autour de ces requêtes, trois questions
ajoutées à la FAQ (villes, proches à l'étranger, actes infirmiers), dans les trois langues.

Volontairement non fait :

- **Pas de liste de mots-clés cachée ni répétée** : Google le traite comme du bourrage et déclasse.
- **Pas de page par ville** au contenu identique (pages satellites).
- **Pas de requête pour un soin absent du catalogue.** « Prise de sang à domicile », « garde-malade
  de nuit » et « vaccination à domicile » sont des recherches plausibles que le site ne peut pas
  viser tant que l'agence ne propose pas ces soins. À trancher par le client.
- **Darija en lettres latines** (« infirmier f dar ») et **néerlandais / espagnol** pour la
  diaspora : pas de version du site ; à envisager si Search Console montre ces requêtes.

La réponse de la FAQ sur les actes infirmiers est un texte fixe : la mettre à jour si le
catalogue change.

## Renfort sémantique et technique — 2026-12-20

Revue du site entier avec `/seo`. Aucun volume de recherche mesuré (pas d'outil de mots-clés
payant) : les choix suivent la carte de mots-clés ci-dessus et les règles de Google.

Constats et corrections :

| Constat | Correction |
| --- | --- |
| `www.azulsante.com` servait le site en double du domaine nu | Redirection permanente (308) de `www` vers le domaine de `NEXT_PUBLIC_SITE_URL` (`next.config.ts`) |
| Les 21 fiches de soins ne déclaraient que Nador (`areaServed`) et ne nommaient aucune autre ville | Les huit villes dans les données structurées, et la question « Dans quelles villes intervenez-vous ? » sur chaque fiche |
| Description de recherche des fiches trop courte (« Injection réalisée à domicile par un infirmier. ») | Le résumé tiré du catalogue : soin, lieu, durée, tarif de jour |
| Aucune fiche ne menait aux fiches voisines | « Autres soins de la même catégorie » sous chaque fiche |
| Titre de la liste des soins sans mot-clé (« Nos soins ») | « Soins à domicile à Nador et dans sa région », avec un chapeau qui nomme les métiers, les villes et les horaires |
| Titre des tarifs sans lieu | « Tarifs des soins à domicile à Nador » |
| Mots courants absents : piqûre, sérum, personne âgée, garde-malade, prix | FAQ : « piqûres » et « sérum » dans la réponse sur les actes, question sur les personnes âgées ou dépendantes, question sur le prix (prix de départ lu dans le catalogue, aucun montant écrit) |
| Plan du site sans version par défaut | `x-default` (français) sur chaque adresse |

Toujours écarté, pour les mêmes raisons qu'au 2026-12-07 : pages par ville au contenu identique,
listes de mots-clés, soins absents du catalogue (prise de sang, vaccination), `llms.txt`
(sans effet sur Google), balisage `FAQPage` (résultats enrichis retirés par Google en mai 2026).

Ce qui pèsera le plus ensuite, et que le code ne peut pas faire :

1. Avis de patients sur la fiche Google, demandés après chaque soin.
2. Nom et titre du responsable médical sur le site (confiance, sujet de santé).
3. Pages Facebook et Instagram au même nom, puis `sameAs`.
4. Une page par ville seulement avec un contenu propre (soignants sur place, délais, quartiers).
5. Relire Search Console après quatre semaines : requêtes réelles, darija en lettres latines,
   néerlandais ou espagnol de la diaspora.

## Plan sémantique local — 2026-12-29

Les pages par ville, écartées jusqu'ici, existent depuis cette date, à une condition : un sujet et
des faits propres à chaque ville (contenu dans `web/src/content/zones.ts`, sources en tête du
fichier). Deux pages de ville partagent au plus 20 % de leurs suites de quatre mots.

| Adresse | Recherche visée | Sujet propre à la ville | Fiches de soins liées |
| --- | --- | --- | --- |
| `/` (accueil) | soins à domicile Nador, infirmier à domicile Nador | page de Nador : pas de seconde page, qui lui ferait concurrence | toutes |
| `/zones` | soins à domicile autour de Nador | sommaire des huit villes | — |
| `/zones/beni-ensar` | infirmier à domicile Beni Ensar | port, parents restés sur place, famille en Europe | constantes, pansement, médecin, hygiène |
| `/zones/selouane` | soins après hospitalisation Selouane | nouvel hôpital provincial, suites d'opération | pansement, injection, perfusion, kiné |
| `/zones/zeghanghane` | aide-soignant à domicile Zeghanghane | proche alité, passages réguliers | hygiène, escarres, constantes, injection |
| `/zones/al-aroui` | médecin à domicile Al Aroui | aéroport, médecin à la maison ou hôpital | médecin, injection, constantes, kiné |
| `/zones/zaio` | pansement à domicile Zaio | plaies longues à guérir | pied diabétique, escarres, pansement infecté |
| `/zones/driouch` | sonde à domicile Driouch | changer une sonde sans déplacer le patient | sondes, perfusion |
| `/zones/midar` | sage-femme à domicile Midar | retour à la maison après une naissance | sage-femme, pansement, injection |

Maillage : pied de page → `/zones` → villes ; accueil (« Où nous intervenons ») → villes ; ville →
fiches de soins et autres villes. Plan du site : 96 adresses (24 de plus), trois langues.

Règles : aucune page « soin × ville » (21 soins × 7 villes en feraient 147, presque identiques) ;
aucune adresse ni fiche d'agence dans une ville où l'agence n'a pas de local ; les communes voisines
sont citées sans promettre d'y aller. Les recherches visées sont des hypothèses, sans volume mesuré :
les comparer à Search Console après quatre à six semaines. À ajouter dès que le client les donne :
photos, avis et cas réels par ville.
