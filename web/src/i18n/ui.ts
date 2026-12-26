export type Locale = "en" | "fr" | "de" | "es" | "ja";

export const NON_DEFAULT_LOCALES: Exclude<Locale, "en">[] = ["fr", "de", "es", "ja"];
export const APP_STORE_ID = "6789273733";
export const APP_STORE_URL = "https://apps.apple.com/app/chromaticly-music-theory/id6789273733";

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

export interface HeroQuestionItem {
  id: "chord-ic" | "clarinet-bb" | "alto-clef" | "meter-54";
  meta: string;
  question: string;
  staveLabel: string;
  hearLabel: string;
  choices: [
    { label: string; sub: string; correct: boolean; feedback: string },
    { label: string; sub: string; correct: boolean; feedback: string },
    { label: string; sub: string; correct: boolean; feedback: string },
  ];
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
    menu: string;
    langAria: string;
  };
  footer: {
    tagline: string;
    product: string;
    refLib: string;
    refLinks: { keys: string; intervals: string; terms: string; syllabuses: string };
    forFamilies: string;
    legal: string;
    privacy: string;
    cookies: string;
    support: string;
    disclaimer: string;
  };
  appStore: { small: string; big: string };
  qrModal: {
    trigger: string;
    title: string;
    subtitle: string;
    copyBtn: string;
    copied: string;
    openAppStore: string;
    closeAria: string;
    qrAlt: string;
  };
  stickyCta: {
    title: string;
    sub: string;
    button: string;
    dismissAria: string;
  };
  home: {
    title: string;
    description: string;
    eyebrow: string;
    h1: string;
    lead: string;
    ctaCheck: string;
    trustItems: [string, string, string];
    demoTag: string;
    demoNext: string;
    demoCounterPrefix: string;
    demoHintPrefix: string;
    demoSuccessPrefix: string;
    demoUnlockCta: string;
    demoSoundHint: string;
    heroQuestions: HeroQuestionItem[];
    proofEyebrow: string;
    proofH2: string;
    proofLead: string;
    proofCards: [
      { title: string; body: string; alt: string; file: string },
      { title: string; body: string; alt: string; file: string },
      { title: string; body: string; alt: string; file: string },
    ];
    valueEyebrow: string;
    valueH2: string;
    valueLead: string;
    compareRows: [
      { label: string; price: string; note: string; featured?: boolean },
      { label: string; price: string; note: string; featured?: boolean },
      { label: string; price: string; note: string; featured?: boolean },
    ];
    cards: [
      { stat: string; title: string; body: string },
      { stat: string; title: string; body: string },
      { stat: string; title: string; body: string },
    ];
    syllabusEyebrow: string;
    syllabusH2: string;
    syllabusLead: string;
    syllabusRefCta: string;
    marksUnit: string;
    examSections: [
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
      { href: string; icon: string; tone: string; title: string; marks: number; pct: number; body: string },
    ];
    diagEyebrow: string;
    diagH2: string;
    diagLead: string;
    diagBeforeTag: string;
    diagBeforeTitle: string;
    diagBeforeBody: string;
    diagBeforePrompt: string;
    diagBeforeWrong: string;
    diagAfterTag: string;
    diagAfterTitle: string;
    diagAfterBody: string;
    diagAfterHint: string;
    diagAfterAction: string;
    labsEyebrow: string;
    labsH2: string;
    labsLead: string;
    labs: [
      { icon: string; title: string; body: string; href: string; cta: string },
      { icon: string; title: string; body: string; href: string; cta: string },
      { icon: string; title: string; body: string; href: string; cta: string },
      { icon: string; title: string; body: string; href: string; cta: string },
    ];
    personaEyebrow: string;
    personaH2: string;
    personas: [
      { badge: string; tone: string; title: string; body: string; href: string; cta: string },
      { badge: string; tone: string; title: string; body: string; href: string; cta: string },
      { badge: string; tone: string; title: string; body: string; href: string; cta: string },
    ];
    calmEyebrow: string;
    calmH2: string;
    calmLead: string;
    calmItems: [
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
    ];
    faqEyebrow: string;
    faqH2: string;
    faq: [
      { q: string; a: string },
      { q: string; a: string },
      { q: string; a: string },
      { q: string; a: string },
      { q: string; a: string },
    ];
    bottomH2: string;
    bottomBody: string;
    bottomSecondary: string;
    // Legacy keys kept for backward compatibility
    ctaGuide: string;
    demoMeta: string;
    demoQuestion: string;
    demoStaveLabel: string;
    demoNoteLabel: string;
    demoChoices: [
      { label: string; correct: boolean; hint?: string },
      { label: string; correct: boolean; hint?: string },
      { label: string; correct: boolean; hint?: string },
    ];
    pillarsH2: string;
    pillars: [
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
    ];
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
    ctaPrimary: string;
    ctaSecondary: string;
    steps: [
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
      { badge: string; title: string; body: string },
    ];
    statsRow: [
      { value: string; label: string },
      { value: string; label: string },
      { value: string; label: string },
      { value: string; label: string },
    ];
    reassureEyebrow: string;
    reassureH2: string;
    reassureBody: string;
    syllabusH2: string;
    syllabusLead: string;
    pathEyebrow: string;
    pathH2: string;
    pathLead: string;
    pathSteps: [
      { grade: string; title: string; count: string },
      { grade: string; title: string; count: string },
      { grade: string; title: string; count: string },
    ];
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
    keySigEyebrow: string;
    keySigH2: string;
    keySigLead: string;
    keySigRefLink: string;
    keySigSelectLabel: string;
    keySigMajorLabel: string;
    keySigMinorLabel: string;
    keySigAccLabel: string;
    keySigTipLabel: string;
    hearTriad: string;
    trEyebrow: string;
    trH2: string;
    trLead: string;
    trRefLink: string;
    trInstLabel: string;
    trDirLabel: string;
    trNoteLabel: string;
    trResultLabel: string;
    trToSounding: string;
    trToWritten: string;
    hearInterval: string;
    ucasEyebrow: string;
    ucasH2: string;
    ucasLead: string;
    ucasPGrade: string;
    ucasPResult: string;
    ucasTGrade: string;
    ucasTResult: string;
    ucasPPts: string;
    ucasTPts: string;
    ucasTotal: string;
    ucasNone: string;
    glossaryH2: string;
    glossaryLead: string;
    glossaryRefLink: string;
    glossaryCol1: string;
    glossaryCol2: string;
    glossaryCol3: string;
    filterAll: string;
    filterNote: string;
    filterItalian: string;
    filterGerman: string;
    filterFrench: string;
    filterSign: string;
    searchPlaceholder: string;
    ctaH2: string;
    ctaBody: string;
    ctaCheck: string;
    ctaPricing: string;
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
      download: "Get on iOS",
      menu: "Menu",
      langAria: "Language",
    },
    footer: {
      tagline: "Calm, accurate Grades 1–5 Music Theory preparation for iPhone and iPad.",
      product: "Product",
      refLib: "Reference Library",
      refLinks: { keys: "Key Signatures", intervals: "Intervals Chart", terms: "Terms & Signs", syllabuses: "Grades 1–5 Syllabuses" },
      forFamilies: "For Families & Schools",
      legal: "Legal & Support",
      privacy: "Privacy Policy",
      cookies: "Cookie Policy",
      support: "Support",
      disclaimer:
        "Independent preparation tool aligned to the ABRSM Grade 1–5 Music Theory syllabus. Chromaticly is not affiliated with, endorsed by, or sponsored by the Associated Board of the Royal Schools of Music (ABRSM). All questions are original and musical excerpts use public-domain classical repertoire.",
    },
    appStore: { small: "Download on the", big: "App Store" },
    qrModal: {
      trigger: "Scan QR for iPhone & iPad",
      title: "Open Chromaticly on iPhone or iPad",
      subtitle: "Point your iPhone or iPad camera at this code to open the App Store listing and start your free daily session.",
      copyBtn: "Copy App Store link",
      copied: "Link copied!",
      openAppStore: "Open in App Store",
      closeAria: "Close QR code dialog",
      qrAlt: "QR code linking to Chromaticly on the App Store",
    },
    stickyCta: {
      title: "Chromaticly",
      sub: "Free daily session · Rated 4+",
      button: "Get iOS App",
      dismissAria: "Dismiss download bar",
    },
    home: {
      title: "Chromaticly — ABRSM Grade 1–5 Music Theory for iPhone & iPad",
      description:
        "Master Grades 1–5 Music Theory aligned to the ABRSM syllabus. Real engraved notation with piano playback, guided Socratic hints, adaptive memory scheduling, and timed 75-mark mock papers.",
      eyebrow: "Grades 1–5 Music Theory • iPhone & iPad • Rated 4+",
      h1: "Master Grades 1–5 Music Theory. Walk into your exam calm and ready.",
      lead: "Grade 5 Theory is the mandatory gateway to Grades 6–8 practical exams. Chromaticly pairs crisp conservatory engraving, instant audio playback, guided hints, and adaptive memory scheduling—with zero ads and no monthly subscription trap.",
      ctaCheck: "Take 5-Question Check",
      trustItems: ["1 free daily session", "£24.99 once • Family Sharing", "Zero ads · Zero tracking"],
      demoTag: "Try 1 question & hear it",
      demoNext: "Next question →",
      demoCounterPrefix: "Q",
      demoHintPrefix: "Guided hint:",
      demoSuccessPrefix: "Mastered:",
      demoUnlockCta: "Liked that? Start 1 free daily 8-question session on iPhone & iPad →",
      demoSoundHint: "Tap Hear to play piano sound",
      heroQuestions: [
        {
          id: "chord-ic",
          meta: "Chords & Cadences • Grade 5",
          question: "In F major, which chord and inversion is engraved on the stave?",
          staveLabel: "F major · Treble clef",
          hearLabel: "Hear chord",
          choices: [
            { label: "Ia", sub: "Root position (F in bass)", correct: false, feedback: "Look at the lowest note on the ledger line below the stave: it is C, not F. Because the 5th is in the bass, this is a 2nd inversion chord." },
            { label: "Ib", sub: "1st inversion (A in bass)", correct: false, feedback: "A 1st inversion puts the 3rd (A) in the bass. Here the lowest note sits on the ledger line below the stave—middle C." },
            { label: "Ic", sub: "2nd inversion (C in bass)", correct: true, feedback: "Stacked in 3rds, C–F–A has F as its root (chord I in F major). The lowest note is C (the 5th), making it Ic." },
          ],
        },
        {
          id: "clarinet-bb",
          meta: "Transposition • Grade 5",
          question: "A Clarinet in B♭ reads this written C5. Which concert pitch sounds?",
          staveLabel: "Clarinet in B♭ · Written",
          hearLabel: "Hear C5 → B♭4",
          choices: [
            { label: "B♭4", sub: "Major 2nd lower", correct: true, feedback: "Clarinet in B♭ sounds a major 2nd lower than written—so reading written C5 produces concert B♭4." },
            { label: "D5", sub: "Major 2nd higher", correct: false, feedback: "Clarinet in B♭ sounds LOWER than written, never higher. Count down a whole tone from C5 to find the sounding pitch." },
            { label: "C5", sub: "Concert pitch", correct: false, feedback: "Only non-transposing instruments (flute, oboe, violin) sound at concert pitch. A B♭ instrument transposes down a major 2nd." },
          ],
        },
        {
          id: "alto-clef",
          meta: "C Clefs • Grade 5",
          question: "In alto clef (viola), which note sits on the middle line?",
          staveLabel: "Alto clef · Line 3",
          hearLabel: "Hear note",
          choices: [
            { label: "B4", sub: "As in treble clef", correct: false, feedback: "The two curves of the alto clef meet right around the middle line to mark Middle C—not treble clef B4." },
            { label: "C4", sub: "Middle C", correct: true, feedback: "The centre of the alto clef points directly to line 3, fixing it as Middle C (C4)." },
            { label: "D3", sub: "As in bass clef", correct: false, feedback: "In bass clef the middle line is D3, but the alto C clef centres on Middle C (C4)." },
          ],
        },
        {
          id: "meter-54",
          meta: "Irregular Metres • Grade 5",
          question: "How is this 5/4 bar classified in Grade 5 Theory?",
          staveLabel: "5/4 · Irregular pulse",
          hearLabel: "Hear 3+2 pulse",
          choices: [
            { label: "Simple quintuple", sub: "5 crotchet beats per bar", correct: true, feedback: "5/4 contains five undotted crotchet (quarter-note) beats per bar—making it simple quintuple time." },
            { label: "Compound duple", sub: "2 dotted beats per bar", correct: false, feedback: "Compound duple time (like 6/8) groups beats into twos of three quavers. Count the five crotchets highlighted in the bar." },
            { label: "Simple quadruple", sub: "4 crotchet beats per bar", correct: false, feedback: "Quadruple time (4/4) has four beats per bar. This time signature indicates five beats per bar—quintuple time." },
          ],
        },
      ],
      proofEyebrow: "Inside the app",
      proofH2: "Every screen built around real engraved scores",
      proofLead: "No cramped PDFs or cartoon noise. See your projected exam score out of 75, practise authentic multi-clef notation, and review full timed mock papers.",
      proofCards: [
        {
          file: "01-today",
          title: "Live /75 Readiness Dial",
          body: "Know your projected mark across all 7 syllabus sections—Pass 50, Merit 60, Distinction 65.",
          alt: "Chromaticly Today screen showing 63/75 Merit readiness dial and 7 syllabus sections",
        },
        {
          file: "02-chords",
          title: "Guided Diagnostic Hints",
          body: "A Warm Amber stave ring highlights the exact chord or note while teaching hints explain why.",
          alt: "Chromaticly chord practice screen with amber highlight ring and Hear button",
        },
        {
          file: "04-mocks",
          title: "20-Min & Full 75-Mark Mocks",
          body: "Build calm exam stamina with realistic timing, trend bars, and missed-question review.",
          alt: "Chromaticly timed mock papers screen showing 50/60/65 exam grade ruler",
        },
      ],
      valueEyebrow: "Honest pricing • No subscription trap",
      valueH2: "Less than one private theory lesson",
      valueLead: "Grade 5 doesn’t need another recurring monthly fee. Pay once, share across your household with Apple Family Sharing (up to 6 members), and keep practicing through exam day.",
      compareRows: [
        { label: "Private theory tuition (UK avg.)", price: "£40 / hr", note: "£55+/hr in London · ongoing cost per lesson" },
        { label: "Single-grade workbook bundle", price: "£37.90", note: "Paper only · no audio · manual marking" },
        { label: "Chromaticly Grades 1–5 Lifetime", price: "£24.99 once", note: "All 58 guides · 75-mark mocks · Family Sharing", featured: true },
      ],
      cards: [
        { stat: "Grades 1–5", title: "58 Study Guides & Exam Tips", body: "30 Grade 5 guides plus 28 cumulative Grades 1–4 foundations so gaps never hold you back." },
        { stat: "10 Min/Day", title: "Adaptive Memory Scheduling", body: "Short, calm sessions surface weak clefs, keys, and terms right before they fade from memory." },
        { stat: "£24.99", title: "One-Time Family Unlock", body: "No recurring subscription for Grades 1–5. Share with up to 6 family members on iPhone and iPad." },
      ],
      syllabusEyebrow: "75-Mark Exam Blueprint",
      syllabusH2: "Every section of the Grade 5 Online paper",
      syllabusLead: "Aligned to the official 2-hour objective exam format—Pass 50 (67%), Merit 60 (80%), Distinction 65 (87%). Tap any section for its free study guide.",
      syllabusRefCta: "Explore full Grades 1–5 Reference Library →",
      marksUnit: "marks",
      examSections: [
        { href: "/reference/key-signatures", icon: "♯", tone: "", title: "Keys & Scales", marks: 15, pct: 100, body: "All major and minor keys up to 6 sharps/flats, harmonic and melodic minors, chromatic scales, and technical degree names." },
        { href: "/reference/time-signatures-and-rhythm", icon: "♩", tone: "sage", title: "Rhythm", marks: 10, pct: 66.7, body: "Irregular time signatures (5/4, 7/8), compound grouping, triplets, duplets, and rests." },
        { href: "/reference/clefs-treble-bass-alto-tenor", icon: "𝄡", tone: "", title: "Pitch & Transposition", marks: 10, pct: 66.7, body: "Alto and tenor C clefs, ledger lines, enharmonics, and Clarinet, Horn, and Trumpet transposition." },
        { href: "/reference/intervals-simple-and-compound", icon: "↕", tone: "amber", title: "Intervals", marks: 10, pct: 66.7, body: "Simple and compound intervals (major, minor, perfect, augmented, diminished) across all clefs." },
        { href: "/reference/chords-inversions-and-cadences", icon: "I", tone: "sage", title: "Chords & Cadences", marks: 10, pct: 66.7, body: "Tonic, subdominant, dominant, and supertonic triads in root, 1st, and 2nd inversions (Ic–V–I)." },
        { href: "/reference/italian-french-german-terms", icon: "tr", tone: "amber", title: "Terms & Signs", marks: 10, pct: 66.7, body: "Italian, German, and French performance directions, ornaments, and orchestral instruments." },
        { href: "/reference/grade-5-syllabus", icon: "𝄞", tone: "", title: "Music in Context", marks: 10, pct: 66.7, body: "Reading a real score excerpt to identify key, transposition, dynamics, and cadences in context." },
      ],
      diagEyebrow: "Why mistakes finally click",
      diagH2: "Guided hints instead of dead-end red crosses",
      diagLead: "Workbooks and generic quiz apps mark you wrong and move on. Our deterministic notation engine isolates the exact note, interval, or inversion and coaches you toward the rule.",
      diagBeforeTag: "Typical workbook or quiz",
      diagBeforeTitle: "“Wrong — try again.”",
      diagBeforeBody: "You see a flat red cross with no clue whether you misread the clef, missed the key signature, or swapped the inversion.",
      diagBeforePrompt: "Question 14: Identify the chord in F major",
      diagBeforeWrong: "✗ Incorrect (Answer: Ic)",
      diagAfterTag: "Chromaticly guided retry",
      diagAfterTitle: "Warm Amber highlight + rule coaching",
      diagAfterBody: "The stave softly rings the exact chord, explains the stacked-thirds check, and lets you hear C4–F4–A4 before trying again.",
      diagAfterHint: "Stacked in 3rds, C–F–A has root F (chord I). Check the lowest note on the ledger line: C is the 5th, so this is 2nd inversion (Ic).",
      diagAfterAction: "Tap to hear • Retry with confidence",
      labsEyebrow: "Interactive Theory Labs",
      labsH2: "Hands-on practice for the hardest Grade 5 skills",
      labsLead: "Build fluency visually and by ear with dedicated labs in the app and free browser companions right here.",
      labs: [
        { icon: "𝄡", title: "4-Clefs Lab", body: "Lock in treble, bass, alto, and tenor clefs around Middle C with instant pitch checks.", href: "/reference/clefs-treble-bass-alto-tenor", cta: "Open Clefs Guide →" },
        { icon: "⇄", title: "Transposition Lab", body: "Convert written and sounding pitches for B♭ Clarinet, A Clarinet, F Horn, and E♭ Saxophone.", href: "/tools#transposition", cta: "Try Calculator →" },
        { icon: "5/4", title: "Irregular Metres", body: "Feel 5/4, 5/8, 7/4, and 7/8 subdivisions by sight and sound so grouping questions become automatic.", href: "/reference/time-signatures-and-rhythm", cta: "Open Rhythm Guide →" },
        { icon: "◎", title: "Circle of Fifths", body: "Explore every sharp and flat key up to 6 accidentals, relative minors, and harmonic leading notes.", href: "/tools#key-signatures", cta: "Explore Keys →" },
      ],
      personaEyebrow: "Built for every role",
      personaH2: "Confidence for students, parents, and teachers",
      personas: [
        { badge: "For Students", tone: "", title: "Short, calm sessions that stick", body: "10-minute daily drills, instant audio playback, and guided hints so alto clef, transposition, and 2-hour mocks stop feeling scary.", href: "/grade-5-guide", cta: "Take 5-Question Check →" },
        { badge: "For Parents", tone: "forest", title: "Zero ads, zero tracking, one-time price", body: "Rated 4+ and built for UK ICO Children’s Code privacy. No social feeds, no streak guilt, and Apple Family Sharing included.", href: "/parents-safety", cta: "Parents & Safety →" },
        { badge: "For Teachers", tone: "amber", title: "Keep lesson time on repertoire", body: "Assign structured Grades 1–5 study between lessons with /75 readiness tracking, UK/US terminology, and a free Reference Hub.", href: "/teachers", cta: "For Teachers & Studios →" },
      ],
      calmEyebrow: "Calm Study Philosophy",
      calmH2: "Designed for real focus—not engagement hacks",
      calmLead: "Serious music study works best in a quiet room. Chromaticly removes everything that distracts young learners.",
      calmItems: [
        { badge: "4+ Rating", title: "Zero ads & zero tracking", body: "No third-party ad networks, no cross-app tracking, and no account sign-up wall." },
        { badge: "No Streak Anxiety", title: "Calm weekly rhythm", body: "Gentle weekly consistency goals instead of punitive lives, energy timers, or lost-streak guilt." },
        { badge: "UK & US Terms", title: "Switch terminology in one tap", body: "Move effortlessly between Crotchet/Minim and Quarter/Half note naming across every lesson." },
        { badge: "Offline Ready", title: "Works everywhere you practise", body: "Study on the train, backstage, or on entry-level iPads without needing Wi-Fi." },
      ],
      faqEyebrow: "Quick Answers",
      faqH2: "Common questions before downloading",
      faq: [
        {
          q: "Is Chromaticly really free to start?",
          a: "Yes. Free Starter gives you 1 free daily 8-question session, the interactive Clefs Lab, 2 preview Study Guides, a 20-minute Mini Paper (25 marks across 7 sections), and full access to the web Reference Hub—no credit card or account required.",
        },
        {
          q: "Do I need a monthly subscription for Grades 1–5?",
          a: "No. You can unlock all of Grades 1–5 forever with a single £24.99 Lifetime Pass that includes Apple Family Sharing (up to 6 family members). If you prefer a short boost right before an exam date, the 3-Month Exam Sprint is £14.99 one-off and never auto-renews.",
        },
        {
          q: "Is Chromaticly affiliated with ABRSM?",
          a: "No. Chromaticly is an independent preparation app aligned to the ABRSM Grade 1–5 Music Theory syllabus. It is not affiliated with, endorsed by, or sponsored by ABRSM, and all practice questions are 100% original.",
        },
        {
          q: "Does it work on older iPads and under-13 Child Accounts?",
          a: "Yes. Every compatible iPhone and iPad—including entry-level iPads and under-13 Child Accounts with Screen Time enabled—gets all 58 Study Guides, audio playback, adaptive memory scheduling, and full step-by-step stave explanations.",
        },
        {
          q: "Can students switch between UK and US music terminology?",
          a: "Yes. One tap toggles between UK naming (semibreve, minim, crotchet, quaver) and US naming (whole, half, quarter, eighth note) throughout lessons, drills, and mock papers.",
        },
      ],
      bottomH2: "Ready to hear the difference? Start free today.",
      bottomBody: "1 free daily 8-question session, Clefs Lab, and a 20-minute Mini Paper on iPhone and iPad—no account required.",
      bottomSecondary: "See Pricing",
      ctaGuide: "Read the Grade 5 Guide",
      demoMeta: "Chords & Cadences • Grade 5",
      demoQuestion: "In F major, which chord and inversion is engraved on the stave?",
      demoStaveLabel: "F major · Treble clef",
      demoNoteLabel: "● Ic",
      demoChoices: [
        { label: "Ia (root position)", correct: false, hint: "Look at the lowest note on the ledger line: C is the 5th." },
        { label: "Ib (1st inversion)", correct: false, hint: "A 1st inversion puts A in the bass. Here C sits at the bottom." },
        { label: "Ic (2nd inversion)", correct: true },
      ],
      pillarsH2: "Three pillars built for conservatory-grade accuracy",
      pillars: [
        { badge: "Deterministic Notation Engine", title: "100% objective music marking", body: "Every key signature, cadence, interval, and transposition is verified by exact music theory rules—no guesswork." },
        { badge: "Adaptive Memory Scheduling", title: "Short 5–10 minute daily sessions", body: "Smart spacing surfaces weak intervals, clefs, and Italian/German/French terms right before they fade." },
        { badge: "Guided Socratic Hints", title: "Helpful hints instead of dead-end red X's", body: "When a student misses a question, Chromaticly highlights the exact bar on the stave and guides them to the rule." },
      ],
      bottomCta: "Take the 5-Question Readiness Check",
    },
    pricing: {
      title: "Pricing — Chromaticly | Free Tier, £14.99 Sprint & £24.99 Lifetime Pass",
      description: "Start free with 1 daily 8-question session and a 20-min Mini Paper. Unlock all of Grades 1–5 for £24.99 one-time with Apple Family Sharing, or £14.99 for a 3-Month Exam Sprint (never auto-renews).",
      eyebrow: "Transparent Pricing",
      h1: "No surprise subscriptions for Grades 1–5.",
      lead: "Less than the cost of a single private theory lesson (£40/hour UK average). Unlock Grades 1–5 once and share across up to 6 Apple Family Sharing members.",
      freeTitle: "Free Starter",
      freePrice: "£0",
      freeSub: "No credit card or account required.",
      freeItems: ["1 free daily 8-question session", "Interactive Clefs Lab & 2 preview Study Guides", "1 free 20-minute Mini Paper (25 marks)", "UK (Crotchet) & US (Quarter note) toggle"],
      sprintTitle: "3-Month Exam Sprint",
      sprintPrice: "£14.99",
      sprintSub: "One-off 3-month pass. Never auto-renews.",
      sprintItems: ["All 58 Study Guides & full Grades 1–5 drills", "Unlimited 75-mark & 20-min timed mocks", "Clef, Transposition & Irregular Metre labs", "Adaptive exam-date scheduling & guided hints"],
      lifeBadge: "Best Value • Family Sharing",
      lifeTitle: "Grades 1–5 Lifetime Pass",
      lifePrice: "£24.99",
      lifeSub: "One-time unlock. Share with up to 6 family members.",
      lifeItems: ["Everything in Exam Sprint, forever", "Apple Family Sharing included at no extra cost", "Offline-ready—practise without Wi-Fi", "Zero ads, zero tracking, zero recurring billing"],
      soonTitle: "Coming Soon: Grades 6–8 Harmony for iPad",
      soonBody: "After passing Grade 5, an optional Grades 6–8 add-on (£5.99/month or £39.99/year) will help older students tackle 4-part harmony, figured bass, and score analysis on iPad. Grades 1–5 never require a subscription.",
    },
    howItWorks: {
      title: "How It Works — Accurate Music Theory & Guided Revision | Chromaticly",
      description: "See how Chromaticly combines a deterministic notation engine, 58 Study Guides, adaptive memory scheduling, and guided Socratic hints for Grades 1–5 Music Theory.",
      eyebrow: "Pedagogy & Craft",
      h1: "Built for how music theory is actually learned.",
      lead: "Paper workbooks wait weeks for a teacher to mark. Chromaticly computes every answer using strict music-theory rules and coaches learners bar by bar—so understanding sticks.",
      ctaPrimary: "Start Free on App Store",
      ctaSecondary: "Explore Free Tools",
      steps: [
        { badge: "1. Read & Hear", title: "Full-size engraving with piano audio", body: "Every question renders crisp, print-grade notation with one-tap playback so learners link what they see on the stave with what they hear." },
        { badge: "2. Guided Socratic Hints", title: "No dead-end red crosses", body: "Instead of marking an answer wrong and moving on, Chromaticly rings the exact note or chord in Warm Amber and asks a guiding question that teaches the rule." },
        { badge: "3. Adaptive Memory Scheduling", title: "5–10 minutes a day that sticks", body: "As your exam date approaches, review timing adapts automatically—pairing confusable clefs and bringing back Grade 1–4 foundations right before they fade." },
      ],
      statsRow: [
        { value: "58", label: "Study Guides & Exam Tips" },
        { value: "75", label: "Marks per timed mock paper" },
        { value: "7", label: "Official syllabus sections" },
        { value: "0", label: "Ads or third-party trackers" },
      ],
      reassureEyebrow: "Every Device & Child Account",
      reassureH2: "Full curriculum on entry-level iPad & under-13 Child Accounts",
      reassureBody: "On every compatible iPhone and iPad—including entry-level iPads and under-13 Child Accounts with Screen Time locks—Chromaticly delivers the exact same 58 Study Guides (30 Grade 5 + 28 Grades 1–4), audio playback, adaptive memory scheduling, and step-by-step stave explanations with zero missing features.",
      syllabusH2: "Every section of the 75-mark online exam",
      syllabusLead: "Practise Keys & Scales (15 marks), Rhythm, Pitch & Transposition, Intervals, Chords & Cadences, Terms & Signs, and Music in Context (10 marks each)—all in the exact objective format of the official exam.",
      pathEyebrow: "Cumulative Curriculum",
      pathH2: "58 Study Guides from first notes to Grade 5 Distinction",
      pathLead: "Never get stuck on a Grade 5 question because of a hidden Grade 2 or Grade 3 gap. Foundation repair automatically routes you back to the exact guide you need.",
      pathSteps: [
        { grade: "Grades 1–2", title: "Notes, beats, basic keys & treble/bass clefs", count: "14 guides" },
        { grade: "Grades 3–4", title: "Alto clef, compounds, triads & foreign terms", count: "14 guides" },
        { grade: "Grade 5", title: "Tenor clef, transposition, irregular metres & Ic–V–I", count: "30 guides" },
      ],
    },
    tools: {
      title: "Free Music Theory Tools — Key Signatures, Transposition, UCAS & Terms | Chromaticly",
      description: "Free interactive music theory tools: Key Signature & Relative Minor Finder, Clarinet/Horn/Trumpet Transposition Calculator, UCAS Music Points Calculator, and searchable Grades 1–5 terms & UK/US note-value glossary.",
      eyebrow: "Free Music Theory Toolkit",
      h1: "Free Music Theory Tools & Calculators",
      lead: "Instant browser utilities for students, parents, and teachers—find key signatures, transpose Clarinet in B♭ or Horn in F parts, calculate UCAS Tariff points, and search all Grades 1–5 terms.",
      jumpKeySig: "Key Signatures",
      jumpTranspose: "Transposition",
      jumpUcas: "UCAS Points",
      jumpGlossary: "Terms & Note Values",
      keySigEyebrow: "Circle of Fifths",
      keySigH2: "Key Signature & Relative Minor Finder",
      keySigLead: "Pick any major key, minor key, or sharp/flat count to see its exact Grade 5 key signature, order of accidentals, and harmonic minor leading note.",
      keySigRefLink: "Read the complete Key Signatures chart →",
      keySigSelectLabel: "Choose a Major Key or Sharp/Flat Count",
      keySigMajorLabel: "Major Key",
      keySigMinorLabel: "Relative Minor",
      keySigAccLabel: "Accidentals in Key Signature",
      keySigTipLabel: "Grade 5 Tip (Harmonic Minor Leading Note)",
      hearTriad: "Hear tonic triad",
      trEyebrow: "Grade 5 Exam Essential",
      trH2: "Transposing Instruments Calculator",
      trLead: "Check whether an instrument sounds higher or lower than written—covering Clarinet in B♭/A, Trumpet in B♭, French Horn in F, Cor Anglais, and Alto Saxophone.",
      trRefLink: "Read the Transposing Instruments guide →",
      trInstLabel: "Instrument",
      trDirLabel: "Conversion Direction",
      trNoteLabel: "Starting Note",
      trResultLabel: "Result",
      trToSounding: "Written Pitch → Sounding (Concert) Pitch",
      trToWritten: "Sounding (Concert) Pitch → Written Pitch",
      hearInterval: "Hear both pitches",
      ucasEyebrow: "UK University Applications",
      ucasH2: "UCAS Music Tariff Points Calculator",
      ucasLead: "Passing Grade 5 Theory unlocks Grades 6–8 Practical and Theory exams—worth up to 40 combined UCAS Tariff points for UK university applications.",
      ucasPGrade: "Practical Grade",
      ucasPResult: "Practical Result",
      ucasTGrade: "Music Theory Grade",
      ucasTResult: "Theory Result",
      ucasPPts: "Practical Points",
      ucasTPts: "Theory Points",
      ucasTotal: "Total UCAS Tariff",
      ucasNone: "None / Grade 5 or below (0 pts)",
      glossaryH2: "ABRSM Terms, Signs & UK/US Note-Value Glossary",
      glossaryLead: "Search 139 official Grades 1–5 Italian, German, and French performance directions, musical signs, and UK/US note names.",
      glossaryRefLink: "Open full dictionary with grade filters & exam traps →",
      glossaryCol1: "Term / UK Name",
      glossaryCol2: "Category / US Equivalent",
      glossaryCol3: "Meaning / Beats (in 4/4)",
      filterAll: "All",
      filterNote: "UK / US Note Values",
      filterItalian: "Italian",
      filterGerman: "German",
      filterFrench: "French",
      filterSign: "Musical Signs",
      searchPlaceholder: "Filter by term, UK name, US name, or meaning (e.g. crotchet, morendo, langsam, vite)...",
      ctaH2: "Practise every Grades 1–5 topic on your iPhone or iPad",
      ctaBody: "Full-screen engraved notation, built-in piano playback, and timed 75-mark mock exams—free to start.",
      ctaCheck: "Take the 5-Question Check",
      ctaPricing: "See Pricing",
    },
    parents: {
      title: "Parents & Safety — Chromaticly | Ages 4+, Zero Tracking",
      description: "Built for families and young musicians. Zero ads, zero third-party tracking, no account required, and UK ICO Children's Code aligned.",
      eyebrow: "Parents & Child Safety",
      h1: "Calm, private practice—with zero ads or tracking.",
      lead: "Chromaticly is designed for young learners preparing for Grade 5. No social feeds, no leaderboards, no third-party ad networks, and no account sign-up wall.",
      cards: [
        { title: "No Account Required", body: "Students can start practising immediately without entering an email address, name, or date of birth." },
        { title: "Zero Third-Party Tracking", body: "No IDFA, no behavioural advertising, and no third-party ad SDKs profiling your child." },
        { title: "Apple Family Sharing", body: "Buy the £24.99 Grades 1–5 Lifetime Pass once and share it across up to 6 family members via Apple Family Sharing." },
        { title: "Offline-First Study", body: "Practise on the train, in music lessons, or at home without needing a constant internet connection." },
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
      download: "Obtenir sur iOS",
      menu: "Menu",
      langAria: "Langue",
    },
    footer: {
      tagline: "Préparation claire et rigoureuse aux Grades 1–5 de solfège sur iPhone et iPad.",
      product: "Produit",
      refLib: "Bibliothèque",
      refLinks: { keys: "Armures", intervals: "Intervalles", terms: "Termes & Signes", syllabuses: "Programmes 1–5" },
      forFamilies: "Familles & Écoles",
      legal: "Mentions & Aide",
      privacy: "Confidentialité",
      cookies: "Cookies",
      support: "Support",
      disclaimer:
        "Outil indépendant aligné sur le programme ABRSM Grades 1–5 Music Theory. Chromaticly n'est ni affilié, ni soutenu, ni parrainé par l'ABRSM. Toutes les questions sont originales et les extraits musicaux appartiennent au domaine public.",
    },
    appStore: { small: "Télécharger dans", big: "l'App Store" },
    qrModal: {
      trigger: "Scanner le QR (iPhone & iPad)",
      title: "Ouvrir Chromaticly sur iPhone ou iPad",
      subtitle: "Pointez l'appareil photo de votre iPhone ou iPad vers ce code pour ouvrir l'App Store et lancer votre séance gratuite du jour.",
      copyBtn: "Copier le lien App Store",
      copied: "Lien copié !",
      openAppStore: "Ouvrir dans l'App Store",
      closeAria: "Fermer la fenêtre QR",
      qrAlt: "Code QR vers Chromaticly sur l'App Store",
    },
    stickyCta: {
      title: "Chromaticly",
      sub: "Séance gratuite/jour · 4+",
      button: "App iOS",
      dismissAria: "Fermer la barre de téléchargement",
    },
    home: {
      title: "Chromaticly — Solfège ABRSM Grades 1–5 sur iPhone et iPad",
      description: "Préparation sereine au programme ABRSM Grades 1–5. Partitions gravées avec écoute piano, indices guidés, révision espacée adaptative et examens blancs sur 75 points.",
      eyebrow: "Solfège Grades 1–5 • iPhone & iPad • 4+",
      h1: "Maîtrisez les Grades 1–5 de solfège. Entrez en examen sereinement.",
      lead: "Le Grade 5 de solfège est indispensable pour passer les examens pratiques Grades 6 à 8. Chromaticly réunit des partitions nettes, une écoute piano instantanée, des indices guidés et une révision adaptative—sans pub ni abonnement forcé.",
      ctaCheck: "Faire le test de 5 questions",
      trustItems: ["1 séance gratuite par jour", "24,99 £ une fois • Famille", "Zéro pub · Zéro suivi"],
      demoTag: "Essayez 1 question avec le son",
      demoNext: "Question suivante →",
      demoCounterPrefix: "Q",
      demoHintPrefix: "Indice guidé :",
      demoSuccessPrefix: "Maîtrisé :",
      demoUnlockCta: "Cela vous plaît ? Lancez 1 séance gratuite de 8 questions/jour sur iPhone & iPad →",
      demoSoundHint: "Touchez Écouter pour le son piano",
      heroQuestions: [
        {
          id: "chord-ic",
          meta: "Accords & Cadences • Grade 5",
          question: "En Fa majeur, quel accord et quel renversement apparaissent sur la portée ?",
          staveLabel: "Fa majeur · Clé de Sol",
          hearLabel: "Écouter l'accord",
          choices: [
            { label: "Ia", sub: "État fondamental (Fa à la basse)", correct: false, feedback: "Regardez la note la plus grave sur la ligne supplémentaire : c'est un Do, pas un Fa. La quinte à la basse indique un deuxième renversement." },
            { label: "Ib", sub: "1er renversement (La à la basse)", correct: false, feedback: "Le premier renversement place la tierce (La) à la basse. Ici, la note inférieure est le Do central." },
            { label: "Ic", sub: "2e renversement (Do à la basse)", correct: true, feedback: "Empilées en tierces, Do–Fa–La ont Fa pour fondamentale (accord I en Fa majeur). Do (la quinte) étant à la basse, c'est Ic." },
          ],
        },
        {
          id: "clarinet-bb",
          meta: "Transposition • Grade 5",
          question: "Une clarinette en Si♭ lit ce Do5 écrit. Quelle hauteur réelle sonne ?",
          staveLabel: "Clarinette en Si♭ · Écrit",
          hearLabel: "Écouter Do5 → Si♭4",
          choices: [
            { label: "Si♭4", sub: "Seconde majeure plus bas", correct: true, feedback: "La clarinette en Si♭ sonne une seconde majeure plus bas que l'écrit : un Do5 écrit sonne Si♭4 réel." },
            { label: "Ré5", sub: "Seconde majeure plus haut", correct: false, feedback: "La clarinette en Si♭ sonne PLUS BAS que l'écrit, jamais plus haut. Descendez d'un ton depuis Do5." },
            { label: "Do5", sub: "Hauteur réelle", correct: false, feedback: "Seuls les instruments non transpositeurs (flûte, hautbois, violon) sonnent à la hauteur écrite." },
          ],
        },
        {
          id: "alto-clef",
          meta: "Clés d'Ut • Grade 5",
          question: "En clé d'Ut 3 (alto), quelle note se trouve sur la troisième ligne ?",
          staveLabel: "Clé d'Ut 3 · 3e ligne",
          hearLabel: "Écouter la note",
          choices: [
            { label: "Si4", sub: "Comme en clé de Sol", correct: false, feedback: "Les deux courbes de la clé d'Ut 3 se rejoignent exactement sur la 3e ligne pour indiquer le Do central, pas le Si4." },
            { label: "Do4", sub: "Do central", correct: true, feedback: "Le centre de la clé d'Ut 3 désigne directement la 3e ligne : c'est le Do central (Do4)." },
            { label: "Ré3", sub: "Comme en clé de Fa", correct: false, feedback: "En clé de Fa la ligne centrale est Ré3, mais la clé d'Ut 3 est centrée sur Do4." },
          ],
        },
        {
          id: "meter-54",
          meta: "Mesures irrégulières • Grade 5",
          question: "Comment classe-t-on cette mesure à 5/4 au Grade 5 ?",
          staveLabel: "5/4 · Pulsation irrégulière",
          hearLabel: "Écouter 3+2",
          choices: [
            { label: "Simple à 5 temps", sub: "5 noires par mesure", correct: true, feedback: "5/4 comporte cinq temps de noire non pointée par mesure : c'est une mesure simple quintuple." },
            { label: "Composée binaire", sub: "2 temps pointés par mesure", correct: false, feedback: "La mesure composée binaire (comme 6/8) regroupe les temps par deux fois trois croches. Comptez les cinq noires." },
            { label: "Simple quaternaire", sub: "4 noires par mesure", correct: false, feedback: "La mesure quaternaire (4/4) compte quatre temps. Ici, l'indication marque cinq temps par mesure." },
          ],
        },
      ],
      proofEyebrow: "Dans l'application",
      proofH2: "Chaque écran repose sur de vraies partitions gravées",
      proofLead: "Fini les PDF illisibles. Suivez votre score estimé sur 75, travaillez toutes les clés et passez des examens blancs chronométrés.",
      proofCards: [
        { file: "01-today", title: "Cadran de préparation /75", body: "Visualisez votre niveau projeté sur les 7 sections (Pass 50, Merit 60, Distinction 65).", alt: "Écran Aujourd'hui Chromaticly avec cadran 63/75" },
        { file: "02-chords", title: "Indices diagnostiques guidés", body: "Un anneau ambre entoure l'accord ou la note exacte pendant que l'indice explique la règle.", alt: "Écran d'exercices d'accords avec anneau ambre" },
        { file: "04-mocks", title: "Examens de 20 min et 75 points", body: "Habituez-vous au chrono officiel avec courbes de progrès et revue des erreurs.", alt: "Écran examens blancs chronométrés sur 75 points" },
      ],
      valueEyebrow: "Tarif transparent • Sans piège d'abonnement",
      valueH2: "Moins cher qu'un seul cours particulier",
      valueLead: "Le Grade 5 ne devrait pas exiger un abonnement mensuel. Payez une fois, partagez avec jusqu'à 6 membres de votre famille via Apple.",
      compareRows: [
        { label: "Cours particulier (moy. Royaume-Uni)", price: "40 £ / h", note: "55 £+/h à Londres · coût à chaque séance" },
        { label: "Cahiers papier d'un seul grade", price: "37,90 £", note: "Sans audio · correction manuelle" },
        { label: "Chromaticly Grades 1–5 à vie", price: "24,99 £ une fois", note: "58 guides · Examens 75 pts · Famille", featured: true },
      ],
      cards: [
        { stat: "Grades 1–5", title: "58 Guides d'étude & conseils", body: "30 guides Grade 5 et 28 bases Grades 1–4 pour combler chaque lacune sans stress." },
        { stat: "10 min/jour", title: "Révision espacée adaptative", body: "Des séances courtes ramènent les clés, armures et termes fragiles avant qu'ils ne s'effacent." },
        { stat: "24,99 £", title: "Accès famille unique", body: "Aucun renouvellement mensuel pour les Grades 1–5. Partageable jusqu'à 6 personnes." },
      ],
      syllabusEyebrow: "Barème officiel sur 75 points",
      syllabusH2: "Les 7 sections de l'examen Grade 5 en ligne",
      syllabusLead: "Fidèle à l'épreuve de 2 heures : Pass 50 (67 %), Merit 60 (80 %), Distinction 65 (87 %). Touchez une section pour lire son guide gratuit.",
      syllabusRefCta: "Explorer la bibliothèque complète Grades 1–5 →",
      marksUnit: "pts",
      examSections: [
        { href: "/reference/key-signatures", icon: "♯", tone: "", title: "Tonalités & Gammes", marks: 15, pct: 100, body: "Toutes les tonalités jusqu'à 6 dièses/bémols, mineures harmoniques et mélodiques, gammes chromatiques et degrés." },
        { href: "/reference/time-signatures-and-rhythm", icon: "♩", tone: "sage", title: "Rythme", marks: 10, pct: 66.7, body: "Mesures irrégulières (5/4, 7/8), regroupements composés, triolets, duolets et silences." },
        { href: "/reference/clefs-treble-bass-alto-tenor", icon: "𝄡", tone: "", title: "Hauteur & Transposition", marks: 10, pct: 66.7, body: "Clés d'Ut 3 et d'Ut 4, lignes supplémentaires, enharmonies et transposition clarinette/cor/trompette." },
        { href: "/reference/intervals-simple-and-compound", icon: "↕", tone: "amber", title: "Intervalles", marks: 10, pct: 66.7, body: "Intervalles simples et redoublés (majeur, mineur, juste, augmenté, diminué) dans toutes les clés." },
        { href: "/reference/chords-inversions-and-cadences", icon: "I", tone: "sage", title: "Accords & Cadences", marks: 10, pct: 66.7, body: "Accords I, II, IV et V à l'état fondamental, 1er et 2e renversement (Ic–V–I)." },
        { href: "/reference/italian-french-german-terms", icon: "tr", tone: "amber", title: "Termes & Signes", marks: 10, pct: 66.7, body: "Nuances et indications italiennes, allemandes et françaises, ornements et instruments." },
        { href: "/reference/grade-5-syllabus", icon: "𝄞", tone: "", title: "Musique en contexte", marks: 10, pct: 66.7, body: "Analyse d'un extrait de partition réel : tonalité, transposition, nuances et cadences." },
      ],
      diagEyebrow: "Comprendre chaque erreur",
      diagH2: "Des indices guidés plutôt qu'une simple croix rouge",
      diagLead: "Notre moteur de notation déterministe repère la note, l'intervalle ou le renversement exact et vous guide vers la règle.",
      diagBeforeTag: "Cahier ou quiz classique",
      diagBeforeTitle: "« Faux — réessayez. »",
      diagBeforeBody: "Une croix rouge sèche, sans savoir si l'erreur vient de la clé, de l'armure ou du renversement.",
      diagBeforePrompt: "Question 14 : Identifier l'accord en Fa majeur",
      diagBeforeWrong: "✗ Incorrect (Réponse : Ic)",
      diagAfterTag: "Essai guidé Chromaticly",
      diagAfterTitle: "Anneau ambre + explication de la règle",
      diagAfterBody: "La portée encadre l'accord exact, détaille les tierces et fait entendre Do4–Fa4–La4 avant de retenter.",
      diagAfterHint: "Empilées en tierces, Do–Fa–La ont Fa pour fondamentale (I). La note la plus grave étant Do (la quinte), c'est Ic.",
      diagAfterAction: "Écouter • Réessayer sereinement",
      labsEyebrow: "Ateliers interactifs",
      labsH2: "Maîtrisez les points clés du Grade 5",
      labsLead: "Développez l'œil et l'oreille avec des ateliers dédiés dans l'app et nos outils gratuits en ligne.",
      labs: [
        { icon: "𝄡", title: "Atelier des 4 clés", body: "Maîtrisez les clés de Sol, Fa, Ut 3 et Ut 4 autour du Do central.", href: "/reference/clefs-treble-bass-alto-tenor", cta: "Guide des clés →" },
        { icon: "⇄", title: "Transposition", body: "Convertissez écrit et réel pour clarinette en Si♭/La, cor en Fa et sax alto.", href: "/tools#transposition", cta: "Calculateur →" },
        { icon: "5/4", title: "Mesures irrégulières", body: "Ressentez les découpages 5/4, 5/8, 7/4 et 7/8 à la vue et à l'oreille.", href: "/reference/time-signatures-and-rhythm", cta: "Guide rythme →" },
        { icon: "◎", title: "Cycle des quintes", body: "Explorez toutes les armures jusqu'à 6 altérations et leurs relatifs mineurs.", href: "/tools#key-signatures", cta: "Explorer →" },
      ],
      personaEyebrow: "Pensé pour chacun",
      personaH2: "Sérénité pour les élèves, les parents et les professeurs",
      personas: [
        { badge: "Élèves", tone: "", title: "Des séances courtes qui marquent", body: "10 minutes par jour, écoute instantanée et indices clairs pour aborder l'épreuve de 2 heures sans peur.", href: "/fr/grade-5-guide", cta: "Faire le test →" },
        { badge: "Parents", tone: "forest", title: "Zéro pub, zéro suivi, paiement unique", body: "Classé 4+, sans réseau social ni pression de séries, avec Partage familial Apple inclus.", href: "/fr/parents-safety", cta: "Parents & Sécurité →" },
        { badge: "Professeurs", tone: "amber", title: "Gardez le cours pour l'instrument", body: "Confiez la révision structurée entre les leçons avec suivi /75 et bibliothèque gratuite.", href: "/fr/teachers", cta: "Enseignants →" },
      ],
      calmEyebrow: "Pédagogie apaisée",
      calmH2: "Pensé pour la concentration réelle",
      calmLead: "La musique demande du calme. Chromaticly élimine toute distraction inutile.",
      calmItems: [
        { badge: "Classé 4+", title: "Zéro pub, zéro suivi", body: "Aucun réseau publicitaire ni inscription obligatoire." },
        { badge: "Sans stress", title: "Rythme hebdomadaire calme", body: "Pas de vies perdues ni de culpabilité de série interrompue." },
        { badge: "UK & US", title: "Terminologie au choix", body: "Basculez entre notation britannique et américaine en un geste." },
        { badge: "Hors ligne", title: "Partout avec vous", body: "Fonctionne sans Wi-Fi dans les transports comme sur iPad standard." },
      ],
      faqEyebrow: "Questions fréquentes",
      faqH2: "L'essentiel avant de télécharger",
      faq: [
        { q: "Chromaticly est-il vraiment gratuit pour commencer ?", a: "Oui : 1 séance gratuite de 8 questions par jour, l'atelier des clés, 2 guides d'aperçu, un mini-examen de 20 min (25 pts) et tout le hub de référence web." },
        { q: "Faut-il un abonnement mensuel pour les Grades 1–5 ?", a: "Non. Le Pass à vie Grades 1–5 coûte 24,99 £ une seule fois avec Partage familial Apple (jusqu'à 6 membres). Le Sprint 3 mois à 14,99 £ ne se renouvelle jamais automatiquement." },
        { q: "Chromaticly est-il affilié à l'ABRSM ?", a: "Non. Chromaticly est une application indépendante alignée sur le programme ABRSM Grades 1–5. Toutes les questions sont originales." },
        { q: "L'app fonctionne-t-elle sur les iPad d'entrée de gamme et comptes enfants ?", a: "Oui : les 58 guides, l'écoute audio, la révision adaptative et les explications pas à pas sont identiques sur tous les appareils compatibles." },
        { q: "Peut-on changer entre terminologie UK et US ?", a: "Oui, un seul geste permet de basculer entre noms britanniques et américains dans toute l'application." },
      ],
      bottomH2: "Prêt à entendre la différence ? Commencez gratuitement.",
      bottomBody: "1 séance gratuite de 8 questions/jour et un mini-examen de 20 min sur iPhone et iPad—sans compte.",
      bottomSecondary: "Voir les tarifs",
      ctaGuide: "Lire le guide Grade 5",
      demoMeta: "Accords & Cadences • Grade 5",
      demoQuestion: "En Fa majeur, quel accord et quel renversement apparaissent sur la portée ?",
      demoStaveLabel: "Fa majeur · Clé de Sol",
      demoNoteLabel: "● Ic",
      demoChoices: [
        { label: "Ia (état fondamental)", correct: false, hint: "La note la plus grave est Do (la quinte)." },
        { label: "Ib (1er renversement)", correct: false, hint: "Le 1er renversement place La à la basse." },
        { label: "Ic (2e renversement)", correct: true },
      ],
      pillarsH2: "Trois piliers pour une précision de conservatoire",
      pillars: [
        { badge: "Moteur déterministe", title: "Correction 100 % objective", body: "Chaque armure, cadence, intervalle et transposition est vérifié par des règles exactes." },
        { badge: "Révision adaptative", title: "5 à 10 minutes par jour", body: "Les notions fragiles reviennent exactement avant d'être oubliées." },
        { badge: "Indices socratiques guidés", title: "Comprendre plutôt que subir", body: "La portée souligne la note exacte et guide l'élève vers la règle." },
      ],
      bottomCta: "Faire le test de 5 questions",
    },
    pricing: {
      title: "Tarifs — Chromaticly | Gratuit, Sprint 14,99 £ & Pass à vie 24,99 £",
      description: "Commencez gratuitement (1 séance de 8 questions/jour + mini-examen). Débloquez les Grades 1–5 pour 24,99 £ à vie avec Partage familial Apple.",
      eyebrow: "Tarifs transparents",
      h1: "Aucun abonnement imposé pour les Grades 1–5.",
      lead: "Moins cher qu'un seul cours particulier. Débloquez une fois et partagez avec jusqu'à 6 proches.",
      freeTitle: "Découverte Gratuite",
      freePrice: "0 £",
      freeSub: "Sans carte bancaire ni création de compte.",
      freeItems: ["1 séance gratuite de 8 questions/jour", "Atelier des clés & 2 guides d'aperçu", "1 mini-examen chronométré (20 min / 25 pts)", "Choix terminologie UK / US"],
      sprintTitle: "Sprint Examen 3 Mois",
      sprintPrice: "14,99 £",
      sprintSub: "Accès unique de 3 mois. Sans renouvellement.",
      sprintItems: ["58 guides & exercices illimités Grades 1–5", "Examens blancs illimités (75 pts & mini)", "Ateliers clés, transposition & mesures", "Planning adaptatif & indices guidés"],
      lifeBadge: "Meilleur choix • Partage familial",
      lifeTitle: "Pass à vie Grades 1–5",
      lifePrice: "24,99 £",
      lifeSub: "Paiement unique. Partage jusqu'à 6 membres.",
      lifeItems: ["Tout le contenu du Sprint, pour toujours", "Partage familial Apple inclus", "Utilisable hors ligne sans Wi-Fi", "Zéro pub, zéro suivi, zéro renouvellement"],
      soonTitle: "Bientôt : Harmonie Grades 6–8 sur iPad",
      soonBody: "Après le Grade 5, une option Grades 6–8 (5,99 £/mois ou 39,99 £/an) accompagnera l'harmonie à 4 voix et l'analyse. Les Grades 1–5 ne nécessitent jamais d'abonnement.",
    },
    howItWorks: {
      title: "Fonctionnement — Pédagogie précise & révision guidée | Chromaticly",
      description: "Découvrez comment Chromaticly associe moteur de notation exact, 58 guides d'étude et indices guidés.",
      eyebrow: "Pédagogie",
      h1: "Conçu pour apprendre le solfège en profondeur.",
      lead: "Les cahiers papier attendent des semaines avant d'être corrigés. Chromaticly vérifie chaque réponse selon les règles exactes et explique chaque mesure instantanément.",
      ctaPrimary: "Commencer sur l'App Store",
      ctaSecondary: "Outils gratuits",
      steps: [
        { badge: "1. Lire & Écouter", title: "Gravure musicale claire avec piano", body: "Chaque question affiche une partition nette avec écoute immédiate pour relier l'œil et l'oreille." },
        { badge: "2. Indices guidés", title: "Aucune croix rouge bloquante", body: "Chromaticly entoure la note exacte en ambre et pose une question qui mène à la règle." },
        { badge: "3. Mémoire adaptative", title: "5 à 10 minutes par jour", body: "La planification cible les clés, armures et termes fragiles juste avant l'oubli." },
      ],
      statsRow: [
        { value: "58", label: "Guides d'étude & conseils" },
        { value: "75", label: "Points par examen blanc" },
        { value: "7", label: "Sections officielles" },
        { value: "0", label: "Pub ou traceur tiers" },
      ],
      reassureEyebrow: "Tous les appareils & comptes enfants",
      reassureH2: "Programme complet sur iPad standard et comptes moins de 13 ans",
      reassureBody: "Chaque iPhone et iPad compatible—y compris les iPad d'entrée de gamme et comptes enfants—propose les 58 guides (30 Grade 5 + 28 Grades 1–4), l'audio, la révision adaptative et toutes les explications.",
      syllabusH2: "Les 7 sections de l'examen sur 75 points",
      syllabusLead: "Tonalités & Gammes (15 pts), Rythme, Hauteur & Transposition, Intervalles, Accords & Cadences, Termes & Signes et Musique en contexte (10 pts chacune).",
      pathEyebrow: "Parcours cumulatif",
      pathH2: "58 guides des premières notes jusqu'à la Distinction",
      pathLead: "Une lacune de Grade 2 ou 3 est immédiatement repérée et réparée automatiquement.",
      pathSteps: [
        { grade: "Grades 1–2", title: "Notes, durées, clés de Sol/Fa et armures simples", count: "14 guides" },
        { grade: "Grades 3–4", title: "Clé d'Ut 3, mesures composées, triades et termes", count: "14 guides" },
        { grade: "Grade 5", title: "Clé d'Ut 4, transposition, mesures irrégulières et Ic–V–I", count: "30 guides" },
      ],
    },
    tools: {
      title: "Outils gratuits de solfège — Armures, Transposition, UCAS & Glossaire | Chromaticly",
      description: "Outils gratuits : armures et relatifs mineurs, transposition clarinette/cor/trompette, points UCAS et glossaire Grades 1–5.",
      eyebrow: "Boîte à outils gratuite",
      h1: "Outils & Calculateurs de Solfège",
      lead: "Utilitaires instantanés pour élèves, parents et professeurs : armures, transposition, points UCAS et glossaire complet.",
      jumpKeySig: "Armures",
      jumpTranspose: "Transposition",
      jumpUcas: "Points UCAS",
      jumpGlossary: "Glossaire",
      keySigEyebrow: "Cycle des quintes",
      keySigH2: "Sélecteur d'armures et relatifs mineurs",
      keySigLead: "Choisissez une tonalité majeure ou un nombre d'altérations pour afficher son armure, l'ordre des altérations et la sensible mineure harmonique.",
      keySigRefLink: "Voir le tableau complet des armures →",
      keySigSelectLabel: "Choisir une tonalité majeure ou une armure",
      keySigMajorLabel: "Tonalité majeure",
      keySigMinorLabel: "Relative mineure",
      keySigAccLabel: "Altérations à la clé",
      keySigTipLabel: "Astuce Grade 5 (sensible mineure harmonique)",
      hearTriad: "Écouter l'accord",
      trEyebrow: "Indispensable Grade 5",
      trH2: "Calculateur d'instruments transpositeurs",
      trLead: "Vérifiez si un instrument sonne plus haut ou plus bas que l'écrit : clarinette en Si♭/La, trompette en Si♭, cor en Fa et saxophone alto.",
      trRefLink: "Lire le guide des transpositions →",
      trInstLabel: "Instrument",
      trDirLabel: "Sens de conversion",
      trNoteLabel: "Note de départ",
      trResultLabel: "Résultat",
      trToSounding: "Note écrite → Hauteur réelle",
      trToWritten: "Hauteur réelle → Note écrite",
      hearInterval: "Écouter les deux notes",
      ucasEyebrow: "Universités britanniques",
      ucasH2: "Calculateur de points UCAS Musique",
      ucasLead: "Le Grade 5 de solfège ouvre l'accès aux examens pratiques et théoriques Grades 6–8 (jusqu'à 40 points UCAS cumulés).",
      ucasPGrade: "Grade pratique",
      ucasPResult: "Résultat pratique",
      ucasTGrade: "Grade théorie",
      ucasTResult: "Résultat théorie",
      ucasPPts: "Points pratique",
      ucasTPts: "Points théorie",
      ucasTotal: "Total UCAS",
      ucasNone: "Aucun / Grade 5 ou moins (0 pt)",
      glossaryH2: "Glossaire ABRSM des termes, signes et valeurs",
      glossaryLead: "Recherchez parmi 139 termes italiens, allemands et français, signes musicaux et équivalences UK/US.",
      glossaryRefLink: "Ouvrir le dictionnaire complet avec filtres →",
      glossaryCol1: "Terme / Nom UK",
      glossaryCol2: "Catégorie / Équivalent US",
      glossaryCol3: "Signification / Temps (en 4/4)",
      filterAll: "Tout",
      filterNote: "Valeurs de notes",
      filterItalian: "Italien",
      filterGerman: "Allemand",
      filterFrench: "Français",
      filterSign: "Signes",
      searchPlaceholder: "Filtrer par terme ou signification (ex. crotchet, morendo, langsam, vite)...",
      ctaH2: "Entraînez-vous sur tout le programme sur iPhone et iPad",
      ctaBody: "Partitions gravées plein écran, lecture piano et examens blancs sur 75 points.",
      ctaCheck: "Faire le test de 5 questions",
      ctaPricing: "Voir les tarifs",
    },
    parents: {
      title: "Parents & Sécurité — Chromaticly | Âge 4+, Zéro suivi",
      description: "Conçu pour les familles et jeunes musiciens : zéro pub, zéro suivi publicitaire, sans inscription.",
      eyebrow: "Parents & Sécurité",
      h1: "Une pratique sereine—sans publicité ni suivi.",
      lead: "Chromaticly est pensé pour les jeunes élèves : aucun réseau social, aucun pistage publicitaire et aucune inscription obligatoire.",
      cards: [
        { title: "Sans création de compte", body: "Commencez immédiatement sans saisir d'e-mail, de nom ou de date de naissance." },
        { title: "Zéro suivi publicitaire", body: "Aucun identifiant publicitaire (IDFA) ni outil de profilage tiers." },
        { title: "Partage familial Apple", body: "Payez une seule fois (24,99 £) et partagez avec jusqu'à 6 membres de la famille." },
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
      menu: "Menü",
      langAria: "Sprache",
    },
    footer: {
      tagline: "Ruhige, präzise Vorbereitung auf Musiktheorie Grades 1–5 für iPhone und iPad.",
      product: "Produkt",
      refLib: "Referenzbibliothek",
      refLinks: { keys: "Tonarten", intervals: "Intervalle", terms: "Begriffe & Zeichen", syllabuses: "Lehrpläne 1–5" },
      forFamilies: "Familien & Schulen",
      legal: "Rechtliches & Hilfe",
      privacy: "Datenschutz",
      cookies: "Cookies",
      support: "Support",
      disclaimer:
        "Unabhängiges Lernprogramm, abgestimmt auf den Lehrplan ABRSM Grades 1–5 Music Theory. Chromaticly steht in keiner Verbindung zum ABRSM und wird weder empfohlen noch gesponsert. Alle Aufgaben sind Eigenentwicklungen.",
    },
    appStore: { small: "Laden im", big: "App Store" },
    qrModal: {
      trigger: "QR für iPhone & iPad",
      title: "Chromaticly auf iPhone oder iPad öffnen",
      subtitle: "Richten Sie die Kamera Ihres iPhone oder iPad auf diesen Code, um direkt in den App Store zu gelangen.",
      copyBtn: "App-Store-Link kopieren",
      copied: "Link kopiert!",
      openAppStore: "Im App Store öffnen",
      closeAria: "QR-Dialog schließen",
      qrAlt: "QR-Code zu Chromaticly im App Store",
    },
    stickyCta: {
      title: "Chromaticly",
      sub: "Gratis-Tagessession · 4+",
      button: "iOS App",
      dismissAria: "Download-Leiste schließen",
    },
    home: {
      title: "Chromaticly — ABRSM Grades 1–5 Musiktheorie für iPhone & iPad",
      description: "Präzise Vorbereitung auf ABRSM Grades 1–5 Musiktheorie. Gestochen scharfe Noten mit Klavierklang, geführte Hinweise, adaptive Wiederholung und 75-Punkte-Probeprüfungen.",
      eyebrow: "Musiktheorie Grades 1–5 • iPhone & iPad • 4+",
      h1: "Musiktheorie Grades 1–5 sicher beherrschen. Ruhig in die Prüfung gehen.",
      lead: "Grade 5 Theorie ist Voraussetzung für praktische Prüfungen ab Grade 6. Chromaticly verbindet klare Noten, direkten Klavierklang, geführte Hinweise und kluge Wiederholung—ohne Werbung und ohne Abo-Falle.",
      ctaCheck: "5-Fragen-Check starten",
      trustItems: ["1 Gratis-Session pro Tag", "24,99 £ einmalig • Familie", "Keine Werbung · Kein Tracking"],
      demoTag: "1 Aufgabe mit Klang testen",
      demoNext: "Nächste Frage →",
      demoCounterPrefix: "Frage",
      demoHintPrefix: "Geführter Hinweis:",
      demoSuccessPrefix: "Gemeistert:",
      demoUnlockCta: "Gefällt dir das? Starte 1 kostenlose 8-Fragen-Session täglich auf iPhone & iPad →",
      demoSoundHint: "Tippe auf Anhören für Klavierklang",
      heroQuestions: [
        {
          id: "chord-ic",
          meta: "Akkorde & Kadenzen • Grade 5",
          question: "Welcher Akkord und welche Umkehrung sind hier in F-Dur notiert?",
          staveLabel: "F-Dur · Violinschlüssel",
          hearLabel: "Akkord anhören",
          choices: [
            { label: "Ia", sub: "Grundstellung (F im Bass)", correct: false, feedback: "Sieh dir den tiefsten Ton auf der Hilfslinie an: Es ist C, nicht F. Mit der Quinte im Bass ist es die zweite Umkehrung." },
            { label: "Ib", sub: "1. Umkehrung (A im Bass)", correct: false, feedback: "Bei der 1. Umkehrung liegt die Terz (A) im Bass. Hier liegt das eingestrichene C unten." },
            { label: "Ic", sub: "2. Umkehrung (C im Bass)", correct: true, feedback: "In Terzen geschichtet ist C–F–A der Akkord I in F-Dur. Da C (die Quinte) im Bass liegt, lautet die Bezeichnung Ic." },
          ],
        },
        {
          id: "clarinet-bb",
          meta: "Transposition • Grade 5",
          question: "Eine Klarinette in B (B♭) liest dieses notierte C5. Welcher Ton erklingt?",
          staveLabel: "Klarinette in B · Notiert",
          hearLabel: "C5 → B4 anhören",
          choices: [
            { label: "B4 (B♭4)", sub: "Große Sekunde tiefer", correct: true, feedback: "Die B-Klarinette klingt eine große Sekunde tiefer als notiert—notiertes C5 klingt als B4 (B♭4)." },
            { label: "D5", sub: "Große Sekunde höher", correct: false, feedback: "Eine B-Klarinette klingt TIEFER als notiert, nie höher. Gehe einen Ganzton von C5 nach unten." },
            { label: "C5", sub: "Klingend (C-Instrument)", correct: false, feedback: "Nur nicht-transponierende Instrumente wie Flöte oder Violine klingen wie notiert." },
          ],
        },
        {
          id: "alto-clef",
          meta: "C-Schlüssel • Grade 5",
          question: "Welcher Ton liegt im Altschlüssel (Bratsche) auf der mittleren Linie?",
          staveLabel: "Altschlüssel · 3. Linie",
          hearLabel: "Ton anhören",
          choices: [
            { label: "H4 (B4)", sub: "Wie im Violinschlüssel", correct: false, feedback: "Die Mitte des Altschlüssels zeigt genau auf die 3. Linie und markiert das eingestrichene C—nicht H4." },
            { label: "C4", sub: "Eingestrichenes C", correct: true, feedback: "Das Zentrum des Altschlüssels legt die mittlere Linie als eingestrichenes C (C4) fest." },
            { label: "D3", sub: "Wie im Bassschlüssel", correct: false, feedback: "Im Bassschlüssel liegt D3 in der Mitte; der Altschlüssel zentriert auf C4." },
          ],
        },
        {
          id: "meter-54",
          meta: "Unregelmäßige Taktarten • Grade 5",
          question: "Wie wird dieser 5/4-Takt in Grade 5 eingeordnet?",
          staveLabel: "5/4 · Unregelmäßiger Puls",
          hearLabel: "3+2 Puls anhören",
          choices: [
            { label: "Einfacher Fünftakt", sub: "5 Viertelschläge pro Takt", correct: true, feedback: "5/4 hat fünf unpunktierte Viertelschläge pro Takt—also ein einfacher ungerader Fünftakt." },
            { label: "Zusammengesetzter Zweitakt", sub: "2 punktierte Schläge", correct: false, feedback: "Zusammengesetzte Zweitakte (wie 6/8) bündeln Dreiergruppen. Zähle hier die fünf Viertel." },
            { label: "Einfacher Viertakt", sub: "4 Viertelschläge pro Takt", correct: false, feedback: "Ein Viertakt (4/4) hat vier Schläge. Hier stehen fünf Viertelschläge pro Takt." },
          ],
        },
      ],
      proofEyebrow: "Einblick in die App",
      proofH2: "Jeder Bildschirm arbeitet mit echten Notensystemen",
      proofLead: "Keine winzigen PDFs. Verfolge deinen geschätzten Punktestand von 75, übe alle Schlüssel und meistere Probeprüfungen unter Zeitdruck.",
      proofCards: [
        { file: "01-today", title: "Live-Stand /75", body: "Sieh deinen erwarteten Wert über alle 7 Bereiche (Pass 50, Merit 60, Distinction 65).", alt: "Chromaticly Heute-Ansicht mit 63/75 Merit-Anzeige" },
        { file: "02-chords", title: "Geführte Hinweise im Takt", body: "Ein warmer Bernstein-Ring hebt den genauen Akkord hervor und erklärt die Regel.", alt: "Chromaticly Akkordübung mit Bernstein-Markierung" },
        { file: "04-mocks", title: "20-Min- & 75-Punkte-Prüfungen", body: "Gewöhne dich ruhig an das Zeitlimit mit Verlaufsbalken und Fehlerüberprüfung.", alt: "Chromaticly Probeprüfungen mit 50/60/65 Skala" },
      ],
      valueEyebrow: "Ehrliche Preise • Keine Abo-Falle",
      valueH2: "Günstiger als eine einzige private Theoriestunde",
      valueLead: "Grade 5 braucht kein monatliches Abo. Einmal freischalten und mit bis zu 6 Familienmitgliedern über Apple teilen.",
      compareRows: [
        { label: "Privatunterricht (UK-Durchschnitt)", price: "40 £ / Std.", note: "55 £+/Std. in London · laufende Kosten" },
        { label: "Arbeitsheft-Paket (1 Grade)", price: "37,90 £", note: "Ohne Audio · manuelle Korrektur" },
        { label: "Chromaticly Grades 1–5 Lebenslang", price: "24,99 £ einmalig", note: "58 Guides · 75-Pkt.-Mocks · Familie", featured: true },
      ],
      cards: [
        { stat: "Grades 1–5", title: "58 Studienführer & Tipps", body: "30 Grade-5-Guides plus 28 Grundlagen aus Grades 1–4 für lückenloses Verständnis." },
        { stat: "10 Min/Tag", title: "Adaptive Wiederholung", body: "Kurze, ruhige Einheiten holen unsichere Schlüssel und Begriffe rechtzeitig zurück." },
        { stat: "24,99 £", title: "Einmalkauf für Familien", body: "Kein monatliches Abo für Grades 1–5. Teilbar mit bis zu 6 Personen." },
      ],
      syllabusEyebrow: "75-Punkte-Prüfungsplan",
      syllabusH2: "Alle 7 Bereiche der Online-Prüfung Grade 5",
      syllabusLead: "Abgestimmt auf die 2-Stunden-Prüfung: Pass 50 (67 %), Merit 60 (80 %), Distinction 65 (87 %).",
      syllabusRefCta: "Komplette Referenzbibliothek Grades 1–5 öffnen →",
      marksUnit: "Pkt.",
      examSections: [
        { href: "/reference/key-signatures", icon: "♯", tone: "", title: "Tonarten & Skalen", marks: 15, pct: 100, body: "Alle Dur- und Molltonarten bis 6 Vorzeichen, harmonisch/melodisch Moll, Chromatik und Stufennamen." },
        { href: "/reference/time-signatures-and-rhythm", icon: "♩", tone: "sage", title: "Rhythmus", marks: 10, pct: 66.7, body: "Unregelmäßige Taktarten (5/4, 7/8), zusammengesetzte Gruppierung, Triolen, Duolen und Pausen." },
        { href: "/reference/clefs-treble-bass-alto-tenor", icon: "𝄡", tone: "", title: "Tonhöhe & Transposition", marks: 10, pct: 66.7, body: "Alt- und Tenorschlüssel, Hilfslinien, Enharmonik sowie Klarinetten-, Horn- und Trompetentransposition." },
        { href: "/reference/intervals-simple-and-compound", icon: "↕", tone: "amber", title: "Intervalle", marks: 10, pct: 66.7, body: "Einfache und weite Intervalle (groß, klein, rein, übermäßig, vermindert) in allen Schlüsseln." },
        { href: "/reference/chords-inversions-and-cadences", icon: "I", tone: "sage", title: "Akkorde & Kadenzen", marks: 10, pct: 66.7, body: "Dreiklänge I, II, IV und V in Grundstellung, 1. und 2. Umkehrung (Ic–V–I)." },
        { href: "/reference/italian-french-german-terms", icon: "tr", tone: "amber", title: "Begriffe & Zeichen", marks: 10, pct: 66.7, body: "Italienische, deutsche und französische Spielanweisungen, Verzierungen und Orchesterinstrumente." },
        { href: "/reference/grade-5-syllabus", icon: "𝄞", tone: "", title: "Musik im Kontext", marks: 10, pct: 66.7, body: "Echte Partiturausschnitte nach Tonart, Transposition, Dynamik und Kadenzen untersuchen." },
      ],
      diagEyebrow: "Warum Fehler plötzlich klar werden",
      diagH2: "Geführte Hinweise statt roter Kreuze",
      diagLead: "Unsere exakte Notationslogik erkennt den genauen Fehler im Takt und führt Schritt für Schritt zur Regel.",
      diagBeforeTag: "Übliches Heft oder Quiz",
      diagBeforeTitle: "„Falsch — nochmal.“",
      diagBeforeBody: "Nur ein rotes Kreuz, ohne Hinweis auf Schlüssel, Vorzeichen oder Umkehrung.",
      diagBeforePrompt: "Frage 14: Bestimme den Akkord in F-Dur",
      diagBeforeWrong: "✗ Falsch (Lösung: Ic)",
      diagAfterTag: "Geführter Versuch in Chromaticly",
      diagAfterTitle: "Bernstein-Markierung + Regelhilfe",
      diagAfterBody: "Das Notensystem rahmt den Akkord ein, zeigt die Terzschichtung und spielt C4–F4–A4 vor.",
      diagAfterHint: "In Terzen ist C–F–A der Akkord I in F-Dur. Der tiefste Ton C ist die Quinte — also 2. Umkehrung (Ic).",
      diagAfterAction: "Anhören • Sicher wiederholen",
      labsEyebrow: "Interaktive Theorie-Labore",
      labsH2: "Gezieltes Training für die schwierigsten Themen",
      labsLead: "Mit Auge und Ohr direkt in der App oder in unseren kostenlosen Browser-Tools.",
      labs: [
        { icon: "𝄡", title: "4-Schlüssel-Labor", body: "Violin-, Bass-, Alt- und Tenorschlüssel sicher rund um C4 beherrschen.", href: "/reference/clefs-treble-bass-alto-tenor", cta: "Schlüssel-Guide →" },
        { icon: "⇄", title: "Transposition", body: "Notiert und klingend für B-/A-Klarinette, F-Horn und Es-Saxophon.", href: "/tools#transposition", cta: "Rechner öffnen →" },
        { icon: "5/4", title: "Ungerade Takte", body: "5/4, 5/8, 7/4 und 7/8 sicher erkennen und hören.", href: "/reference/time-signatures-and-rhythm", cta: "Rhythmus-Guide →" },
        { icon: "◎", title: "Quintenzirkel", body: "Alle Kreuz- und b-Tonarten bis 6 Vorzeichen samt Parallel-Moll.", href: "/tools#key-signatures", cta: "Entdecken →" },
      ],
      personaEyebrow: "Für alle Rollen gedacht",
      personaH2: "Sicherheit für Lernende, Eltern und Lehrkräfte",
      personas: [
        { badge: "Lernende", tone: "", title: "Kurze Einheiten, die bleiben", body: "10 Minuten täglich, Audio und ruhige Hinweise gegen Prüfungsstress.", href: "/de/grade-5-guide", cta: "5-Fragen-Check →" },
        { badge: "Eltern", tone: "forest", title: "Keine Werbung, Einmalkauf", body: "Altersfreigabe 4+, kein Tracking, keine Streak-Angst und Apple Familienfreigabe.", href: "/de/parents-safety", cta: "Eltern & Schutz →" },
        { badge: "Lehrkräfte", tone: "amber", title: "Mehr Zeit fürs Instrument", body: "Strukturiertes Üben zwischen den Stunden mit /75-Übersicht und Gratis-Referenz.", href: "/de/teachers", cta: "Für Lehrkräfte →" },
      ],
      calmEyebrow: "Ruhige Lernphilosophie",
      calmH2: "Für echte Konzentration gestaltet",
      calmLead: "Musiktheorie gelingt am besten in Ruhe—ohne Ablenkung.",
      calmItems: [
        { badge: "Ab 4 Jahren", title: "Keine Werbung & kein Tracking", body: "Keine Werbenetzwerke und keine Konto-Pflicht." },
        { badge: "Ohne Druck", title: "Ruhiger Wochenrhythmus", body: "Keine verlorenen Leben oder stressigen Serien." },
        { badge: "UK & US", title: "Terminologie wählbar", body: "Mit einem Tipp zwischen britischen und US-Namen wechseln." },
        { badge: "Offline", title: "Überall üben", body: "Läuft unterwegs und auf Standard-iPads ohne WLAN." },
      ],
      faqEyebrow: "Häufige Fragen",
      faqH2: "Wichtiges vor dem Download",
      faq: [
        { q: "Ist der Start wirklich kostenlos?", a: "Ja: 1 kostenlose 8-Fragen-Session täglich, das Schlüssel-Labor, 2 Vorschau-Guides, ein 20-Min-Mini-Test (25 Pkt.) und das komplette Web-Referenzarchiv." },
        { q: "Brauche ich ein monatliches Abo für Grades 1–5?", a: "Nein. Der Lifetime-Pass für Grades 1–5 kostet einmalig 24,99 £ inklusive Apple Familienfreigabe (bis zu 6 Personen). Der 3-Monats-Sprint für 14,99 £ verlängert sich nie automatisch." },
        { q: "Ist Chromaticly mit dem ABRSM verbunden?", a: "Nein. Chromaticly ist eine unabhängige Lern-App, ausgerichtet auf den Lehrplan ABRSM Grades 1–5, mit ausschließlich eigenen Aufgaben." },
        { q: "Läuft die App auf günstigen iPads und Kinderkonten?", a: "Ja. Alle 58 Guides, Audio, adaptive Wiederholung und Schritt-für-Schritt-Erklärungen sind auf allen kompatiblen Geräten vollständig enthalten." },
        { q: "Kann man UK- und US-Notennamen umschalten?", a: "Ja, jederzeit mit einem Tipp in allen Lektionen, Übungen und Probeprüfungen." },
      ],
      bottomH2: "Bereit, den Unterschied zu hören? Starte gratis.",
      bottomBody: "1 Gratis-Session mit 8 Fragen täglich und 20-Min-Mini-Test—ohne Konto.",
      bottomSecondary: "Preise ansehen",
      ctaGuide: "Zum Grade-5-Leitfaden",
      demoMeta: "Akkorde & Kadenzen • Grade 5",
      demoQuestion: "Welcher Akkord und welche Umkehrung sind hier in F-Dur notiert?",
      demoStaveLabel: "F-Dur · Violinschlüssel",
      demoNoteLabel: "● Ic",
      demoChoices: [
        { label: "Ia (Grundstellung)", correct: false, hint: "Der tiefste Ton ist C (die Quinte)." },
        { label: "Ib (1. Umkehrung)", correct: false, hint: "Bei der 1. Umkehrung liegt A im Bass." },
        { label: "Ic (2. Umkehrung)", correct: true },
      ],
      pillarsH2: "Drei Säulen für echte Konservatoriums-Präzision",
      pillars: [
        { badge: "Exakte Notationslogik", title: "100 % objektive Bewertung", body: "Jede Tonart, Kadenz, jedes Intervall und jede Transposition wird regelbasiert geprüft." },
        { badge: "Adaptive Wiederholung", title: "5–10 Minuten täglich", body: "Schwächere Themen kehren genau vor dem Vergessen zurück." },
        { badge: "Geführte Hinweise", title: "Verstehen statt roter Kreuze", body: "Die genaue Note im System wird markiert und verständlich erklärt." },
      ],
      bottomCta: "5-Fragen-Check starten",
    },
    pricing: {
      title: "Preise — Chromaticly | Gratis, Sprint 14,99 £ & 24,99 £ Lebenslang",
      description: "Kostenlos starten mit 1 Tagessession (8 Fragen). Grades 1–5 einmalig für 24,99 £ mit Apple Familienfreigabe freischalten.",
      eyebrow: "Transparente Preise",
      h1: "Keine versteckten Abos für Grades 1–5.",
      lead: "Günstiger als eine einzige private Theoriestunde. Einmal freischalten und mit bis zu 6 Familienmitgliedern teilen.",
      freeTitle: "Kostenloser Start",
      freePrice: "0 £",
      freeSub: "Ohne Kreditkarte oder Konto.",
      freeItems: ["1 kostenlose 8-Fragen-Session/Tag", "Schlüssel-Labor & 2 Vorschau-Guides", "1 Mini-Prüfung (20 Min / 25 Pkt.)", "UK- / US-Bezeichnungen wählbar"],
      sprintTitle: "3-Monats-Prüfungssprint",
      sprintPrice: "14,99 £",
      sprintSub: "Einmalig 3 Monate. Keine Verlängerung.",
      sprintItems: ["Alle 58 Guides & unbegrenzte Übungen", "Unbegrenzte 75-Pkt.- & Mini-Mocks", "Schlüssel-, Transpositions- & Taktlabore", "Adaptiver Lernplan & geführte Hinweise"],
      lifeBadge: "Bester Wert • Familienfreigabe",
      lifeTitle: "Grades 1–5 Lebenslang",
      lifePrice: "24,99 £",
      lifeSub: "Einmalkauf. Bis zu 6 Familienmitglieder.",
      lifeItems: ["Alle Sprint-Funktionen dauerhaft", "Apple Familienfreigabe inklusive", "Offline nutzbar ohne WLAN", "Keine Werbung, kein Tracking, kein Abo"],
      soonTitle: "Demnächst: Grades 6–8 Harmonie für iPad",
      soonBody: "Nach Grade 5 hilft ein optionales Add-on (5,99 £/Monat oder 39,99 £/Jahr) bei vierstimmigem Satz und Analyse. Grades 1–5 brauchen nie ein Abo.",
    },
    howItWorks: {
      title: "So funktioniert's — Präzise Theorie & geführte Wiederholung | Chromaticly",
      description: "Wie Chromaticly exakte Notationsregeln, 58 Guides und geführte Hinweise verbindet.",
      eyebrow: "Methodik",
      h1: "Gebaut für echtes Verständnis.",
      lead: "Gedruckte Hefte warten Wochen auf Korrektur. Chromaticly prüft nach strengen Regeln und gibt sofortiges, ruhiges Feedback.",
      ctaPrimary: "Gratis im App Store",
      ctaSecondary: "Gratis-Tools",
      steps: [
        { badge: "1. Sehen & Hören", title: "Gestochen scharfer Notensatz mit Klavier", body: "Jede Aufgabe verbindet klare Notation mit direkter Klangwiedergabe." },
        { badge: "2. Geführte Hinweise", title: "Keine Sackgassen", body: "Die genaue Note wird in Bernstein hervorgehoben und Schritt für Schritt erklärt." },
        { badge: "3. Adaptive Wiederholung", title: "5–10 Minuten täglich", body: "Vorzeichen, Schlüssel und Fachbegriffe kehren genau rechtzeitig zurück." },
      ],
      statsRow: [
        { value: "58", label: "Studienführer & Tipps" },
        { value: "75", label: "Punkte pro Probeprüfung" },
        { value: "7", label: "Offizielle Bereiche" },
        { value: "0", label: "Werbung oder Tracking" },
      ],
      reassureEyebrow: "Alle Geräte & Kinderkonten",
      reassureH2: "Voller Umfang auf Standard-iPad & Kinderkonten",
      reassureBody: "Jedes kompatible iPhone und iPad—inklusive Einsteiger-iPads und Konten unter 13 Jahren—bietet alle 58 Guides (30 Grade 5 + 28 Grades 1–4), Audio und vollständige Erklärungen.",
      syllabusH2: "Alle 7 Bereiche der 75-Punkte-Prüfung",
      syllabusLead: "Tonarten & Skalen (15 Pkt.), Rhythmus, Tonhöhe & Transposition, Intervalle, Akkorde & Kadenzen, Begriffe & Zeichen sowie Musik im Kontext (je 10 Pkt.).",
      pathEyebrow: "Aufbauender Lehrplan",
      pathH2: "58 Guides von den ersten Noten bis Grade 5",
      pathLead: "Lücken aus früheren Stufen werden automatisch erkannt und gezielt geschlossen.",
      pathSteps: [
        { grade: "Grades 1–2", title: "Noten, Werte, Violin-/Bassschlüssel & Grundtonarten", count: "14 Guides" },
        { grade: "Grades 3–4", title: "Altschlüssel, zusammengesetzte Takte, Dreiklänge", count: "14 Guides" },
        { grade: "Grade 5", title: "Tenorschlüssel, Transposition, ungerade Takte & Ic–V–I", count: "30 Guides" },
      ],
    },
    tools: {
      title: "Gratis Musiktheorie-Tools — Tonarten, Transposition, UCAS & Glossar | Chromaticly",
      description: "Kostenlose Tools: Tonarten-Finder, Transpositionsrechner, UCAS-Punkte und vollständiges Glossar.",
      eyebrow: "Kostenlose Tools",
      h1: "Gratis Musiktheorie-Tools & Rechner",
      lead: "Sofortige Helfer für Schüler, Eltern und Lehrkräfte: Tonarten, Transposition, UCAS-Punkte und Glossar.",
      jumpKeySig: "Tonarten",
      jumpTranspose: "Transposition",
      jumpUcas: "UCAS-Punkte",
      jumpGlossary: "Glossar",
      keySigEyebrow: "Quintenzirkel",
      keySigH2: "Tonarten- & Paralleltonart-Finder",
      keySigLead: "Wähle eine Dur-Tonart oder Vorzeichenanzahl für das genaue Notenbild und den Leitton in harmonisch Moll.",
      keySigRefLink: "Komplette Tonarten-Übersicht →",
      keySigSelectLabel: "Dur-Tonart oder Vorzeichen wählen",
      keySigMajorLabel: "Dur-Tonart",
      keySigMinorLabel: "Parallel-Moll",
      keySigAccLabel: "Vorzeichen",
      keySigTipLabel: "Grade-5-Tipp (Leitton harmonisch Moll)",
      hearTriad: "Dreiklang anhören",
      trEyebrow: "Prüfungswissen Grade 5",
      trH2: "Transpositionsrechner",
      trLead: "Prüfe sofort klingende und notierte Tonhöhen für Klarinette (B/A), Trompete (B), Horn (F) und Altsaxophon (Es).",
      trRefLink: "Transpositions-Leitfaden lesen →",
      trInstLabel: "Instrument",
      trDirLabel: "Richtung",
      trNoteLabel: "Ausgangston",
      trResultLabel: "Ergebnis",
      trToSounding: "Notiert → Klingend",
      trToWritten: "Klingend → Notiert",
      hearInterval: "Beide Töne anhören",
      ucasEyebrow: "Studienbewerbung UK",
      ucasH2: "UCAS-Musikpunkte-Rechner",
      ucasLead: "Bestandenes Grade 5 öffnet Grades 6–8 (bis zu 40 UCAS-Punkte).",
      ucasPGrade: "Praktischer Grad",
      ucasPResult: "Praxisergebnis",
      ucasTGrade: "Theorie-Grad",
      ucasTResult: "Theorieergebnis",
      ucasPPts: "Praxispunkte",
      ucasTPts: "Theoriepunkte",
      ucasTotal: "Gesamte UCAS-Punkte",
      ucasNone: "Keine / Grade 5 oder darunter (0 Pkt.)",
      glossaryH2: "ABRSM-Begriffe, Zeichen & Notenwerte",
      glossaryLead: "Durchsuche 139 offizielle italienische, deutsche und französische Begriffe, Zeichen und Notenwerte.",
      glossaryRefLink: "Vollständiges Wörterbuch mit Filtern →",
      glossaryCol1: "Begriff / UK-Name",
      glossaryCol2: "Kategorie / US-Name",
      glossaryCol3: "Bedeutung / Schläge (4/4)",
      filterAll: "Alle",
      filterNote: "Notenwerte",
      filterItalian: "Italienisch",
      filterGerman: "Deutsch",
      filterFrench: "Französisch",
      filterSign: "Zeichen",
      searchPlaceholder: "Nach Begriff oder Bedeutung filtern (z. B. crotchet, morendo, langsam, vite)...",
      ctaH2: "Übe alle Themen auf iPhone oder iPad",
      ctaBody: "Klare Notendarstellung, Klavierklang und 75-Punkte-Probeprüfungen.",
      ctaCheck: "5-Fragen-Check starten",
      ctaPricing: "Preise ansehen",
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
        { title: "Apple Familienfreigabe", body: "Einmal für 24,99 £ kaufen und mit bis zu 6 Familienmitgliedern teilen." },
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
      download: "Obtener en iOS",
      menu: "Menú",
      langAria: "Idioma",
    },
    footer: {
      tagline: "Preparación clara y precisa de Teoría Musical Grades 1–5 en iPhone y iPad.",
      product: "Producto",
      refLib: "Biblioteca",
      refLinks: { keys: "Armaduras", intervals: "Intervalos", terms: "Términos y signos", syllabuses: "Temarios 1–5" },
      forFamilies: "Familias y Escuelas",
      legal: "Legal y Soporte",
      privacy: "Privacidad",
      cookies: "Cookies",
      support: "Soporte",
      disclaimer:
        "Herramienta independiente alineada con el temario ABRSM Grades 1–5 Music Theory. Chromaticly no está afiliado, respaldado ni patrocinado por ABRSM. Todas las preguntas son originales.",
    },
    appStore: { small: "Descárgalo en el", big: "App Store" },
    qrModal: {
      trigger: "Escanear QR (iPhone y iPad)",
      title: "Abrir Chromaticly en iPhone o iPad",
      subtitle: "Apunta con la cámara de tu iPhone o iPad a este código para abrir el App Store y comenzar tu sesión gratuita diaria.",
      copyBtn: "Copiar enlace del App Store",
      copied: "¡Enlace copiado!",
      openAppStore: "Abrir en el App Store",
      closeAria: "Cerrar diálogo QR",
      qrAlt: "Código QR a Chromaticly en el App Store",
    },
    stickyCta: {
      title: "Chromaticly",
      sub: "Sesión gratis/día · 4+",
      button: "App iOS",
      dismissAria: "Cerrar barra de descarga",
    },
    home: {
      title: "Chromaticly — Teoría Musical ABRSM Grades 1–5 para iPhone y iPad",
      description: "Preparación serena para ABRSM Grades 1–5. Notación grabada con audio de piano, pistas guiadas, repaso adaptativo y simulacros de 75 puntos.",
      eyebrow: "Teoría Grades 1–5 • iPhone y iPad • 4+",
      h1: "Domina la Teoría Musical Grades 1–5. Entra al examen con calma.",
      lead: "El Grado 5 de Teoría es obligatorio para acceder a los exámenes prácticos 6–8. Chromaticly une partituras nítidas, audio instantáneo, pistas guiadas y repaso adaptativo—sin anuncios ni suscripción mensual obligatoria.",
      ctaCheck: "Hacer test de 5 preguntas",
      trustItems: ["1 sesión gratis al día", "24,99 £ pago único • Familia", "Sin anuncios · Sin rastreo"],
      demoTag: "Prueba 1 pregunta con sonido",
      demoNext: "Siguiente pregunta →",
      demoCounterPrefix: "P",
      demoHintPrefix: "Pista guiada:",
      demoSuccessPrefix: "Dominado:",
      demoUnlockCta: "¿Te ha gustado? Empieza 1 sesión gratuita de 8 preguntas al día en iPhone y iPad →",
      demoSoundHint: "Pulsa Escuchar para oír el piano",
      heroQuestions: [
        {
          id: "chord-ic",
          meta: "Acordes y cadencias • Grado 5",
          question: "En Fa mayor, ¿qué acorde e inversión aparecen en el pentagrama?",
          staveLabel: "Fa mayor · Clave de Sol",
          hearLabel: "Escuchar acorde",
          choices: [
            { label: "Ia", sub: "Estado fundamental (Fa en el bajo)", correct: false, feedback: "Mira la nota más grave en la línea adicional: es Do, no Fa. Con la quinta en el bajo es una segunda inversión." },
            { label: "Ib", sub: "1.ª inversión (La en el bajo)", correct: false, feedback: "La primera inversión coloca la tercera (La) en el bajo. Aquí la nota inferior es Do central." },
            { label: "Ic", sub: "2.ª inversión (Do en el bajo)", correct: true, feedback: "Apiladas por terceras, Do–Fa–La tiene fundamental Fa (acorde I en Fa mayor). Al estar Do (la quinta) en el bajo, es Ic." },
          ],
        },
        {
          id: "clarinet-bb",
          meta: "Transposición • Grado 5",
          question: "Un clarinete en Si♭ lee este Do5 escrito. ¿Qué nota real suena?",
          staveLabel: "Clarinete en Si♭ · Escrito",
          hearLabel: "Escuchar Do5 → Si♭4",
          choices: [
            { label: "Si♭4", sub: "2.ª mayor más grave", correct: true, feedback: "El clarinete en Si♭ suena una segunda mayor más grave que lo escrito: Do5 escrito suena Si♭4 real." },
            { label: "Re5", sub: "2.ª mayor más aguda", correct: false, feedback: "El clarinete en Si♭ suena MÁS GRAVE que lo escrito, nunca más agudo. Baja un tono desde Do5." },
            { label: "Do5", sub: "Sonido real", correct: false, feedback: "Solo los instrumentos no transpositores (flauta, oboe, violín) suenan a la altura escrita." },
          ],
        },
        {
          id: "alto-clef",
          meta: "Claves de Do • Grado 5",
          question: "En clave de Do en 3.ª (viola), ¿qué nota está en la línea central?",
          staveLabel: "Clave de Do en 3.ª · Línea 3",
          hearLabel: "Escuchar nota",
          choices: [
            { label: "Si4", sub: "Como en clave de Sol", correct: false, feedback: "El centro de la clave de Do en 3.ª señala exactamente la tercera línea como Do central, no Si4." },
            { label: "Do4", sub: "Do central", correct: true, feedback: "El centro de la clave de Do en 3.ª fija la tercera línea como Do central (Do4)." },
            { label: "Re3", sub: "Como en clave de Fa", correct: false, feedback: "En clave de Fa la línea central es Re3; en Do en 3.ª es Do4." },
          ],
        },
        {
          id: "meter-54",
          meta: "Compases irregulares • Grado 5",
          question: "¿Cómo se clasifica este compás de 5/4 en Grado 5?",
          staveLabel: "5/4 · Pulso irregular",
          hearLabel: "Escuchar 3+2",
          choices: [
            { label: "Simple quintuple", sub: "5 negras por compás", correct: true, feedback: "El 5/4 contiene cinco pulsos de negra sin puntillo por compás: es un compás simple de cinco tiempos." },
            { label: "Compuesto binario", sub: "2 pulsos con puntillo", correct: false, feedback: "El compuesto binario (como 6/8) agrupa en dos de tres corcheas. Cuenta las cinco negras del compás." },
            { label: "Simple cuaternario", sub: "4 negras por compás", correct: false, feedback: "El cuaternario (4/4) tiene cuatro pulsos. Aquí la indicación marca cinco por compás." },
          ],
        },
      ],
      proofEyebrow: "Dentro de la app",
      proofH2: "Cada pantalla gira en torno a partituras reales",
      proofLead: "Adiós a los PDF apretados. Consulta tu nota estimada sobre 75 y practica simulacros realistas con cronómetro.",
      proofCards: [
        { file: "01-today", title: "Indicador /75 en vivo", body: "Conoce tu puntuación proyectada en las 7 secciones (Pass 50, Merit 60, Distinction 65).", alt: "Pantalla Hoy de Chromaticly con indicador 63/75" },
        { file: "02-chords", title: "Pistas diagnósticas guiadas", body: "Un anillo ámbar resalta el acorde exacto mientras una pista clara enseña la regla.", alt: "Pantalla de acordes con anillo ámbar" },
        { file: "04-mocks", title: "Simulacros de 20 min y 75 pts", body: "Gana calma frente al reloj con gráficos de progreso y repaso de fallos.", alt: "Pantalla de simulacros con regla 50/60/65" },
      ],
      valueEyebrow: "Precio claro • Sin trampas de suscripción",
      valueH2: "Menos que una sola clase particular",
      valueLead: "Grado 5 no necesita otra cuota mensual. Paga una vez y compártelo con hasta 6 familiares mediante Apple.",
      compareRows: [
        { label: "Clase particular (media UK)", price: "40 £ / h", note: "55 £+/h en Londres · coste recurrente" },
        { label: "Cuadernos impresos (1 grado)", price: "37,90 £", note: "Sin audio · corrección manual" },
        { label: "Chromaticly Grades 1–5 Vitalicio", price: "24,99 £ único", note: "58 guías · Simulacros 75 pts · Familia", featured: true },
      ],
      cards: [
        { stat: "Grados 1–5", title: "58 Guías de estudio y consejos", body: "30 guías de Grado 5 y 28 bases de Grados 1–4 para no dejar lagunas." },
        { stat: "10 min/día", title: "Repaso adaptativo", body: "Sesiones breves que refuerzan claves, armaduras y términos antes de olvidarlos." },
        { stat: "24,99 £", title: "Pago único familiar", body: "Sin cuota mensual para Grados 1–5. Hasta 6 miembros con En familia de Apple." },
      ],
      syllabusEyebrow: "Estructura oficial de 75 puntos",
      syllabusH2: "Las 7 secciones del examen online Grado 5",
      syllabusLead: "Fiel al examen de 2 horas: Pass 50 (67 %), Merit 60 (80 %), Distinction 65 (87 %).",
      syllabusRefCta: "Explorar biblioteca completa Grades 1–5 →",
      marksUnit: "pts",
      examSections: [
        { href: "/reference/key-signatures", icon: "♯", tone: "", title: "Tonalidades y escalas", marks: 15, pct: 100, body: "Todas las tonalidades hasta 6 alteraciones, menores armónica y melódica, cromática y grados." },
        { href: "/reference/time-signatures-and-rhythm", icon: "♩", tone: "sage", title: "Ritmo", marks: 10, pct: 66.7, body: "Compases irregulares (5/4, 7/8), agrupación compuesta, tresillos, dosillos y silencios." },
        { href: "/reference/clefs-treble-bass-alto-tenor", icon: "𝄡", tone: "", title: "Altura y transposición", marks: 10, pct: 66.7, body: "Claves de Do en 3.ª y 4.ª, líneas adicionales, enarmonías y transposición." },
        { href: "/reference/intervals-simple-and-compound", icon: "↕", tone: "amber", title: "Intervalos", marks: 10, pct: 66.7, body: "Intervalos simples y compuestos en todas las claves." },
        { href: "/reference/chords-inversions-and-cadences", icon: "I", tone: "sage", title: "Acordes y cadencias", marks: 10, pct: 66.7, body: "Tríadas I, II, IV y V en estado fundamental, 1.ª y 2.ª inversión (Ic–V–I)." },
        { href: "/reference/italian-french-german-terms", icon: "tr", tone: "amber", title: "Términos y signos", marks: 10, pct: 66.7, body: "Indicaciones italianas, alemanas y francesas, adornos e instrumentos." },
        { href: "/reference/grade-5-syllabus", icon: "𝄞", tone: "", title: "Música en contexto", marks: 10, pct: 66.7, body: "Lectura de un fragmento real: tonalidad, transposición, dinámicas y cadencias." },
      ],
      diagEyebrow: "Por qué se entienden los errores",
      diagH2: "Pistas guiadas en lugar de cruces rojas",
      diagLead: "Nuestro motor determinista señala la nota o inversión exacta y guía hacia la regla.",
      diagBeforeTag: "Cuaderno o quiz habitual",
      diagBeforeTitle: "«Incorrecto — inténtalo otra vez.»",
      diagBeforeBody: "Solo una cruz roja sin explicar si el fallo está en la clave, la armadura o la inversión.",
      diagBeforePrompt: "Pregunta 14: Identifica el acorde en Fa mayor",
      diagBeforeWrong: "✗ Incorrecto (Respuesta: Ic)",
      diagAfterTag: "Reintento guiado Chromaticly",
      diagAfterTitle: "Anillo ámbar + explicación de la regla",
      diagAfterBody: "El pentagrama rodea el acorde, explica las terceras y reproduce Do4–Fa4–La4.",
      diagAfterHint: "En terceras, Do–Fa–La tiene fundamental Fa (I). Como Do (la quinta) está en el bajo, es Ic.",
      diagAfterAction: "Escuchar • Reintentar con calma",
      labsEyebrow: "Laboratorios interactivos",
      labsH2: "Práctica visual y auditiva para lo más difícil",
      labsLead: "Refuerza claves, transposición y compases irregulares en la app o en el navegador.",
      labs: [
        { icon: "𝄡", title: "Laboratorio de 4 claves", body: "Domina Sol, Fa, Do en 3.ª y Do en 4.ª alrededor del Do central.", href: "/reference/clefs-treble-bass-alto-tenor", cta: "Guía de claves →" },
        { icon: "⇄", title: "Transposición", body: "Convierte escrito y real para clarinete, trompa en Fa y saxo alto.", href: "/tools#transposition", cta: "Calculadora →" },
        { icon: "5/4", title: "Compases irregulares", body: "Siente 5/4, 5/8, 7/4 y 7/8 por vista y oído.", href: "/reference/time-signatures-and-rhythm", cta: "Guía de ritmo →" },
        { icon: "◎", title: "Círculo de quintas", body: "Explora hasta 6 alteraciones y sus relativas menores.", href: "/tools#key-signatures", cta: "Explorar →" },
      ],
      personaEyebrow: "Pensado para todos",
      personaH2: "Confianza para alumnos, familias y profesores",
      personas: [
        { badge: "Alumnos", tone: "", title: "Sesiones cortas que funcionan", body: "10 minutos al día, audio y pistas claras para perder el miedo al examen.", href: "/es/grade-5-guide", cta: "Hacer el test →" },
        { badge: "Familias", tone: "forest", title: "Sin anuncios ni cuotas", body: "Edad 4+, sin rastreo, sin presión de rachas y En familia de Apple.", href: "/es/parents-safety", cta: "Familias y seguridad →" },
        { badge: "Profesores", tone: "amber", title: "Más tiempo para el instrumento", body: "Asigna repaso entre clases con seguimiento /75 y referencia gratuita.", href: "/es/teachers", cta: "Para profesores →" },
      ],
      calmEyebrow: "Estudio sereno",
      calmH2: "Diseñado para concentrarse de verdad",
      calmLead: "Sin distracciones ni trucos de adicción.",
      calmItems: [
        { badge: "Edad 4+", title: "Cero anuncios ni rastreo", body: "Sin redes publicitarias ni obligación de crear cuenta." },
        { badge: "Sin estrés", title: "Ritmo semanal tranquilo", body: "Sin vidas ni penalizaciones por perder una racha." },
        { badge: "UK y US", title: "Nomenclatura a elección", body: "Cambia entre nombres británicos y americanos en un toque." },
        { badge: "Sin conexión", title: "Estudia donde quieras", body: "Funciona sin Wi-Fi en cualquier iPad compatible." },
      ],
      faqEyebrow: "Preguntas frecuentes",
      faqH2: "Dudas habituales antes de descargar",
      faq: [
        { q: "¿Es realmente gratis para empezar?", a: "Sí: 1 sesión diaria gratuita de 8 preguntas, laboratorio de claves, 2 guías de muestra, miniexamen de 20 min (25 pts) y la biblioteca web." },
        { q: "¿Necesito una suscripción mensual para Grados 1–5?", a: "No. El Pase Vitalicio Grades 1–5 cuesta 24,99 £ una vez con En familia de Apple (hasta 6 miembros). El Sprint de 3 meses (14,99 £) nunca se renueva automáticamente." },
        { q: "¿Chromaticly está afiliado a ABRSM?", a: "No. Es una aplicación independiente alineada con el temario ABRSM Grades 1–5, con preguntas 100 % originales." },
        { q: "¿Funciona en iPads básicos y cuentas infantiles?", a: "Sí. Las 58 guías, audio, repaso adaptativo y explicaciones están disponibles en todos los dispositivos compatibles." },
        { q: "¿Puedo alternar entre terminología UK y US?", a: "Sí, con un toque en lecciones, ejercicios y simulacros." },
      ],
      bottomH2: "¿Listo para escuchar la diferencia? Empieza gratis hoy.",
      bottomBody: "1 sesión diaria gratis de 8 preguntas y miniexamen de 20 min—sin cuenta.",
      bottomSecondary: "Ver precios",
      ctaGuide: "Leer la guía de Grado 5",
      demoMeta: "Acordes y cadencias • Grado 5",
      demoQuestion: "En Fa mayor, ¿qué acorde e inversión aparecen en el pentagrama?",
      demoStaveLabel: "Fa mayor · Clave de Sol",
      demoNoteLabel: "● Ic",
      demoChoices: [
        { label: "Ia (fundamental)", correct: false, hint: "La nota más grave es Do (la quinta)." },
        { label: "Ib (1.ª inversión)", correct: false, hint: "La 1.ª inversión lleva La en el bajo." },
        { label: "Ic (2.ª inversión)", correct: true },
      ],
      pillarsH2: "Tres pilares con rigor de conservatorio",
      pillars: [
        { badge: "Motor determinista", title: "Corrección 100 % objetiva", body: "Cada armadura, cadencia, intervalo y transposición sigue reglas musicales exactas." },
        { badge: "Repaso adaptativo", title: "5–10 minutos al día", body: "Recupera los temas débiles justo antes de que se olviden." },
        { badge: "Pistas guiadas", title: "Aprender de cada error", body: "Resalta la nota exacta y guía hasta comprender la regla." },
      ],
      bottomCta: "Hacer el test de 5 preguntas",
    },
    pricing: {
      title: "Precios — Chromaticly | Gratis, Sprint 14,99 £ y Vitalicio 24,99 £",
      description: "Empieza gratis con 1 sesión diaria de 8 preguntas. Desbloquea Grados 1–5 por 24,99 £ pago único con En familia de Apple.",
      eyebrow: "Precios transparentes",
      h1: "Sin suscripciones sorpresa para Grados 1–5.",
      lead: "Menos que una sola clase particular. Desbloquea una vez y compártelo con hasta 6 familiares.",
      freeTitle: "Inicio Gratuito",
      freePrice: "0 £",
      freeSub: "Sin tarjeta ni registro.",
      freeItems: ["1 sesión diaria gratuita de 8 preguntas", "Laboratorio de claves y 2 guías", "1 miniexamen de 20 min (25 pts)", "Selector UK / US"],
      sprintTitle: "Sprint de Examen (3 meses)",
      sprintPrice: "14,99 £",
      sprintSub: "Pago único de 3 meses. Sin renovación.",
      sprintItems: ["58 guías y práctica ilimitada Grades 1–5", "Simulacros ilimitados (75 pts y mini)", "Laboratorios de claves, transposición y compás", "Plan adaptativo y pistas guiadas"],
      lifeBadge: "Mejor valor • En familia",
      lifeTitle: "Pase Vitalicio Grades 1–5",
      lifePrice: "24,99 £",
      lifeSub: "Pago único. Hasta 6 miembros.",
      lifeItems: ["Todo el contenido del Sprint para siempre", "En familia de Apple incluido", "Funciona sin conexión a internet", "Cero anuncios, cero rastreo, cero renovaciones"],
      soonTitle: "Próximamente: Armonía Grados 6–8 para iPad",
      soonBody: "Tras aprobar Grado 5, un complemento opcional (5,99 £/mes o 39,99 £/año) cubrirá armonía a 4 voces y análisis.",
    },
    howItWorks: {
      title: "Cómo funciona — Teoría exacta y repaso guiado | Chromaticly",
      description: "Descubre cómo Chromaticly combina motor de notación exacto, 58 guías y pistas guiadas.",
      eyebrow: "Pedagogía",
      h1: "Diseñado para entender la teoría musical.",
      lead: "Los cuadernos tardan semanas en corregirse. Chromaticly verifica cada respuesta con reglas exactas y da respuesta inmediata compás a compás.",
      ctaPrimary: "Empezar gratis",
      ctaSecondary: "Herramientas gratis",
      steps: [
        { badge: "1. Leer y Escuchar", title: "Notación nítida con piano", body: "Cada pregunta muestra partitura limpia con reproducción instantánea." },
        { badge: "2. Pistas guiadas", title: "Sin callejones sin salida", body: "Resalta la nota exacta en ámbar y guía hasta la regla." },
        { badge: "3. Memoria adaptativa", title: "5–10 minutos al día", body: "Refuerza armaduras, claves y términos justo antes del olvido." },
      ],
      statsRow: [
        { value: "58", label: "Guías de estudio y consejos" },
        { value: "75", label: "Puntos por simulacro" },
        { value: "7", label: "Secciones oficiales" },
        { value: "0", label: "Anuncios o rastreadores" },
      ],
      reassureEyebrow: "Todos los dispositivos y cuentas infantiles",
      reassureH2: "Temario completo en iPad básico y cuentas infantiles",
      reassureBody: "En cualquier iPhone o iPad compatible tienes las 58 guías (30 Grado 5 + 28 Grados 1–4), audio y explicaciones completas.",
      syllabusH2: "Las 7 secciones del examen de 75 puntos",
      syllabusLead: "Tonalidades y escalas (15 pts), Ritmo, Altura y transposición, Intervalos, Acordes y cadencias, Términos y signos, y Música en contexto (10 pts cada una).",
      pathEyebrow: "Recorrido progresivo",
      pathH2: "58 guías desde las primeras notas hasta Grado 5",
      pathLead: "Las lagunas de cursos anteriores se detectan y se repasan automáticamente.",
      pathSteps: [
        { grade: "Grados 1–2", title: "Notas, valores, claves de Sol/Fa y armaduras básicas", count: "14 guías" },
        { grade: "Grados 3–4", title: "Clave de Do en 3.ª, compases compuestos y tríadas", count: "14 guías" },
        { grade: "Grado 5", title: "Clave de Do en 4.ª, transposición, irregulares e Ic–V–I", count: "30 guías" },
      ],
    },
    tools: {
      title: "Herramientas Gratis de Teoría Musical — Armaduras, Transposición, UCAS y Glosario | Chromaticly",
      description: "Calculadoras gratuitas de armaduras, transposición, puntos UCAS y glosario completo Grades 1–5.",
      eyebrow: "Herramientas gratuitas",
      h1: "Herramientas y Calculadoras de Teoría",
      lead: "Utilidades instantáneas para alumnos, padres y profesores: armaduras, transposición, puntos UCAS y glosario.",
      jumpKeySig: "Armaduras",
      jumpTranspose: "Transposición",
      jumpUcas: "Puntos UCAS",
      jumpGlossary: "Glosario",
      keySigEyebrow: "Círculo de quintas",
      keySigH2: "Buscador de armaduras y relativas menores",
      keySigLead: "Elige una tonalidad o número de alteraciones para ver su armadura y la sensible menor armónica.",
      keySigRefLink: "Ver tabla completa de armaduras →",
      keySigSelectLabel: "Elige tonalidad mayor o alteraciones",
      keySigMajorLabel: "Tonalidad mayor",
      keySigMinorLabel: "Relativa menor",
      keySigAccLabel: "Alteraciones",
      keySigTipLabel: "Consejo Grado 5 (sensible menor armónica)",
      hearTriad: "Escuchar tríada",
      trEyebrow: "Esencial Grado 5",
      trH2: "Calculadora de transposición",
      trLead: "Comprueba si un instrumento suena más agudo o más grave que lo escrito: clarinete, trompeta, trompa y saxo alto.",
      trRefLink: "Ver guía de transposición →",
      trInstLabel: "Instrumento",
      trDirLabel: "Dirección",
      trNoteLabel: "Nota inicial",
      trResultLabel: "Resultado",
      trToSounding: "Escrito → Sonido real",
      trToWritten: "Sonido real → Escrito",
      hearInterval: "Escuchar ambas notas",
      ucasEyebrow: "Universidades de UK",
      ucasH2: "Calculadora de puntos UCAS",
      ucasLead: "Aprobar Grado 5 abre acceso a Grados 6–8 (hasta 40 puntos UCAS).",
      ucasPGrade: "Grado práctico",
      ucasPResult: "Resultado práctico",
      ucasTGrade: "Grado teoría",
      ucasTResult: "Resultado teoría",
      ucasPPts: "Puntos práctica",
      ucasTPts: "Puntos teoría",
      ucasTotal: "Total UCAS",
      ucasNone: "Ninguno / Grado 5 o inferior (0 pts)",
      glossaryH2: "Glosario ABRSM de términos, signos y figuras",
      glossaryLead: "Busca entre 139 términos italianos, alemanes y franceses, signos y figuras UK/US.",
      glossaryRefLink: "Abrir diccionario completo con filtros →",
      glossaryCol1: "Término / Nombre UK",
      glossaryCol2: "Categoría / Equivalente US",
      glossaryCol3: "Significado / Pulsos (4/4)",
      filterAll: "Todos",
      filterNote: "Figuras",
      filterItalian: "Italiano",
      filterGerman: "Alemán",
      filterFrench: "Francés",
      filterSign: "Signos",
      searchPlaceholder: "Filtrar por término o significado (ej. crotchet, morendo, langsam, vite)...",
      ctaH2: "Practica todo el temario en iPhone y iPad",
      ctaBody: "Notación nítida, audio de piano y simulacros de 75 puntos.",
      ctaCheck: "Hacer test de 5 preguntas",
      ctaPricing: "Ver precios",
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
        { title: "En familia de Apple", body: "Compra una vez por 24,99 £ y compártelo con hasta 6 familiares." },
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
      menu: "メニュー",
      langAria: "言語",
    },
    footer: {
      tagline: "iPhone・iPadで学ぶ、明快で正確なGrade 1〜5 音楽理論対策アプリ。",
      product: "製品",
      refLib: "リファレンス",
      refLinks: { keys: "調号", intervals: "音程", terms: "用語と記号", syllabuses: "Grade 1〜5要項" },
      forFamilies: "ご家庭・学校向け",
      legal: "規約・サポート",
      privacy: "プライバシー",
      cookies: "Cookie",
      support: "サポート",
      disclaimer:
        "独立した学習支援アプリであり、ABRSM Grade 1〜5 音楽理論シラバスに準拠しています。ChromaticlyはABRSMとの提携・推奨・スポンサー関係にありません。すべての問題はオリジナルです。",
    },
    appStore: { small: "App Storeから", big: "ダウンロード" },
    qrModal: {
      trigger: "QRでiPhone / iPadへ",
      title: "iPhone・iPadでChromaticlyを開く",
      subtitle: "カメラでQRコードを読み取るとApp Storeが開き、毎日の無料セッションをすぐ始められます。",
      copyBtn: "App Storeリンクをコピー",
      copied: "コピーしました！",
      openAppStore: "App Storeで開く",
      closeAria: "QRダイアログを閉じる",
      qrAlt: "ChromaticlyのApp StoreリンクQRコード",
    },
    stickyCta: {
      title: "Chromaticly",
      sub: "毎日無料セッション · 4+",
      button: "iOSアプリ",
      dismissAria: "ダウンロードバーを閉じる",
    },
    home: {
      title: "Chromaticly — ABRSM Grade 1〜5 音楽理論アプリ（iPhone・iPad）",
      description: "ABRSM Grade 1〜5シラバス準拠。鮮明な楽譜とピアノ再生、ガイドヒント、適応型復習、75点満点の模擬試験を搭載。",
      eyebrow: "Grade 1〜5 音楽理論 • iPhone & iPad • 4+",
      h1: "Grade 1〜5 音楽理論を確実に習得。落ち着いた気持ちで本番へ。",
      lead: "Grade 5理論合格は実技Grade 6〜8受験の必須条件です。Chromaticlyは美しい楽譜、即座のピアノ再生、段階的ヒント、適応型復習スケジュールを広告なし・月額サブスク不要でお届けします。",
      ctaCheck: "5問チェックを試す",
      trustItems: ["毎日1回無料セッション", "買い切り£24.99・ファミリー共有", "広告なし・追跡なし"],
      demoTag: "1問試して音を聴く",
      demoNext: "次の問題 →",
      demoCounterPrefix: "Q",
      demoHintPrefix: "ガイドヒント：",
      demoSuccessPrefix: "習得：",
      demoUnlockCta: "続きをiPhone・iPadで。毎日1回・8問の無料セッションから →",
      demoSoundHint: "「聴く」をタップしてピアノ音を再生",
      heroQuestions: [
        {
          id: "chord-ic",
          meta: "和音と終止形 • Grade 5",
          question: "ヘ長調（F major）で、譜面の和音と転回形はどれですか？",
          staveLabel: "ヘ長調 · ト音記号",
          hearLabel: "和音を聴く",
          choices: [
            { label: "Ia", sub: "基本形（バスにF）", correct: false, feedback: "五線の下の加線にある最低音を確認しましょう。FではなくC（第5音）なので第2転回形です。" },
            { label: "Ib", sub: "第1転回形（バスにA）", correct: false, feedback: "第1転回形は第3音（A）がバスに来ます。ここでは中央のド（C4）が最低音です。" },
            { label: "Ic", sub: "第2転回形（バスにC）", correct: true, feedback: "3度に並べるとC–F–Aとなり、根音はF（ヘ長調のI）。第5音のCがバスにあるためIcです。" },
          ],
        },
        {
          id: "clarinet-bb",
          meta: "移調楽器 • Grade 5",
          question: "B♭クラリネットが記譜音C5を読むとき、実際に鳴る音はどれですか？",
          staveLabel: "B♭クラリネット · 記譜音",
          hearLabel: "C5 → B♭4を聴く",
          choices: [
            { label: "B♭4", sub: "長2度低い", correct: true, feedback: "B♭クラリネットは記譜より長2度低く鳴るため、記譜C5は実音B♭4になります。" },
            { label: "D5", sub: "長2度高い", correct: false, feedback: "B♭クラリネットは記譜より「低く」鳴ります。C5から全音下げて実音を探しましょう。" },
            { label: "C5", sub: "実音と同じ", correct: false, feedback: "フルートやバイオリンなどの非移調楽器のみ記譜通りに鳴ります。" },
          ],
        },
        {
          id: "alto-clef",
          meta: "ハ音記号 • Grade 5",
          question: "アルト記号（ヴィオラ）で、第3線の音は何ですか？",
          staveLabel: "アルト記号 · 第3線",
          hearLabel: "音を聴く",
          choices: [
            { label: "B4", sub: "ト音記号と同じ", correct: false, feedback: "アルト記号の中心は第3線を指し、そこはB4ではなく中央ハ（C4）です。" },
            { label: "C4", sub: "中央ハ（ド）", correct: true, feedback: "アルト記号の中央のくぼみが第3線を指し、中央ハ（C4）を表します。" },
            { label: "D3", sub: "ヘ音記号と同じ", correct: false, feedback: "ヘ音記号の第3線はD3ですが、アルト記号はC4を示します。" },
          ],
        },
        {
          id: "meter-54",
          meta: "変拍子 • Grade 5",
          question: "Grade 5ではこの5/4拍子をどのように分類しますか？",
          staveLabel: "5/4 · 変拍子",
          hearLabel: "3+2拍を聴く",
          choices: [
            { label: "単純5拍子", sub: "1小節に四分音符5拍", correct: true, feedback: "5/4は付点のない四分音符が1小節に5拍あるため、単純5拍子です。" },
            { label: "複合2拍子", sub: "付点音符が2拍", correct: false, feedback: "複合2拍子（6/8など）は3連グループが2つです。小節内の5つの四分音符を数えましょう。" },
            { label: "単純4拍子", sub: "1小節に四分音符4拍", correct: false, feedback: "4/4は4拍子です。この拍子記号は1小節に5拍を示します。" },
          ],
        },
      ],
      proofEyebrow: "アプリ画面",
      proofH2: "すべての画面が本物の楽譜を中心に設計",
      proofLead: "見づらいPDFとはさようなら。75点満点の到達予測、全記号の練習、本番同様の模擬試験を体験できます。",
      proofCards: [
        { file: "01-today", title: "到達予測ダイヤル /75", body: "全7分野の予測得点を確認（合格50 / 優良60 / 優秀65）。", alt: "Chromaticly 今日画面 63/75 Merit表示" },
        { file: "02-chords", title: "やさしい診断ヒント", body: "琥珀色のリングが対象の和音や音符を示し、理由をわかりやすく解説します。", alt: "琥珀色のハイライトリング付き和音練習画面" },
        { file: "04-mocks", title: "20分＆75点満点の模擬試験", body: "時間配分と推移グラフ、間違い問題の復習で落ち着いて本番へ。", alt: "50/60/65基準線付き模擬試験画面" },
      ],
      valueEyebrow: "明朗な買い切り • サブスクの罠なし",
      valueH2: "個人レッスン1回分未満の価格で",
      valueLead: "Grade 5に毎月の課金は不要。1回の購入でAppleファミリー共有（最大6人）に対応します。",
      compareRows: [
        { label: "個人理論レッスン（英国平均）", price: "£40 / 時間", note: "ロンドンは£55+/時間・毎回費用が発生" },
        { label: "紙の問題集セット（1グレード）", price: "£37.90", note: "音声なし・手作業の採点" },
        { label: "Chromaticly Grade 1–5 永久パス", price: "£24.99 買い切り", note: "58ガイド・模擬試験・ファミリー共有", featured: true },
      ],
      cards: [
        { stat: "Grade 1–5", title: "58の学習ガイド＆試験のコツ", body: "Grade 5の30ガイドに加え、Grade 1〜4の基礎28ガイドを収録。" },
        { stat: "1日10分", title: "適応型メモリ復習", body: "忘れやすい音部記号・調号・用語を最適なタイミングで再出題。" },
        { stat: "£24.99", title: "買い切りファミリー共有", body: "Grade 1〜5は月額課金なし。ご家族最大6人で共有できます。" },
      ],
      syllabusEyebrow: "75点満点 試験構成",
      syllabusH2: "Grade 5オンライン試験の全7分野",
      syllabusLead: "2時間・選択式の公式形式に準拠（合格50 / 優良60 / 優秀65）。各項目から無料ガイドを読めます。",
      syllabusRefCta: "Grade 1〜5 リファレンス集を見る →",
      marksUnit: "点",
      examSections: [
        { href: "/reference/key-signatures", icon: "♯", tone: "", title: "調と音階", marks: 15, pct: 100, body: "シャープ・フラット6つまでの長短調、和声的・旋律的短音階、半音階、音階各音の名称。" },
        { href: "/reference/time-signatures-and-rhythm", icon: "♩", tone: "sage", title: "リズム", marks: 10, pct: 66.7, body: "変拍子（5/4、7/8）、複合拍子の連桁、3連符・2連符、休符。" },
        { href: "/reference/clefs-treble-bass-alto-tenor", icon: "𝄡", tone: "", title: "音高と移調", marks: 10, pct: 66.7, body: "アルト・テノール記号、加線、異名同音、クラリネット・ホルン・トランペットの移調。" },
        { href: "/reference/intervals-simple-and-compound", icon: "↕", tone: "amber", title: "音程", marks: 10, pct: 66.7, body: "単音程と複音程（長・短・完全・増・減）を全音部記号で判定。" },
        { href: "/reference/chords-inversions-and-cadences", icon: "I", tone: "sage", title: "和音と終止形", marks: 10, pct: 66.7, body: "I・II・IV・Vの三和音（基本形・第1・第2転回形、Ic–V–I）。" },
        { href: "/reference/italian-french-german-terms", icon: "tr", tone: "amber", title: "用語と記号", marks: 10, pct: 66.7, body: "イタリア語・ドイツ語・フランス語の演奏標語、装飾音、管弦楽器。" },
        { href: "/reference/grade-5-syllabus", icon: "𝄞", tone: "", title: "楽曲読解", marks: 10, pct: 66.7, body: "実際の楽譜から調性・移調・強弱・終止形を読み取る総合問題。" },
      ],
      diagEyebrow: "間違いが納得に変わる理由",
      diagH2: "赤いバツの代わりに、やさしいガイドヒント",
      diagLead: "厳密な楽譜判定エンジンが該当する音や転回形を特定し、ルールへ導きます。",
      diagBeforeTag: "一般的な問題集・アプリ",
      diagBeforeTitle: "「不正解。もう一度。」",
      diagBeforeBody: "記号の読み間違いか、調号の見落としか、転回形か分からず行き詰まります。",
      diagBeforePrompt: "問14：ヘ長調の和音を答えよ",
      diagBeforeWrong: "✗ 不正解（正解：Ic）",
      diagAfterTag: "Chromaticlyのガイド付き再挑戦",
      diagAfterTitle: "琥珀色ハイライト＋理論ヒント",
      diagAfterBody: "対象の和音を囲み、3度の積み上げと実際のピアノ音を確認してから再挑戦できます。",
      diagAfterHint: "3度に並べるとC–F–Aは根音F（I）。最低音がC（第5音）なので第2転回形Icです。",
      diagAfterAction: "聴いて確認 • 自信を持って再挑戦",
      labsEyebrow: "インタラクティブ・ラボ",
      labsH2: "つまずきやすい分野を手と耳で練習",
      labsLead: "アプリ内ラボと無料ブラウザツールで、視覚と聴覚の両方から定着させます。",
      labs: [
        { icon: "𝄡", title: "4記号ラボ", body: "中央ハを基準にト音・ヘ音・アルト・テノール記号を習得。", href: "/reference/clefs-treble-bass-alto-tenor", cta: "記号ガイド →" },
        { icon: "⇄", title: "移調ラボ", body: "B♭/Aクラリネット、Fホルン、E♭サックスの記譜と実音を変換。", href: "/tools#transposition", cta: "計算機へ →" },
        { icon: "5/4", title: "変拍子", body: "5/4・5/8・7/4・7/8の拍感を視覚と音で体得。", href: "/reference/time-signatures-and-rhythm", cta: "リズムガイド →" },
        { icon: "◎", title: "五度圏", body: "6つまでの調号と平行短調・導音を一覧探索。", href: "/tools#key-signatures", cta: "探索する →" },
      ],
      personaEyebrow: "立場に合わせた設計",
      personaH2: "生徒・保護者・先生すべてに安心を",
      personas: [
        { badge: "生徒向け", tone: "", title: "10分で定着する静かな学習", body: "音声とやさしいヒントで、アルト記号や2時間試験への不安を解消。", href: "/ja/grade-5-guide", cta: "5問チェック →" },
        { badge: "保護者向け", tone: "forest", title: "広告なし・買い切りの安心", body: "4+対象、追跡なし、連続記録のプレッシャーなし、ファミリー共有対応。", href: "/ja/parents-safety", cta: "保護者と安全性 →" },
        { badge: "指導者向け", tone: "amber", title: "レッスンは実技に集中", body: "レッスン間の理論復習を自動化し、/75到達度と無料資料を活用。", href: "/ja/teachers", cta: "指導者・学校 →" },
      ],
      calmEyebrow: "落ち着いた学習哲学",
      calmH2: "本当の集中のためのデザイン",
      calmLead: "音楽学習に必要なのは静かな集中です。",
      calmItems: [
        { badge: "4+ 対象", title: "広告なし・追跡なし", body: "広告ネットワークや必須アカウントはありません。" },
        { badge: "焦らせない", title: "穏やかな週間リズム", body: "ライフ制や連続記録の罰則を排除しました。" },
        { badge: "UK / US", title: "用語をワンタップ切替", body: "英国式と米国式の音価表記を自在に切り替え。" },
        { badge: "オフライン", title: "どこでも学習", body: "Wi-Fiなしでも通学中や標準iPadで使えます。" },
      ],
      faqEyebrow: "よくある質問",
      faqH2: "ダウンロード前の確認ポイント",
      faq: [
        { q: "本当に無料で始められますか？", a: "はい。毎日1回・8問の無料セッション、記号ラボ、2つのプレビューガイド、20分ミニ模擬試験（25点）、Webリファレンス集が無料で使えます。" },
        { q: "Grade 1〜5に月額サブスクは必要ですか？", a: "いいえ。£24.99の買い切りで最大6人のファミリー共有が使えます。直前対策用の3か月スプリント（£14.99）も自動更新はありません。" },
        { q: "ChromaticlyはABRSMの公式アプリですか？", a: "いいえ。ABRSM Grade 1〜5シラバスに準拠した独立アプリで、問題はすべてオリジナルです。" },
        { q: "エントリーモデルのiPadや子ども用アカウントでも使えますか？", a: "はい。58の学習ガイド、音声再生、適応型復習、解説のすべてが同一に利用できます。" },
        { q: "英国式と米国式の用語を切り替えられますか？", a: "はい。ワンタップですべてのレッスン・演習・模擬試験で切り替わります。" },
      ],
      bottomH2: "違いを音で体感。まずは今日から無料で。",
      bottomBody: "毎日8問の無料セッションと20分ミニ試験をiPhone・iPadで。登録不要。",
      bottomSecondary: "料金を見る",
      ctaGuide: "Grade 5 ガイドを見る",
      demoMeta: "和音と終止形 • Grade 5",
      demoQuestion: "ヘ長調（F major）で、譜面の和音と転回形はどれですか？",
      demoStaveLabel: "ヘ長調 · ト音記号",
      demoNoteLabel: "● Ic",
      demoChoices: [
        { label: "Ia（基本形）", correct: false, hint: "最低音がC（第5音）です。" },
        { label: "Ib（第1転回形）", correct: false, hint: "第1転回形はバスにAが来ます。" },
        { label: "Ic（第2転回形）", correct: true },
      ],
      pillarsH2: "音楽院水準の正確さを支える3つの柱",
      pillars: [
        { badge: "決定的楽譜エンジン", title: "100%客観的な正誤判定", body: "調号・終止形・音程・移調を厳密な理論ルールで判定します。" },
        { badge: "適応型復習", title: "1日5〜10分で定着", body: "忘れやすい知識を最適なタイミングで再出題します。" },
        { badge: "ガイドヒント", title: "間違いから理解を育む", body: "五線譜上の音符を強調してルールへ導きます。" },
      ],
      bottomCta: "5問の理解度チェックを試す",
    },
    pricing: {
      title: "料金 — Chromaticly | 無料・3か月スプリント£14.99・買い切り£24.99",
      description: "毎日8問の無料セッションからスタート。Grade 1〜5を£24.99の買い切り（ファミリー共有対応）でアンロック。",
      eyebrow: "明朗な料金体系",
      h1: "Grade 1〜5に予期せぬ月額課金はありません。",
      lead: "個人レッスン1回分未満。一度購入すれば最大6人の家族と共有できます。",
      freeTitle: "無料スターター",
      freePrice: "£0",
      freeSub: "クレジットカード・登録不要。",
      freeItems: ["毎日1回・8問の無料セッション", "記号ラボ＆2つのプレビューガイド", "20分ミニ模擬試験（25点）", "英国式 / 米国式 用語切り替え"],
      sprintTitle: "3か月 試験スプリント",
      sprintPrice: "£14.99",
      sprintSub: "3か月限定パス。自動更新なし。",
      sprintItems: ["全58ガイド＆無制限演習", "75点＆ミニ模擬試験が無制限", "記号・移調・変拍子ラボ", "適応型スケジュール＆ヒント"],
      lifeBadge: "一番人気 • ファミリー共有",
      lifeTitle: "Grade 1–5 永久パス",
      lifePrice: "£24.99",
      lifeSub: "買い切り。最大6人で共有可能。",
      lifeItems: ["スプリントの全機能を永久に利用", "Appleファミリー共有込み", "Wi-Fiなしのオフライン学習", "広告なし・追跡なし・自動更新なし"],
      soonTitle: "近日公開：iPad向け Grade 6–8 和声スタジオ",
      soonBody: "Grade 5合格後、任意のアドオン（£5.99/月または£39.99/年）で4声体和声と分析を学べます。",
    },
    howItWorks: {
      title: "学習の流れ — 正確な理論とガイド付き復習 | Chromaticly",
      description: "決定的楽譜エンジン、58の学習ガイド、適応型復習でGrade 1〜5を習得する仕組み。",
      eyebrow: "学習メソッド",
      h1: "音楽理論が本当に身につく設計。",
      lead: "紙の問題集は添削まで何週間もかかります。Chromaticlyは厳密なルールで即座に判定し、小節ごとに解説します。",
      ctaPrimary: "App Storeで無料で始める",
      ctaSecondary: "無料ツール",
      steps: [
        { badge: "1. 見て聴く", title: "印刷品質の楽譜とピアノ再生", body: "鮮明な楽譜とワンタップ再生で、視覚と聴覚を結びつけます。" },
        { badge: "2. ガイドヒント", title: "行き止まりにしない解説", body: "該当する音を琥珀色で囲み、正しいルールへ導きます。" },
        { badge: "3. 適応型復習", title: "1日5〜10分で定着", body: "苦手な調号・音部記号・用語を忘れる前に復習します。" },
      ],
      statsRow: [
        { value: "58", label: "学習ガイド＆試験のコツ" },
        { value: "75", label: "模擬試験の満点" },
        { value: "7", label: "公式試験分野" },
        { value: "0", label: "広告・追跡SDK" },
      ],
      reassureEyebrow: "すべての端末＆子ども用アカウント",
      reassureH2: "標準iPadや13歳未満アカウントでも全機能に対応",
      reassureBody: "対応するすべてのiPhone・iPadで、58の学習ガイド（Grade 5：30＋Grade 1〜4：28）、音声再生、適応型復習、解説を完全に利用できます。",
      syllabusH2: "75点満点オンライン試験の全7分野",
      syllabusLead: "調と音階（15点）、リズム、音高と移調、音程、和音と終止形、用語と記号、楽曲読解（各10点）。",
      pathEyebrow: "段階的カリキュラム",
      pathH2: "最初の音符からGrade 5優秀まで58ガイド",
      pathLead: "前のグレードの基礎抜けも自動で検出し、必要なガイドへ案内します。",
      pathSteps: [
        { grade: "Grades 1–2", title: "音符・拍子・基本の調・ト音/ヘ音記号", count: "14ガイド" },
        { grade: "Grades 3–4", title: "アルト記号・複合拍子・三和音・音楽用語", count: "14ガイド" },
        { grade: "Grade 5", title: "テノール記号・移調・変拍子・Ic–V–I", count: "30ガイド" },
      ],
    },
    tools: {
      title: "無料音楽理論ツール — 調号・移調計算・UCAS・用語集 | Chromaticly",
      description: "調号＆平行短調ファインダー、移調計算機、UCASポイント計算機、Grade 1〜5用語集を無料で提供。",
      eyebrow: "無料ツール集",
      h1: "無料 音楽理論ツール＆計算機",
      lead: "生徒・保護者・先生のためのブラウザツール：調号検索、移調計算、UCASポイント、用語集。",
      jumpKeySig: "調号検索",
      jumpTranspose: "移調計算",
      jumpUcas: "UCAS計算",
      jumpGlossary: "用語集",
      keySigEyebrow: "五度圏",
      keySigH2: "調号＆平行短調ファインダー",
      keySigLead: "長調または調号の数を選ぶと、正確な調号と和声的短音階の導音を表示します。",
      keySigRefLink: "調号一覧を見る →",
      keySigSelectLabel: "長調または調号を選択",
      keySigMajorLabel: "長調",
      keySigMinorLabel: "平行短調",
      keySigAccLabel: "調号の臨時記号",
      keySigTipLabel: "Grade 5 ヒント（和声的短音階の導音）",
      hearTriad: "主和音を聴く",
      trEyebrow: "Grade 5 必須",
      trH2: "移調楽器計算機",
      trLead: "B♭/Aクラリネット、トランペット、Fホルン、アルトサックスの記譜音と実音を即座に変換します。",
      trRefLink: "移調ガイドを読む →",
      trInstLabel: "楽器",
      trDirLabel: "変換方向",
      trNoteLabel: "元の音",
      trResultLabel: "結果",
      trToSounding: "記譜音 → 実音",
      trToWritten: "実音 → 記譜音",
      hearInterval: "2音を聴く",
      ucasEyebrow: "英国大学進学",
      ucasH2: "UCASポイント計算機",
      ucasLead: "Grade 5理論合格でGrade 6〜8受験が可能（最大40ポイント）。",
      ucasPGrade: "実技グレード",
      ucasPResult: "実技結果",
      ucasTGrade: "理論グレード",
      ucasTResult: "理論結果",
      ucasPPts: "実技ポイント",
      ucasTPts: "理論ポイント",
      ucasTotal: "UCAS合計",
      ucasNone: "なし / Grade 5以下（0点）",
      glossaryH2: "ABRSM 音楽用語・記号・音価用語集",
      glossaryLead: "公式Grade 1〜5のイタリア語・ドイツ語・フランス語標語、記号、音価139項目を検索。",
      glossaryRefLink: "フィルター付き完全辞書を開く →",
      glossaryCol1: "用語 / 英国名",
      glossaryCol2: "分類 / 米国名",
      glossaryCol3: "意味 / 拍数（4/4）",
      filterAll: "すべて",
      filterNote: "音価",
      filterItalian: "イタリア語",
      filterGerman: "ドイツ語",
      filterFrench: "フランス語",
      filterSign: "記号",
      searchPlaceholder: "用語や意味で検索（例: crotchet, morendo, langsam, vite）...",
      ctaH2: "iPhone・iPadでGrade 1〜5を楽しく練習",
      ctaBody: "高精細楽譜、ピアノ再生、75点満点模擬試験—登録不要でスタート。",
      ctaCheck: "5問チェックを試す",
      ctaPricing: "料金を見る",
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
        { title: "Appleファミリー共有", body: "£24.99の買い切りパスを最大6人のご家族で共有できます。" },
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
