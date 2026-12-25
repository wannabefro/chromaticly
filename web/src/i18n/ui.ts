export type Locale = "en" | "fr" | "de" | "es" | "ja";

export const NON_DEFAULT_LOCALES: Exclude<Locale, "en">[] = ["fr", "de", "es", "ja"];

export const LOCALE_LABELS: Record<Locale, { code: string; name: string; htmlLang: string }> = {
  en: { code: "EN", name: "English", htmlLang: "en-GB" },
  fr: { code: "FR", name: "Français", htmlLang: "fr" },
  de: { code: "DE", name: "Deutsch", htmlLang: "de" },
  es: { code: "ES", name: "Español", htmlLang: "es" },
  ja: { code: "JA", name: "日本語", htmlLang: "ja" },
};

export function cleanPath(path: string): string {
  let clean = path.startsWith("/") ? path : `/${path}`;
  if (clean === "/index.html") return "/";
  clean = clean.replace(/\.html($|[?#])/, "$1");
  return clean;
}

export function localePath(locale: Locale, path: string): string {
  const clean = cleanPath(path);
  if (locale === "en") return clean;
  if (clean === "/") return `/${locale}`;
  return `/${locale}${clean}`;
}

export interface SiteStrings {
  nav: {
    howItWorks: string;
    grade5Guide: string;
    reference: string;
    pricing: string;
    teachers: string;
    parentsSafety: string;
    tools: string;
    download: string;
  };
  footer: {
    tagline: string;
    product: string;
    forFamilies: string;
    legal: string;
    privacy: string;
    cookies: string;
    support: string;
    disclaimer: string;
  };
  appStore: {
    small: string;
    big: string;
  };
  home: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    ctaGuide: string;
    demoTag: string;
    demoMeta: string;
    demoQuestion: string;
    demoStaveLabel: string;
    demoNoteLabel: string;
    demoChoices: [
      { label: string; correct: boolean; hint?: string },
      { label: string; correct: boolean; hint?: string },
      { label: string; correct: boolean; hint?: string },
    ];
    valueH2: string;
    valueLead: string;
    cards: [
      { title: string; body: string },
      { title: string; body: string },
      { title: string; body: string },
    ];
    pillarsH2: string;
    pillars: [
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
    ];
    bottomH2: string;
    bottomBody: string;
    bottomCta: string;
  };
  pricing: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    freeTitle: string;
    freePrice: string;
    freeSub: string;
    freeItems: string[];
    sprintTitle: string;
    sprintPrice: string;
    sprintSub: string;
    sprintItems: string[];
    lifeBadge: string;
    lifeTitle: string;
    lifePrice: string;
    lifeSub: string;
    lifeItems: string[];
    soonTitle: string;
    soonBody: string;
  };
  howItWorks: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    steps: [
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
    ];
    syllabusH2: string;
    syllabusLead: string;
  };
  tools: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    jumpKeySig: string;
    jumpTranspose: string;
    jumpUcas: string;
    jumpGlossary: string;
    glossaryH2: string;
    glossaryLead: string;
    filterAll: string;
    filterNote: string;
    filterItalian: string;
    filterGerman: string;
    filterFrench: string;
    filterSign: string;
    searchPlaceholder: string;
  };
  parents: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    cards: [
      { title: string; body: string },
      { title: string; body: string },
      { title: string; body: string },
      { title: string; body: string },
    ];
  };
  teachers: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    cards: [
      { title: string; body: string },
      { title: string; body: string },
      { title: string; body: string },
    ];
  };
  guide: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    cta: string;
    stats: {
      totalMarks: string;
      passLine: string;
      onlineExam: string;
      sevenSections: string;
      gateway: string;
      gatewayNote: string;
    };
  };
  support: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    contactTitle: string;
    contactBody: string;
  };
}

