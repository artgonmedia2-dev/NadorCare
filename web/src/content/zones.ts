import type { Locale } from '@/i18n/config';

type ZoneText = {
  /** Une ou deux phrases, 160 caractères environ : chapeau de la page et description de recherche. */
  intro: string;
  contextTitle: string;
  context: string;
  faq: { q: string; a: string }[];
};

export type Zone = {
  slug: string;
  /** Distance de Nador à vol d'oiseau, calculée sur les coordonnées d'OpenStreetMap (2026-12-29). */
  km: number;
  province: 'zoneProvinceNador' | 'zoneProvinceDriouch';
  /** Soins du catalogue en rapport avec le sujet de la page ; un soin retiré disparaît tout seul. */
  care: string[];
  text: Record<Locale, ZoneText>;
};

/**
 * Pages des villes desservies. Règle : chaque ville traite un sujet à elle, tiré d'un fait local
 * vérifié. Une page qui resterait vraie en changeant le nom de la ville est une page satellite,
 * que Google déclasse : ne pas en ajouter. Nador n'est pas ici, sa page est l'accueil.
 *
 * Sources des faits : hôpital provincial de Selouane, 250 lits, ouvert en décembre 2026 (MAP
 * Express, Le360) ; hôpital provincial de Driouch, 150 lits, 2022 (Médias24, Le360) ; hôpital de
 * proximité de Midar, 45 lits (La Vie éco, Hespress) ; Al Aroui et Zaio (SNRT News). Les communes
 * voisines sont citées sans promettre d'y aller : le client n'a confirmé que `servedTowns`.
 */
