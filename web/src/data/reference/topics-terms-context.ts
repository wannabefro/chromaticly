import type { ReferenceTopic } from "./types";

export const TERMS_CONTEXT_TOPICS: ReferenceTopic[] = [
  {
    slug: "ornaments-and-musical-signs",
    title: "Musical Ornaments & Performance Signs (Grades 1–5)",
    metaTitle: "Musical Ornaments Guide: Trill, Turn, Mordents, Acciaccatura & Appoggiatura | Chromaticly",
    description:
      "Complete reference table for all 6 ABRSM ornaments (trill, turn, upper & lower mordent, acciaccatura, appoggiatura) plus essential articulation, repeat, and octave signs.",
    eyebrow: "Terms & Signs • Grades 1–5",
    eyebrowTone: "amber",
    strand: "Terms & Signs",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-ornaments.webp",
    visualKind: "ornaments",
    featureTag: "Playable Ornament Curves",
    lead: "Recognise every ornament symbol—and match written-out Grade 5 ornament figures back to the correct sign—alongside articulation, repeat, and score directions.",
    quickAnswer:
      "ABRSM Grades 4–5 test six ornaments: trill (tr, rapid alternation with the note above), turn (above–main–below–main), upper mordent (single flick up and back), lower mordent (single flick down and back), acciaccatura (slashed grace note crushed very quickly), and appoggiatura (unslashed grace note leaning on the beat).",
    cardSummary: "All 6 ornaments (with written-out cues) plus essential articulation, dynamic, and repeat signs.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "ornaments",
        heading: "The 6 ABRSM Ornaments (Written-Out → Sign)",
        tables: [
          {
            caption: "Ornaments Tested in Grades 4 and 5",
            display: "cards",
            headers: ["Ornament", "Written-Out Pattern (on C)", "Key Visual Cue", "Timing Character"],
            rows: [
              ["Trill (tr)", "C–D–C–D–C–D…", "Letters 'tr' (often with wavy line)", "Rapid alternation with the note above"],
              ["Turn", "D–C–B–C", "Horizontal S-curve above note", "Curls above → main → below → main"],
              ["Upper mordent", "C–D–C", "Short zig-zag (no vertical line)", "Single quick flick UP to note above and back"],
              ["Lower mordent", "C–B–C", "Short zig-zag WITH vertical slash", "Single quick flick DOWN to note below and back"],
              ["Acciaccatura", "Very quick B before C", "Small grace note WITH diagonal slash", "Crushed in as fast as possible before/on the beat"],
              ["Appoggiatura", "Leaning D (takes half of C)", "Small grace note, NO slash", "Leans on the beat; steals time from main note"],
            ],
          },
        ],
        tip: "At Grade 5, you are only asked to replace written-out ornamentation with its symbol (never asked to write out ornaments yourself). Spot the direction of the first note: up–main–down–main = turn; single flick up = upper mordent; single flick down = lower mordent.",
      },
      {
        id: "signs",
        heading: "Essential Score, Articulation & Repeat Signs (Grades 1–5)",
        tables: [
          {
            caption: "Key Musical Signs Appearing in Exam Excerpts",
            display: "specimen",
            headers: ["Sign", "Name", "Meaning", "Grade"],
            rows: [
              ["< / >", "Crescendo / diminuendo hairpin", "Gradually get louder / quieter", "G1"],
              ["Slur vs Tie", "Slur / Tie", "Slur connects different pitches smoothly; tie joins identical pitches into one held value", "G1"],
              ["Dot above/below", "Staccato", "Detached, shorter than full value", "G1"],
              [">", "Accent", "Play with emphasis", "G1"],
              ["𝄐", "Pause (fermata)", "Hold the note or rest longer than written", "G1"],
              ["C / ¢", "Common time / Cut common time", "4/4 (four crotchet beats) / 2/2 (two minim beats)", "G1 / G2"],
              ["^", "Marcato accent", "Strong accent on the note", "G2"],
              ["— (line)", "Tenuto (ten.)", "Hold for its full value (slight emphasis)", "G2"],
              ["Dot + slur", "Portato", "Slightly detached under a slur", "G2"],
              ["▼ / ▲", "Staccatissimo", "Very short and detached", "G2"],
              ["8va / 8vb", "Ottava", "Perform one octave higher / lower than written", "G2"],
              ["1. / 2.", "First- & second-time bars", "Play bar 1 first time only; jump to bar 2 on repeat", "G2"],
              ["D.C. / D.S.", "Da capo / Dal segno", "Repeat from the beginning / from the sign (𝄋)", "G1 / G2"],
            ],
          },
        ],
      },
    ],
    miniQuiz: [
      {
        question: "A written-out figure reads C–B–C quickly before settling on C. Which ornament symbol matches?",
        choices: [
          { label: "Lower mordent (slashed zig-zag)", correct: true, explain: "Single quick flick DOWN to the note below and back = lower mordent." },
          { label: "Upper mordent", correct: false, explain: "An upper mordent flicks UP (C–D–C), not down." },
          { label: "Turn", correct: false, explain: "A turn curls both ways around the note (D–C–B–C)." },
        ],
      },
      {
        question: "Which grace note has a diagonal slash drawn through its stem?",
        choices: [
          { label: "Acciaccatura", correct: true, explain: "The slashed acciaccatura is crushed in as quickly as possible before the main note." },
          { label: "Appoggiatura", correct: false, explain: "An appoggiatura has no slash and leans on the beat." },
          { label: "Portato", correct: false, explain: "Portato is an articulation mark (dots under a slur), not a grace note." },
        ],
      },
      {
        question: "What does a tenuto line (—) placed over a note instruct?",
        choices: [
          { label: "Hold the note for its full value", correct: true, explain: "Tenuto (ten.) tells the player to sustain the note fully (often with gentle weight)." },
          { label: "Play very short and detached", correct: false, explain: "Very short and detached is staccatissimo (wedge mark)." },
          { label: "Hold longer than written", correct: false, explain: "That is a pause (fermata)." },
        ],
      },
    ],
    pitfalls: [
      "Mixing up upper and lower mordents: the lower mordent has the vertical line cutting straight through the zig-zag.",
      "Confusing acciaccatura (slashed stem, crushed in quickly) with appoggiatura (no slash, leans on the beat).",
      "Confusing a tie (connects two notes of the EXACT same pitch) with a slur (connects different pitches smoothly).",
      "Forgetting that a turn written AFTER a note starts on the main note (C–D–C–B–C), whereas a turn directly over a note typically starts above.",
    ],
    faqs: [
      {
        question: "What is the visual difference between an acciaccatura and an appoggiatura?",
        answer: "An acciaccatura has a diagonal slash drawn through the stem and flag of the small grace note (played as quickly as possible). An appoggiatura has no slash and steals part of the main note's value.",
      },
      {
        question: "How do I tell an upper mordent from a lower mordent?",
        answer: "An upper mordent flicks UP (C–D–C) and has no vertical stroke. A lower mordent flicks DOWN (C–B–C) and has a vertical line drawn through the middle.",
      },
      {
        question: "What does a wavy line after 'tr' mean?",
        answer: "It indicates a trill held across the full duration of the note beneath the wavy line.",
      },
      {
        question: "What does '8va' written beneath a bass stave mean?",
        answer: "Play the notes one octave lower than written (often written '8vb' in modern editions).",
      },
      {
        question: "Are candidates asked to write out ornaments on the Grade 5 Online exam?",
        answer: "No—Grade 5 tests recognising ornaments and matching written-out patterns to the correct symbol.",
      },
    ],
    related: [
      { href: "/reference/italian-french-german-terms", label: "139 Terms & Signs Dictionary", meta: "Interactive • Searchable" },
      { href: "/reference/orchestral-instruments-and-voices", label: "Instruments & SATB Voices", meta: "Reference • Grades 4–5" },
      { href: "/reference/grade-4-syllabus", label: "Grade 4 Syllabus Guide", meta: "Syllabus • Ornaments" },
      { href: "/grade-5-guide", label: "Grade 5 Pass Mark Guide", meta: "Guide • 10 marks" },
    ],
  },
  {
    slug: "orchestral-instruments-and-voices",
    title: "Orchestral Instruments, Clefs, Directions & SATB Voices",
    metaTitle: "Orchestral Instruments, Families, Clefs, Playing Directions & SATB Voices | Chromaticly",
    description:
      "Complete reference for the 4 orchestral families + harp, sound production, clefs, playing directions (arco, pizzicato, con sordino), vocal ranges, and SATB stem rules.",
    eyebrow: "Instruments & Voices • Grades 4–5",
    strand: "Instruments & Voices",
    grades: "Grades 4–5",
    heroImage: "/images/reference/chromaticly-ref-instruments.webp",
    visualKind: "orchestra-satb",
    featureTag: "Interactive Seating & SATB",
    lead: "Everything tested about orchestral instruments, reeds, clefs, string/brass playing directions, vocal ranges from soprano to bass, and SATB short-score voicing.",
    quickAnswer:
      "Orchestral instruments divide into Strings (bowed/plucked), Woodwind (edge-blown, single reed, or double reed), Brass (lips buzzing into cupped or funnel mouthpiece), and Percussion (struck—timpani uses a stretched skin). In SATB short score, treble stave holds Soprano (stems up) and Alto (stems down); bass stave holds Tenor (stems up) and Bass (stems down).",
    cardSummary: "4 families + harp, reed types, clefs, arco/pizzicato/sordino, vocal ranges, and SATB stem rules.",
    educationalLevel: "ABRSM Music Theory Grades 4–5",
    sections: [
      {
        id: "orchestra",
        heading: "Orchestral Instruments Table (Families, Sound & Clefs)",
        tables: [
          {
            caption: "All Key ABRSM Grades 4–5 Instruments",
            display: "family-groups",
            headers: ["Instrument", "Family", "Sound Production / Reed", "Standard Clef(s)", "Transposing?"],
            rows: [
              ["Violin", "Strings", "Bowed or plucked string", "Treble", "No (concert)"],
              ["Viola", "Strings", "Bowed or plucked string", "Alto (treble if high)", "No (concert)"],
              ["Cello", "Strings", "Bowed or plucked string", "Bass (tenor if high)", "No (concert)"],
              ["Double bass", "Strings", "Bowed or plucked string", "Bass", "Sounds 8ve lower"],
              ["Harp (G5)", "Strings / plucked", "Plucked strings with pedals", "Treble & Bass", "No (concert)"],
              ["Flute", "Woodwind", "Air across edge (no reed)", "Treble", "No (concert)"],
              ["Oboe", "Woodwind", "Double reed", "Treble", "No (concert)"],
              ["Clarinet (B♭ / A)", "Woodwind", "Single reed", "Treble", "Down M2 (B♭) / m3 (A)"],
              ["Bassoon", "Woodwind", "Double reed", "Bass (tenor if high)", "No (concert)"],
              ["Trumpet (B♭)", "Brass", "Lips in cup mouthpiece", "Treble", "Down M2 (B♭)"],
              ["French horn (F)", "Brass", "Lips in funnel mouthpiece", "Treble (bass if low)", "Down P5 (F)"],
              ["Trombone", "Brass", "Lips in cup mouthpiece (slide)", "Bass (tenor if high)", "No (concert)"],
              ["Tuba", "Brass", "Lips in deep cup mouthpiece", "Bass", "No (concert)"],
              ["Timpani", "Percussion", "Struck stretched skin (tuned)", "Bass", "No (concert)"],
            ],
          },
        ],
      },
      {
        id: "directions",
        heading: "Playing Directions (Strings, Brass & Keyboard)",
        tables: [
          {
            caption: "Pairs of Playing Directions to Memorise",
            display: "pairs",
            headers: ["Direction", "Cancels With", "Instruments", "Meaning"],
            rows: [
              ["pizzicato (pizz.)", "arco", "Strings", "Pluck the string / resume bowing"],
              ["con sordino (con sord.)", "senza sordino (senza sord.)", "Strings & Brass", "With the mute / remove the mute"],
              ["sul G / sul ponticello", "ordinario (ord.)", "Strings", "Play on the G string / near the bridge"],
              ["una corda", "tre corde", "Piano", "Left soft pedal / release soft pedal"],
              ["ped. (con pedale)", "asterisk / release", "Piano", "Press right sustain pedal / lift pedal"],
            ],
          },
        ],
      },
      {
        id: "voices-satb",
        heading: "Vocal Types & SATB 4-Part Short Score Rules (Grade 5)",
        tables: [
          {
            caption: "Standard Vocal Ranges (Highest to Lowest)",
            display: "cards",
            headers: ["Voice Group", "Voice Types (High → Low)", "SATB Short-Score Position", "Stem Direction"],
            rows: [
              ["Higher voices", "Soprano → Mezzo-soprano → Contralto (Alto)", "Treble stave (Soprano top, Alto bottom)", "Soprano UP / Alto DOWN"],
              ["Lower voices", "Tenor → Baritone → Bass", "Bass stave (Tenor top, Bass bottom)", "Tenor UP / Bass DOWN"],
            ],
          },
        ],
        tip: "Stave first, then stem: treble stave = Soprano or Alto; bass stave = Tenor or Bass. On either stave, the higher voice always stems UP and the lower voice stems DOWN.",
      },
    ],
    miniQuiz: [
      {
        question: "Which woodwind instrument has NO reed at all?",
        choices: [
          { label: "Flute", correct: true, explain: "The flute sounds by blowing air across an open embouchure hole." },
          { label: "Clarinet", correct: false, explain: "Clarinet uses a single reed." },
          { label: "Oboe", correct: false, explain: "Oboe uses a double reed." },
        ],
      },
      {
        question: "In SATB short score, which voice appears on the treble stave with stems pointing DOWN?",
        choices: [
          { label: "Alto", correct: true, explain: "Treble stave carries Soprano (stems UP) and Alto (stems DOWN)." },
          { label: "Tenor", correct: false, explain: "Tenor sits on the bass stave with stems pointing UP." },
          { label: "Soprano", correct: false, explain: "Soprano sits on the treble stave with stems pointing UP." },
        ],
      },
      {
        question: "Which brass instrument plays with a funnel-shaped mouthpiece and transposes in F?",
        choices: [
          { label: "French horn", correct: true, explain: "French horn uses a funnel mouthpiece and sounds a perfect 5th lower than written." },
          { label: "Trumpet", correct: false, explain: "Trumpet uses a cupped mouthpiece and transposes in B♭." },
          { label: "Trombone", correct: false, explain: "Trombone uses a cupped mouthpiece and reads concert pitch." },
        ],
      },
    ],
    pitfalls: [
      "Thinking the flute uses a single reed: the flute has NO reed—air is blown across an open edge (embouchure hole).",
      "Confusing single-reed (clarinet, saxophone) with double-reed (oboe, cor anglais, bassoon).",
      "Forgetting that cello, bassoon, and trombone all read tenor clef in their high register, whereas viola reads alto clef as its standard clef.",
      "Reading voice stems across the wrong stave in SATB short score—always confirm treble vs bass stave first.",
    ],
    faqs: [
      {
        question: "Which woodwind instruments use a double reed?",
        answer: "Oboe, cor anglais (English horn), bassoon, and contrabassoon use a double reed. Clarinet and saxophone use a single reed, while flute and piccolo have no reed.",
      },
      {
        question: "Which orchestral family does the harp belong to?",
        answer: "Strings—its sound is produced by plucked strings (not struck like percussion or piano).",
      },
      {
        question: "What does 'arco' mean after 'pizzicato'?",
        answer: "'Arco' cancels 'pizzicato' and tells string players to resume playing with the bow.",
      },
      {
        question: "What are the 6 main voice types ordered from highest to lowest?",
        answer: "Soprano, mezzo-soprano, contralto (alto), tenor, baritone, and bass.",
      },
      {
        question: "Which voices share the bass stave in SATB short score?",
        answer: "Tenor (stems pointing UP) and Bass (stems pointing DOWN) share the bass stave.",
      },
    ],
    related: [
      { href: "/reference/transposing-instruments", label: "Transposing Instruments Guide", meta: "Reference • B♭, A, F" },
      { href: "/reference/clefs-treble-bass-alto-tenor", label: "Treble, Bass, Alto & Tenor Clefs", meta: "Reference • C4 anchors" },
      { href: "/reference/italian-french-german-terms", label: "139 Terms & Signs Dictionary", meta: "Interactive • Searchable" },
      { href: "/reference/grade-5-syllabus", label: "Grade 5 Syllabus Guide", meta: "Syllabus • Instruments & SATB" },
    ],
  },
];