export const UI: Record<Locale, SiteStrings> = {
  en: {
    nav: {
      howItWorks: "How It Works",
      grade5Guide: "Grade 5 Guide",
      reference: "Reference",
      pricing: "Pricing",
      teachers: "For Teachers",
      parentsSafety: "Parents & Safety",
      tools: "Free Tools",
      download: "Download iOS",
    },
    footer: {
      tagline: "Calm, accurate ABRSM Grades 1–5 Music Theory preparation for iPhone and iPad.",
      product: "Product",
      forFamilies: "For Families & Schools",
      legal: "Legal & Support",
      privacy: "Privacy Policy",
      cookies: "Cookie Policy",
      support: "Support",
      disclaimer:
        "Independent preparation tool. Chromaticly is not affiliated with, endorsed by, or sponsored by the Associated Board of the Royal Schools of Music (ABRSM). All syllabus topics are structured to support candidates preparing for official ABRSM Grades 1–5 Music Theory examinations.",
    },
    appStore: { small: "Download on the", big: "App Store" },
    home: {
      title: "Chromaticly — Pass ABRSM Grade 5 Music Theory",
      description:
        "Calm, accurate ABRSM Grade 5 Music Theory preparation for iPhone and iPad. Full-screen notation, gentle guided hints, smart revision scheduling, and timed 75-mark mock papers.",
      eyebrow: "iOS App • ABRSM Grade 5",
      h1: "Pass ABRSM Grade 5 Music Theory—with clarity, not guesswork.",
      lead: "Grade 5 Theory is the mandatory gateway to Grades 6–8 practical exams. Chromaticly replaces cramped PDFs and last-minute cramming with full-size, crystal-clear notation, gentle guided hints, and smart revision scheduling built specifically for iPhone and iPad.",
      ctaGuide: "Read the Grade 5 Guide",
      demoTag: "Interactive Question",
      demoMeta: "ABRSM Grade 5 • Transposition",
      demoQuestion: "In a part written for Clarinet in B♭, what pitch sounds when the player reads written C5?",
      demoStaveLabel: "Clarinet in B♭ (written)",
      demoNoteLabel: "● Written C5",
      demoChoices: [
        { label: "B♭4 (a major 2nd lower)", correct: true },
        { label: "D5 (a major 2nd higher)", correct: false, hint: "Clarinet in B♭ sounds LOWER than written—when it reads written C, it sounds concert B♭." },
        { label: "C5 (concert pitch)", correct: false, hint: "Only non-transposing instruments like flute or oboe sound at concert pitch." },
      ],
      valueH2: "Structured daily mastery—for less than one private lesson",
      valueLead:
        "Private music theory tuition averages £40/hour across the UK (over £55/hour in London), and single-grade workbook bundles cost £37.90. Chromaticly gives your child calm, structured daily practice for a single £24.99 family unlock.",
      cards: [
        { title: "75-Mark Exam Format", body: "Aligned to all 7 sections of the official ABRSM Grade 5 Online paper—Pass 50, Merit 60, Distinction 65." },
        { title: "£24.99 Family Unlock", body: "One-time purchase with Apple Family Sharing included—no recurring monthly subscription for Grade 5." },
        { title: "Zero Ads. Zero Tracking.", body: "Ages 4+ App Store rating and UK ICO Children's Code aligned—built for focused practice without distractions." },
      ],
      pillarsH2: "Three pillars built for conservatory-grade accuracy",
      pillars: [
        { badge: "Exact Music Theory Rules", title: "100% objective music marking", body: "Every key signature, cadence, interval, and transposition check is verified by exact music theory rules—no guesswork." },
        { badge: "Smart Memory Scheduling", title: "Short 5–10 minute daily sessions", body: "Adaptive spaced repetition surfaces weak intervals, clefs, and Italian/German/French terms right before they fade." },
        { badge: "Gentle On-Device Hints", title: "Helpful hints instead of dead-end red X's", body: "When a student misses a transposition or cadence, Chromaticly highlights the exact bar on the stave and guides them to the rule." },
      ],
      bottomH2: "Start with 10 free questions a day—no account required",
      bottomBody: "Available on iPhone and iPad. Switch seamlessly between UK (Crotchet) and US (Quarter note) terminology.",
      bottomCta: "Take the 5-Question Readiness Check",
    },
    pricing: {
      title: "Pricing — Chromaticly | Free Tier, Exam Sprint & £24.99 Lifetime Pass",
      description: "Start free with 10 daily questions. Unlock unlimited Grade 5 mastery for £24.99 one-time with Apple Family Sharing, or £14.99 for a 3-Month Exam Sprint.",
      eyebrow: "Transparent Pricing",
      h1: "No surprise subscriptions for Grade 5.",
      lead: "Less than the cost of a single private theory lesson (£40/hour UK average). Unlock Grade 5 once and share it across your Apple Family Sharing group.",
      freeTitle: "Free Starter",
      freePrice: "£0",
      freeSub: "No credit card or account required.",
      freeItems: ["10 daily practice questions", "Full crystal-clear notation & audio playback", "1 full 75-mark timed mock paper", "UK (Crotchet) & US (Quarter note) toggle"],
      sprintTitle: "3-Month Exam Sprint",
      sprintPrice: "£14.99",
      sprintSub: "One-off 3-month pass for upcoming exam dates.",
      sprintItems: ["Unlimited daily drills across all 7 sections", "Unlimited 75-mark timed mock papers", "Smart daily revision schedule", "Full guided hints on mistakes"],
      lifeBadge: "Best Value • Family Sharing",
      lifeTitle: "Grade 5 Lifetime Pass",
      lifePrice: "£24.99",
      lifeSub: "One-time unlock. Share with up to 5 family members.",
      lifeItems: ["Everything in Exam Sprint, forever", "Apple Family Sharing included at no extra cost", "Offline-ready—practice without Wi-Fi", "Zero ads, zero tracking, zero recurring billing"],
      soonTitle: "Coming Soon: Grades 6–8 Harmony for iPad",
      soonBody: "After passing Grade 5, an optional Grades 6–8 add-on (£5.99/month or £39.99/year) will help older students tackle 4-part harmony, figured bass, and score analysis on iPad. Grade 5 never requires a subscription.",
    },
    howItWorks: {
      title: "How It Works — Chromaticly",
      description: "Learn how Chromaticly uses crystal-clear engraving, smart revision scheduling, and gentle guided hints to prepare students for ABRSM Grade 5 Music Theory.",
      eyebrow: "Pedagogy & Craft",
      h1: "Built for how music theory is actually learned.",
      lead: "Paper workbooks wait weeks for a teacher to mark. Chromaticly gives instant, gentle feedback on every bar—so students understand why an answer works.",
      steps: [
        { badge: "1. Read & Hear", title: "Full-size music engraving with audio", body: "Every question renders crisp, print-grade notation with one-tap playback so students connect what they see on the stave with what they hear." },
        { badge: "2. Guided Hints", title: "No dead-end red crosses", body: "Instead of just marking an answer wrong, Chromaticly highlights the exact note or bar and asks a guiding question that teaches the underlying rule." },
        { badge: "3. Smart Revision", title: "5–10 minutes a day that sticks", body: "Adaptive scheduling brings back tricky key signatures, tenor clef notes, and Italian/German/French terms right before you forget them." },
      ],
      syllabusH2: "Every section of the 75-mark online exam",
      syllabusLead: "Practice Rhythm, Pitch, Keys & Scales, Intervals, Chords, Terms & Signs, and Music in Context—all in the exact objective format of the official online paper.",
    },
    tools: {
      title: "Free Music Theory Tools — Key Signatures, Transposition, UCAS & Terms | Chromaticly",
      description: "Free interactive music theory tools: Key Signature & Relative Minor Finder, Clarinet/Horn/Trumpet Transposition Calculator, UCAS Music Points Calculator, and searchable ABRSM Grades 1–5 terms & UK/US note-value glossary.",
      eyebrow: "Free Music Theory Toolkit",
      h1: "Free Music Theory Tools & Calculators",
      lead: "Instant browser utilities for students, parents, and teachers—find key signatures, transpose Clarinet in B♭ or Horn in F parts, calculate UCAS Tariff points, and search all Grades 1–5 terms.",
      jumpKeySig: "Key Signatures",
      jumpTranspose: "Transposition",
      jumpUcas: "UCAS Points",
      jumpGlossary: "Terms & Note Values",
      glossaryH2: "ABRSM Terms, Signs & UK/US Note-Value Glossary",
      glossaryLead: "Search 139 official Grades 1–5 Italian, German, and French performance directions, musical signs, and UK/US note names.",
      filterAll: "All",
      filterNote: "UK / US Note Values",
      filterItalian: "Italian",
      filterGerman: "German",
      filterFrench: "French",
      filterSign: "Musical Signs",
      searchPlaceholder: "Filter by term, UK name, US name, or meaning (e.g. crotchet, morendo, langsam, vite)...",
    },
    parents: {
      title: "Parents & Safety — Chromaticly | Ages 4+, Zero Tracking",
      description: "Built for families and young musicians. Zero ads, zero third-party tracking, no account required, and UK ICO Children's Code aligned.",
      eyebrow: "Parents & Child Safety",
      h1: "Calm, private practice—with zero ads or tracking.",
      lead: "Chromaticly is designed for young learners preparing for ABRSM Grade 5. No social feeds, no leaderboards, no third-party ad networks, and no account sign-up wall.",
      cards: [
        { title: "No Account Required", body: "Students can start practicing immediately without entering an email address, name, or date of birth." },
        { title: "Zero Third-Party Tracking", body: "No IDFA, no behavioural advertising, and no third-party analytics SDKs profiling your child." },
        { title: "Apple Family Sharing", body: "Buy the £24.99 Grade 5 Lifetime Pass once and share it across up to five family members via Apple Family Sharing." },
        { title: "Offline-First Study", body: "Practice on the train, in music lessons, or at home without needing a constant internet connection." },
      ],
    },
    teachers: {
      title: "For Teachers & Schools — Chromaticly",
      description: "Deploy Chromaticly across music hubs, independent schools, and private studios with Apple School Manager volume purchasing.",
      eyebrow: "Music Hubs & Studios",
      h1: "Built for school iPad fleets and private studios.",
      lead: "Assign structured Grade 5 revision between weekly instrumental lessons—without spending lesson time marking theory workbooks by hand.",
      cards: [
        { title: "Apple School Manager Ready", body: "Purchase and deploy across managed school iPads with volume licensing and zero student account provisioning." },
        { title: "UK & US Terminology", body: "Students can switch between UK (Crotchet/Minim) and US (Quarter/Half note) naming in one tap." },
        { title: "75-Mark Mock Readiness", body: "Timed mock papers mirror the 7-section online exam so students walk in calm and familiar with the format." },
      ],
    },
    guide: {
      title: "ABRSM Grade 5 Music Theory Exam Guide & Readiness Check | Chromaticly",
      description: "Everything parents and students need to know about the ABRSM Grade 5 Online Music Theory exam: 75 marks, 2 hours, Pass/Merit/Distinction boundaries, and a 5-question check.",
      eyebrow: "Exam Guide",
      h1: "The Parent & Student Guide to ABRSM Grade 5 Theory",
      lead: "Grade 5 Music Theory is required before entering any ABRSM Grades 6–8 practical exam. Here is the exact 75-mark format, pass boundaries, and a 5-question readiness check.",
      cta: "Open Free Tools",
      stats: {
        totalMarks: "Total Marks",
        passLine: "Pass 50 • Merit 60 • Distinction 65",
        onlineExam: "Online Exam",
        sevenSections: "7 objective sections",
        gateway: "Gateway",
        gatewayNote: "Required before Grades 6–8 practical",
      },
    },
    support: {
      title: "Support — Chromaticly",
      description: "Get help with Chromaticly on iPhone and iPad, Family Sharing, Restore Purchases, and school enquiries.",
      eyebrow: "Help & Contact",
      h1: "Chromaticly Support",
      lead: "Need help with Family Sharing, restoring a purchase, or deploying Chromaticly in your school?",
      contactTitle: "Contact Us",
      contactBody: "Email support@chromaticly.com and we will reply within one working day.",
    },
  },

  fr: {
    nav: {
      howItWorks: "Fonctionnement",
      grade5Guide: "Guide Grade 5",
      reference: "Référence",
      pricing: "Tarifs",
      teachers: "Enseignants",
      parentsSafety: "Parents & Sécurité",
      tools: "Outils gratuits",
      download: "Télécharger iOS",
    },
    footer: {
      tagline: "Préparation claire et rigoureuse à l'examen ABRSM Grade 5 Music Theory sur iPhone et iPad.",
      product: "Produit",
      forFamilies: "Familles & Écoles",
      legal: "Mentions & Aide",
      privacy: "Confidentialité",
      cookies: "Cookies",
      support: "Support",
      disclaimer:
        "Outil de préparation indépendant. Chromaticly n'est pas affilié à l'ABRSM. Le programme est structuré pour aider les candidats à préparer l'examen officiel ABRSM Grade 5 Online Music Theory.",
    },
    appStore: { small: "Télécharger dans", big: "l'App Store" },
    home: {
      title: "Chromaticly — Réussir le Grade 5 ABRSM de Solfège",
      description: "Préparation sereine à l'examen ABRSM Grade 5 Music Theory sur iPhone et iPad. Partitions haute définition, indices guidés, révision intelligente et examens blancs chronométrés.",
      eyebrow: "App iOS • ABRSM Grade 5",
      h1: "Réussissez le Grade 5 ABRSM—avec méthode, sans devinettes.",
      lead: "Le Grade 5 de solfège est indispensable pour accéder aux examens pratiques Grades 6 à 8. Chromaticly remplace les PDF serrés et le bachotage par des partitions nettes, des indices bienveillants et un planning de révision adapté sur iPhone et iPad.",
      ctaGuide: "Lire le guide Grade 5",
      demoTag: "Question interactive",
      demoMeta: "ABRSM Grade 5 • Transposition",
      demoQuestion: "Pour une clarinette en Si♭, quel son réel entend-on lorsque le musicien lit un Do5 écrit ?",
      demoStaveLabel: "Clarinette en Si♭ (écrit)",
      demoNoteLabel: "● Do5 écrit",
      demoChoices: [
        { label: "Si♭4 (une seconde majeure plus bas)", correct: true },
        { label: "Ré5 (une seconde majeure plus haut)", correct: false, hint: "La clarinette en Si♭ sonne PLUS BAS que l'écrit : un Do écrit sonne Si♭." },
        { label: "Do5 (son réel)", correct: false, hint: "Seuls les instruments non transpositeurs (flûte, hautbois) sonnent à la hauteur écrite." },
      ],
      valueH2: "Une maîtrise quotidienne structurée—pour moins qu'un seul cours particulier",
      valueLead: "Un cours particulier coûte en moyenne 40 £/h au Royaume-Uni, et les cahiers imprimés 37,90 £. Chromaticly offre une pratique quotidienne guidée pour un paiement unique de 24,99 £ partageable en famille.",
      cards: [
        { title: "Format officiel sur 75 points", body: "Aligné sur les 7 sections de l'examen en ligne ABRSM Grade 5 (Pass 50, Merit 60, Distinction 65)." },
        { title: "24,99 £ Accès Famille", body: "Achat unique avec Partage familial Apple inclus—aucun abonnement mensuel pour le Grade 5." },
        { title: "Zéro pub. Zéro suivi.", body: "Classé 4+ sur l'App Store et conforme à la protection des mineurs—conçu pour se concentrer." },
      ],
      pillarsH2: "Trois piliers pour une précision de conservatoire",
      pillars: [
        { badge: "Règles exactes de solfège", title: "Correction 100 % objective", body: "Chaque armure, cadence, intervalle et transposition est vérifié selon les règles exactes du solfège." },
        { badge: "Révision espacée", title: "Séances courtes de 5 à 10 minutes", body: "Le calendrier adaptatif fait revenir les intervalles, clés et termes italiens/allemands/français au bon moment." },
        { badge: "Indices intégrés", title: "Des indices utiles plutôt qu'une croix rouge", body: "En cas d'erreur, Chromaticly met en évidence la mesure exacte sur la portée et guide l'élève vers la règle." },
      ],
      bottomH2: "Commencez avec 10 questions gratuites par jour—sans compte",
      bottomBody: "Disponible sur iPhone et iPad. Passez facilement de la notation britannique à la notation américaine.",
      bottomCta: "Faire le test de 5 questions",
    },
    pricing: {
      title: "Tarifs — Chromaticly | Gratuit, Sprint Examen & Accès à vie 24,99 £",
      description: "Commencez gratuitement avec 10 questions par jour. Débloquez tout le Grade 5 pour 24,99 £ avec le Partage familial Apple.",
      eyebrow: "Tarifs transparents",
      h1: "Aucun abonnement imposé pour le Grade 5.",
      lead: "Moins cher qu'un seul cours particulier. Débloquez le Grade 5 une fois et partagez-le avec votre famille via Apple.",
      freeTitle: "Découverte Gratuite",
      freePrice: "0 £",
      freeSub: "Sans carte bancaire ni création de compte.",
      freeItems: ["10 questions quotidiennes", "Partitions nettes & lecture audio", "1 examen blanc chronométré sur 75 points", "Choix terminologie UK / US"],
      sprintTitle: "Sprint Examen 3 Mois",
      sprintPrice: "14,99 £",
      sprintSub: "Accès ponctuel de 3 mois avant l'examen.",
      sprintItems: ["Exercices illimités sur les 7 sections", "Examens blancs illimités sur 75 points", "Planning de révision intelligent", "Indices guidés complets"],
      lifeBadge: "Meilleur choix • Partage familial",
      lifeTitle: "Pass à vie Grade 5",
      lifePrice: "24,99 £",
      lifeSub: "Paiement unique. Partage jusqu'à 5 proches.",
      lifeItems: ["Tout le contenu du Sprint, pour toujours", "Partage familial Apple inclus", "Utilisable hors ligne sans Wi-Fi", "Zéro pub, zéro suivi, zéro renouvellement"],
      soonTitle: "Bientôt disponible : Harmonie Grades 6–8 sur iPad",
      soonBody: "Après le Grade 5, une option Grades 6–8 (5,99 £/mois ou 39,99 £/an) accompagnera les élèves sur l'harmonie à 4 voix, la basse chiffrée et l'analyse sur iPad. Le Grade 5 ne nécessite jamais d'abonnement.",
    },
    howItWorks: {
      title: "Fonctionnement — Chromaticly",
      description: "Découvrez comment Chromaticly associe gravure musicale nette, révision espacée et indices guidés pour réussir le Grade 5.",
      eyebrow: "Pédagogie",
      h1: "Conçu pour apprendre le solfège en profondeur.",
      lead: "Les cahiers papier attendent des semaines avant d'être corrigés. Chromaticly explique chaque erreur instantanément sur la portée.",
      steps: [
        { badge: "1. Lire & Écouter", title: "Gravure musicale claire avec audio", body: "Chaque question affiche une partition nette avec écoute immédiate pour relier l'œil et l'oreille." },
        { badge: "2. Indices guidés", title: "Comprendre plutôt que subir", body: "Au lieu d'afficher une simple croix rouge, Chromaticly souligne la note concernée et pose une question qui mène à la règle." },
        { badge: "3. Révision ciblée", title: "5 à 10 minutes par jour", body: "La répétition espacée cible les armures, la clé d'ut et les termes musicaux juste avant l'oubli." },
      ],
      syllabusH2: "Les 7 sections de l'examen sur 75 points",
      syllabusLead: "Rythme, Hauteur, Tonalités & Gammes, Intervalles, Accords, Termes & Signes, et Musique en contexte.",
    },
    tools: {
      title: "Outils gratuits de solfège — Armures, Transposition, UCAS & Glossaire | Chromaticly",
      description: "Outils gratuits en ligne : calculateur d'armures et relatifs mineurs, transposition clarinette/cor/trompette, points UCAS et glossaire musical complet.",
      eyebrow: "Boîte à outils gratuite",
      h1: "Outils & Calculateurs de Solfège",
      lead: "Utilitaires instantanés pour élèves, parents et professeurs : armures, transposition, points UCAS et glossaire complet Grades 1–5.",
      jumpKeySig: "Armures",
      jumpTranspose: "Transposition",
      jumpUcas: "Points UCAS",
      jumpGlossary: "Glossaire",
      glossaryH2: "Glossaire des termes, signes et valeurs de notes",
      glossaryLead: "Recherchez parmi 139 termes italiens, allemands et français, signes musicaux et équivalences de notes UK/US.",
      filterAll: "Tout",
      filterNote: "Valeurs de notes",
      filterItalian: "Italien",
      filterGerman: "Allemand",
      filterFrench: "Français",
      filterSign: "Signes",
      searchPlaceholder: "Filtrer par terme ou signification (ex. crotchet, morendo, langsam, vite)...",
    },
    parents: {
      title: "Parents & Sécurité — Chromaticly | Âge 4+, Zéro suivi",
      description: "Conçu pour les familles et jeunes musiciens : zéro pub, zéro suivi publicitaire, sans inscription.",
      eyebrow: "Parents & Sécurité",
      h1: "Une pratique sereine—sans publicité ni suivi.",
      lead: "Chromaticly est pensé pour les jeunes élèves : aucun réseau social, aucun pistage publicitaire et aucune inscription obligatoire.",
      cards: [
        { title: "Sans création de compte", body: "Commencez immédiatement sans saisir d'e-mail, de nom ou de date de naissance." },
        { title: "Zéro suivi publicitaire", body: "Aucun identifiant publicitaire (IDFA) ni outil d'analyse tiers." },
        { title: "Partage familial Apple", body: "Payez une seule fois (24,99 £) et partagez avec jusqu'à 5 membres de la famille." },
        { title: "Mode hors ligne", body: "Révisez dans les transports ou en salle d'attente sans connexion Wi-Fi." },
      ],
    },
    teachers: {
      title: "Enseignants & Écoles — Chromaticly",
      description: "Déployez Chromaticly dans les conservatoires, écoles et cours particuliers via Apple School Manager.",
      eyebrow: "Écoles & Professeurs",
      h1: "Idéal pour les iPad scolaires et les cours privés.",
      lead: "Donnez une préparation structurée entre deux cours instrumentaux sans corriger des pages d'exercices à la main.",
      cards: [
        { title: "Compatible Apple School Manager", body: "Déploiement en volume sur iPad gérés sans création de comptes élèves." },
        { title: "Terminologie UK & US", body: "Passage instantané entre les noms britanniques et américains." },
        { title: "Examens blancs sur 75 points", body: "Des épreuves chronométrées fidèles aux 7 sections de l'examen en ligne." },
      ],
    },
    guide: {
      title: "Guide de l'examen ABRSM Grade 5 Music Theory | Chromaticly",
      description: "Tout savoir sur l'examen ABRSM Grade 5 en ligne : 75 points, 2 heures, seuils de réussite et quiz de 5 questions.",
      eyebrow: "Guide d'examen",
      h1: "Guide de l'examen ABRSM Grade 5 Theory",
      lead: "Le Grade 5 de solfège est requis avant de passer les examens pratiques Grades 6–8. Découvrez le barème sur 75 points et testez-vous.",
      cta: "Ouvrir les outils gratuits",
      stats: {
        totalMarks: "Note totale",
        passLine: "Pass 50 • Merit 60 • Distinction 65",
        onlineExam: "Examen en ligne",
        sevenSections: "7 sections objectives",
        gateway: "Passerelle",
        gatewayNote: "Requis avant les examens pratiques Grades 6–8",
      },
    },
    support: {
      title: "Support — Chromaticly",
      description: "Aide sur Chromaticly pour iPhone et iPad, Partage familial et établissements scolaires.",
      eyebrow: "Aide & Contact",
      h1: "Support Chromaticly",
      lead: "Une question sur le Partage familial, la restauration d'un achat ou un déploiement scolaire ?",
      contactTitle: "Nous contacter",
      contactBody: "Écrivez à support@chromaticly.com, nous répondons sous un jour ouvré.",
    },
  },

  de: {
    nav: {
      howItWorks: "So funktioniert's",
      grade5Guide: "Grade 5 Leitfaden",
      reference: "Referenz",
      pricing: "Preise",
      teachers: "Lehrkräfte",
      parentsSafety: "Eltern & Schutz",
      tools: "Gratis-Tools",
      download: "iOS laden",
    },
    footer: {
      tagline: "Ruhige, präzise Vorbereitung auf ABRSM Grade 5 Musiktheorie für iPhone und iPad.",
      product: "Produkt",
      forFamilies: "Familien & Schulen",
      legal: "Rechtliches & Hilfe",
      privacy: "Datenschutz",
      cookies: "Cookies",
      support: "Support",
      disclaimer:
        "Unabhängiges Lernprogramm. Chromaticly steht in keiner Verbindung zum ABRSM. Alle Themen orientieren sich an der offiziellen Online-Prüfung ABRSM Grade 5 Music Theory.",
    },
    appStore: { small: "Laden im", big: "App Store" },
    home: {
      title: "Chromaticly — ABRSM Grade 5 Musiktheorie sicher bestehen",
      description: "Präzise Vorbereitung auf ABRSM Grade 5 Music Theory für iPhone und iPad. Klare Notendarstellung, geführte Hinweise und 75-Punkte-Probeprüfungen.",
      eyebrow: "iOS App • ABRSM Grade 5",
      h1: "ABRSM Grade 5 Musiktheorie bestehen—mit Klarheit statt Rätselraten.",
      lead: "Grade 5 Theorie ist Voraussetzung für praktische Prüfungen ab Grade 6. Chromaticly ersetzt winzige PDFs durch gestochen scharfe Noten, hilfreiche Hinweise und kluge Lernplanung auf iPhone und iPad.",
      ctaGuide: "Zum Grade-5-Leitfaden",
      demoTag: "Interaktive Aufgabe",
      demoMeta: "ABRSM Grade 5 • Transposition",
      demoQuestion: "Welcher Ton erklingt bei einer Klarinette in B (B♭), wenn notiertes C5 gelesen wird?",
      demoStaveLabel: "Klarinette in B (notiert)",
      demoNoteLabel: "● Notiertes C5",
      demoChoices: [
        { label: "B4 / B♭4 (eine große Sekunde tiefer)", correct: true },
        { label: "D5 (eine große Sekunde höher)", correct: false, hint: "Eine Klarinette in B klingt TIEFER als notiert: aus notiertem C wird klingendes B (B♭)." },
        { label: "C5 (Kammerton / klingend)", correct: false, hint: "Nur nicht-transponierende Instrumente wie Flöte oder Oboe klingen wie notiert." },
      ],
      valueH2: "Strukturiertes tägliches Üben—für weniger als eine einzige Nachhilfestunde",
      valueLead: "Einzelunterricht kostet durchschnittlich 40 £/Std., gedruckte Übungspakete 37,90 £. Chromaticly bietet tägliche Übung für einmalige 24,99 £ inklusive Familienfreigabe.",
      cards: [
        { title: "75-Punkte-Prüfungsformat", body: "Abgestimmt auf alle 7 Bereiche der offiziellen Online-Prüfung (Pass 50, Merit 60, Distinction 65)." },
        { title: "24,99 £ Familienpass", body: "Einmalkauf mit Apple Familienfreigabe—kein monatliches Abo für Grade 5." },
        { title: "Keine Werbung. Kein Tracking.", body: "Altersfreigabe 4+ und strenger Jugendschutz—für ruhiges, konzentriertes Lernen." },
      ],
      pillarsH2: "Drei Säulen für echte Konservatoriums-Präzision",
      pillars: [
        { badge: "Exakte Musikregeln", title: "100 % objektive Bewertung", body: "Jede Tonart, Kadenz, jedes Intervall und jede Transposition wird nach exakten Regeln der Musiktheorie geprüft." },
        { badge: "Intelligente Wiederholung", title: "Kurze 5–10-Minuten-Einheiten", body: "Gezielte Abstände holen schwierige Tonarten, Schlüssel und Fachbegriffe rechtzeitig zurück." },
        { badge: "Sanfte Lernhinweise", title: "Hilfreiche Hinweise statt roter Kreuze", body: "Bei Fehlern markiert Chromaticly die genaue Stelle im Notensystem und führt Schritt für Schritt zur Regel." },
      ],
      bottomH2: "Starte mit 10 kostenlosen Fragen pro Tag—ohne Konto",
      bottomBody: "Für iPhone und iPad. Jederzeit zwischen britischer und amerikanischer Notenbezeichnung wechseln.",
      bottomCta: "5-Fragen-Check starten",
    },
    pricing: {
      title: "Preise — Chromaticly | Gratis-Start, Prüfungssprint & 24,99 £ Lebenslang",
      description: "Kostenlos starten mit 10 Fragen täglich. Einmalig 24,99 £ für unbegrenzten Grade-5-Zugang mit Apple Familienfreigabe.",
      eyebrow: "Transparente Preise",
      h1: "Keine versteckten Abos für Grade 5.",
      lead: "Günstiger als eine einzige private Theoriestunde. Einmal freischalten und per Apple Familienfreigabe teilen.",
      freeTitle: "Kostenloser Start",
      freePrice: "0 £",
      freeSub: "Ohne Kreditkarte oder Konto.",
      freeItems: ["10 tägliche Übungsfragen", "Klare Notendarstellung & Audio", "1 vollständige 75-Punkte-Probeprüfung", "UK- / US-Bezeichnungen wählbar"],
      sprintTitle: "3-Monats-Prüfungssprint",
      sprintPrice: "14,99 £",
      sprintSub: "Einmaliger 3-Monats-Pass vor dem Prüfungstermin.",
      sprintItems: ["Unbegrenzte Übungen in allen 7 Bereichen", "Unbegrenzte 75-Punkte-Probeprüfungen", "Intelligenter Lernplan", "Alle geführten Lernhinweise"],
      lifeBadge: "Bester Wert • Familienfreigabe",
      lifeTitle: "Grade 5 Lebenslang",
      lifePrice: "24,99 £",
      lifeSub: "Einmalkauf. Teilbar mit bis zu 5 Familienmitgliedern.",
      lifeItems: ["Alle Sprint-Funktionen dauerhaft", "Apple Familienfreigabe inklusive", "Offline nutzbar ohne WLAN", "Keine Werbung, kein Tracking, keine Verlängerung"],
      soonTitle: "Demnächst: Grades 6–8 Harmonie für iPad",
      soonBody: "Nach Grade 5 hilft ein optionales Add-on für Grades 6–8 (5,99 £/Monat oder 39,99 £/Jahr) bei vierstimmigem Satz, Generalbass und Partituranalyse auf dem iPad.",
    },
    howItWorks: {
      title: "So funktioniert's — Chromaticly",
      description: "Wie Chromaticly Notensatz, intelligente Wiederholung und geführte Hinweise für Grade 5 verbindet.",
      eyebrow: "Methodik",
      h1: "Gebaut für echtes Verständnis.",
      lead: "Gedruckte Hefte warten oft Wochen auf Korrektur. Chromaticly gibt sofortiges, ruhiges Feedback direkt im Takt.",
      steps: [
        { badge: "1. Sehen & Hören", title: "Gestochen scharfer Notensatz mit Audio", body: "Jede Aufgabe verbindet klare Notation mit direkter Klangwiedergabe." },
        { badge: "2. Geführte Hinweise", title: "Verstehen statt raten", body: "Chromaticly zeigt die genaue Note im System und leitet zur passenden Regel." },
        { badge: "3. Kluge Wiederholung", title: "5–10 Minuten täglich", body: "Schwierige Vorzeichen, Tenorschlüssel und Fachbegriffe erscheinen genau vor dem Vergessen." },
      ],
      syllabusH2: "Alle 7 Bereiche der 75-Punkte-Prüfung",
      syllabusLead: "Rhythmus, Tonhöhe, Tonarten & Skalen, Intervalle, Akkorde, Begriffe & Zeichen sowie Musik im Kontext.",
    },
    tools: {
      title: "Gratis Musiktheorie-Tools — Tonarten, Transposition, UCAS & Glossar | Chromaticly",
      description: "Kostenlose Browser-Tools: Tonarten- & Paralleltonart-Finder, Transpositionsrechner, UCAS-Punkterechner und vollständiges Glossar.",
      eyebrow: "Kostenlose Tools",
      h1: "Gratis Musiktheorie-Tools & Rechner",
      lead: "Sofortige Helfer für Schüler, Eltern und Lehrkräfte: Tonarten, Transposition, UCAS-Punkte und vollständiges Glossar.",
      jumpKeySig: "Tonarten",
      jumpTranspose: "Transposition",
      jumpUcas: "UCAS-Punkte",
      jumpGlossary: "Glossar",
      glossaryH2: "ABRSM-Begriffe, Zeichen & Notenwerte",
      glossaryLead: "Durchsuche 139 offizielle italienische, deutsche und französische Vortragsbezeichnungen, Zeichen und Notenwerte.",
      filterAll: "Alle",
      filterNote: "Notenwerte",
      filterItalian: "Italienisch",
      filterGerman: "Deutsch",
      filterFrench: "Französisch",
      filterSign: "Zeichen",
      searchPlaceholder: "Nach Begriff oder Bedeutung filtern (z. B. crotchet, morendo, langsam, vite)...",
    },
    parents: {
      title: "Eltern & Schutz — Chromaticly | Ab 4 Jahren, ohne Tracking",
      description: "Für Familien entwickelt: keine Werbung, kein Tracking, keine Registrierung nötig.",
      eyebrow: "Eltern & Kinderschutz",
      h1: "Ruhiges Üben—ohne Werbung oder Tracking.",
      lead: "Chromaticly ist für junge Lernende gebaut: keine Feeds, keine Werbenetzwerke, keine Konto-Pflicht.",
      cards: [
        { title: "Kein Konto nötig", body: "Sofort starten ohne E-Mail-Adresse, Namen oder Geburtsdatum." },
        { title: "Kein Drittanbieter-Tracking", body: "Keine IDFA-Nutzung und keine Werbe-Profile." },
        { title: "Apple Familienfreigabe", body: "Einmal für 24,99 £ kaufen und mit bis zu 5 Familienmitgliedern teilen." },
        { title: "Offline nutzbar", body: "Unterwegs oder im Unterricht ohne WLAN üben." },
      ],
    },
    teachers: {
      title: "Für Lehrkräfte & Schulen — Chromaticly",
      description: "Chromaticly über Apple School Manager auf Schul-iPads einsetzen.",
      eyebrow: "Musikschulen & Studios",
      h1: "Für Schul-iPads und Privatunterricht.",
      lead: "Strukturierte Grade-5-Übung zwischen den wöchentlichen Unterrichtsstunden—ohne manuelles Korrigieren.",
      cards: [
        { title: "Apple School Manager", body: "Einfache Volumenlizenzierung ohne Schüler-Konten." },
        { title: "UK- & US-Bezeichnungen", body: "Mit einem Tipp zwischen britischer und amerikanischer Terminologie wechseln." },
        { title: "75-Punkte-Probeprüfungen", body: "Realistische Zeitprüfungen für alle 7 Prüfungsbereiche." },
      ],
    },
    guide: {
      title: "ABRSM Grade 5 Prüfungsleitfaden | Chromaticly",
      description: "Alles zur ABRSM Grade 5 Online-Prüfung: 75 Punkte, 2 Stunden, Bewertungsgrenzen und 5-Fragen-Check.",
      eyebrow: "Prüfungsleitfaden",
      h1: "Leitfaden zur ABRSM Grade 5 Musiktheorie",
      lead: "Grade 5 ist Pflicht vor den praktischen Prüfungen 6–8. Hier findest du das 75-Punkte-Format und einen 5-Fragen-Test.",
      cta: "Gratis-Tools öffnen",
      stats: {
        totalMarks: "Gesamtpunktzahl",
        passLine: "Pass 50 • Merit 60 • Distinction 65",
        onlineExam: "Online-Prüfung",
        sevenSections: "7 objektive Bereiche",
        gateway: "Voraussetzung",
        gatewayNote: "Erforderlich vor praktischen Prüfungen Grades 6–8",
      },
    },
    support: {
      title: "Support — Chromaticly",
      description: "Hilfe zu Chromaticly, Familienfreigabe, Käufe wiederherstellen und Schulanfragen.",
      eyebrow: "Hilfe & Kontakt",
      h1: "Chromaticly Support",
      lead: "Fragen zur Familienfreigabe, zum Kauf oder zum Einsatz an Ihrer Schule?",
      contactTitle: "Kontakt",
      contactBody: "Schreiben Sie an support@chromaticly.com – wir antworten innerhalb eines Werktags.",
    },
  },

  es: {
    nav: {
      howItWorks: "Cómo funciona",
      grade5Guide: "Guía Grado 5",
      reference: "Referencia",
      pricing: "Precios",
      teachers: "Profesores",
      parentsSafety: "Familias",
      tools: "Herramientas",
      download: "Descargar iOS",
    },
    footer: {
      tagline: "Preparación clara y precisa para el examen ABRSM Grade 5 de Teoría Musical en iPhone y iPad.",
      product: "Producto",
      forFamilies: "Familias y Escuelas",
      legal: "Legal y Soporte",
      privacy: "Privacidad",
      cookies: "Cookies",
      support: "Soporte",
      disclaimer:
        "Herramienta independiente de preparación. Chromaticly no está afiliado ni respaldado por ABRSM. El temario sigue la estructura oficial del examen online ABRSM Grade 5 Music Theory.",
    },
    appStore: { small: "Descárgalo en el", big: "App Store" },
    home: {
      title: "Chromaticly — Aprueba ABRSM Grade 5 de Teoría Musical",
      description: "Preparación serena y precisa para ABRSM Grade 5 Music Theory en iPhone y iPad. Partituras nítidas, pistas guiadas y simulacros cronometrados de 75 puntos.",
      eyebrow: "App iOS • ABRSM Grade 5",
      h1: "Aprueba ABRSM Grade 5 de Teoría—con claridad, sin adivinar.",
      lead: "El Grado 5 de Teoría es obligatorio para acceder a los exámenes prácticos de Grados 6 a 8. Chromaticly sustituye los PDF apretados por notación a pantalla completa, pistas guiadas y repaso inteligente en iPhone y iPad.",
      ctaGuide: "Leer la guía de Grado 5",
      demoTag: "Pregunta interactiva",
      demoMeta: "ABRSM Grade 5 • Transposición",
      demoQuestion: "En una partitura para Clarinete en Si♭, ¿qué nota real suena al leer un Do5 escrito?",
      demoStaveLabel: "Clarinete en Si♭ (escrito)",
      demoNoteLabel: "● Do5 escrito",
      demoChoices: [
        { label: "Si♭4 (una 2.ª mayor más grave)", correct: true },
        { label: "Re5 (una 2.ª mayor más aguda)", correct: false, hint: "El clarinete en Si♭ suena MÁS GRAVE de lo escrito: un Do escrito suena Si♭ real." },
        { label: "Do5 (altura real)", correct: false, hint: "Solo los instrumentos no transpositores como la flauta o el oboe suenan en tono real." },
      ],
      valueH2: "Dominio diario estructurado—por menos de una sola clase particular",
      valueLead: "Una clase particular cuesta de media 40 £/h en Reino Unido y los cuadernos impresos 37,90 £. Chromaticly ofrece práctica diaria guiada por un pago único familiar de 24,99 £.",
      cards: [
        { title: "Formato oficial de 75 puntos", body: "Alineado con las 7 secciones del examen online ABRSM Grade 5 (Pass 50, Merit 60, Distinction 65)." },
        { title: "24,99 £ Acceso Familiar", body: "Pago único con En familia de Apple incluido—sin suscripción mensual para Grado 5." },
        { title: "Cero anuncios. Cero rastreo.", body: "Clasificación 4+ en App Store y diseñado para estudiar sin distracciones." },
      ],
      pillarsH2: "Tres pilares con rigor de conservatorio",
      pillars: [
        { badge: "Reglas exactas de teoría", title: "Corrección 100 % objetiva", body: "Cada armadura, cadencia, intervalo y transposición se verifica con reglas musicales exactas." },
        { badge: "Repaso espaciado", title: "Sesiones cortas de 5–10 minutos", body: "La programación adaptativa recupera intervalos, claves y términos justo antes de que se olviden." },
        { badge: "Pistas en el dispositivo", title: "Ayuda guiada en lugar de cruces rojas", body: "Si el alumno falla, Chromaticly resalta el compás exacto en el pentagrama y le guía hacia la regla." },
      ],
      bottomH2: "Empieza con 10 preguntas gratis al día—sin cuenta",
      bottomBody: "Disponible en iPhone y iPad. Cambia al instante entre terminología británica y americana.",
      bottomCta: "Hacer el test de 5 preguntas",
    },
    pricing: {
      title: "Precios — Chromaticly | Gratis, Sprint de Examen y Pase Vitalicio",
      description: "Empieza gratis con 10 preguntas al día. Desbloquea Grado 5 para siempre por 24,99 £ con En familia de Apple.",
      eyebrow: "Precios transparentes",
      h1: "Sin suscripciones sorpresa para Grado 5.",
      lead: "Menos que una sola clase particular. Desbloquea Grado 5 una vez y compártelo con tu familia en Apple.",
      freeTitle: "Inicio Gratuito",
      freePrice: "0 £",
      freeSub: "Sin tarjeta ni registro.",
      freeItems: ["10 preguntas diarias", "Notación nítida y reproducción de audio", "1 simulacro cronometrado de 75 puntos", "Selector de terminología UK / US"],
      sprintTitle: "Sprint de Examen (3 meses)",
      sprintPrice: "14,99 £",
      sprintSub: "Pase único de 3 meses para tu fecha de examen.",
      sprintItems: ["Práctica ilimitada en las 7 secciones", "Simulacros ilimitados de 75 puntos", "Calendario inteligente de repaso", "Todas las pistas guiadas"],
      lifeBadge: "Mejor valor • En familia",
      lifeTitle: "Pase Vitalicio Grado 5",
      lifePrice: "24,99 £",
      lifeSub: "Pago único. Compártelo con hasta 5 familiares.",
      lifeItems: ["Todo el contenido del Sprint, para siempre", "En familia de Apple incluido", "Funciona sin conexión a internet", "Cero anuncios, cero rastreo, cero renovaciones"],
      soonTitle: "Próximamente: Armonía Grados 6–8 para iPad",
      soonBody: "Tras aprobar Grado 5, un complemento opcional para Grados 6–8 (5,99 £/mes o 39,99 £/año) ayudará con armonía a 4 voces, bajo cifrado y análisis en iPad.",
    },
    howItWorks: {
      title: "Cómo funciona — Chromaticly",
      description: "Descubre cómo Chromaticly combina notación clara, repaso inteligente y pistas guiadas.",
      eyebrow: "Pedagogía",
      h1: "Diseñado para entender la teoría musical.",
      lead: "Los cuadernos en papel tardan semanas en corregirse. Chromaticly da respuesta inmediata compás a compás.",
      steps: [
        { badge: "1. Leer y Escuchar", title: "Notación nítida con audio", body: "Cada pregunta muestra partitura limpia con reproducción instantánea." },
        { badge: "2. Pistas guiadas", title: "Sin callejones sin salida", body: "Resalta la nota exacta y guía al estudiante hasta comprender la regla." },
        { badge: "3. Repaso inteligente", title: "5–10 minutos al día", body: "Refuerza armaduras, clave de Do y términos italianos, alemanes y franceses." },
      ],
      syllabusH2: "Las 7 secciones del examen de 75 puntos",
      syllabusLead: "Ritmo, Altura, Tonalidades y Escalas, Intervalos, Acordes, Términos y Signos, y Música en contexto.",
    },
    tools: {
      title: "Herramientas Gratis de Teoría Musical — Armaduras, Transposición, UCAS y Glosario | Chromaticly",
      description: "Calculadoras gratuitas de armaduras, transposición de clarinete/trompa/trompeta, puntos UCAS y glosario completo ABRSM.",
      eyebrow: "Herramientas gratuitas",
      h1: "Herramientas y Calculadoras de Teoría",
      lead: "Utilidades instantáneas para alumnos, padres y profesores: armaduras, transposición, puntos UCAS y glosario completo.",
      jumpKeySig: "Armaduras",
      jumpTranspose: "Transposición",
      jumpUcas: "Puntos UCAS",
      jumpGlossary: "Glosario",
      glossaryH2: "Glosario ABRSM de términos, signos y figuras",
      glossaryLead: "Busca entre 139 términos italianos, alemanes y franceses, signos musicales y nombres de figuras UK/US.",
      filterAll: "Todos",
      filterNote: "Figuras",
      filterItalian: "Italiano",
      filterGerman: "Alemán",
      filterFrench: "Francés",
      filterSign: "Signos",
      searchPlaceholder: "Filtrar por término o significado (ej. crotchet, morendo, langsam, vite)...",
    },
    parents: {
      title: "Familias y Seguridad — Chromaticly | Edad 4+, Cero rastreo",
      description: "Pensado para familias y jóvenes músicos: sin anuncios, sin rastreo y sin registro obligatorio.",
      eyebrow: "Familias y Seguridad",
      h1: "Práctica tranquila—sin anuncios ni rastreo.",
      lead: "Chromaticly protege a los estudiantes jóvenes: sin redes sociales, sin publicidad de terceros y sin registro.",
      cards: [
        { title: "Sin crear cuenta", body: "Empieza al instante sin introducir correo, nombre ni edad." },
        { title: "Cero rastreo", body: "Sin IDFA ni perfiles publicitarios." },
        { title: "En familia de Apple", body: "Compra una vez por 24,99 £ y compártelo con hasta 5 familiares." },
        { title: "Estudio sin conexión", body: "Practica en cualquier lugar sin depender de Wi-Fi." },
      ],
    },
    teachers: {
      title: "Profesores y Escuelas — Chromaticly",
      description: "Despliega Chromaticly en conservatorios y aulas con Apple School Manager.",
      eyebrow: "Escuelas y Profesores",
      h1: "Pensado para aulas con iPad y estudios privados.",
      lead: "Asigna práctica diaria de Grado 5 entre clases sin corregir cuadernos a mano.",
      cards: [
        { title: "Apple School Manager", body: "Licencias por volumen sin cuentas individuales de alumnos." },
        { title: "Terminología UK y US", body: "Cambia entre nomenclatura británica y americana en un toque." },
        { title: "Simulacros de 75 puntos", body: "Pruebas cronometradas idénticas al examen online." },
      ],
    },
    guide: {
      title: "Guía del examen ABRSM Grade 5 | Chromaticly",
      description: "Todo sobre el examen online ABRSM Grade 5: 75 puntos, 2 horas, notas de corte y test de 5 preguntas.",
      eyebrow: "Guía de examen",
      h1: "Guía para familias y alumnos: ABRSM Grade 5",
      lead: "El Grado 5 es obligatorio para los exámenes prácticos 6–8. Consulta el formato de 75 puntos y haz la prueba rápida.",
      cta: "Abrir herramientas gratis",
      stats: {
        totalMarks: "Puntuación total",
        passLine: "Pass 50 • Merit 60 • Distinction 65",
        onlineExam: "Examen online",
        sevenSections: "7 secciones objetivas",
        gateway: "Requisito previo",
        gatewayNote: "Necesario antes de los grados prácticos 6–8",
      },
    },
    support: {
      title: "Soporte — Chromaticly",
      description: "Ayuda con Chromaticly en iPhone y iPad, En familia y centros educativos.",
      eyebrow: "Ayuda y Contacto",
      h1: "Soporte de Chromaticly",
      lead: "¿Necesitas ayuda con En familia, restaurar una compra o licencias escolares?",
      contactTitle: "Contacto",
      contactBody: "Escríbenos a support@chromaticly.com y responderemos en un día laborable.",
    },
  },

  ja: {
    nav: {
      howItWorks: "学習の流れ",
      grade5Guide: "Grade 5 ガイド",
      reference: "リファレンス",
      pricing: "料金",
      teachers: "指導者・学校",
      parentsSafety: "保護者と安全性",
      tools: "無料ツール",
      download: "iOSを入手",
    },
    footer: {
      tagline: "iPhone・iPadで学ぶ、明快で正確なABRSM Grade 5 音楽理論対策アプリ。",
      product: "製品",
      forFamilies: "ご家庭・学校向け",
      legal: "規約・サポート",
      privacy: "プライバシー",
      cookies: "Cookie",
      support: "サポート",
      disclaimer:
        "独立した学習支援アプリです。ChromaticlyはABRSMの公式提携・推奨アプリではありません。出題内容はABRSM Grade 5オンライン音楽理論試験の公式要項に沿っています。",
    },
    appStore: { small: "App Storeから", big: "ダウンロード" },
    home: {
      title: "Chromaticly — ABRSM Grade 5 音楽理論を確実に合格へ",
      description: "iPhone・iPad向けのABRSM Grade 5音楽理論対策アプリ。高精細な楽譜表示、段階的ヒント、間隔反復、75点満点の模擬試験を搭載。",
      eyebrow: "iOSアプリ • ABRSM Grade 5",
      h1: "ABRSM Grade 5 音楽理論を、勘ではなく確かな理解で合格へ。",
      lead: "Grade 5の理論合格は、実技Grade 6〜8受験の必須条件です。Chromaticlyは小さなPDFや直前の詰め込み学習に代わり、見やすい楽譜・やさしいヒント・最適な復習スケジュールをiPhoneとiPadでお届けします。",
      ctaGuide: "Grade 5 ガイドを見る",
      demoTag: "体験問題",
      demoMeta: "ABRSM Grade 5 • 移調楽器",
      demoQuestion: "B♭管クラリネットの楽譜で「記譜音 C5」を演奏したとき、実際に鳴る音（実音）はどれですか？",
      demoStaveLabel: "B♭管クラリネット（記譜音）",
      demoNoteLabel: "● 記譜音 C5",
      demoChoices: [
        { label: "B♭4（長2度低い音）", correct: true },
        { label: "D5（長2度高い音）", correct: false, hint: "B♭管クラリネットは記譜より低く鳴ります。記譜のCを吹くと実音B♭が鳴ります。" },
        { label: "C5（実音と同じ）", correct: false, hint: "記譜通りに鳴るのはフルートやオーボエなどの非移調楽器です。" },
      ],
      valueH2: "個人レッスン1回分未満の価格で、毎日の体系的な習熟を",
      valueLead: "英国の音楽理論個人レッスンは平均£40/時間、紙の問題集セットは£37.90かかります。Chromaticlyなら£24.99の買い切り（ファミリー共有対応）で毎日じっくり学べます。",
      cards: [
        { title: "75点満点の公式形式", body: "ABRSM Grade 5オンライン試験の全7セクションに対応（合格50 / 優良60 / 優秀65）。" },
        { title: "£24.99 ファミリー共有", body: "Grade 5は月額サブスク不要の買い切り。Appleファミリー共有で家族みんなで使えます。" },
        { title: "広告なし・追跡なし", body: "App Store 4+対象。お子さまが集中できるよう広告や行動追跡を一切排除しました。" },
      ],
      pillarsH2: "音楽院水準の正確さを支える3つの柱",
      pillars: [
        { badge: "厳密な音楽理論ルール", title: "100%客観的な正誤判定", body: "調号・終止形・音程・移調のすべてを正確な音楽理論ルールで判定します。" },
        { badge: "スマート復習設計", title: "1日5〜10分の定着学習", body: "忘れやすい調号やハ音記号、イタリア語・ドイツ語・フランス語標語を最適なタイミングで再出題。" },
        { badge: "やさしいガイドヒント", title: "赤いバツではなく理解への導き", body: "間違えた箇所は五線譜上の該当小節をハイライトし、ルールを思い出せるヒントを表示します。" },
      ],
      bottomH2: "まずは1日10問無料・アカウント登録不要でスタート",
      bottomBody: "iPhone・iPad対応。英国式（Crotchet）と米国式（Quarter note）の用語をワンタップで切り替えられます。",
      bottomCta: "5問の理解度チェックを試す",
    },
    pricing: {
      title: "料金 — Chromaticly | 無料プラン・試験スプリント・買い切り£24.99",
      description: "1日10問まで無料。Grade 5全範囲を£24.99の買い切り（ファミリー共有対応）で永久アンロック。",
      eyebrow: "明朗な料金体系",
      h1: "Grade 5に予期せぬ月額課金はありません。",
      lead: "個人レッスン1回分より手頃な価格。一度購入すればAppleファミリー共有でご家族と共有できます。",
      freeTitle: "無料スターター",
      freePrice: "£0",
      freeSub: "クレジットカード・登録不要。",
      freeItems: ["1日10問の練習問題", "高精細な楽譜と音声再生", "75点満点の模擬試験1回分", "英国式 / 米国式 用語切り替え"],
      sprintTitle: "3か月 試験スプリント",
      sprintPrice: "£14.99",
      sprintSub: "試験直前向けの3か月限定パス。",
      sprintItems: ["全7セクション無制限演習", "75点満点の模擬試験が無制限", "自動復習スケジュール", "すべての段階的ヒント"],
      lifeBadge: "一番人気 • ファミリー共有",
      lifeTitle: "Grade 5 永久パス",
      lifePrice: "£24.99",
      lifeSub: "1回の買い切り。最大5人の家族と共有可能。",
      lifeItems: ["スプリントの全機能を永久に利用可能", "Appleファミリー共有を追加料金なしで利用", "Wi-Fiなしのオフライン学習に対応", "広告なし・追跡なし・自動更新なし"],
      soonTitle: "近日公開：iPad向け Grade 6–8 和声スタジオ",
      soonBody: "Grade 5合格後は、任意のGrades 6–8アドオン（£5.99/月または£39.99/年）で4声体和声・数字付き低音・スコア分析をiPadで学べます。",
    },
    howItWorks: {
      title: "学習の流れ — Chromaticly",
      description: "美しい楽譜描写、スマート復習、ガイドヒントでGrade 5を確実に身につける仕組み。",
      eyebrow: "学習メソッド",
      h1: "音楽理論が本当に身につく設計。",
      lead: "紙の問題集は添削まで何週間もかかります。Chromaticlyは小節ごとに即座にやさしい解説を届けます。",
      steps: [
        { badge: "1. 見て聴く", title: "印刷品質の楽譜と音声再生", body: "すべての問題で鮮明な楽譜とワンタップ再生を利用でき、視覚と聴覚を結びつけます。" },
        { badge: "2. 段階的ヒント", title: "間違いからルールを学ぶ", body: "該当する音符や小節を強調し、正しい理論へ導くヒントを表示します。" },
        { badge: "3. 効率的な復習", title: "1日5〜10分で定着", body: "苦手な調号、テノール記号、音楽用語を忘却曲線に合わせて復習します。" },
      ],
      syllabusH2: "75点満点オンライン試験の全7分野",
      syllabusLead: "リズム、音高、調と音階、音程、和音、用語と記号、楽曲読解を公式形式で演習。",
    },
    tools: {
      title: "無料音楽理論ツール — 調号・移調計算・UCAS・用語集 | Chromaticly",
      description: "調号＆平行短調ファインダー、クラリネット/ホルン移調計算機、UCASポイント計算機、ABRSM Grade 1–5用語集を無料で利用できます。",
      eyebrow: "無料ツール集",
      h1: "無料 音楽理論ツール＆計算機",
      lead: "生徒・保護者・先生のためのブラウザツール：調号検索、移調計算、UCASポイント、Grade 1–5全用語集。",
      jumpKeySig: "調号検索",
      jumpTranspose: "移調計算",
      jumpUcas: "UCAS計算",
      jumpGlossary: "用語集",
      glossaryH2: "ABRSM 音楽用語・記号・音価用語集",
      glossaryLead: "公式Grade 1〜5のイタリア語・ドイツ語・フランス語標語、音楽記号、英国/米国音価139項目を瞬時に検索。",
      filterAll: "すべて",
      filterNote: "音価",
      filterItalian: "イタリア語",
      filterGerman: "ドイツ語",
      filterFrench: "フランス語",
      filterSign: "記号",
      searchPlaceholder: "用語や意味で検索（例: crotchet, morendo, langsam, vite）...",
    },
    parents: {
      title: "保護者と安全性 — Chromaticly | 対象4歳以上・追跡なし",
      description: "ご家族と若い音楽家のために設計。広告なし、行動追跡なし、アカウント登録不要。",
      eyebrow: "保護者・お子さまの安全",
      h1: "広告も追跡もない、落ち着いた学習環境。",
      lead: "Chromaticlyは若い学習者の安全を第一に設計されています。SNS機能、広告ネットワーク、必須の会員登録はありません。",
      cards: [
        { title: "アカウント登録不要", body: "メールアドレスや氏名、生年月日を入力せずにすぐ練習を始められます。" },
        { title: "第三者トラッキングなし", body: "IDFAや行動広告プロファイリングを一切行いません。" },
        { title: "Appleファミリー共有", body: "£24.99の買い切りパスを最大5人のご家族で共有できます。" },
        { title: "オフライン学習対応", body: "通学中やレッスン待ち時間にもWi-Fi不要で練習できます。" },
      ],
    },
    teachers: {
      title: "指導者・学校向け — Chromaticly",
      description: "Apple School Manager対応。学校iPadや個人教室でのGrade 5理論対策に。",
      eyebrow: "学校・音楽教室向け",
      h1: "学校のiPadや個人レッスン教室に最適。",
      lead: "実技レッスンの合間にGrade 5の体系的な復習を割り当てられ、手作業の丸付け負担をなくします。",
      cards: [
        { title: "Apple School Manager対応", body: "管理対象iPadへの一括配布が可能で、生徒アカウント作成は不要です。" },
        { title: "英国式・米国式対応", body: "ワンタップでUK表記とUS表記を切り替えられます。" },
        { title: "75点満点の模擬試験", body: "本番と同じ7セクションの時間制限付き模擬試験を備えています。" },
      ],
    },
    guide: {
      title: "ABRSM Grade 5 音楽理論試験ガイド | Chromaticly",
      description: "ABRSM Grade 5オンライン試験の概要（75点満点、2時間、合格ライン）と5問の実力チェック。",
      eyebrow: "試験ガイド",
      h1: "ABRSM Grade 5 音楽理論 受験ガイド",
      lead: "Grade 5理論は実技Grade 6〜8受験の前提条件です。75点満点の構成と5問のチェックテストを確認しましょう。",
      cta: "無料ツールを開く",
      stats: {
        totalMarks: "満点",
        passLine: "合格 50 • 優良 60 • 優秀 65",
        onlineExam: "オンライン試験",
        sevenSections: "7つの選択式セクション",
        gateway: "必須ステップ",
        gatewayNote: "実技Grade 6〜8受験の前提条件",
      },
    },
    support: {
      title: "サポート — Chromaticly",
      description: "iPhone/iPad版Chromaticly、ファミリー共有、購入復元、学校導入のお問い合わせ。",
      eyebrow: "ヘルプ＆お問い合わせ",
      h1: "Chromaticly サポート",
      lead: "ファミリー共有、購入の復元、学校での導入についてお困りですか？",
      contactTitle: "お問い合わせ",
      contactBody: "support@chromaticly.com までメールをお送りください。1営業日以内にご返信いたします。",
    },
  },
};
