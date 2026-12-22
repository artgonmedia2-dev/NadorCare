import type { Locale } from '@/i18n/config';
import type { Dictionary } from '@/i18n/dictionary';

/**
 * Textes du site vitrine : tant que la réservation en ligne est fermée (`DEMO_CATALOGUE=1`), ils
 * remplacent ceux qui promettent une réservation en ligne, un dépôt d'ordonnance ou un suivi dans
 * l'application. Le reste vient des dictionnaires.
 */
export const phoneBookingTexts: Record<Locale, Partial<Dictionary>> = {
  fr: {
    heroBody:
      "Notre équipe de médecins, d'infirmiers et d'aides-soignants se déplace chez vous ou chez un proche. Appelez-nous ou écrivez-nous : nous fixons le créneau avec vous.",
    how2Title: "Appelez-nous ou écrivez-nous",
    how2Body: "Donnez-nous l'adresse, pour vous ou pour un proche : nous fixons le jour et l'heure avec vous.",
    aboutBody:
      'Azul Santé est une agence de soins à domicile. Nos médecins, infirmiers et aides-soignants se déplacent chez vous. Vous choisissez le soin et nous fixons le créneau ensemble ; un soignant de notre équipe se rend à votre adresse.',
    aboutPoint4: 'Réservation par WhatsApp ou par téléphone',
    ctaBody: 'Appelez-nous ou écrivez-nous sur WhatsApp, tous les jours de 8 h à 22 h.',
    faq2A: "Certains soins l'exigent : c'est indiqué sur leur fiche. Signalez-le quand vous réservez, et gardez l'ordonnance à portée de main.",
    faq4A: 'Nous fixons le créneau avec vous, puis un soignant de notre équipe se rend à votre adresse.',
    servicePrescriptionHelp: "Signalez-le quand vous réservez, et gardez l'ordonnance à portée de main.",
    metaServicesDescription:
      'Tous les soins à domicile de notre équipe à Nador et dans sa région, avec leur durée et leur tarif de jour. Réservation par WhatsApp ou par téléphone.',
    servicePrescriptionYes: "Oui. Signalez-le quand vous réservez, et gardez l'ordonnance à portée de main.",
  },
  en: {
    heroBody:
      "Our team of doctors, nurses and care assistants comes to your home or to a relative's. Call or message us: we set the time with you.",
    how2Title: 'Call or message us',
    how2Body: 'Give us the address, for you or for a relative: we set the day and time with you.',
    aboutBody:
      'Azul Santé is a home care agency. Our doctors, nurses and care assistants come to your home. You choose the care service and we set the time together; a caregiver from our team comes to your address.',
    aboutPoint4: 'Booking by WhatsApp or by phone',
    ctaBody: 'Call us or message us on WhatsApp, every day from 8 am to 10 pm.',
    faq2A: 'Some care services require one: it is stated on their page. Tell us when you book, and keep the prescription at hand.',
    faq4A: 'We set the time with you, then a caregiver from our team comes to your address.',
    servicePrescriptionHelp: 'Tell us when you book, and keep the prescription at hand.',
    metaServicesDescription:
      'All home care provided by our team in Nador and the surrounding area, with duration and daytime price. Book by WhatsApp or by phone.',
    servicePrescriptionYes: 'Yes. Tell us when you book, and keep the prescription at hand.',
  },
  ar: {
    heroBody:
      'فريقنا من الأطباء والممرضين ومساعدي العلاج يأتي إلى منزلك أو منزل أحد أقاربك. اتصل بنا أو راسلنا، ونحدد الموعد معك.',
    how2Title: 'اتصل بنا أو راسلنا',
    how2Body: 'أعطنا العنوان، لك أو لأحد أقاربك، ونحدد اليوم والساعة معك.',
    aboutBody:
      'أزول للصحة وكالة للرعاية الصحية في المنزل. أطباؤنا وممرضونا ومساعدو العلاج يأتون إلى منزلك. تختار العلاج ونحدد الموعد معا، ثم ينتقل أحد معالجي فريقنا إلى عنوانك.',
    aboutPoint4: 'الحجز عبر واتساب أو الهاتف',
    ctaBody: 'اتصل بنا أو راسلنا عبر واتساب، كل يوم من 8 صباحا إلى 10 ليلا.',
    faq2A: 'بعض العلاجات تتطلبها، وذلك مذكور في صفحة العلاج. أخبرنا بذلك عند الحجز، واحتفظ بالوصفة في متناول يدك.',
    faq4A: 'نحدد الموعد معك، ثم ينتقل أحد معالجي فريقنا إلى عنوانك.',
    servicePrescriptionHelp: 'أخبرنا بذلك عند الحجز، واحتفظ بالوصفة في متناول يدك.',
    metaServicesDescription:
      'جميع العلاجات في المنزل التي يقدمها فريقنا في الناظور ونواحيها، مع مدتها وسعرها خلال النهار. الحجز عبر واتساب أو الهاتف.',
    servicePrescriptionYes: 'نعم. أخبرنا بذلك عند الحجز، واحتفظ بالوصفة في متناول يدك.',
  },
};
