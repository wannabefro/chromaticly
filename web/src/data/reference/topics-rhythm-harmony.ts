import type { ReferenceTopic } from "./types";

export const RHYTHM_HARMONY_TOPICS: ReferenceTopic[] = [
  {
    slug: "time-signatures-and-rhythm",
    title: "Time Signatures, Note Values & Irregular Metres",
    metaTitle: "ABRSM Time Signatures, UK/US Note Values, Beaming & Irregular Metres | Chromaticly",
    description:
      "Complete guide to simple, compound, and irregular time signatures (2/4 to 7/8), UK vs US note and rest values, beaming rules, tuplets, and rewriting simple ↔ compound time.",
    eyebrow: "Rhythm • Grades 1–5",
    eyebrowTone: "forest",
    strand: "Rhythm",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-rhythm.webp",
    visualKind: "rhythm",
    featureTag: "UK/US Pyramid & Pulse",
    lead: "Every note value, rest rule, time signature classification, beaming rule, and simple-to-compound rewrite formula tested across ABRSM Grades 1–5.",
    quickAnswer:
      "Simple metres have beats divisible by 2 (top number 2, 3, or 4). Compound metres have dotted beats divisible by 3 (top number 6, 9, or 12—divide the top by 3 to count the beats). Irregular metres (5 or 7 on top, such as 5/4, 5/8, 7/4, 7/8) group unequally into 2s and 3s shown by the beaming.",
    cardSummary: "UK/US note & rest chart, simple/compound/irregular metres, beaming rules, and ×3/2 rewrites.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "note-values",
        heading: "UK vs US Note Values & Rest Rules",
        tables: [
          {
            caption: "Complete Note & Rest Value Table (Grades 1–5)",
            display: "specimen",
            headers: ["UK Name", "US Name", "Crotchet Beats (in 4/4)", "Grade", "Key Rule / Rest Placement"],
            rows: [
              ["Breve", "Double whole note", "8 beats", "G4", "Box filling the entire 3rd space between lines 3 and 4"],
              ["Semibreve", "Whole note", "4 beats", "G1", "Hangs BELOW the 4th line; also used for any whole-bar rest"],
              ["Minim", "Half note", "2 beats", "G1", "Sits ON the 3rd line"],
              ["Crotchet", "Quarter note", "1 beat", "G1", "Standard beat unit in 2/4, 3/4, 4/4, 5/4"],
              ["Quaver", "Eighth note", "1/2 beat", "G1", "1 flag/beam; 3 quavers = 1 dotted crotchet beat in 6/8"],
              ["Semiquaver", "Sixteenth note", "1/4 beat", "G1", "2 flags/beams"],
              ["Demisemiquaver", "Thirty-second note", "1/8 beat", "G3", "3 flags/beams"],
            ],
          },
        ],
        tip: "Single dot adds half the note's value (e.g., dotted crotchet = 1½ beats). Double dot (Grade 4+) adds half plus a quarter (e.g., double-dotted minim = 2 + 1 + ½ = 3½ beats).",
      },
      {
        id: "time-signatures",
        heading: "Simple, Compound & Irregular Time Signatures",
        tables: [
          {
            caption: "All Core ABRSM Grades 1–5 Time Signatures",
            display: "metre-families",
            headers: ["Time Signature", "Category", "Beats per Bar", "Beat Unit", "Grade"],
            rows: [
              ["2/4, 3/4, 4/4 (C)", "Simple duple / triple / quadruple", "2, 3, or 4", "Crotchet (♩)", "G1"],
              ["2/2 (¢), 3/2, 4/2", "Simple duple / triple / quadruple", "2, 3, or 4", "Minim", "G2"],
              ["3/8", "Simple triple", "3", "Quaver (♪)", "G2"],
              ["6/8, 9/8, 12/8", "Compound duple / triple / quadruple", "2, 3, or 4", "Dotted crotchet (♩.)", "G3"],
              ["2/8, 4/8", "Simple duple / quadruple", "2 or 4", "Quaver", "G4"],
              ["6/4, 9/4, 12/4", "Compound duple / triple / quadruple", "2, 3, or 4", "Dotted minim", "G4"],
              ["6/16, 9/16, 12/16", "Compound duple / triple / quadruple", "2, 3, or 4", "Dotted quaver", "G4"],
              ["5/4, 5/8", "Irregular quintuple", "5 (grouped 2+3 or 3+2)", "Crotchet or quaver", "G5"],
              ["7/4, 7/8", "Irregular septuple", "7 (grouped 3+4, 4+3, 3+2+2)", "Crotchet or quaver", "G5"],
            ],
          },
        ],
        staves: [
          {
            caption: "Irregular 5/8 Grouped as 3 + 2",
            abc: "X:1\nM:5/8\nL:1/8\nK:C\nCDE FG |]",
            note: "Beaming clearly separates the 3-quaver and 2-quaver groups.",
            staffwidth: 320,
          },
          {
            caption: "Rewriting 2/4 (Simple) → 6/8 (Compound)",
            abc: "X:1\nM:2/4\nL:1/8\nK:C\nC2 DE |]",
            note: "In 6/8, undotted beats gain dots: C3 (dotted crotchet) then triplet-like D E F inside 3 quavers.",
            staffwidth: 320,
          },
        ],
      },
      {
        id: "beaming-and-rewrite",
        heading: "Grouping Rules, Tuplets & Simple ↔ Compound Rewriting",
        bullets: [
          "4/4 beaming rule: you may beam beats 1–2 together or beats 3–4 together, but NEVER beam across the middle of the bar (between beats 2 and 3).",
          "Compound beaming (6/8, 9/8, 12/8): show every dotted-beat boundary clearly—do not merge two dotted beats into one beam.",
          "Triplets (3 in the time of 2) fit into simple time; duplets (2 in the time of 3) fit into compound time; quintuplets/sextuplets/septuplets appear at Grade 5.",
          "Simple → Compound rewrite: keep the exact pitches and bar count, but scale every duration by ×3/2 (undotted crotchet → dotted crotchet; a triplet of 3 quavers becomes 3 normal quavers).",
          "Compound → Simple rewrite: scale every duration by ×2/3 (dotted crotchet → plain crotchet; 3 normal quavers become a triplet of 3 quavers).",
          "Anacrusis (upbeat): the incomplete opening bar is balanced by shortening the final bar by the same duration.",
        ],
      },
    ],
    miniQuiz: [
      {
        question: "How is 9/8 classified?",
        choices: [
          { label: "Compound triple", correct: true, explain: "Divide the top number 9 by 3 = 3 dotted-crotchet beats per bar." },
          { label: "Simple triple", correct: false, explain: "Simple triple has 3 plain beats (like 3/4 or 3/8); 9/8 beats divide in threes." },
          { label: "Irregular", correct: false, explain: "Irregular metres have 5 or 7 on top (5/4, 7/8), not 9." },
        ],
      },
      {
        question: "When rewriting a bar from 2/4 into 6/8, how do durations scale?",
        choices: [
          { label: "Multiply by 3/2 (add dots to plain beats)", correct: true, explain: "Plain crotchets become dotted crotchets, and quaver triplets become three ordinary quavers." },
          { label: "Multiply by 2/3", correct: false, explain: "2/3 is for converting compound (6/8) back to simple (2/4)." },
          { label: "Double every value", correct: false, explain: "Doubling changes 2/4 into 2/2 (cut common time), not 6/8." },
        ],
      },
      {
        question: "How many crotchet beats does a double-dotted minim last in 4/4?",
        choices: [
          { label: "3½ beats", correct: true, explain: "Minim (2) + first dot (1) + second dot (½) = 3½ beats." },
          { label: "3 beats", correct: false, explain: "3 beats is a single-dotted minim." },
          { label: "4 beats", correct: false, explain: "A semibreve lasts 4 beats; the second dot adds half of the first dot (½), not a whole beat." },
        ],
      },
    ],
    pitfalls: [
      "Calling 6/8 'simple sextuple'—it is compound duple (2 dotted-crotchet beats per bar).",
      "Beaming quavers across beats 2 and 3 in 4/4 time, which hides the halfway division of the bar.",
      "Confusing a minim rest (sits ON line 3) with a semibreve rest (hangs BELOW line 4).",
      "Using a minim rest for a whole bar of 2/4: a whole bar of silence in almost any time signature uses the semibreve (whole-bar) rest.",
    ],
    faqs: [
      {
        question: "How can I tell if a time signature is simple, compound, or irregular?",
        answer: "Look at the top number: 2, 3, or 4 means simple; 6, 9, or 12 means compound (divide by 3 for the number of dotted beats); 5 or 7 means irregular.",
      },
      {
        question: "What is the difference between a triplet and a duplet?",
        answer: "A triplet fits 3 notes into the time of 2 of the same value (common in simple time). A duplet fits 2 notes into the time of 3 of the same value (common in compound time).",
      },
      {
        question: "How do you rewrite a 2/4 bar into 6/8?",
        answer: "Multiply every note and rest value by 3/2: plain crotchets become dotted crotchets, and quaver triplets become three ordinary beamed quavers. Keep all pitches unchanged.",
      },
      {
        question: "Which rest represents a whole bar of silence in 3/4 or 5/8?",
        answer: "A semibreve (whole-bar) rest hanging from the 4th line—regardless of how many beats are in the bar (only 4/2 typically uses a breve rest).",
      },
      {
        question: "Why is 7/8 classified as irregular septuple?",
        answer: "It contains 7 quaver beats per bar, which cannot split evenly into equal groups of 2 or 3; composers beam it asymmetrically (such as 3+2+2 or 2+2+3).",
      },
    ],
    related: [
      { href: "/reference/grade-1-syllabus", label: "Grade 1 Syllabus", meta: "Syllabus • 2/4, 3/4, 4/4" },
      { href: "/reference/grade-3-syllabus", label: "Grade 3 Syllabus", meta: "Syllabus • 6/8, 9/8, 12/8" },
      { href: "/reference/grade-5-syllabus", label: "Grade 5 Syllabus", meta: "Syllabus • 5/4, 7/8" },
      { href: "/reference/italian-french-german-terms", label: "Tempo & Terms Dictionary", meta: "139 terms & signs" },
    ],
  },
  {
    slug: "intervals-simple-and-compound",
    title: "Musical Intervals Chart: Simple & Compound Intervals",
    metaTitle: "Musical Intervals Chart: Semitones, Quality & Compound Intervals | Chromaticly",
    description:
      "Complete chart of simple intervals (unison to octave), quality rules (diminished, minor, major, perfect, augmented), and compound intervals (9th to 15th) for ABRSM Grade 5.",
    eyebrow: "Intervals • Grades 1–5",
    eyebrowTone: "amber",
    strand: "Intervals",
    grades: "Grades 1–5",
    heroImage: "/images/reference/chromaticly-ref-intervals.webp",
    visualKind: "intervals",
    featureTag: "2-Octave Audio Keyboard",
    lead: "Name any simple or compound interval between any two notes—with or without a key signature—across treble, bass, alto, and tenor clefs.",
    quickAnswer:
      "Intervals divide into two families: Perfect (1st, 4th, 5th, 8th) and Major/Minor (2nd, 3rd, 6th, 7th). To name a compound interval larger than an octave, bring the upper note down by an octave, name the simple interval, and add 7 to the number (keeping the exact same quality). Example: major 3rd + 7 = major 10th (compound major 3rd).",
    cardSummary: "0–12 semitone chart, quality ladder, compound +7 rule, and 3-step exam method.",
    educationalLevel: "ABRSM Music Theory Grades 1–5",
    sections: [
      {
        id: "simple-chart",
        heading: "Complete Simple Intervals Chart (0–12 Semitones)",
        tables: [
          {
            caption: "Simple Intervals from Unison to Octave",
            display: "compact-grid",
            headers: ["Semitones", "Interval Name", "Example from C4", "Family"],
            rows: [
              ["0", "Perfect unison (1st)", "C4 → C4", "Perfect"],
              ["1", "Minor 2nd", "C4 → D♭4", "Major/Minor"],
              ["2", "Major 2nd", "C4 → D4", "Major/Minor"],
              ["3", "Minor 3rd (or Aug 2nd)", "C4 → E♭4 (C → D♯)", "Major/Minor"],
              ["4", "Major 3rd", "C4 → E4", "Major/Minor"],
              ["5", "Perfect 4th", "C4 → F4", "Perfect"],
              ["6", "Augmented 4th / Diminished 5th", "C4 → F♯4 / C4 → G♭4", "Perfect (altered)"],
              ["7", "Perfect 5th", "C4 → G4", "Perfect"],
              ["8", "Minor 6th (or Aug 5th)", "C4 → A♭4 (C → G♯)", "Major/Minor"],
              ["9", "Major 6th", "C4 → A4", "Major/Minor"],
              ["10", "Minor 7th (or Aug 6th)", "C4 → B♭4 (C → A♯)", "Major/Minor"],
              ["11", "Major 7th", "C4 → B4", "Major/Minor"],
              ["12", "Perfect octave (8th)", "C4 → C5", "Perfect"],
            ],
          },
        ],
        staves: [
          {
            caption: "Harmonic Interval Examples (M3, P5, m7, M10)",
            abc: "X:1\nL:1/2\nK:C\n[CE] [CG] [C_B] [Ce] |]",
            note: "From C4: Major 3rd, Perfect 5th, Minor 7th, Major 10th (compound major 3rd).",
            staffwidth: 400,
          },
        ],
      },
      {
        id: "quality-ladder",
        heading: "Quality Modification Ladder",
        tables: [
          {
            caption: "How Semitone Changes Alter Interval Quality",
            display: "ladder",
            headers: ["Family", "Numbers", "Order from Smallest to Largest"],
            rows: [
              ["Perfect family", "1st, 4th, 5th, 8th", "Diminished (−1 st) ← Perfect → Augmented (+1 st)"],
              ["Major/Minor family", "2nd, 3rd, 6th, 7th", "Diminished (−2 st) ← Minor (−1 st) ← Major → Augmented (+1 st)"],
            ],
          },
        ],
      },
      {
        id: "compound",
        heading: "Compound Intervals (9th to 15th)",
        paragraphs: [
          "ABRSM Grade 5 accepts either name for compound intervals (for example, 'major 10th' or 'compound major 3rd'). Remember: add 7, never 8, because the bottom note is counted twice when spanning two octaves.",
        ],
        tables: [
          {
            caption: "Simple ↔ Compound Interval Conversion (+7 Rule)",
            display: "pairs",
            headers: ["Simple Interval", "Compound Name (Preferred)", "Equivalent Number"],
            rows: [
              ["2nd", "Compound 2nd", "9th (2 + 7)"],
              ["3rd", "Compound 3rd", "10th (3 + 7)"],
              ["4th", "Compound 4th", "11th (4 + 7)"],
              ["5th", "Compound 5th", "12th (5 + 7)"],
              ["6th", "Compound 6th", "13th (6 + 7)"],
              ["7th", "Compound 7th", "14th (7 + 7)"],
              ["8th (Octave)", "Compound octave", "15th (double octave)"],
            ],
          },
        ],
        workedExample: {
          title: "Worked Example: Naming E4 up to G♯5",
          steps: [
            "Read the clef and apply the key signature (assume no key signature).",
            "Count letter names from E up to G: E–F–G = 3rd, plus one octave = 10th (compound 3rd).",
            "Check E major scale: the 3rd degree of E major is G♯.",
            "Because the upper note matches E major exactly, the quality is Major.",
          ],
          answer: "Major 10th (compound major 3rd).",
        },
        tip: "Always count letter names FIRST to lock in the number—C to A♭ is a minor 6th, never an augmented 5th, even though both span 8 semitones.",
      },
    ],
    miniQuiz: [
      {
        question: "What is the compound equivalent of a minor 6th?",
        choices: [
          { label: "Minor 13th", correct: true, explain: "Add 7 to the number (6 + 7 = 13) and keep the exact same quality (minor)." },
          { label: "Minor 14th", correct: false, explain: "Adding 8 is a classic trap—remember the bottom note isn't counted twice." },
          { label: "Major 13th", correct: false, explain: "Quality never changes when adding an octave." },
        ],
      },
      {
        question: "What is the interval from C4 up to A♯4?",
        choices: [
          { label: "Augmented 6th", correct: true, explain: "C–A is a major 6th; raising A to A♯ widens it by one semitone to augmented 6th." },
          { label: "Minor 7th", correct: false, explain: "A minor 7th is spelled C–B♭ (7 letters). C–A♯ spans 6 letters." },
          { label: "Major 6th", correct: false, explain: "Major 6th is C–A♮; the sharp enlarges the interval by a semitone." },
        ],
      },
      {
        question: "Which interval numbers belong to the Perfect family?",
        choices: [
          { label: "1st, 4th, 5th, and 8th", correct: true, explain: "These four intervals can only be perfect, diminished, or augmented—never major or minor." },
          { label: "2nd, 3rd, 6th, and 7th", correct: false, explain: "Those four belong to the major/minor family." },
          { label: "4th and 5th only", correct: false, explain: "Unisons (1st) and octaves (8th) are also part of the perfect family." },
        ],
      },
    ],
    pitfalls: [
      "Adding 8 instead of 7 when converting simple to compound intervals (a 3rd plus an octave is a 10th, not an 11th).",
      "Ignoring the key signature or earlier accidentals in the same bar when working out the interval.",
      "Calling a 4th or 5th 'major' or 'minor'—4ths, 5ths, unisons, and octaves are ONLY perfect, augmented, or diminished.",
      "Misreading the interval when the two notes sit in alto or tenor clef.",
    ],
    faqs: [
      {
        question: "How do I find a compound interval quickly?",
        answer: "Temporarily lower the top note by one octave, name the simple interval (number + quality), then add 7 to the number while keeping the exact same quality.",
      },
      {
        question: "Can a 5th ever be major or minor?",
        answer: "No. Unisons, 4ths, 5ths, and octaves belong to the perfect family—they can only be perfect, diminished, or augmented.",
      },
      {
        question: "What is the difference between an augmented 4th and a diminished 5th?",
        answer: "Both span 6 semitones (a tritone), but the letter count differs: C to F♯ spans 4 letters (augmented 4th), while C to G♭ spans 5 letters (diminished 5th).",
      },
      {
        question: "What interval is a 12th?",
        answer: "Subtract 7 from 12 to get 5: a 12th is a compound 5th (for example, C4 to G5 is a perfect 12th).",
      },
      {
        question: "In which ABRSM grade are compound intervals introduced?",
        answer: "Grade 1 teaches interval numbers above the tonic; Grade 3 adds major/minor/perfect; Grade 4 adds augmented/diminished between any two diatonic notes; Grade 5 adds compound intervals.",
      },
    ],
    related: [
      { href: "/reference/clefs-treble-bass-alto-tenor", label: "All Four Clefs Guide", meta: "Reference • C4 anchors" },
      { href: "/reference/key-signatures", label: "Key Signatures Chart", meta: "Reference • Accidentals" },
      { href: "/reference/chords-inversions-and-cadences", label: "Chords & Cadences", meta: "Reference • Triads" },
      { href: "/grade-5-guide", label: "Take Readiness Check", meta: "Quiz • 5 questions" },
    ],
  },
  {
    slug: "chords-inversions-and-cadences",
    title: "Chords (I, II, IV, V), Inversions (a, b, c) & Cadences",
    metaTitle: "ABRSM Grade 5 Chords, Inversions (a/b/c) & Cadences Guide | Chromaticly",
    description:
      "Complete guide to primary and supertonic chords (I, II, IV, V), root, 1st, and 2nd inversions (a, b, c), and Perfect, Plagal, and Imperfect cadences including Ic–V–I.",
    eyebrow: "Harmony • Grades 4–5",
    eyebrowTone: "forest",
    strand: "Chords & Cadences",
    grades: "Grades 4–5",
    heroImage: "/images/reference/chromaticly-ref-chords.webp",
    visualKind: "chords",
    featureTag: "Playable Cadence Lab",
    lead: "Identify any Grade 5 chord, its exact inversion (a, b, or c), and every cadence progression quickly by checking the bass note first.",
    quickAnswer:
      "Grade 5 tests chords I (tonic), II (supertonic), IV (subdominant), and V (dominant) in root position (a, root in bass), 1st inversion (b, 3rd in bass), and 2nd inversion (c, 5th in bass). Perfect cadence = V → I, Plagal cadence = IV → I, and Imperfect cadence ends on V (e.g., I → V, II → V, or IV → V).",
    cardSummary: "I/II/IV/V chord tables, root/1st/2nd inversion (a/b/c) method, and Perfect/Plagal/Imperfect cadences.",
    educationalLevel: "ABRSM Music Theory Grades 4–5",
    sections: [
      {
        id: "chord-tables",
        heading: "Grade 5 Chords I, II, IV & V in Major Cadence Keys",
        tables: [
          {
            caption: "Chords I, II, IV, and V in C, G, D, and F Major",
            display: "harmony-keys",
            headers: ["Key", "I (Tonic)", "II (Supertonic)", "IV (Subdominant)", "V (Dominant)"],
            rows: [
              ["C major", "C – E – G", "D – F – A", "F – A – C", "G – B – D"],
              ["G major", "G – B – D", "A – C – E", "C – E – G", "D – F♯ – A"],
              ["D major", "D – F♯ – A", "E – G – B", "G – B – D", "A – C♯ – E"],
              ["F major", "F – A – C", "G – B♭ – D", "B♭ – D – F", "C – E – G"],
            ],
          },
        ],
        tip: "In a minor key, always raise the 7th degree (leading note) in chord V—making V a major triad in harmonic minor (e.g., E–G♯–B in A minor).",
      },
      {
        id: "inversions",
        heading: "Chord Inversions: a, b, and c",
        tables: [
          {
            caption: "Root Position, First Inversion & Second Inversion",
            display: "cards",
            headers: ["Position", "ABRSM Symbol", "Lowest (Bass) Note", "Example in C Major (Chord I)", "Common Exam Usage"],
            rows: [
              ["Root position", "a (e.g. Ia, Va)", "Root of the triad", "C in bass (C–E–G)", "Default ending chord; strongest stability"],
              ["1st inversion", "b (e.g. Ib, IIb)", "3rd of the triad", "E in bass (E–G–C)", "Smooth bass lines; IIb → V"],
              ["2nd inversion", "c (e.g. Ic)", "5th of the triad", "G in bass (G–C–E)", "Cadential 6/4 approach: Ic → Va → Ia"],
            ],
          },
        ],
        workedExample: {
          title: "Worked Example: Naming an Inverted Chord",
          steps: [
            "List every unique letter name in the chord across all staves (ignore doubled notes).",
            "Stack the three unique letters in 3rds like a snowman: for {B, D, G}, stacking gives G–B–D.",
            "The bottom of the stack (G) is the root. In C major, G is degree 5 → chord V.",
            "Check the actual lowest sounding note in the bass: if B is lowest (the 3rd), it is Vb.",
          ],
          answer: "Vb (dominant chord in 1st inversion).",
        },
      },
      {
        id: "cadences",
        heading: "Perfect, Plagal & Imperfect Cadences",
        tables: [
          {
            caption: "The Three ABRSM Grade 5 Cadences",
            display: "cards",
            headers: ["Cadence", "Progression", "Musical Feel", "Typical Approach"],
            rows: [
              ["Perfect", "V → I (Va → Ia)", "Finished full stop (strongest resolution)", "Often preceded by Ic, IV, or IIb (e.g., Ic–V–I)"],
              ["Plagal", "IV → I", "Warm 'Amen' ending at the close of a hymn", "Subdominant resolving directly to tonic"],
              ["Imperfect", "I → V, II → V, or IV → V", "Unfinished comma (leaves a question)", "Any phrase ending on chord V"],
            ],
          },
        ],
        staves: [
          {
            caption: "Cadential Progression in C Major: Ic → Va → Ia (Perfect Cadence)",
            abc: "X:1\nL:1/2\nK:C\n[G,CE] [G,B,D] | [CEG]2 |]",
            note: "Both G (bass) and tonic C resolving from V (G–B–D) to I (C–E–G).",
            staffwidth: 360,
          },
        ],
      },
    ],
    miniQuiz: [
      {
        question: "In D major, the notes F♯ (bass), A, and D form which chord and inversion?",
        choices: [
          { label: "Ib (tonic 1st inversion)", correct: true, explain: "Stack in 3rds: D–F♯–A = chord I. The 3rd (F♯) is in the bass → 1st inversion (b)." },
          { label: "Ia (tonic root position)", correct: false, explain: "Root position requires D in the bass, not F♯." },
          { label: "Ic (tonic 2nd inversion)", correct: false, explain: "2nd inversion requires the 5th (A) in the bass." },
        ],
      },
      {
        question: "Which progression is an Imperfect cadence in G major?",
        choices: [
          { label: "C major → D major (IV → V)", correct: true, explain: "Any phrase ending on the dominant chord (V) forms an imperfect cadence." },
          { label: "D major → G major (V → I)", correct: false, explain: "V → I is a Perfect cadence." },
          { label: "C major → G major (IV → I)", correct: false, explain: "IV → I is a Plagal ('Amen') cadence." },
        ],
      },
      {
        question: "What bass note sits at the bottom of a cadential 2nd-inversion chord (Ic) in C major?",
        choices: [
          { label: "G (the 5th of chord I)", correct: true, explain: "Chord I is C–E–G, so 2nd inversion (c) puts the 5th (G) in the bass." },
          { label: "E (the 3rd of chord I)", correct: false, explain: "E in the bass is 1st inversion (Ib), not Ic." },
          { label: "C (the root)", correct: false, explain: "C in the bass is root position (Ia)." },
        ],
      },
    ],
    pitfalls: [
      "Naming an inversion from the TOP note instead of the LOWEST sounding note (bass clef).",
      "Assuming a chord ending on I is automatically a perfect cadence—check the preceding chord: V → I is perfect, IV → I is plagal.",
      "Forgetting the raised leading note inside chord V of a minor key (e.g., writing G♮ instead of G♯ in A minor).",
      "Missing doubled notes when identifying a chord from a 4-part SATB extract.",
    ],
    faqs: [
      {
        question: "What do the letters a, b, and c mean after a Roman numeral chord?",
        answer: "They denote the inversion: 'a' means root position (root in the bass), 'b' means 1st inversion (3rd in the bass), and 'c' means 2nd inversion (5th in the bass).",
      },
      {
        question: "What is the difference between a perfect and a plagal cadence?",
        answer: "Both end on the tonic chord (I). A perfect cadence moves V → I, whereas a plagal cadence ('Amen') moves IV → I.",
      },
      {
        question: "How do I spot an imperfect cadence immediately?",
        answer: "An imperfect cadence ends on the dominant chord (V)—whether preceded by I, II, or IV.",
      },
      {
        question: "Why is Ic followed by Va so common before a perfect cadence?",
        answer: "In Ic, the 5th of the tonic chord sits in the bass—the same bass note as root-position V—creating strong harmonic momentum into Va → Ia.",
      },
      {
        question: "Which chords are tested in ABRSM Grade 5?",
        answer: "Chords I (tonic), II (supertonic), IV (subdominant), and V (dominant) in root position (a), 1st inversion (b), and 2nd inversion (c).",
      },
    ],
    related: [
      { href: "/reference/scales-and-scale-degrees", label: "Scale Degree Names", meta: "Reference • Tonic–Leading Note" },
      { href: "/reference/intervals-simple-and-compound", label: "Intervals Chart", meta: "Reference • Building triads" },
      { href: "/reference/grade-5-syllabus", label: "Grade 5 Syllabus Guide", meta: "Syllabus • 10 marks" },
      { href: "/grade-5-guide", label: "Grade 5 Pass Mark Guide", meta: "Guide • Exam format" },
    ],
  },
];
