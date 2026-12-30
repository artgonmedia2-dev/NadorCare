import type { Locale } from '@/i18n/config';

/**
 * Pages légales du site. Faits donnés par le client le 2026-12-30 : Artgon MEDIA édite le site,
 * une autre entité réalise les soins. Rédigées sans juriste : à faire relire (question 40 de
 * `docs/03-questions-ouvertes.md`). N'y écrire que ce que le site et l'API font vraiment.
 */
export const legalEmail = 'contact@azulsante.com';

/** Entité qui réalise les soins (nom, forme, RC, ICE). `null` tant que le client ne l'a pas donnée : la ligne ne s'affiche pas. */
export const careProvider: string | null = null;

export const legalSlugs = ['mentions-legales', 'confidentialite', 'conditions-utilisation', 'supprimer-compte'] as const;
export type LegalSlug = (typeof legalSlugs)[number];

type Section = { title: string; body?: string[]; rows?: [string, string][]; list?: string[] };
type LegalPage = { title: string; intro: string; sections: Section[] };

export const legalUpdated: Record<Locale, string> = {
  fr: 'Dernière mise à jour : 30 décembre 2026',
  en: 'Last updated: 30 December 2026',
  ar: 'آخر تحديث: 30 دجنبر 2026',
};

/** Identité de l'éditeur : celle du registre du commerce, la même dans les trois langues. */
const publisher = {
  name: 'Artgon MEDIA',
  register: '30499 – Nador',
  ice: '003821715000064',
  address: '580, Bd Al Massira, 2e étage, Appt 3, 62000 Nador, Maroc',
  director: 'Youssef GOUNANE',
};
const host = 'Hostinger International Ltd., 61 Lordou Vironos Street, 6023 Larnaca (hostinger.com)';

