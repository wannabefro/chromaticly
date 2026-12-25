import type { ReferenceTopic } from "./types";

export const PITCH_TOPICS: ReferenceTopic[] = [
  {
    slug: "key-signatures",
    title: "Complete Key Signatures Chart (Grades 1–5)",
    metaTitle: "ABRSM Grades 1–5 Key Signatures Chart & Circle of Fifths | Chromaticly",
    description:
      "Complete reference chart of all 13 major and minor key signatures up to 6 sharps and 6 flats, order of sharps and flats, relative minor rule, and harmonic minor raised 7ths.",
    eyebrow: "Keys & Scales • Grades 1–5",
    strand: "Keys & Scales",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-key-signatures.webp",
    visualKind: "circle-of-fifths",
    featureTag: "Interactive Circle of Fifths",
    lead: "Every major and relative minor key signature tested across ABRSM Grades 1–5 Music Theory, from C major (0 accidentals) to F♯ and G♭ major (6 accidentals).",
    quickAnswer:
      "Sharps follow the fixed order F♯, C♯, G♯, D♯, A♯, E♯ and flats follow the exact reverse: B♭, E♭, A♭, D♭, G♭, C♭. For sharp keys, the major tonic is one semitone above the last sharp; for flat keys, the major tonic is the penultimate flat. Every relative minor sits a minor 3rd (3 semitones) below its major key.",
    cardSummary: "All 13 major/minor pairs (0–6 sharps & flats), accidental order, and raised 7th rules.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "all-keys",
        heading: "All 13 Major & Relative Minor Key Signatures",
        paragraphs: [
          "Keys & Scales carries 15 of the 75 marks on the Grade 5 Online Music Theory exam—the single largest section. Memorising the count of accidentals and their order removes guesswork under exam pressure.",
        ],
        tables: [
          {
            caption: "Key Signatures from 0 to 6 Sharps and Flats",
            display: "key-ladder",
            headers: ["Accidentals", "Major Key", "Relative Minor", "Order of Sharps / Flats", "Grade", "Harmonic Minor 7th"],
            rows: [
              ["0", "C major", "A minor", "None", "G1 / G2", "G → G♯"],
              ["1♯", "G major", "E minor", "F♯", "G1 / G2", "D → D♯"],
              ["2♯", "D major", "B minor", "F♯, C♯", "G1 / G3", "A → A♯"],
              ["3♯", "A major", "F♯ minor", "F♯, C♯, G♯", "G2 / G3", "E → E♯"],
              ["4♯", "E major", "C♯ minor", "F♯, C♯, G♯, D♯", "G3", "B → B♯"],
              ["5♯", "B major", "G♯ minor", "F♯, C♯, G♯, D♯, A♯", "G4", "F♯ → F𝄪"],
              ["6♯", "F♯ major", "D♯ minor", "F♯, C♯, G♯, D♯, A♯, E♯", "G5", "C♯ → C𝄪"],
              ["1♭", "F major", "D minor", "B♭", "G1 / G2", "C → C♯"],
              ["2♭", "B♭ major", "G minor", "B♭, E♭", "G2 / G3", "F → F♯"],
              ["3♭", "E♭ major", "C minor", "B♭, E♭, A♭", "G2 / G3", "B♭ → B♮"],
              ["4♭", "A♭ major", "F minor", "B♭, E♭, A♭, D♭", "G3", "E♭ → E♮"],
              ["5♭", "D♭ major", "B♭ minor", "B♭, E♭, A♭, D♭, G♭", "G4", "A♭ → A♮"],
              ["6♭", "G♭ major", "E♭ minor", "B♭, E♭, A♭, D♭, G♭, C♭", "G5", "D♭ → D♮"],
            ],
          },
        ],
        staves: [
          {
            caption: "6 Sharps — F♯ Major / D♯ Minor",
            abc: "X:1\nL:1/2\nK:F#\nF2 |]",
            note: "Order: F♯, C♯, G♯, D♯, A♯, E♯ (treble clef placement).",
            staffwidth: 320,
          },
          {
            caption: "6 Flats — G♭ Major / E♭ Minor",
            abc: "X:1\nL:1/2\nK:Gb\nG2 |]",
            note: "Order: B♭, E♭, A♭, D♭, G♭, C♭ (treble clef placement).",
            staffwidth: 320,
          },
        ],
      },
      {
        id: "fast-rules",
        heading: "Order of Accidentals & Instant Identification Rules",
        bullets: [
          "Order of sharps: F♯ – C♯ – G♯ – D♯ – A♯ – E♯ (mnemonic: Father Charles Goes Down And Ends Battle).",
          "Order of flats: B♭ – E♭ – A♭ – D♭ – G♭ – C♭ (the exact reverse: Battle Ends And Down Goes Charles' Father).",
          "Identifying a sharp major key: go up one semitone (one letter step) from the last sharp. Example: last sharp D♯ → E major.",
          "Identifying a flat major key: read the second-to-last flat. Example: B♭, E♭, A♭, D♭ → penultimate flat is A♭ major. Memorise 1 flat = F major.",
          "Finding the relative minor: count 3 semitones (a minor 3rd) down from the major tonic—always 2 letter names down. Example: E major → C♯ minor (E–D–C).",
        ],
        workedExample: {
          title: "Worked Example: Identifying a 5-Sharp Minor Key",
          steps: [
            "Read the 5 sharps in order: F♯, C♯, G♯, D♯, A♯.",
            "Last sharp is A♯. One semitone above A♯ (next letter) is B major.",
            "Count down 3 semitones (a minor 3rd) from B: B → B♭ → A → G♯.",
            "Verify the key signature has G♯: yes, G♯ is sharp #3, so the relative minor is G♯ minor.",
          ],
          answer: "B major / G♯ minor (5 sharps).",
        },
        tip: "In harmonic minor keys with 5 or 6 sharps (G♯ minor and D♯ minor), the 7th degree is already sharpened by the key signature—raising it requires a double sharp (F𝄪 or C𝄪).",
      },
      {
        id: "clef-placement",
        heading: "Key Signature Placement Across All Four Clefs",
        paragraphs: [
          "In Grade 4 and Grade 5 exams, key signatures appear in alto and tenor clefs as well as treble and bass. The order of accidentals never changes, and the shapes sit on the lines and spaces matching each clef.",
        ],
        tables: [
          {
            caption: "Key Signature Accidentals in Treble, Bass, Alto & Tenor Clefs",
            display: "cards",
            headers: ["Clef", "Sharp Pattern Note", "Flat Pattern Note"],
            rows: [
              ["Treble", "Starts on top line (F5); drops to G4/D5/A4/E5 for 3–6 sharps.", "Starts on middle line (B4) and zig-zags up/down."],
              ["Bass", "Starts on 4th line (F3); mirrors treble one line lower.", "Starts on 2nd line (B2); mirrors treble one line lower."],
              ["Alto", "Starts on top space (F4); mirrors treble half a space lower.", "Starts on 2nd space (B3); zig-zags across the stave."],
              ["Tenor", "Uniquely starts LOW on 2nd line (F3), then climbs up to G3.", "Starts on 3rd line (B3); slopes evenly across the stave."],
            ],
          },
        ],
        staves: [
          {
            caption: "4 Sharps in Alto Clef (E Major / C♯ Minor)",
            abc: "X:1\nL:1/2\nK:E clef=alto\nE2 |]",
            staffwidth: 320,
          },
          {
            caption: "4 Sharps in Tenor Clef (E Major / C♯ Minor)",
            abc: "X:1\nL:1/2\nK:E clef=tenor\nE2 |]",
            staffwidth: 320,
          },
        ],
      },
    ],
    miniQuiz: [
      {
        question: "Which minor key shares the key signature of 5 sharps (B major)?",
        choices: [
          { label: "G♯ minor", correct: true, explain: "Count 3 semitones down from B: B → B♭ → A → G♯. Both share F♯, C♯, G♯, D♯, A♯." },
          { label: "F♯ minor", correct: false, explain: "F♯ minor has 3 sharps (relative to A major), not 5 sharps." },
          { label: "D♯ minor", correct: false, explain: "D♯ minor has 6 sharps (relative to F♯ major)." },
        ],
      },
      {
        question: "What is the raised 7th degree in G♯ harmonic minor?",
        choices: [
          { label: "F𝄪 (F double sharp)", correct: true, explain: "G♯ minor already has F♯ in its key signature, so raising it a semitone requires F𝄪." },
          { label: "F♯", correct: false, explain: "F♯ is already in the key signature—it is the natural 7th, not raised." },
          { label: "G♮", correct: false, explain: "A leading note must be spelled with the letter F (one letter below G), so F𝄪 is required." },
        ],
      },
      {
        question: "If a key signature has 4 flats (B♭, E♭, A♭, D♭), what is the major key?",
        choices: [
          { label: "A♭ major", correct: true, explain: "Look at the penultimate (second-to-last) flat: A♭." },
          { label: "D♭ major", correct: false, explain: "D♭ is the last flat—D♭ major actually has 5 flats." },
          { label: "E♭ major", correct: false, explain: "E♭ major has only 3 flats (B♭, E♭, A♭)." },
        ],
      },
    ],
    pitfalls: [
      "Forgetting enharmonic keys: F♯ major (6♯) and G♭ major (6♭) sound identical, and D♯ minor (6♯) matches E♭ minor (6♭)—count the exact symbols before choosing.",
      "Writing E♯ or B♯ wrongly as F or C in harmonic minor keys (e.g., A major's relative F♯ minor has raised 7th E♯, not F♮).",
      "Assuming a passage with 3 flats must be E♭ major—always check the final note, tonic chord, and raised leading note (B♮) to distinguish C minor from E♭ major.",
      "Placing sharps in tenor clef on the top line like treble clef; tenor clef always starts its sharp pattern down on the 2nd line (F3).",
    ],
    faqs: [
      {
        question: "How many key signatures are on the ABRSM Grade 5 Music Theory exam?",
        answer: "ABRSM Grade 5 tests all 13 major keys and their 13 relative minor keys up to and including 6 sharps (F♯ major / D♯ minor) and 6 flats (G♭ major / E♭ minor).",
      },
      {
        question: "What is the order of sharps and flats in music theory?",
        answer: "The order of sharps is F♯, C♯, G♯, D♯, A♯, E♯. The order of flats is the exact reverse: B♭, E♭, A♭, D♭, G♭, C♭.",
      },
      {
        question: "How do I quickly find the relative minor of any major key?",
        answer: "Count down 3 semitones (a minor 3rd, always two letter names lower) from the major tonic. For example, from D major count D → C → B (3 semitones down) to find B minor.",
      },
      {
        question: "Which minor key uses a double sharp in its harmonic minor scale?",
        answer: "G♯ minor (5 sharps) raises F♯ to F𝄪, and D♯ minor (6 sharps) raises C♯ to C𝄪 for the leading note.",
      },
      {
        question: "What is the difference between F♯ major and G♭ major?",
        answer: "They are enharmonic equivalents—every pitch sounds the same—but F♯ major is spelled with 6 sharps (including E♯) while G♭ major uses 6 flats (including C♭).",
      },
    ],
    related: [
      { href: "/tools#key-signatures", label: "Interactive Key Signature Finder", meta: "Tool • Live stave" },
      { href: "/reference/scales-and-scale-degrees", label: "Major, Minor & Chromatic Scales", meta: "Reference • Grades 1–5" },
      { href: "/reference/clefs-treble-bass-alto-tenor", label: "Treble, Bass, Alto & Tenor Clefs", meta: "Reference • Grades 1–5" },
      { href: "/reference/grade-5-syllabus", label: "Grade 5 Syllabus Guide", meta: "Syllabus • 15 marks" },
    ],
  },
  {
    slug: "scales-and-scale-degrees",
    title: "Major, Minor & Chromatic Scales + Degree Names",
    metaTitle: "Major, Harmonic Minor, Melodic Minor & Chromatic Scales Guide | Chromaticly",
    description:
      "Tone/semitone formulas for major, harmonic minor, melodic minor (ascending and descending), chromatic scales, and all 7 technical scale degree names.",
    eyebrow: "Keys & Scales • Grades 1–5",
    strand: "Keys & Scales",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-scales.webp",
    visualKind: "scales",
    featureTag: "Playable Scale Explorer",
    lead: "Build any major, harmonic minor, melodic minor, or chromatic scale accurately—and memorise all seven technical degree names from Tonic to Leading Note.",
    quickAnswer:
      "A major scale follows T–T–S–T–T–T–S. Harmonic minor raises the 7th degree both ascending and descending (T–S–T–T–S–3S–S). Melodic minor raises both the 6th and 7th degrees ascending, then reverts to the natural minor (key signature only) descending. A chromatic scale uses 12 consecutive semitones with no key signature.",
    cardSummary: "Tone/semitone patterns, harmonic vs melodic minor, chromatic rules, and 7 technical names.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "formulas",
        heading: "Scale Construction Formulas (T = Tone, S = Semitone)",
        tables: [
          {
            caption: "Essential ABRSM Scale Patterns",
            display: "formula-cards",
            headers: ["Scale Type", "Direction", "Interval Pattern", "Key Alteration"],
            rows: [
              ["Major", "Ascending & Descending", "T – T – S – T – T – T – S", "Matches key signature (no extra accidentals)"],
              ["Harmonic minor", "Ascending & Descending", "T – S – T – T – S – (T+S) – S", "Raise 7th degree by 1 semitone both ways"],
              ["Melodic minor", "Ascending", "T – S – T – T – T – T – S", "Raise 6th and 7th degrees by 1 semitone"],
              ["Melodic minor", "Descending", "T – S – T – T – S – T – T (from bottom up)", "Lower 6th and 7th back to the key signature"],
              ["Chromatic", "Ascending & Descending", "12 semitones (13 notes)", "No key signature; max 2 notes on any letter name"],
            ],
          },
        ],
        staves: [
          {
            caption: "A Harmonic Minor (Ascending & Descending — G♯ raised both ways)",
            abc: "X:1\nL:1/4\nK:Am\nA B c d e f ^g a | a ^g f e d c B A |]",
            staffwidth: 440,
          },
          {
            caption: "A Melodic Minor (F♯ & G♯ up, G♮ & F♮ down)",
            abc: "X:1\nL:1/4\nK:Am\nA B c d e ^f ^g a | a =g =f e d c B A |]",
            staffwidth: 440,
          },
        ],
      },
      {
        id: "degrees",
        heading: "Technical Names of the 7 Scale Degrees (Grade 4+)",
        paragraphs: [
          "Every note of a major or minor scale carries a technical name describing its harmonic role. These terms appear frequently in Grade 4 and Grade 5 exams alongside Roman-numeral chords.",
        ],
        tables: [
          {
            caption: "Scale Degree Numbers, Technical Names & Examples",
            display: "compact-grid",
            headers: ["Degree", "Technical Name", "In C Major", "In A Minor (Harmonic)", "Role"],
            rows: [
              ["1st", "Tonic", "C", "A", "Home note; tonal centre"],
              ["2nd", "Supertonic", "D", "B", "One step above the tonic"],
              ["3rd", "Mediant", "E", "C", "Midway between tonic and dominant"],
              ["4th", "Subdominant", "F", "D", "A 5th below the tonic (sub-dominant)"],
              ["5th", "Dominant", "G", "E", "A 5th above the tonic; strongest relation"],
              ["6th", "Submediant", "A", "F", "Midway between tonic and subdominant (below)"],
              ["7th", "Leading note", "B", "G♯", "A semitone below the tonic; pulls home"],
            ],
          },
        ],
        tip: "Subdominant means the 5th BELOW the tonic—not 'one below the dominant' in the abstract. Mirroring tonic → dominant (+5th) gives tonic → subdominant (−5th).",
      },
      {
        id: "chromatic",
        heading: "Writing a Chromatic Scale Correctly",
        bullets: [
          "A chromatic scale spans one octave in 12 semitone steps (13 notes total including both tonics).",
          "It does not belong to a major or minor key, so write it without a key signature.",
          "Ascending: insert sharps between whole-tone steps (C–C♯–D–D♯–E–F–F♯–G–G♯–A–A♯–B–C).",
          "Descending: insert flats between whole-tone steps (C–B–B♭–A–A♭–G–G♭–F–E–E♭–D–D♭–C).",
          "Natural semitone pairs (E–F and B–C) need no chromatic note between them.",
          "Rule check: never use the same letter name three times in a row (e.g., G–G♯–G𝄪 is incorrect).",
        ],
      },
    ],
    miniQuiz: [
      {
        question: "Which degrees are raised in an ascending melodic minor scale?",
        choices: [
          { label: "6th and 7th degrees", correct: true, explain: "Ascending melodic minor raises both the 6th and 7th degrees; descending reverts to the natural minor." },
          { label: "7th degree only", correct: false, explain: "Raising only the 7th degree describes the harmonic minor scale." },
          { label: "3rd and 7th degrees", correct: false, explain: "The 3rd degree stays minor—raising it would turn the scale major." },
        ],
      },
      {
        question: "What is the technical name of the 4th degree of any scale?",
        choices: [
          { label: "Subdominant", correct: true, explain: "Subdominant sits a 5th below the tonic, mirroring the dominant a 5th above." },
          { label: "Submediant", correct: false, explain: "Submediant is the 6th degree, not the 4th." },
          { label: "Supertonic", correct: false, explain: "Supertonic is the 2nd degree (one step above tonic)." },
        ],
      },
      {
        question: "How many notes are in a one-octave chromatic scale (including both tonics)?",
        choices: [
          { label: "13 notes (12 semitone steps)", correct: true, explain: "Twelve semitone steps link 13 consecutive notes from tonic to upper tonic." },
          { label: "12 notes", correct: false, explain: "There are 12 semitone steps, so including both starting and ending tonics makes 13 notes." },
          { label: "8 notes", correct: false, explain: "An 8-note span is a diatonic scale (major or minor), not chromatic." },
        ],
      },
    ],
    pitfalls: [
      "Forgetting to cancel raised 6th and 7th degrees when descending in melodic minor (remember to write naturals, flats, or single sharps as needed).",
      "Confusing mediant (3rd) with submediant (6th), or supertonic (2nd) with subdominant (4th).",
      "Writing a key signature on a chromatic scale question, or forgetting the natural semitone gaps at E–F and B–C.",
      "Using the 6th degree instead of the 7th when checking a descending harmonic minor scale: harmonic minor keeps the augmented 2nd gap between 6th and raised 7th in both directions.",
    ],
    faqs: [
      {
        question: "What is the difference between harmonic and melodic minor?",
        answer: "Harmonic minor raises the 7th degree both ascending and descending. Melodic minor raises both the 6th and 7th degrees on the way up, then returns to the unaltered key signature (natural minor) on the way down.",
      },
      {
        question: "Why does the subdominant mean the 4th degree of the scale?",
        answer: "The prefix 'sub-' means below. The dominant is a 5th above the tonic; counting a 5th below the tonic lands on the 4th degree (for example, F in C major).",
      },
      {
        question: "How many notes are in a one-octave chromatic scale?",
        answer: "Thirteen notes (twelve semitone steps) from the starting tonic up to the tonic one octave higher.",
      },
      {
        question: "In which ABRSM grade are technical degree names introduced?",
        answer: "Technical names (tonic, supertonic, mediant, subdominant, dominant, submediant, leading note) are introduced at Grade 4 and tested heavily in Grade 5.",
      },
      {
        question: "When is a natural sign needed to raise a note in a minor scale?",
        answer: "Whenever the key signature flattens that note. For instance, in C minor (3 flats: B♭, E♭, A♭), raising the 7th degree B♭ gives B♮, not B♯.",
      },
    ],
    related: [
      { href: "/reference/key-signatures", label: "Key Signatures Chart", meta: "Reference • 0–6 accidentals" },
      { href: "/reference/chords-inversions-and-cadences", label: "Chords & Cadences", meta: "Reference • I, II, IV, V" },
      { href: "/reference/grade-4-syllabus", label: "Grade 4 Syllabus Guide", meta: "Syllabus • Chromatic & degrees" },
      { href: "/tools#key-signatures", label: "Key Signature Finder", meta: "Tool • Interactive" },
    ],
  },
  {
    slug: "clefs-treble-bass-alto-tenor",
    title: "Music Clefs Guide: Treble, Bass, Alto & Tenor Clefs",
    metaTitle: "Treble, Bass, Alto & Tenor Clefs Guide (Middle C & Ranges) | Chromaticly",
    description:
      "How to read treble, bass, alto, and tenor clefs, where Middle C (C4) sits on every stave, clef equivalence rules, double accidentals, and enharmonic equivalents.",
    eyebrow: "Pitch & Clefs • Grades 1–5",
    strand: "Pitch",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-clefs.webp",
    visualKind: "clefs",
    featureTag: "4-Clef Middle C Map",
    lead: "All four clefs required for ABRSM Grade 5 Music Theory—with Middle C (C4) engraved across every stave, instrument assignments, and quick reading landmarks.",
    quickAnswer:
      "Treble (G) clef fixes G4 on the 2nd line; Bass (F) clef fixes F3 on the 4th line; Alto (C) clef fixes Middle C (C4) on the 3rd (middle) line; Tenor (C) clef fixes Middle C (C4) on the 4th line. The alto clef is used primarily by the viola, while the tenor clef is used for upper-register cello, bassoon, and trombone parts.",
    cardSummary: "Lines, spaces, Middle C anchors, clef equivalence, double accidentals, and enharmonics.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "four-clefs",
        heading: "All Four Clefs Compared Side by Side",
        tables: [
          {
            caption: "Treble, Bass, Alto & Tenor Clef Reference",
            display: "specimen",
            headers: ["Clef", "Symbol Type", "Anchor Line", "Middle C (C4) Position", "Lines (Bottom → Top)", "Spaces (Bottom → Top)", "Main Instruments"],
            rows: [
              ["Treble", "G clef", "2nd line = G4", "1st ledger line below stave", "E4 G4 B4 D5 F5", "F4 A4 C5 E5", "Violin, flute, oboe, clarinet, trumpet, right-hand piano"],
              ["Bass", "F clef", "4th line = F3", "1st ledger line above stave", "G2 B2 D3 F3 A3", "A2 C3 E3 G3", "Cello, double bass, bassoon, trombone, tuba, left-hand piano"],
              ["Alto", "C clef", "3rd line = C4", "3rd (middle) line", "F3 A3 C4 E4 G4", "G3 B3 D4 F4", "Viola (standard clef)"],
              ["Tenor", "C clef", "4th line = C4", "4th line from bottom", "D3 F3 A3 C4 E4", "E3 G3 B3 D4", "Cello, bassoon, trombone (high passages)"],
            ],
          },
        ],
        staves: [
          {
            caption: "Middle C (C4) in Treble & Bass Clef",
            abc: "X:1\nL:1/1\nK:C clef=treble\nC |]",
            note: "Treble: 1st ledger line below the stave.",
            staffwidth: 240,
          },
          {
            caption: "Middle C (C4) in Bass Clef",
            abc: "X:1\nL:1/1\nK:C clef=bass\nc |]",
            note: "Bass: 1st ledger line above the stave.",
            staffwidth: 240,
          },
          {
            caption: "Middle C (C4) in Alto Clef",
            abc: "X:1\nL:1/1\nK:C clef=alto\nC |]",
            note: "Alto: directly on the 3rd (middle) line.",
            staffwidth: 240,
          },
          {
            caption: "Middle C (C4) in Tenor Clef",
            abc: "X:1\nL:1/1\nK:C clef=tenor\nC |]",
            note: "Tenor: directly on the 4th line.",
            staffwidth: 240,
          },
        ],
      },
      {
        id: "clef-switching",
        heading: "Rewriting a Melody in a Different Clef (Same Pitch vs Octave)",
        paragraphs: [
          "ABRSM Grade 5 frequently asks you to verify whether a melody rewritten in another clef sounds at the exact same pitch, or one octave higher/lower. Always verify the exact octave number of the first note using Middle C (C4) as your anchor.",
        ],
        workedExample: {
          title: "Worked Example: Checking Pitch Equivalence Between Alto and Tenor Clef",
          steps: [
            "A note sits in the 3rd space of the alto clef. Since the 3rd line is C4, the space above it is D4.",
            "Move the note to the tenor clef, where the 4th line is C4.",
            "One space above C4 is the 4th space (D4). That keeps the exact same sounding pitch.",
            "If placed in the 3rd space of tenor clef (B3), it would sound a minor 3rd lower.",
          ],
          answer: "D4 in alto clef (3rd space) = D4 in tenor clef (4th space).",
        },
        tip: "Tenor clef is simply alto clef shifted UP one line—so any note drawn at the same vertical spot on the stave sounds a 3rd LOWER in tenor clef than in alto clef.",
      },
      {
        id: "accidentals-enharmonics",
        heading: "Double Accidentals & Enharmonic Equivalents (Grade 4+)",
        tables: [
          {
            caption: "Double Sharps, Double Flats & Common Enharmonic Equivalents",
            display: "specimen",
            headers: ["Symbol", "Name", "Effect", "Cancelling Rule", "Enharmonic Example"],
            rows: [
              ["𝄪", "Double sharp", "Raises pitch by 2 semitones", "Use a single sharp (♯) to lower by 1 semitone, or ♮ to cancel completely", "F𝄪 = G♮; C𝄪 = D♮"],
              ["𝄫", "Double flat", "Lowers pitch by 2 semitones", "Use a single flat (♭) to raise by 1 semitone, or ♮ to cancel completely", "B𝄫 = A♮; E𝄫 = D♮"],
              ["E♯ / F♭", "White-key enharmonics", "Raises E / lowers F by 1 semitone", "Return with ♮ (or next barline)", "E♯ = F♮; F♭ = E♮; B♯ = C♮; C♭ = B♮"],
            ],
          },
        ],
      },
    ],
    miniQuiz: [
      {
        question: "In the tenor clef, which line is Middle C (C4)?",
        choices: [
          { label: "4th line from the bottom", correct: true, explain: "The tenor C-clef centres on the 4th line, placing C4 one line higher than in alto clef." },
          { label: "3rd (middle) line", correct: false, explain: "The 3rd line is Middle C in the alto clef, used by the viola." },
          { label: "2nd line from the bottom", correct: false, explain: "The 2nd line is G4 in treble clef (not C4 in tenor clef)." },
        ],
      },
      {
        question: "Which note is enharmonically equivalent to F𝄪 (F double sharp)?",
        choices: [
          { label: "G♮", correct: true, explain: "Raising F by two semitones lands on the exact same pitch as G♮." },
          { label: "F♯", correct: false, explain: "F♯ is only one semitone above F♮." },
          { label: "A♭", correct: false, explain: "A♭ is three semitones above F♮ (enharmonic with G♯)." },
        ],
      },
      {
        question: "Which orchestral instrument reads alto clef as its main everyday clef?",
        choices: [
          { label: "Viola", correct: true, explain: "The viola lives in alto clef; cello, bassoon, and trombone read bass clef and visit tenor clef for high notes." },
          { label: "Cello", correct: false, explain: "Cello reads bass clef most of the time and switches to tenor clef for high passages." },
          { label: "Oboe", correct: false, explain: "Oboe reads treble clef." },
        ],
      },
    ],
    pitfalls: [
      "Reading tenor clef as if it were alto clef: check whether the C-clef centre points to line 3 (alto) or line 4 (tenor) before reading a single note.",
      "Forgetting the octave shift when converting between treble and bass clefs—C5 (3rd space treble) is an octave ABOVE C4, not the same note as C4.",
      "Assuming a barline cancels a key-signature accidental: barlines cancel temporary accidentals only, never the key signature.",
    ],
    faqs: [
      {
        question: "Which line is Middle C on in the alto and tenor clefs?",
        answer: "Middle C (C4) is on the 3rd (middle) line in the alto clef and on the 4th line from the bottom in the tenor clef.",
      },
      {
        question: "Which instruments use the tenor clef in ABRSM Grade 5?",
        answer: "Cello, bassoon, and trombone read bass clef most of the time and switch to tenor clef for high passages to avoid excessive ledger lines.",
      },
      {
        question: "How do you cancel a double sharp back to a single sharp?",
        answer: "Write a single sharp (♯) before the note—modern ABRSM convention does not require writing a natural before the single sharp.",
      },
      {
        question: "What is an enharmonic equivalent?",
        answer: "Two differently named notes that share the exact same sounding pitch on the keyboard, such as F♯ and G♭, or B♯ and C♮.",
      },
      {
        question: "Which grade introduces the alto clef and which introduces the tenor clef?",
        answer: "The alto clef is introduced at Grade 4 and the tenor clef is introduced at Grade 5.",
      },
    ],
    related: [
      { href: "/reference/transposing-instruments", label: "Transposing Instruments Guide", meta: "Reference • B♭, A, F" },
      { href: "/reference/orchestral-instruments-and-voices", label: "Instruments, Clefs & SATB", meta: "Reference • Grades 4–5" },
      { href: "/reference/grade-4-syllabus", label: "Grade 4 Syllabus Guide", meta: "Syllabus • Alto clef" },
      { href: "/reference/grade-5-syllabus", label: "Grade 5 Syllabus Guide", meta: "Syllabus • Tenor clef" },
    ],
  },
  {
    slug: "transposing-instruments",
    title: "Transposing Instruments Guide (B♭, A, F & E♭)",
    metaTitle: "Transposing Instruments Chart: Clarinet in B♭/A, Horn in F & Trumpet | Chromaticly",
    description:
      "Complete ABRSM Grade 5 transposing instruments chart covering Clarinet in B♭ and A, Trumpet in B♭, Horn in F, Cor Anglais, and Alto Saxophone with step-by-step method.",
    eyebrow: "Transposition • Grade 5 Essential",
    eyebrowTone: "amber",
    strand: "Pitch & Transposition",
    grades: "Grade 5",
    heroImage: "/images/reference/chromaticly-ref-transposing.webp",
    visualKind: "transposition",
    featureTag: "Interactive Transposer",
    lead: "Never get 'up vs down' backwards again: master the golden rule, key-signature shifts, and exact intervals for every orchestral transposing instrument.",
    quickAnswer:
      "A transposing instrument sounds the note of its name when it plays written C. Clarinet/Trumpet in B♭ sounds a major 2nd lower (write a major 2nd higher); Clarinet in A sounds a minor 3rd lower (write a minor 3rd higher); Horn/Cor Anglais in F sounds a perfect 5th lower (write a perfect 5th higher).",
    cardSummary: "Written vs sounding pitch rules for B♭, A, F, and E♭ instruments plus 4-step exam method.",
    educationalLevel: "ABRSM Music Theory Grade 5",
    sections: [
      {
        id: "chart",
        heading: "Transposing Instruments Reference Table",
        tables: [
          {
            caption: "Common Orchestral Transposing Instruments",
            display: "compact-grid",
            headers: ["Instrument", "Family", "Written C Sounds As", "Written → Sounding", "Sounding → Written", "Key Sig Shift (to Written)"],
            rows: [
              ["Clarinet in B♭", "Woodwind", "B♭", "Down major 2nd (2 st)", "Up major 2nd (2 st)", "Add 2 sharps / remove 2 flats"],
              ["Trumpet in B♭", "Brass", "B♭", "Down major 2nd (2 st)", "Up major 2nd (2 st)", "Add 2 sharps / remove 2 flats"],
              ["Clarinet in A", "Woodwind", "A", "Down minor 3rd (3 st)", "Up minor 3rd (3 st)", "Add 3 sharps / remove 3 flats"],
              ["French Horn in F", "Brass", "F", "Down perfect 5th (7 st)", "Up perfect 5th (7 st)", "Add 1 sharp / remove 1 flat"],
              ["Cor Anglais in F", "Woodwind", "F", "Down perfect 5th (7 st)", "Up perfect 5th (7 st)", "Add 1 sharp / remove 1 flat"],
              ["Alto Saxophone in E♭", "Woodwind", "E♭", "Down major 6th (9 st)", "Up major 6th (9 st)", "Add 3 sharps / remove 3 flats"],
              ["Double Bass", "Strings", "C (8ve lower)", "Down 1 octave", "Up 1 octave", "Same key signature"],
              ["Piccolo", "Woodwind", "C (8ve higher)", "Up 1 octave", "Down 1 octave", "Same key signature"],
              ["Flute / Oboe / Violin / Bassoon", "Non-transposing", "C (concert pitch)", "No change", "No change", "Same key signature"],
            ],
          },
        ],
        staves: [
          {
            caption: "Written Pitch for Clarinet in B♭ (C5–D5–E5)",
            abc: "X:1\nL:1/4\nK:C\nc d e |]",
            staffwidth: 280,
          },
          {
            caption: "Actual Sounding (Concert) Pitch (B♭4–C5–D5)",
            abc: "X:1\nL:1/4\nK:Bb\nB c d |]",
            staffwidth: 280,
          },
        ],
      },
      {
        id: "four-step-method",
        heading: "4-Step ABRSM Grade 5 Transposition Method",
        bullets: [
          "Step 1 — Check the direction: written-to-sounding goes DOWN for B♭, A, F instruments; sounding-to-written goes UP.",
          "Step 2 — Transpose the key signature FIRST (never rely on peppering accidentals onto every note).",
          "Step 3 — Move every note by the exact interval (major 2nd for B♭, minor 3rd for A, perfect 5th for F), preserving octave contour.",
          "Step 4 — Check any accidentals carefully relative to the NEW key signature (e.g., a raised accidental in concert key stays raised by 1 semitone in the transposed key—which might turn a flat into a natural, or a natural into a sharp).",
        ],
        workedExample: {
          title: "Worked Example: Concert F Major → Horn in F (Written)",
          steps: [
            "Horn in F sounds a perfect 5th LOWER than written, so to make it sound concert F major, write a perfect 5th HIGHER.",
            "A perfect 5th above F major is C major (1 flat removed → 0 accidentals).",
            "A melody note of concert B♭4 becomes written F5 (a perfect 5th higher).",
            "A chromatic concert B♮4 (raised 1 semitone above B♭ in F major) becomes written F♯5 (raised 1 semitone above F in C major).",
          ],
          answer: "Key signature changes from 1 flat (F major) to no sharps/flats (C major); every note moves up a perfect 5th.",
        },
        tip: "Golden rule: 'Sounds lower → write higher.' Remember: a B♭ clarinet sounds a tone lower than written, so the player needs notes written a tone higher to hit concert pitch.",
      },
    ],
    miniQuiz: [
      {
        question: "A French horn in F reads written G5. What concert pitch actually sounds?",
        choices: [
          { label: "C5 (a perfect 5th lower)", correct: true, explain: "Horn in F sounds a perfect 5th lower than written: G5 down a P5 is C5." },
          { label: "D6 (a perfect 5th higher)", correct: false, explain: "Horn in F sounds LOWER than written, not higher." },
          { label: "F5 (a major 2nd lower)", correct: false, explain: "A major 2nd lower describes B♭ instruments (clarinet/trumpet), not horn in F." },
        ],
      },
      {
        question: "To write a concert D major melody for Clarinet in A, which key signature do you use?",
        choices: [
          { label: "F major (1 flat)", correct: true, explain: "Clarinet in A sounds a minor 3rd lower, so write a minor 3rd higher: D major → F major (+3 flats / −3 sharps)." },
          { label: "B major (5 sharps)", correct: false, explain: "That transposes down a minor 3rd instead of up." },
          { label: "E major (4 sharps)", correct: false, explain: "E major is a major 2nd higher (for a B♭ clarinet, not A clarinet)." },
        ],
      },
      {
        question: "Which woodwind instrument sounds one octave higher than written?",
        choices: [
          { label: "Piccolo", correct: true, explain: "Piccolo sounds an octave higher than written; double bass sounds an octave lower." },
          { label: "Flute", correct: false, explain: "Standard concert flute sounds at written pitch." },
          { label: "Cor anglais", correct: false, explain: "Cor anglais in F sounds a perfect 5th lower than written." },
        ],
      },
    ],
    pitfalls: [
      "Flipping the direction: accidentally moving UP when converting from written Clarinet in B♭ to sounding pitch.",
      "Copying a concert accidental literally (e.g., keeping a ♭ sign) instead of translating its semitone effect into the new key signature.",
      "Forgetting that Clarinet in A moves by a minor 3rd (3 semitones), not a major 3rd (4 semitones).",
      "Confusing French horn transposition with octave transposition: the modern horn in F sounds a perfect 5th lower (not a 12th).",
    ],
    faqs: [
      {
        question: "When a B♭ clarinet plays a written C, what note sounds?",
        answer: "Concert B♭—a major 2nd (two semitones) lower than written.",
      },
      {
        question: "If a melody is in concert E♭ major, what key signature does a B♭ trumpet read?",
        answer: "Up a major 2nd from E♭ major gives F major (1 flat instead of 3 flats—removing 2 flats).",
      },
      {
        question: "How do you transpose from concert pitch to Clarinet in A?",
        answer: "Change the key signature up a minor 3rd (adding 3 sharps or removing 3 flats) and write every note a minor 3rd higher.",
      },
      {
        question: "Does a French horn in F sound higher or lower than written?",
        answer: "Lower—specifically a perfect 5th lower than written. Therefore, its written part must be placed a perfect 5th higher than concert pitch.",
      },
      {
        question: "Which orchestral instruments transpose by an octave?",
        answer: "The piccolo sounds an octave higher than written, while the double bass (and contrabassoon) sounds an octave lower than written.",
      },
    ],
    related: [
      { href: "/tools#transposition", label: "Transposing Instruments Calculator", meta: "Tool • Instant converter" },
      { href: "/reference/key-signatures", label: "Key Signatures Chart", meta: "Reference • Key shifts" },
      { href: "/reference/orchestral-instruments-and-voices", label: "Orchestral Instruments & Families", meta: "Reference • Clefs & reeds" },
      { href: "/grade-5-guide", label: "Grade 5 Exam Guide", meta: "Guide • 75-mark paper" },
    ],
  },
];