export const zones: Zone[] = [
  {
    slug: 'beni-ensar',
    km: 10,
    province: 'zoneProvinceNador',
    care: ['constantes-vitales', 'pansement-chirurgical-propre', 'consultation-medecin-generaliste', 'passage-d-hygiene'],
    text: {
      fr: {
        intro:
          'À Beni Ensar, ville du port et de la frontière avec Melilla, nos infirmiers et notre médecin viennent soigner à la maison, 7 j/7 de 8 h à 22 h.',
        contextTitle: 'Vos parents sont à Beni Ensar, vous êtes en Europe',
        context:
          "Quand les enfants repartent par le port, il faut quelqu'un pour les pansements, la tension ou la toilette d'un parent. Vous organisez tout par WhatsApp depuis l'étranger : le soin, l'adresse, le jour et l'heure. Donnez-nous aussi le numéro d'une personne sur place, qui ouvrira la porte au soignant.",
        faq: [
          {
            q: 'Je reprends le bateau : qui continue les soins de mon père ?',
            a: "Un soignant de notre équipe. Avant votre départ, envoyez-nous l'ordonnance et le rythme des soins : nous fixons les rendez-vous avec vous. Le soin se règle en espèces au soignant, sur place.",
          },
          {
            q: 'Venez-vous aussi à Farkhana ou à Beni Chiker ?',
            a: 'Ces deux communes sont voisines de Beni Ensar. Envoyez-nous votre position par WhatsApp : nous vous disons si nous pouvons venir avant de fixer le rendez-vous.',
          },
        ],
      },
      en: {
        intro:
          'In Beni Ensar, the port town on the border with Melilla, our nurses and doctor provide care at home, every day from 8 am to 10 pm.',
        contextTitle: 'Your parents are in Beni Ensar, you are in Europe',
        context:
          'When the children leave again through the port, someone has to look after a parent’s dressings, blood pressure or washing. You arrange everything on WhatsApp from abroad: the care, the address, the day and the time. Please also give us the number of someone on site who will open the door to the caregiver.',
        faq: [
          {
            q: 'I am taking the ferry back: who will continue my father’s care?',
            a: 'A caregiver from our team. Before you leave, send us the prescription and how often the care is needed: we set the appointments with you. Care is paid in cash to the caregiver, on site.',
          },
          {
            q: 'Do you also come to Farkhana or Beni Chiker?',
            a: 'These two communes are next to Beni Ensar. Send us your location on WhatsApp: we tell you whether we can come before setting the appointment.',
          },
        ],
      },
      ar: {
        intro: 'في بني انصار، مدينة الميناء والحدود مع مليلية، يأتي ممرضونا وطبيبنا للعلاج في المنزل، كل يوم من 8 صباحا إلى 10 ليلا.',
        contextTitle: 'والداك في بني انصار وأنت في أوروبا',
        context:
          'عندما يغادر الأبناء عبر الميناء، يحتاج الوالدان إلى من يهتم بالضمادات أو قياس الضغط أو النظافة. تنظم كل شيء عبر واتساب من الخارج: العلاج والعنوان واليوم والساعة. أعطنا أيضا رقم شخص موجود في عين المكان ليفتح الباب للمعالج.',
        faq: [
          {
            q: 'سأعود بالباخرة: من يواصل علاج والدي؟',
            a: 'أحد معالجي فريقنا. قبل سفرك، أرسل إلينا الوصفة الطبية وعدد مرات العلاج، ونحدد المواعيد معك. يُدفع ثمن العلاج نقدا للمعالج في عين المكان.',
          },
          {
            q: 'هل تأتون أيضا إلى فرخانة أو بني شيكر؟',
            a: 'هاتان الجماعتان مجاورتان لبني انصار. أرسل إلينا موقعك عبر واتساب، ونخبرك هل يمكننا المجيء قبل تحديد الموعد.',
          },
        ],
      },
    },
  },
  {
    slug: 'selouane',
    km: 11,
    province: 'zoneProvinceNador',
    care: ['pansement-chirurgical-propre', 'injection-im-sc', 'perfusion-jusqu-a-1h', 'seance-de-kinesitherapie'],
    text: {
      fr: {
        intro:
          "À Selouane, où le nouvel hôpital provincial a ouvert en décembre 2026, notre équipe prend le relais à la maison : pansements, injections, perfusions, kiné.",
        contextTitle: "Après l'hôpital de Selouane, les soins continuent chez vous",
        context:
          "Le nouvel hôpital provincial de Nador, 250 lits, se trouve à Selouane. Après une opération ou une hospitalisation, il reste souvent des pansements à refaire, des injections à terminer ou une rééducation à commencer. Un infirmier ou un kinésithérapeute de notre équipe peut les faire à la maison, sans nouveau trajet pour le patient.",
        faq: [
          {
            q: "Que demander avant de quitter l'hôpital ?",
            a: "L'ordonnance des soins à faire à la maison, leur rythme, la date de retrait des fils et le compte rendu de sortie. Gardez ces papiers à portée de main pour le soignant, et appelez-nous dès que la date de sortie est connue.",
          },
          {
            q: "Travaillez-vous pour l'hôpital ?",
            a: "Non. Azul Santé est une agence privée de soins à domicile, sans lien avec l'hôpital. Le médecin qui vous a opéré reste celui qui décide de votre traitement ; notre équipe suit son ordonnance.",
          },
        ],
      },
      en: {
        intro:
          'In Selouane, where the new provincial hospital opened in December 2026, our team takes over at home: dressings, injections, infusions, physiotherapy.',
        contextTitle: 'After Selouane hospital, care continues at home',
        context:
          'Nador’s new 250-bed provincial hospital is in Selouane. After surgery or a hospital stay, there are often dressings to change, injections to finish or physiotherapy to start. A nurse or physiotherapist from our team can do this at home, with no extra journey for the patient.',
        faq: [
          {
            q: 'What should I ask for before leaving hospital?',
            a: 'The prescription for care at home, how often it is needed, the date the stitches come out and the discharge report. Keep these papers at hand for the caregiver, and call us as soon as you know the discharge date.',
          },
          {
            q: 'Do you work for the hospital?',
            a: 'No. Azul Santé is a private home care agency, not connected with the hospital. The doctor who operated on you still decides on your treatment; our team follows their prescription.',
          },
        ],
      },
      ar: {
        intro: 'في سلوان، حيث افتُتح المستشفى الإقليمي الجديد في دجنبر 2026، يواصل فريقنا العلاج في المنزل: ضمادات وحقن ومحاليل وريدية وترويض طبي.',
        contextTitle: 'بعد مستشفى سلوان، يتواصل العلاج في منزلك',
        context:
          'يوجد المستشفى الإقليمي الجديد للناظور، بسعة 250 سريرا، في سلوان. بعد عملية جراحية أو إقامة في المستشفى، تبقى غالبا ضمادات يجب تغييرها أو حقن يجب إتمامها أو ترويض يجب بدؤه. يمكن لممرض أو أخصائي ترويض من فريقنا القيام بذلك في المنزل، دون تنقل جديد للمريض.',
        faq: [
          {
            q: 'ماذا أطلب قبل مغادرة المستشفى؟',
            a: 'وصفة العلاجات التي ستتم في المنزل وعدد مراتها، وتاريخ نزع الخيوط، وتقرير الخروج. احتفظ بهذه الوثائق في متناول يدك للمعالج، واتصل بنا فور معرفة تاريخ الخروج.',
          },
          {
            q: 'هل تعملون لحساب المستشفى؟',
            a: 'لا. أزول للصحة وكالة خاصة للرعاية في المنزل، ولا علاقة لها بالمستشفى. الطبيب الذي أجرى العملية هو من يقرر علاجك، وفريقنا يتبع وصفته.',
          },
        ],
      },
    },
  },
  {
    slug: 'zeghanghane',
    km: 7,
    province: 'zoneProvinceNador',
    care: ['passage-d-hygiene', 'escarres-stade-1-2', 'constantes-vitales', 'injection-im-sc'],
    text: {
      fr: {
        intro:
          "À Zeghanghane, tout près de Nador, nos aides-soignants et nos infirmiers s'occupent à la maison d'un proche âgé ou alité, 7 j/7 de 8 h à 22 h.",
        contextTitle: 'Garder un parent alité à la maison, à Zeghanghane',
        context:
          "Zeghanghane est la plus proche de Nador des villes où nous nous déplaçons. C'est utile quand un proche ne se lève plus : la toilette, la surveillance de la peau et les soins d'escarres demandent des passages réguliers. L'aide-soignant fait la toilette au lit ; l'infirmier soigne la peau et contrôle les constantes.",
        faq: [
          {
            q: 'Peut-on prévoir plusieurs passages par semaine ?',
            a: 'Oui. Dites-nous le rythme dont votre proche a besoin : nous fixons les rendez-vous un à un avec vous, selon les disponibilités de notre équipe.',
          },
          {
            q: 'Venez-vous à Beni Bouifrour ou à Iksane ?',
            a: "Ces localités touchent Zeghanghane. Appelez-nous avec l'adresse exacte ou envoyez votre position : nous vous répondons avant de fixer le rendez-vous.",
          },
        ],
      },
      en: {
        intro:
          'In Zeghanghane, very close to Nador, our care assistants and nurses look after an elderly or bedridden relative at home, every day from 8 am to 10 pm.',
        contextTitle: 'Keeping a bedridden parent at home in Zeghanghane',
        context:
          'Zeghanghane is the closest to Nador of the towns we travel to. That helps when a relative no longer gets up: washing, checking the skin and treating pressure sores call for regular visits. The care assistant gives the bed bath; the nurse treats the skin and checks the vital signs.',
        faq: [
          {
            q: 'Can we plan several visits a week?',
            a: 'Yes. Tell us how often your relative needs care: we set the appointments one by one with you, depending on our team’s availability.',
          },
          {
            q: 'Do you come to Beni Bouifrour or Iksane?',
            a: 'These places are right next to Zeghanghane. Call us with the exact address or send your location: we answer before setting the appointment.',
          },
        ],
      },
      ar: {
        intro: 'في أزغنغان، على مقربة من الناظور، يهتم مساعدو العلاج والممرضون في المنزل بقريب مسن أو طريح الفراش، كل يوم من 8 صباحا إلى 10 ليلا.',
        contextTitle: 'رعاية والد طريح الفراش في المنزل بأزغنغان',
        context:
          'أزغنغان هي الأقرب إلى الناظور بين المدن التي نتنقل إليها. وهذا مفيد عندما لا يستطيع القريب مغادرة الفراش: النظافة ومراقبة الجلد وعلاج تقرحات الفراش تتطلب زيارات منتظمة. يقوم مساعد العلاج بالنظافة في السرير، ويعالج الممرض الجلد ويراقب العلامات الحيوية.',
        faq: [
          {
            q: 'هل يمكن برمجة عدة زيارات في الأسبوع؟',
            a: 'نعم. أخبرنا بعدد المرات التي يحتاجها قريبك، ونحدد المواعيد معك واحدا تلو الآخر، حسب توفر فريقنا.',
          },
          {
            q: 'هل تأتون إلى بني بويفرور أو إكسان؟',
            a: 'هذه المناطق مجاورة لأزغنغان. اتصل بنا مع العنوان الدقيق أو أرسل موقعك، ونجيبك قبل تحديد الموعد.',
          },
        ],
      },
    },
  },
  {
    slug: 'al-aroui',
    km: 20,
    province: 'zoneProvinceNador',
    care: ['consultation-medecin-generaliste', 'injection-im-sc', 'constantes-vitales', 'seance-de-kinesitherapie'],
    text: {
      fr: {
        intro:
          "À Al Aroui, la ville de l'aéroport, un médecin généraliste, un infirmier ou un kiné de notre équipe vient chez vous, 7 j/7 de 8 h à 22 h.",
        contextTitle: 'Médecin à la maison ou hôpital : que choisir à Al Aroui ?',
        context:
          "Al Aroui a son hôpital de proximité. Le médecin à domicile sert à autre chose : une fièvre qui dure, une toux, un renouvellement de traitement, une personne âgée difficile à déplacer. Pour une douleur dans la poitrine, un malaise, une gêne pour respirer ou un accident, n'attendez pas notre visite : appelez le 141 ou le 15.",
        faq: [
          {
            q: "J'arrive par l'aéroport de Nador-Al Aroui : peut-on prévoir un soin le jour même ?",
            a: "Oui, si un soignant est libre. Écrivez-nous par WhatsApp avant le vol avec l'adresse où vous logez, l'heure d'arrivée et le soin prescrit : nous vous confirmons le créneau.",
          },
          {
            q: 'Faut-il une ordonnance étrangère traduite ?',
            a: "Envoyez-nous d'abord une photo de l'ordonnance, même étrangère. Si le soignant ne peut pas s'en servir telle quelle, notre médecin généraliste peut vous voir en consultation à domicile.",
          },
        ],
      },
      en: {
        intro:
          'In Al Aroui, the airport town, a doctor, nurse or physiotherapist from our team comes to your home, every day from 8 am to 10 pm.',
        contextTitle: 'Doctor at home or hospital: which one in Al Aroui?',
        context:
          'Al Aroui has its own local hospital. A doctor at home is for something else: a fever that lasts, a cough, renewing a treatment, an elderly person who is hard to move. For chest pain, fainting, trouble breathing or an accident, do not wait for our visit: call 141 or 15.',
        faq: [
          {
            q: 'I am landing at Nador Al Aroui airport: can care be arranged for the same day?',
            a: 'Yes, if a caregiver is free. Message us on WhatsApp before your flight with the address where you are staying, your arrival time and the care prescribed: we confirm the time with you.',
          },
          {
            q: 'Does a foreign prescription need to be translated?',
            a: 'Send us a photo of the prescription first, even a foreign one. If the caregiver cannot use it as it is, our general practitioner can see you at home.',
          },
        ],
      },
      ar: {
        intro: 'في العروي، مدينة المطار، يأتي إليك طبيب عام أو ممرض أو أخصائي ترويض من فريقنا، كل يوم من 8 صباحا إلى 10 ليلا.',
        contextTitle: 'طبيب في المنزل أم المستشفى: ماذا تختار في العروي؟',
        context:
          'في العروي مستشفى للقرب. أما الطبيب في المنزل فلحالات أخرى: حمى مستمرة، سعال، تجديد علاج، أو شخص مسن يصعب نقله. عند ألم في الصدر أو إغماء أو صعوبة في التنفس أو حادث، لا تنتظر زيارتنا: اتصل بالرقم 141 أو 15.',
        faq: [
          {
            q: 'سأصل عبر مطار الناظور العروي: هل يمكن برمجة علاج في اليوم نفسه؟',
            a: 'نعم، إذا كان أحد المعالجين متاحا. راسلنا عبر واتساب قبل الرحلة مع عنوان إقامتك وساعة الوصول والعلاج الموصوف، ونؤكد لك الموعد.',
          },
          {
            q: 'هل يجب ترجمة وصفة طبية أجنبية؟',
            a: 'أرسل إلينا أولا صورة الوصفة، ولو كانت أجنبية. إذا تعذر على المعالج استعمالها كما هي، يمكن لطبيبنا العام أن يفحصك في المنزل.',
          },
        ],
      },
    },
  },
  {
    slug: 'zaio',
    km: 31,
    province: 'zoneProvinceNador',
    care: ['pied-diabetique-stade-1-2', 'pied-diabetique-stade-3', 'escarres-stade-3', 'pansement-chirurgical-infecte'],
    text: {
      fr: {
        intro:
          'À Zaio, un infirmier de notre équipe soigne à la maison les plaies longues à guérir : pied diabétique, escarres, pansements infectés. 7 j/7, de 8 h à 22 h.',
        contextTitle: 'Une plaie qui ne guérit pas, à une trentaine de kilomètres de Nador',
        context:
          "Une plaie du pied diabétique ou une escarre se soigne sur des semaines, avec des pansements refaits souvent. Depuis Zaio, multiplier les allers-retours vers Nador fatigue le patient et fait sauter des soins. Notre infirmier vient refaire le pansement à la maison et vous dit quand la plaie doit être montrée à un médecin.",
        faq: [
          {
            q: 'Quand faut-il aller à l’hôpital sans attendre ?',
            a: "Si le patient a de la fièvre, si la peau noircit, si la rougeur ou le gonflement s'étend vite, ou si la douleur augmente brusquement. Allez alors à l'hôpital de proximité de Zaio ou aux urgences, sans attendre le prochain pansement.",
          },
          {
            q: 'Nous habitons à Oulad Settout, hors de la ville : venez-vous ?',
            a: "La commune entoure Zaio et les adresses y sont parfois difficiles à trouver. Envoyez votre position par WhatsApp : nous vous disons si nous pouvons venir, puis nous fixons l'heure.",
          },
        ],
      },
      en: {
        intro:
          'In Zaio, a nurse from our team treats slow-healing wounds at home: diabetic foot, pressure sores, infected dressings. Every day, 8 am to 10 pm.',
        contextTitle: 'A wound that will not heal, some thirty kilometres from Nador',
        context:
          'A diabetic foot wound or a pressure sore takes weeks to treat, with frequent dressing changes. From Zaio, repeated trips to Nador tire the patient and lead to missed care. Our nurse comes to change the dressing at home and tells you when the wound should be shown to a doctor.',
        faq: [
          {
            q: 'When should we go to hospital without waiting?',
            a: 'If the patient has a fever, if the skin turns black, if redness or swelling spreads quickly, or if the pain suddenly gets worse. Go to Zaio’s local hospital or an emergency department, without waiting for the next dressing.',
          },
          {
            q: 'We live in Oulad Settout, outside the town: do you come?',
            a: 'The commune surrounds Zaio and addresses there can be hard to find. Send your location on WhatsApp: we tell you whether we can come, then we set the time.',
          },
        ],
      },
      ar: {
        intro: 'في زايو، يعالج ممرض من فريقنا في المنزل الجروح البطيئة الالتئام: القدم السكري وتقرحات الفراش والضمادات المتعفنة. كل يوم من 8 صباحا إلى 10 ليلا.',
        contextTitle: 'جرح لا يلتئم، على بعد نحو ثلاثين كيلومترا من الناظور',
        context:
          'علاج جرح القدم السكري أو تقرح الفراش يستغرق أسابيع، مع تغيير الضمادات باستمرار. من زايو، تكرار الذهاب إلى الناظور يتعب المريض ويؤدي إلى تفويت بعض العلاجات. يأتي ممرضنا لتغيير الضماد في المنزل، ويخبرك متى يجب عرض الجرح على طبيب.',
        faq: [
          {
            q: 'متى يجب الذهاب إلى المستشفى دون انتظار؟',
            a: 'إذا أصيب المريض بالحمى، أو اسود الجلد، أو انتشر الاحمرار أو الانتفاخ بسرعة، أو اشتد الألم فجأة. اذهب حينها إلى مستشفى القرب بزايو أو إلى المستعجلات، دون انتظار الضماد القادم.',
          },
          {
            q: 'نسكن في أولاد ستوت خارج المدينة: هل تأتون؟',
            a: 'تحيط هذه الجماعة بزايو، وقد يصعب العثور على العناوين فيها. أرسل موقعك عبر واتساب، ونخبرك هل يمكننا المجيء، ثم نحدد الساعة.',
          },
        ],
      },
    },
  },
  {
    slug: 'driouch',
    km: 47,
    province: 'zoneProvinceDriouch',
    care: ['sonde-urinaire-avec-consommable', 'sonde-urinaire-hors-consommable', 'sonde-gastrique-avec-consommable', 'perfusion-jusqu-a-1h'],
    text: {
      fr: {
        intro:
          "À Driouch, chef-lieu de la province, notre infirmier vient poser ou changer une sonde et faire une perfusion à la maison, sur ordonnance, 7 j/7.",
        contextTitle: 'Changer une sonde à Driouch sans déplacer le patient',
        context:
          "Driouch a son hôpital provincial, 150 lits, pour les urgences et les hospitalisations. Mais déplacer une personne alitée pour changer une sonde est lourd pour elle et pour sa famille. Notre infirmier le fait au lit du patient, sur ordonnance. Appelez-nous avant la date de changement prévue, pas le jour même : l'infirmier vient de loin.",
        faq: [
          {
            q: 'Le matériel est-il fourni ?',
            a: "Vous choisissez : la sonde avec le matériel inclus, ou sans, si vous l'avez déjà acheté en pharmacie. Les deux tarifs sont affichés sur les fiches. Dites-nous le type et la taille notés sur l'ordonnance.",
          },
          {
            q: "La sonde ne coule plus : que faire ?",
            a: "Si le patient a mal au ventre, de la fièvre ou du sang dans la poche, allez aux urgences de l'hôpital sans attendre. Sinon, vérifiez que le tuyau n'est pas plié et appelez-nous.",
          },
        ],
      },
      en: {
        intro:
          'In Driouch, the provincial capital, our nurse comes to fit or change a catheter and give an infusion at home, on prescription, every day of the week.',
        contextTitle: 'Changing a catheter in Driouch without moving the patient',
        context:
          'Driouch has its own 150-bed provincial hospital for emergencies and hospital stays. But moving a bedridden person to change a catheter is hard on them and on their family. Our nurse does it at the bedside, on prescription. Call us before the planned change date, not on the day: the nurse has a long way to come.',
        faq: [
          {
            q: 'Is the equipment supplied?',
            a: 'You choose: the catheter with equipment included, or without, if you have already bought it at a pharmacy. Both prices are shown on the care pages. Tell us the type and size written on the prescription.',
          },
          {
            q: 'The catheter has stopped draining: what should we do?',
            a: 'If the patient has belly pain, a fever or blood in the bag, go to the hospital’s emergency department without waiting. Otherwise, check that the tube is not bent and call us.',
          },
        ],
      },
      ar: {
        intro: 'في الدريوش، عاصمة الإقليم، يأتي ممرضنا لوضع القسطرة أو تغييرها وإعطاء المحاليل الوريدية في المنزل، بوصفة طبية، طيلة أيام الأسبوع.',
        contextTitle: 'تغيير القسطرة في الدريوش دون نقل المريض',
        context:
          'في الدريوش مستشفى إقليمي بسعة 150 سريرا للمستعجلات والاستشفاء. لكن نقل شخص طريح الفراش من أجل تغيير القسطرة مرهق له ولعائلته. يقوم ممرضنا بذلك قرب سرير المريض، بوصفة طبية. اتصل بنا قبل التاريخ المحدد للتغيير وليس في اليوم نفسه، لأن الممرض يأتي من بعيد.',
        faq: [
          {
            q: 'هل توفرون المستلزمات؟',
            a: 'الاختيار لك: القسطرة مع المستلزمات، أو بدونها إذا اشتريتها من الصيدلية. السعران معروضان في صفحات العلاجات. أخبرنا بالنوع والحجم المكتوبين في الوصفة.',
          },
          {
            q: 'توقفت القسطرة عن التصريف: ماذا نفعل؟',
            a: 'إذا كان المريض يعاني من ألم في البطن أو حمى أو دم في الكيس، اذهب إلى مستعجلات المستشفى دون انتظار. وإلا فتأكد أن الأنبوب غير مثني واتصل بنا.',
          },
        ],
      },
    },
  },
  {
    slug: 'midar',
    km: 61,
    province: 'zoneProvinceDriouch',
    care: ['passage-sage-femme', 'pansement-chirurgical-propre', 'injection-im-sc', 'constantes-vitales'],
    text: {
      fr: {
        intro:
          "À Midar, une sage-femme ou un infirmier de notre équipe vient à la maison, après une naissance ou une opération. Appelez-nous à l'avance, 7 j/7.",
        contextTitle: 'Rentrer à Midar après une naissance',
        context:
          "L'hôpital de proximité de Midar, 45 lits, assure les soins de la mère et de l'enfant. Une fois la famille rentrée, une sage-femme de notre équipe peut passer à la maison, et un infirmier refaire le pansement après une césarienne. En cas de saignement abondant, de fièvre, ou si le bébé ne tète plus, allez à l'hôpital sans attendre.",
        faq: [
          {
            q: 'Midar est loin de Nador : comment organiser la visite ?',
            a: "C'est la plus éloignée des villes où nous allons. Appelez-nous dès que vous connaissez la date de sortie, et dites-nous tous les soins à faire : nous voyons avec vous ce qui peut se faire le même jour.",
          },
          {
            q: 'Venez-vous à Tafersit ou à Ben Taïeb ?',
            a: 'Ces communes sont entre 7 et 14 km de Midar à vol d’oiseau. Envoyez-nous votre position : nous vous disons si un soignant peut faire le trajet avant de fixer la date.',
          },
        ],
      },
      en: {
        intro:
          'In Midar, a midwife or nurse from our team comes to your home after a birth or an operation. Please call us ahead of time, any day of the week.',
        contextTitle: 'Back home in Midar after a birth',
        context:
          'Midar’s 45-bed local hospital provides mother and child care. Once the family is home, a midwife from our team can visit, and a nurse can change the dressing after a caesarean. In case of heavy bleeding, fever, or if the baby stops feeding, go to hospital without waiting.',
        faq: [
          {
            q: 'Midar is far from Nador: how do we arrange the visit?',
            a: 'It is the farthest of the towns we travel to. Call us as soon as you know the discharge date and tell us all the care needed: we work out with you what can be done on the same day.',
          },
          {
            q: 'Do you come to Tafersit or Ben Taïeb?',
            a: 'These communes are 7 to 14 km from Midar as the crow flies. Send us your location: we tell you whether a caregiver can make the journey before setting the date.',
          },
        ],
      },
      ar: {
        intro: 'في ميضار، تأتي إلى منزلك قابلة أو ممرض من فريقنا بعد الولادة أو بعد عملية جراحية. اتصل بنا مسبقا، طيلة أيام الأسبوع.',
        contextTitle: 'العودة إلى المنزل في ميضار بعد الولادة',
        context:
          'يقدم مستشفى القرب بميضار، بسعة 45 سريرا، علاجات الأم والطفل. بعد عودة العائلة إلى المنزل، يمكن لقابلة من فريقنا أن تزوركم، ولممرض أن يغير الضماد بعد العملية القيصرية. عند نزيف حاد أو حمى، أو إذا توقف الرضيع عن الرضاعة، اذهبوا إلى المستشفى دون انتظار.',
        faq: [
          {
            q: 'ميضار بعيدة عن الناظور: كيف ننظم الزيارة؟',
            a: 'هي أبعد مدينة نتنقل إليها. اتصل بنا فور معرفة تاريخ الخروج، وأخبرنا بكل العلاجات المطلوبة، ونرى معك ما يمكن القيام به في اليوم نفسه.',
          },
          {
            q: 'هل تأتون إلى تفرسيت أو ابن الطيب؟',
            a: 'تبعد هاتان الجماعتان عن ميضار بين 7 و14 كيلومترا في خط مستقيم. أرسل إلينا موقعك، ونخبرك هل يمكن لأحد المعالجين التنقل قبل تحديد التاريخ.',
          },
        ],
      },
    },
  },
];