export const legalPages: Record<Locale, Record<LegalSlug, LegalPage>> = {
  fr: {
    'mentions-legales': {
      title: 'Mentions légales',
      intro: "Qui édite le site azulsante.com et l'application Azul Santé, et qui les héberge.",
      sections: [
        {
          title: 'Éditeur du site',
          rows: [
            ['Raison sociale', publisher.name],
            ['Forme juridique', 'SARL au capital de 100 000 DH'],
            ['Registre du commerce', publisher.register],
            ['ICE', publisher.ice],
            ['Siège social', publisher.address],
            ['Directeur de la publication', `${publisher.director}, gérant`],
          ],
        },
        {
          title: 'Réalisation des soins',
          body: [
            "Artgon MEDIA édite le site et l'application ; elle ne réalise pas de soins. Les soins à domicile sont réalisés par l'équipe soignante d'Azul Santé.",
          ],
          rows: careProvider ? [['Entité responsable des soins', careProvider]] : undefined,
        },
        { title: 'Hébergement', rows: [['Hébergeur', `${host}, Chypre`]] },
        {
          title: 'Informations de santé',
          body: [
            "Les textes du site informent sur nos soins. Ils ne remplacent ni un diagnostic, ni l'avis de votre médecin. En cas d'urgence vitale, appelez le 141 ou le 15.",
          ],
        },
        {
          title: 'Propriété intellectuelle',
          body: [
            "La marque Azul Santé, son logo, les textes, les photos et le code du site et de l'application sont protégés. Toute reproduction sans autorisation écrite est interdite.",
            'Les photos de soins sont publiées avec l’accord des familles. Pour demander le retrait d’une photo, écrivez-nous.',
          ],
        },
      ],
    },
    confidentialite: {
      title: 'Politique de confidentialité',
      intro:
        "Quelles données personnelles Azul Santé recueille, pourquoi, qui peut les voir et comment exercer vos droits. Elle s'appuie sur la loi marocaine n° 09-08.",
      sections: [
        {
          title: 'Quand vous visitez le site',
          body: [
            "Le site se consulte sans compte. Aucun cookie publicitaire ni outil de mesure d'audience n'est actif aujourd'hui. Si nous activons la mesure de nos annonces Google Ads, un bandeau vous demandera votre accord avant tout dépôt de cookie ; votre choix est gardé sur votre appareil. La réservation en ligne, une fois ouverte, déposera un seul cookie, nécessaire à la connexion, pour 30 jours au plus.",
            "Comme tout site, l'hébergeur enregistre des données techniques (adresse IP, page demandée, heure) pour la sécurité et le bon fonctionnement.",
          ],
        },
        {
          title: 'Quand vous nous appelez ou nous écrivez sur WhatsApp',
          body: [
            "Nous recevons votre numéro et ce que vous nous dites : nom du patient, adresse, soin demandé, ordonnance. Ces informations servent à organiser le soin. Les messages WhatsApp passent par le service de Meta, soumis à ses propres règles : n'envoyez que ce qui est nécessaire.",
          ],
        },
        {
          title: "Quand vous utilisez l'application ou la réservation en ligne",
          body: [
            "L'application est en période d'essai et la réservation en ligne du site n'est pas encore ouverte au public. À leur ouverture, elles recueilleront :",
          ],
          list: [
            'votre numéro de téléphone, vérifié par un code, et votre nom ;',
            'pour chaque patient : nom, prénom, lien avec vous, et si vous les donnez, date de naissance, sexe, téléphone et consignes de soin ;',
            "l'adresse du soin, sa position et les indications d'accès ;",
            "le soin réservé, l'ordonnance, votre note ;",
            'le compte rendu du soignant : constantes, actes, observations, photos utiles au soin, signature.',
          ],
        },
        {
          title: 'Vos données de santé',
          body: [
            "Elles sont recueillies avec votre accord exprès et servent seulement à organiser et à réaliser vos soins. Dans l'application, les consignes de soin, les ordonnances et les photos sont chiffrées. Un soignant ne voit que les patients de ses missions, et chaque consultation d'un dossier de santé est enregistrée.",
          ],
        },
        {
          title: 'Qui reçoit vos données',
          list: [
            'le soignant qui intervient chez vous, pour la durée de sa mission ;',
            "l'équipe de coordination, pour fixer et suivre le rendez-vous ;",
            "nos prestataires techniques, pour faire fonctionner le service : Hostinger (hébergement), Neon (base de données de l'application, serveurs en Allemagne), OpenStreetMap (fonds de carte de l'application), Meta (WhatsApp, si vous l'utilisez).",
            'les autorités, quand la loi nous y oblige.',
          ],
          body: [
            'Vos données ne sont jamais vendues. Certains prestataires sont situés hors du Maroc : nous limitons ces transferts à ce que demande le service.',
          ],
        },
        {
          title: 'Combien de temps nous les gardons',
          body: [
            "Le temps d'organiser et de suivre vos soins, puis aussi longtemps que la loi oblige à conserver les documents de santé et de comptabilité. Une ordonnance ajoutée dans l'application sans réservation est effacée automatiquement, au plus tard deux jours après.",
          ],
        },
        {
          title: 'Vos droits',
          body: [
            "Vous pouvez demander à voir vos données, à les corriger, à vous opposer à leur utilisation ou à les faire effacer, dans les limites des obligations de conservation. Écrivez-nous ou appelez-nous : nous vérifierons votre identité avant de répondre. Un proche qui réserve pour un patient doit avoir son accord.",
            'Vous pouvez aussi saisir la Commission nationale de contrôle de la protection des données à caractère personnel (CNDP, cndp.ma).',
          ],
        },
        {
          title: 'Responsable du traitement',
          body: [
            `${publisher.name}, ${publisher.address}, pour le site et l'application. L'équipe soignante d'Azul Santé est tenue au secret professionnel pour les soins qu'elle réalise.`,
          ],
        },
      ],
    },
    'conditions-utilisation': {
      title: "Conditions d'utilisation",
      intro: "Les règles qui s'appliquent quand vous utilisez le site ou l'application Azul Santé et quand vous demandez un soin à domicile.",
      sections: [
        {
          title: 'Le service',
          body: [
            "Azul Santé est une agence de soins à domicile à Nador et dans sa région. Les soins sont réalisés par sa propre équipe soignante. Le site présente les soins et leurs tarifs ; l'éditeur et les responsables sont indiqués dans les mentions légales.",
          ],
        },
        {
          title: "Ce n'est pas un service d'urgence",
          body: [
            "En cas de douleur dans la poitrine, de malaise, de difficulté à respirer, d'accident ou de tout autre danger pour la vie, n'attendez pas notre réponse : appelez le 141 ou le 15.",
          ],
        },
        {
          title: 'Demander un soin',
          list: [
            "Vous nous donnez des informations exactes : identité du patient, adresse, état de santé utile au soin, allergies et traitements en cours.",
            "Le rendez-vous n'est ferme qu'après notre confirmation. Nous pouvons le refuser ou le déplacer si aucun soignant n'est disponible ou si le soin ne peut pas se faire à domicile sans risque.",
            "Certains soins exigent une ordonnance : sans elle, le soignant ne les réalise pas.",
            "Si vous demandez un soin pour un proche, vous devez avoir son accord, ou celui de son représentant légal.",
          ],
        },
        {
          title: 'Le jour du soin',
          body: [
            "Le patient, ou une personne qui le représente, est présent et donne accès au logement dans de bonnes conditions de sécurité. Le soignant peut ne pas commencer ou arrêter le soin si l'état du patient demande un médecin ou l'hôpital, ou si sa propre sécurité est menacée.",
          ],
        },
        {
          title: 'Prix et paiement',
          body: [
            "Les tarifs affichés sont en dirhams, pour un soin de jour, déplacement à Nador compris. Une majoration s'applique le soir ; elle est indiquée sur la page des tarifs. Hors de Nador, le total, déplacement compris, vous est confirmé avant le soin.",
            'Vous réglez en espèces au soignant.',
          ],
        },
        {
          title: 'Annuler ou déplacer un rendez-vous',
          body: ["Prévenez-nous le plus tôt possible, par téléphone ou WhatsApp. Nous n'appliquons pas de frais d'annulation à ce jour."],
        },
        {
          title: 'Responsabilité',
          body: [
            "Chaque soignant exerce selon les règles de sa profession. Nos soins complètent le suivi de votre médecin, ils ne le remplacent pas. Nous ne pouvons pas être tenus responsables des conséquences d'une information fausse ou cachée, ni d'une interruption du site. Rien ici ne limite les droits que la loi vous donne.",
          ],
        },
        {
          title: 'Réclamations et droit applicable',
          body: [
            "Une question ou un problème après un soin ? Écrivez-nous ou appelez-nous, avec la date du soin : nous cherchons d'abord une solution avec vous. Ces conditions sont soumises au droit marocain ; à défaut d'accord, les tribunaux marocains compétents sont saisis.",
          ],
        },
      ],
    },
    'supprimer-compte': {
      title: 'Supprimer votre compte',
      intro: "Comment demander la suppression de votre compte Azul Santé et des données qui y sont liées, avec ou sans l'application.",
      sections: [
        {
          title: 'Faire la demande',
          list: [
            "Dans l'application Azul Santé : onglet Compte, puis Réglages, et « Supprimer mon compte » tout en bas. La suppression est immédiate.",
            `Sans l'application : envoyez-nous « Supprimer mon compte » sur WhatsApp ou par e-mail à ${legalEmail}, ou appelez-nous.`,
            'Écrivez ou appelez depuis le numéro de téléphone de votre compte : il nous sert à vérifier que la demande vient de vous. Par e-mail, indiquez ce numéro.',
            "Notre équipe vous confirme la suppression. N'envoyez ni pièce d'identité ni document médical avec votre demande.",
          ],
          body: ["La suppression est gratuite. Désinstaller l'application ne supprime pas votre compte."],
        },
        {
          title: 'Ce qui est supprimé',
          list: [
            'votre nom, votre numéro de téléphone et votre accès au compte ;',
            'les adresses, et les fiches des patients qui n’ont reçu aucun soin ;',
            'les ordonnances et les notes qui ne sont liées à aucun soin réalisé.',
          ],
        },
        {
          title: 'Ce que nous devons garder',
          body: [
            "Les comptes rendus des soins déjà réalisés, avec le nom, la date de naissance et le sexe du patient, la note et l'ordonnance de ce soin, ainsi que les documents de comptabilité, sont conservés aussi longtemps que la loi l'exige. Ils ne servent à rien d'autre.",
          ],
        },
        {
          title: 'Avant de supprimer',
          body: [
            "Si un soin est prévu, annulez-le d'abord ou attendez sa fin. La suppression est définitive : pour revenir, il faudra créer un nouveau compte.",
            'Vous pouvez aussi demander à effacer une seule information, par exemple une adresse ou la fiche d’un patient, et garder votre compte.',
          ],
        },
        {
          title: 'Soignants',
          body: ["Les comptes de l'application Azul Santé Pro sont créés par l'agence : adressez votre demande à la coordination."],
        },
      ],
    },
  },
  en: {
    'mentions-legales': {
      title: 'Legal notice',
      intro: 'Who publishes the azulsante.com website and the Azul Santé app, and who hosts them.',
      sections: [
        {
          title: 'Publisher',
          rows: [
            ['Company name', publisher.name],
            ['Legal form', 'Limited liability company (SARL), share capital 100,000 DH'],
            ['Trade register', publisher.register],
            ['ICE', publisher.ice],
            ['Registered office', publisher.address],
            ['Publication director', `${publisher.director}, manager`],
          ],
        },
        {
          title: 'Who provides the care',
          body: [
            'Artgon MEDIA publishes the website and the app; it does not provide care. Home care is provided by the Azul Santé care team.',
          ],
          rows: careProvider ? [['Entity responsible for care', careProvider]] : undefined,
        },
        { title: 'Hosting', rows: [['Host', `${host}, Cyprus`]] },
        {
          title: 'Health information',
          body: [
            'The texts on this site describe our care. They do not replace a diagnosis or your doctor’s advice. In a life-threatening emergency, call 141 or 15.',
          ],
        },
        {
          title: 'Intellectual property',
          body: [
            'The Azul Santé brand, its logo, and the texts, photos and code of the website and app are protected. Any reproduction without written permission is forbidden.',
            'Photos of care are published with the families’ agreement. To ask for a photo to be removed, write to us.',
          ],
        },
      ],
    },
    confidentialite: {
      title: 'Privacy policy',
      intro:
        'What personal data Azul Santé collects, why, who can see it and how to exercise your rights. It is based on Moroccan law no. 09-08.',
      sections: [
        {
          title: 'When you visit the website',
          body: [
            'You can browse the site without an account. No advertising cookie or audience measurement tool is active today. If we turn on measurement of our Google Ads, a banner will ask for your agreement before any cookie is set; your choice is kept on your device. Once open, online booking will set a single cookie, needed to sign in, for 30 days at most.',
            'As with any website, the host records technical data (IP address, page requested, time) for security and proper operation.',
          ],
        },
        {
          title: 'When you call us or message us on WhatsApp',
          body: [
            'We receive your number and what you tell us: the patient’s name, address, care needed, prescription. This information is used to arrange the care. WhatsApp messages go through Meta’s service, under its own rules: send only what is needed.',
          ],
        },
        {
          title: 'When you use the app or online booking',
          body: ['The app is in a trial period and online booking on the site is not yet open to the public. Once open, they will collect:'],
          list: [
            'your phone number, checked with a code, and your name;',
            'for each patient: first and last name, relationship to you and, if you give them, date of birth, sex, phone number and care instructions;',
            'the address where care is given, its location and access directions;',
            'the care booked, the prescription, your note;',
            'the caregiver’s report: vital signs, procedures, observations, photos needed for the care, signature.',
          ],
        },
        {
          title: 'Your health data',
          body: [
            'It is collected with your express agreement and used only to arrange and provide your care. In the app, care instructions, prescriptions and photos are encrypted. A caregiver sees only the patients of their own visits, and every time a health record is opened, it is logged.',
          ],
        },
        {
          title: 'Who receives your data',
          list: [
            'the caregiver who comes to your home, for the duration of the visit;',
            'the coordination team, to set and follow the appointment;',
            'our technical providers, to run the service: Hostinger (hosting), Neon (app database, servers in Germany), OpenStreetMap (maps in the app), Meta (WhatsApp, if you use it).',
            'the authorities, when the law requires it.',
          ],
          body: [
            'Your data is never sold. Some providers are located outside Morocco: we limit these transfers to what the service needs.',
          ],
        },
        {
          title: 'How long we keep it',
          body: [
            'For the time needed to arrange and follow your care, then for as long as the law requires health and accounting documents to be kept. A prescription added in the app without a booking is deleted automatically, two days later at most.',
          ],
        },
        {
          title: 'Your rights',
          body: [
            'You can ask to see your data, correct it, object to its use or have it deleted, within the limits of our legal duty to keep records. Write to us or call us: we will check your identity before answering. A relative who books for a patient must have their agreement.',
            'You can also contact the Moroccan data protection authority (CNDP, cndp.ma).',
          ],
        },
        {
          title: 'Data controller',
          body: [
            `${publisher.name}, ${publisher.address}, for the website and the app. The Azul Santé care team is bound by professional secrecy for the care it provides.`,
          ],
        },
      ],
    },
    'conditions-utilisation': {
      title: 'Terms of use',
      intro: 'The rules that apply when you use the Azul Santé website or app and when you ask for care at home.',
      sections: [
        {
          title: 'The service',
          body: [
            'Azul Santé is a home care agency in Nador and the surrounding area. Care is provided by its own care team. The website presents the care and its prices; the publisher and those responsible are named in the legal notice.',
          ],
        },
        {
          title: 'This is not an emergency service',
          body: [
            'For chest pain, fainting, trouble breathing, an accident or any other danger to life, do not wait for our answer: call 141 or 15.',
          ],
        },
        {
          title: 'Asking for care',
          list: [
            'You give us accurate information: the patient’s identity, address, state of health relevant to the care, allergies and current treatments.',
            'The appointment is firm only once we have confirmed it. We may refuse or move it if no caregiver is available or if the care cannot be given safely at home.',
            'Some care requires a prescription: without it, the caregiver does not provide it.',
            'If you ask for care for a relative, you must have their agreement, or that of their legal representative.',
          ],
        },
        {
          title: 'On the day',
          body: [
            'The patient, or someone representing them, is present and gives access to the home in safe conditions. The caregiver may not start, or may stop, the care if the patient’s condition calls for a doctor or hospital, or if their own safety is at risk.',
          ],
        },
        {
          title: 'Price and payment',
          body: [
            'Prices are shown in dirhams, for daytime care, travel within Nador included. A surcharge applies in the evening; it is shown on the prices page. Outside Nador, the total, travel included, is confirmed before the care.',
            'You pay the caregiver in cash.',
          ],
        },
        {
          title: 'Cancelling or moving an appointment',
          body: ['Tell us as early as possible, by phone or WhatsApp. We do not currently charge a cancellation fee.'],
        },
        {
          title: 'Liability',
          body: [
            'Each caregiver works under the rules of their profession. Our care adds to your doctor’s follow-up; it does not replace it. We cannot be held responsible for the consequences of false or hidden information, or for an interruption of the site. Nothing here limits the rights the law gives you.',
          ],
        },
        {
          title: 'Complaints and applicable law',
          body: [
            'A question or a problem after care? Write to us or call us with the date of the care: we first look for a solution with you. These terms are governed by Moroccan law; failing agreement, the competent Moroccan courts decide.',
          ],
        },
      ],
    },
    'supprimer-compte': {
      title: 'Delete your account',
      intro: 'How to ask for your Azul Santé account and its data to be deleted, with or without the app.',
      sections: [
        {
          title: 'Make the request',
          list: [
            'In the Azul Santé app: Account tab, then Settings, and “Delete my account” at the very bottom. Deletion is immediate.',
            `Without the app: send us “Delete my account” on WhatsApp or by email to ${legalEmail}, or call us.`,
            'Write or call from the phone number of your account: we use it to check that the request comes from you. By email, tell us that number.',
            'Our team confirms the deletion to you. Do not send an identity or medical document with your request.',
          ],
          body: ['Deletion is free. Uninstalling the app does not delete your account.'],
        },
        {
          title: 'What is deleted',
          list: [
            'your name, phone number and access to the account;',
            'addresses, and the profiles of patients who have not received any care;',
            'prescriptions and notes that are not linked to any care already given.',
          ],
        },
        {
          title: 'What we have to keep',
          body: [
            'Reports of care already given, with the patient’s name, date of birth and sex, the note and prescription for that care, and accounting documents are kept for as long as the law requires. They are not used for anything else.',
          ],
        },
        {
          title: 'Before you delete',
          body: [
            'If care is planned, cancel it first or wait until it ends. Deletion is permanent: to come back, you will need to create a new account.',
            'You can also ask us to erase a single item, such as an address or a patient profile, and keep your account.',
          ],
        },
        {
          title: 'Caregivers',
          body: ['Azul Santé Pro accounts are created by the agency: send your request to the coordination team.'],
        },
      ],
    },
  },
  ar: {
    'mentions-legales': {
      title: 'الإشعار القانوني',
      intro: 'من ينشر موقع azulsante.com وتطبيق أزول للصحة، ومن يستضيفهما.',
      sections: [
        {
          title: 'ناشر الموقع',
          rows: [
            ['اسم الشركة', publisher.name],
            ['الشكل القانوني', 'شركة ذات مسؤولية محدودة، رأسمالها 100000 درهم'],
            ['السجل التجاري', publisher.register],
            ['التعريف الموحد للمقاولة (ICE)', publisher.ice],
            ['المقر الاجتماعي', publisher.address],
            ['مدير النشر', `${publisher.director}، المسير`],
          ],
        },
        {
          title: 'من يقدم العلاج',
          body: ['تنشر Artgon MEDIA الموقع والتطبيق، ولا تقدم أي علاج. يقدم العلاج في المنزل فريق المعالجين في أزول للصحة.'],
          rows: careProvider ? [['الجهة المسؤولة عن العلاج', careProvider]] : undefined,
        },
        { title: 'الاستضافة', rows: [['المستضيف', `${host}، قبرص`]] },
        {
          title: 'المعلومات الصحية',
          body: ['تعرّف نصوص الموقع بعلاجاتنا، ولا تعوض التشخيص ولا رأي طبيبك. عند وجود خطر على الحياة، اتصل بالرقم 141 أو 15.'],
        },
        {
          title: 'الملكية الفكرية',
          body: [
            'علامة أزول للصحة وشعارها ونصوص الموقع والتطبيق وصورهما وبرمجتهما محمية. يُمنع أي نسخ دون إذن كتابي.',
            'تُنشر صور العلاجات بموافقة العائلات. لطلب حذف صورة، راسلنا.',
          ],
        },
      ],
    },
    confidentialite: {
      title: 'سياسة الخصوصية',
      intro: 'ما هي المعطيات الشخصية التي تجمعها أزول للصحة، ولماذا، ومن يطلع عليها، وكيف تمارس حقوقك. تستند هذه السياسة إلى القانون المغربي رقم 09-08.',
      sections: [
        {
          title: 'عند زيارة الموقع',
          body: [
            'يمكن تصفح الموقع دون حساب. لا يوجد اليوم أي ملف تعريف ارتباط إعلاني ولا أي أداة لقياس الزيارات. إذا فعّلنا قياس إعلانات Google Ads، فسيطلب منك شريط موافقتك قبل وضع أي ملف، ويُحفظ اختيارك على جهازك. عند فتح الحجز عبر الإنترنت، سيضع ملفا واحدا ضروريا لتسجيل الدخول، لمدة 30 يوما على الأكثر.',
            'كما في كل المواقع، يسجل المستضيف معطيات تقنية (عنوان IP والصفحة المطلوبة والوقت) من أجل الأمان وحسن سير الموقع.',
          ],
        },
        {
          title: 'عندما تتصل بنا أو تراسلنا عبر واتساب',
          body: [
            'نتوصل برقمك وبما تخبرنا به: اسم المريض والعنوان والعلاج المطلوب والوصفة الطبية. تُستعمل هذه المعلومات لتنظيم العلاج. تمر رسائل واتساب عبر خدمة Meta الخاضعة لقواعدها: لا ترسل إلا ما هو ضروري.',
          ],
        },
        {
          title: 'عند استعمال التطبيق أو الحجز عبر الإنترنت',
          body: ['التطبيق في فترة تجريبية، والحجز عبر الموقع غير مفتوح للعموم بعد. عند فتحهما، سيجمعان:'],
          list: [
            'رقم هاتفك، بعد التحقق منه برمز، واسمك؛',
            'لكل مريض: الاسم الشخصي والعائلي وصلته بك، وإذا أدخلتها: تاريخ الميلاد والجنس والهاتف وتعليمات العلاج؛',
            'عنوان العلاج وموقعه وإرشادات الوصول؛',
            'العلاج المحجوز والوصفة الطبية وملاحظتك؛',
            'تقرير المعالج: العلامات الحيوية والأعمال المنجزة والملاحظات والصور الضرورية للعلاج والتوقيع.',
          ],
        },
        {
          title: 'معطياتك الصحية',
          body: [
            'تُجمع بموافقتك الصريحة، ولا تُستعمل إلا لتنظيم علاجك وتقديمه. في التطبيق، تكون تعليمات العلاج والوصفات والصور مشفرة. لا يرى المعالج إلا مرضى مهامه، ويُسجل كل اطلاع على ملف صحي.',
          ],
        },
        {
          title: 'من يتوصل بمعطياتك',
          list: [
            'المعالج الذي يأتي إلى منزلك، طيلة مدة مهمته؛',
            'فريق التنسيق، لتحديد الموعد وتتبعه؛',
            'مزودونا التقنيون، لتشغيل الخدمة: Hostinger (الاستضافة)، وNeon (قاعدة بيانات التطبيق، خوادم في ألمانيا)، وOpenStreetMap (خرائط التطبيق)، وMeta (واتساب، إذا استعملته).',
            'السلطات، عندما يلزمنا القانون بذلك.',
          ],
          body: ['لا نبيع معطياتك أبدا. يوجد بعض المزودين خارج المغرب: نحصر هذا النقل في ما تتطلبه الخدمة.'],
        },
        {
          title: 'مدة الاحتفاظ بها',
          body: [
            'المدة اللازمة لتنظيم علاجك وتتبعه، ثم المدة التي يفرضها القانون لحفظ الوثائق الصحية والمحاسبية. الوصفة المضافة في التطبيق دون حجز تُحذف تلقائيا، بعد يومين على الأكثر.',
          ],
        },
        {
          title: 'حقوقك',
          body: [
            'يمكنك طلب الاطلاع على معطياتك أو تصحيحها أو التعرض على استعمالها أو حذفها، في حدود واجب الحفظ القانوني. راسلنا أو اتصل بنا: نتحقق من هويتك قبل الرد. على القريب الذي يحجز لمريض أن يحصل على موافقته.',
            'يمكنك أيضا اللجوء إلى اللجنة الوطنية لمراقبة حماية المعطيات ذات الطابع الشخصي (CNDP، cndp.ma).',
          ],
        },
        {
          title: 'المسؤول عن المعالجة',
          body: [
            `${publisher.name}، ${publisher.address}، بالنسبة إلى الموقع والتطبيق. يلتزم فريق المعالجين في أزول للصحة بالسر المهني في العلاجات التي يقدمها.`,
          ],
        },
      ],
    },
    'conditions-utilisation': {
      title: 'شروط الاستخدام',
      intro: 'القواعد المطبقة عند استعمال موقع أو تطبيق أزول للصحة وعند طلب علاج في المنزل.',
      sections: [
        {
          title: 'الخدمة',
          body: [
            'أزول للصحة وكالة للرعاية الصحية في المنزل بالناظور ونواحيها. يقدم العلاج فريقها الخاص من المعالجين. يعرض الموقع العلاجات وأسعارها، ويُذكر الناشر والمسؤولون في الإشعار القانوني.',
          ],
        },
        {
          title: 'هذه ليست خدمة مستعجلات',
          body: ['عند ألم في الصدر أو إغماء أو صعوبة في التنفس أو حادث أو أي خطر آخر على الحياة، لا تنتظر جوابنا: اتصل بالرقم 141 أو 15.'],
        },
        {
          title: 'طلب علاج',
          list: [
            'تعطينا معلومات صحيحة: هوية المريض والعنوان والحالة الصحية المفيدة للعلاج والحساسية والأدوية الحالية.',
            'لا يصبح الموعد مؤكدا إلا بعد تأكيدنا. يمكننا رفضه أو تغييره إذا لم يتوفر معالج أو إذا تعذر تقديم العلاج في المنزل بأمان.',
            'تتطلب بعض العلاجات وصفة طبية: دونها لا يقدمها المعالج.',
            'إذا طلبت علاجا لأحد أقاربك، فيجب أن تحصل على موافقته أو موافقة ممثله القانوني.',
          ],
        },
        {
          title: 'يوم العلاج',
          body: [
            'يكون المريض أو من يمثله حاضرا، ويتيح الدخول إلى المنزل في ظروف آمنة. يمكن للمعالج ألا يبدأ العلاج أو أن يوقفه إذا كانت حالة المريض تستدعي طبيبا أو المستشفى، أو إذا كانت سلامته مهددة.',
          ],
        },
        {
          title: 'السعر والدفع',
          body: [
            'الأسعار المعروضة بالدرهم، لعلاج خلال النهار، والتنقل داخل الناظور مشمول. تُطبق زيادة في المساء، وهي مذكورة في صفحة الأسعار. خارج الناظور، نؤكد لك المبلغ الإجمالي، مع التنقل، قبل العلاج.',
            'تدفع نقدا للمعالج.',
          ],
        },
        {
          title: 'إلغاء موعد أو تغييره',
          body: ['أخبرنا في أقرب وقت ممكن عبر الهاتف أو واتساب. لا نطبق حاليا أي رسوم على الإلغاء.'],
        },
        {
          title: 'المسؤولية',
          body: [
            'يعمل كل معالج وفق قواعد مهنته. علاجاتنا تكمل متابعة طبيبك ولا تعوضها. لا نتحمل مسؤولية عواقب معلومات خاطئة أو مخفية، ولا انقطاع الموقع. لا شيء هنا يحد من الحقوق التي يمنحها لك القانون.',
          ],
        },
        {
          title: 'الشكايات والقانون المطبق',
          body: [
            'سؤال أو مشكلة بعد العلاج؟ راسلنا أو اتصل بنا مع ذكر تاريخ العلاج: نبحث أولا عن حل معك. تخضع هذه الشروط للقانون المغربي، وعند عدم الاتفاق تُعرض على المحاكم المغربية المختصة.',
          ],
        },
      ],
    },
    'supprimer-compte': {
      title: 'حذف حسابك',
      intro: 'كيف تطلب حذف حسابك في أزول للصحة والمعطيات المرتبطة به، سواء كان التطبيق لديك أم لا.',
      sections: [
        {
          title: 'تقديم الطلب',
          list: [
            'في تطبيق أزول للصحة: تبويب الحساب، ثم الإعدادات، و«حذف حسابي» في أسفل الصفحة. الحذف فوري.',
            `دون التطبيق: أرسل لنا «حذف حسابي» عبر واتساب أو بالبريد الإلكتروني إلى ${legalEmail}، أو اتصل بنا.`,
            'راسلنا أو اتصل بنا من رقم الهاتف المرتبط بحسابك: نستعمله للتحقق من أن الطلب صادر عنك. عبر البريد الإلكتروني، اذكر هذا الرقم.',
            'يؤكد لك فريقنا الحذف. لا ترسل وثيقة هوية ولا وثيقة طبية مع طلبك.',
          ],
          body: ['الحذف مجاني. إزالة التطبيق من الهاتف لا تحذف حسابك.'],
        },
        {
          title: 'ما الذي يُحذف',
          list: [
            'اسمك ورقم هاتفك وإمكانية الدخول إلى الحساب؛',
            'العناوين، وملفات المرضى الذين لم يتلقوا أي علاج؛',
            'الوصفات والملاحظات غير المرتبطة بأي علاج منجز.',
          ],
        },
        {
          title: 'ما يجب علينا الاحتفاظ به',
          body: ['نحتفظ بتقارير العلاجات المنجزة، مع اسم المريض وتاريخ ميلاده وجنسه وملاحظة ذلك العلاج ووصفته، وبالوثائق المحاسبية، طيلة المدة التي يفرضها القانون. لا تُستعمل لأي غرض آخر.'],
        },
        {
          title: 'قبل الحذف',
          body: [
            'إذا كان لديك علاج مبرمج، فألغه أولا أو انتظر نهايته. الحذف نهائي: للعودة، يجب إنشاء حساب جديد.',
            'يمكنك أيضا طلب محو معلومة واحدة فقط، مثل عنوان أو ملف مريض، مع الاحتفاظ بحسابك.',
          ],
        },
        {
          title: 'المعالجون',
          body: ['تنشئ الوكالة حسابات تطبيق أزول للصحة Pro: وجّه طلبك إلى فريق التنسيق.'],
        },
      ],
    },
  },
};
