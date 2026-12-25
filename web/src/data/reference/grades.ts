import { GLOSSARY_ENTRIES } from "../glossary";
import { GRADE_STRAND_GROUPS } from "./grade-lessons";
import type { GradeScopeRow, GradeSyllabusGuide, ReferenceFaq, RelatedLink } from "./types";

function loadGradeLessons(grade: number) {
  return GRADE_STRAND_GROUPS[grade] ?? [];
}

interface GradeMeta {
  grade: 1 | 2 | 3 | 4 | 5;
  eyebrowTone?: "cobalt" | "amber" | "forest";
  highlights: string;
  maxAccidentals: string;
  clefsSummary: string;
  lead: string;
  quickAnswer: string;
  scopeRows: GradeScopeRow[];
  pitfalls: string[];
  faqs: ReferenceFaq[];
  related: RelatedLink[];
}

const GRADE_META: GradeMeta[] = [
  {
    grade: 1,
    eyebrowTone: "forest",
    highlights: "Treble & bass clefs, 2/4–4/4, C/G/D/F major, tonic triads, 24 Italian terms & 10 signs.",
    maxAccidentals: "Up to 1 sharp / 1 flat",
    clefsSummary: "Treble & Bass",
    lead: "Everything required for ABRSM Grade 1 Music Theory: core note reading, basic time signatures, four major keys, tonic triads, and your first 34 Italian terms and signs.",
    quickAnswer:
      "Grade 1 covers treble and bass clefs (middle C ledger line only), time signatures 2/4, 3/4, and 4/4, semibreve to semiquaver notes/rests, ties and single dots, major keys C, G, D, and F, intervals by number only above the tonic, root-position tonic triads, plus 24 Italian terms and 10 musical signs.",
    scopeRows: [
      { area: "Clefs & Ledger Lines", added: "Treble and bass clefs; middle C ledger line (plus D4 above bass)" },
      { area: "Time Signatures", added: "2/4, 3/4, 4/4 (common time C)" },
      { area: "Note & Rest Values", added: "Semibreve, minim, crotchet, quaver, semiquaver + whole-bar rest" },
      { area: "Rhythm Devices", added: "Ties and single dotted notes/rests" },
      { area: "Keys & Scales", added: "Major keys: C, G (1♯), D (2♯), F (1♭); degrees by number" },
      { area: "Intervals", added: "Number only (2nd–8th), measured above the tonic" },
      { area: "Chords", added: "Root-position tonic triads in C, G, D, and F major" },
      { area: "Terms & Signs", added: "24 Italian terms + 10 musical signs" },
    ],
    pitfalls: [
      "Reading bass clef notes as if they were treble clef—anchor on F3 (4th line) and G2 (bottom line).",
      "Beaming quavers across the middle of a 4/4 bar instead of grouping beats 1–2 and 3–4.",
      "Writing a crotchet or minim rest when a whole-bar semibreve rest is required.",
    ],
    faqs: [
      { question: "Which keys are tested in ABRSM Grade 1 Music Theory?", answer: "Four major keys only: C major, G major (1 sharp), D major (2 sharps), and F major (1 flat). Minor keys start at Grade 2." },
      { question: "Do I need to name interval qualities like major or minor at Grade 1?", answer: "No—Grade 1 only asks for the interval number above the tonic (e.g., 3rd, 5th, octave)." },
      { question: "How many terms and signs are in Grade 1?", answer: "24 Italian performance terms and 10 musical signs." },
    ],
    related: [
      { href: "/reference/key-signatures.html", label: "Key Signatures Chart", meta: "C, G, D, F major" },
      { href: "/reference/time-signatures-and-rhythm.html", label: "Note Values & Time Signatures", meta: "2/4, 3/4, 4/4" },
      { href: "/reference/italian-french-german-terms.html", label: "Terms & Signs Dictionary", meta: "Filter by Grade 1" },
      { href: "/reference/grade-2-syllabus.html", label: "Next: Grade 2 Syllabus →", meta: "Relative minors & triplets" },
    ],
  },
  {
    grade: 2,
    eyebrowTone: "forest",
    highlights: "Adds A/B♭/E♭ major, A/E/D harmonic minor, minim beats & 3/8, triplets, 2 ledger lines.",
    maxAccidentals: "Up to 2 sharps / 3 flats",
    clefsSummary: "Treble & Bass (2 ledger lines)",
    lead: "Grade 2 introduces relative minor keys, the harmonic minor scale, minim-beat time signatures (2/2, 3/2, 4/2), 3/8, triplets, and 33 new terms and signs.",
    quickAnswer:
      "Building cumulatively on Grade 1, Grade 2 adds major keys A, B♭, and E♭, minor keys A, E, and D (harmonic minor form), time signatures 2/2, 3/2, 4/2, and 3/8, triplets and dotted rests, up to 2 ledger lines above/below the stave, plus 24 new Italian terms and 9 musical signs.",
    scopeRows: [
      { area: "Clefs & Ledger Lines", added: "Up to 2 ledger lines above and below treble/bass staves" },
      { area: "Time Signatures", added: "2/2 (¢), 3/2, 4/2, and 3/8" },
      { area: "Rhythm Devices", added: "Triplets, triplets with rests, and dotted rests" },
      { area: "Major Keys Added", added: "A major (3♯), B♭ major (2♭), E♭ major (3♭)" },
      { area: "Minor Keys Added", added: "A minor (0), E minor (1♯), D minor (1♭) — harmonic form" },
      { area: "Intervals & Chords", added: "Intervals & tonic triads extended to all Grade 2 keys (incl. minor)" },
      { area: "Terms & Signs", added: "24 new Italian terms + 9 new signs (cumulative: 48 terms, 19 signs)" },
    ],
    pitfalls: [
      "Forgetting to raise the 7th degree in harmonic minor scales (G♯ in A minor, D♯ in E minor, C♯ in D minor).",
      "Beaming 3/8 quavers incorrectly or confusing 2/2 (two minim beats) with 4/4 (four crotchet beats).",
      "Confusing ritardando/rallentando (gradually slower) with ritenuto (immediately held back).",
    ],
    faqs: [
      { question: "Which minor keys are introduced at ABRSM Grade 2?", answer: "A minor, E minor, and D minor—all in harmonic minor form (with raised 7th degree)." },
      { question: "What new time signatures appear at Grade 2?", answer: "2/2 (cut common time), 3/2, 4/2, and 3/8." },
      { question: "Are triplets tested at Grade 2?", answer: "Yes, including triplets containing rests and simple grouping in minim-beat metres." },
    ],
    related: [
      { href: "/reference/scales-and-scale-degrees.html", label: "Harmonic Minor Guide", meta: "Raised 7th rule" },
      { href: "/reference/time-signatures-and-rhythm.html", label: "Time Signatures & Triplets", meta: "2/2, 3/2, 4/2, 3/8" },
      { href: "/reference/grade-1-syllabus.html", label: "← Previous: Grade 1 Syllabus", meta: "Foundations" },
      { href: "/reference/grade-3-syllabus.html", label: "Next: Grade 3 Syllabus →", meta: "Compound time & intervals" },
    ],
  },
  {
    grade: 3,
    eyebrowTone: "cobalt",
    highlights: "Adds 6/8, 9/8, 12/8 compound time, melodic minor, 4 sharps/flats, interval quality.",
    maxAccidentals: "Up to 4 sharps / 4 flats",
    clefsSummary: "Treble & Bass (3+ ledger lines, 8ve transposition)",
    lead: "Grade 3 marks the big leap into compound time (6/8, 9/8, 12/8), melodic minor scales, keys up to 4 sharps/flats, and major/minor/perfect interval qualities.",
    quickAnswer:
      "Grade 3 adds compound time signatures (6/8, 9/8, 12/8), demisemiquavers, anacrusis (upbeats), simple vs compound classification, major keys E and A♭, 6 minor keys (B, G, F♯, C, C♯, F) in both harmonic and melodic forms, octave transposition between treble and bass clefs, interval qualities (major, minor, perfect), and 23 new Italian terms.",
    scopeRows: [
      { area: "Time Signatures", added: "6/8, 9/8, 12/8 (compound duple, triple, quadruple)" },
      { area: "Note & Rest Values", added: "Demisemiquaver (thirty-second note) and rest" },
      { area: "Rhythm Devices", added: "Anacrusis (upbeat) and metre classification (simple vs compound)" },
      { area: "Pitch & Transposition", added: "3+ ledger lines; octave transposition treble ↔ bass" },
      { area: "Major Keys Added", added: "E major (4♯), A♭ major (4♭)" },
      { area: "Minor Keys Added", added: "B, G, F♯, C, C♯, F minor — harmonic AND melodic forms" },
      { area: "Intervals", added: "Number + quality (major, minor, perfect) above tonic" },
      { area: "Terms & Signs", added: "23 new Italian terms (cumulative: 71 terms, 19 signs)" },
    ],
    pitfalls: [
      "Forgetting to lower both the 6th and 7th degrees back to the key signature when descending in melodic minor.",
      "Classifying 6/8 as 'sextuple' instead of compound duple (2 dotted-crotchet beats).",
      "Forgetting that raising B♭ (in C minor) gives B♮, not B♯.",
    ],
    faqs: [
      { question: "When are compound time signatures introduced in ABRSM Theory?", answer: "6/8, 9/8, and 12/8 are introduced at Grade 3, alongside simple vs compound metre classification." },
      { question: "What interval qualities are tested at Grade 3?", answer: "Major, minor, and perfect intervals measured above the tonic of the key. Augmented and diminished arrive at Grade 4." },
      { question: "Are melodic minor scales required at Grade 3?", answer: "Yes—both harmonic and melodic minor forms across all Grade 2–3 minor keys." },
    ],
    related: [
      { href: "/reference/time-signatures-and-rhythm.html", label: "Compound Time & Beaming", meta: "6/8, 9/8, 12/8" },
      { href: "/reference/intervals-simple-and-compound.html", label: "Interval Quality Chart", meta: "Major, minor, perfect" },
      { href: "/reference/grade-2-syllabus.html", label: "← Previous: Grade 2 Syllabus", meta: "Relative minors" },
      { href: "/reference/grade-4-syllabus.html", label: "Next: Grade 4 Syllabus →", meta: "Alto clef & ornaments" },
    ],
  },
  {
    grade: 4,
    eyebrowTone: "amber",
    highlights: "Adds alto clef, double accidentals, 5 sharps/flats, I/IV/V chords, ornaments, French terms.",
    maxAccidentals: "Up to 5 sharps / 5 flats",
    clefsSummary: "Treble, Bass & Alto (C clef line 3)",
    lead: "Grade 4 adds the alto clef, double sharps/flats, enharmonic equivalents, keys to 5 accidentals, chromatic scales, degree names, primary chords I/IV/V, ornaments, orchestral instruments, and French terms.",
    quickAnswer:
      "Grade 4 introduces the alto clef (Middle C on line 3), breves, double-dotted notes, duplets, double sharps/flats, B & D♭ major with G♯ & B♭ minor, chromatic scales, technical degree names (tonic to leading note), augmented/diminished intervals between any two diatonic notes, root-position primary chords I/IV/V, 6 ornaments, orchestral families, plus 15 Italian and 6 French terms.",
    scopeRows: [
      { area: "Clefs & Pitch", added: "Alto clef (C4 on 3rd line); double sharp (𝄪) & double flat (𝄫); enharmonics" },
      { area: "Time Signatures", added: "2/8, 4/8, 6/4, 9/4, 12/4, 6/16, 9/16, 12/16" },
      { area: "Note Values & Devices", added: "Breve & breve rest; double-dotted notes/rests; duplets" },
      { area: "Keys & Scales", added: "B major (5♯), D♭ major (5♭), G♯ & B♭ minor; chromatic scale; technical degree names" },
      { area: "Intervals", added: "Any two diatonic notes; adds augmented, diminished & minor 2nd (up to 8ve)" },
      { area: "Chords", added: "Primary triads & chords I, IV, V (root position only)" },
      { area: "Ornaments & Instruments", added: "Trill, turn, upper/lower mordent, acciaccatura, appoggiatura; 4 orchestral families" },
      { area: "Terms & Signs", added: "15 Italian + 6 French terms (animé, lent, modéré, retenu, vite, douce)" },
    ],
    pitfalls: [
      "Reading the alto clef middle line as B4 instead of Middle C (C4).",
      "Forgetting that G♯ minor (5 sharps) needs a double sharp (F𝄪) for its raised 7th degree.",
      "Confusing French 'douce' (soft, sweet) and 'retenu' (held back) with Italian terms.",
    ],
    faqs: [
      { question: "Which 6 French terms are introduced at ABRSM Grade 4?", answer: "animé (animated), lent (slow), modéré (moderate speed), retenu (held back), vite (quick), and douce (soft, sweet)." },
      { question: "Which new clef is introduced at Grade 4?", answer: "The alto clef (C clef), where Middle C sits directly on the 3rd (middle) line—used primarily by the viola." },
      { question: "What chords are tested at Grade 4?", answer: "Primary chords I (tonic), IV (subdominant), and V (dominant) in root position only. Chord II and inversions arrive at Grade 5." },
    ],
    related: [
      { href: "/reference/clefs-treble-bass-alto-tenor.html", label: "Alto Clef & Double Accidentals", meta: "C4 on line 3" },
      { href: "/reference/ornaments-and-musical-signs.html", label: "Ornaments Guide", meta: "All 6 ornaments" },
      { href: "/reference/orchestral-instruments-and-voices.html", label: "Orchestral Families", meta: "Strings, woodwind, brass" },
      { href: "/reference/grade-5-syllabus.html", label: "Next: Grade 5 Syllabus →", meta: "Full 75-mark exam" },
    ],
  },
  {
    grade: 5,
    eyebrowTone: "amber",
    highlights: "Adds tenor clef, 6 sharps/flats, 5/4 & 7/8, transposing instruments, compound intervals, inversions & cadences, German terms.",
    maxAccidentals: "Up to 6 sharps / 6 flats",
    clefsSummary: "Treble, Bass, Alto & Tenor (C clef line 4)",
    lead: "The complete ABRSM Grade 5 Online Music Theory syllabus (75 marks, 2 hours)—the gateway required before entering Grades 6–8 Practical exams.",
    quickAnswer:
      "Grade 5 completes the foundation with tenor clef (Middle C on line 4), F♯/G♭ major and D♯/E♭ minor (6 accidentals), irregular metres (5/4, 7/4, 5/8, 7/8), simple ↔ compound rewrites, transposing instruments (B♭, A, F), compound intervals (9th–15th), chords I/II/IV/V in inversions a/b/c, Perfect/Plagal/Imperfect cadences, SATB voicing, harp, and 15 Italian + 6 German terms.",
    scopeRows: [
      { area: "Clefs & Transposition", added: "Tenor clef (C4 on 4th line); any-clef octave transposition; B♭, A, F transposing instruments" },
      { area: "Time Signatures & Devices", added: "5/4, 7/4, 5/8, 7/8 (irregular); quintuplets/sextuplets/septuplets; simple ↔ compound rewrites" },
      { area: "Keys & Scales", added: "F♯ major (6♯), G♭ major (6♭), D♯ & E♭ minor (cumulative: all 13 major/minor pairs)" },
      { area: "Intervals", added: "Compound intervals (9th–15th) between any two notes, with or without key signature" },
      { area: "Chords & Cadences", added: "I, II, IV, V in root (a), 1st (b), 2nd (c) inversions; Perfect, Plagal & Imperfect cadences" },
      { area: "Voices & Instruments", added: "SATB short-score voicing; 6 voice types; harp; sound production & clefs" },
      { area: "Ornaments", added: "Match written-out ornaments back to signs (trill, turn, mordents, grace notes)" },
      { area: "Terms & Signs", added: "15 Italian + 6 German terms (langsam, lebhaft, mässig, schnell, ruhig, traurig)" },
    ],
    pitfalls: [
      "Flipping transposition direction for B♭ clarinet, A clarinet, or horn in F (remember: sounds lower → write higher).",
      "Adding 8 instead of 7 when naming compound intervals (major 3rd + octave = major 10th).",
      "Confusing chord inversion letters (a = root, b = 1st, c = 2nd) or naming cadences without checking both chords.",
      "Underestimating Keys & Scales—at 15/75 marks (20% of the paper), it is the single biggest section.",
    ],
    faqs: [
      { question: "What is the pass mark for ABRSM Grade 5 Online Music Theory?", answer: "Out of 75 marks: 50 is a Pass (66.7%), 60 is Merit (80%), and 65 is Distinction (86.7%)." },
      { question: "Which 6 German terms are tested in ABRSM Grade 5?", answer: "langsam (slow), lebhaft (lively), mässig (moderate speed), schnell (fast), ruhig (peaceful), and traurig (sad)." },
      { question: "Do I need Grade 5 Theory before taking Grade 6 Practical?", answer: "Yes—ABRSM requires a pass in Grade 5 Music Theory (or Grade 5 Practical Musicianship / solo Jazz) before entering Grades 6–8 Practical exams." },
    ],
    related: [
      { href: "/grade-5-guide.html", label: "75-Mark Exam Guide & Quiz", meta: "Pass 50 / Merit 60 / Dist 65" },
      { href: "/reference/transposing-instruments.html", label: "Transposing Instruments Guide", meta: "B♭, A, F rules" },
      { href: "/reference/chords-inversions-and-cadences.html", label: "Chords, Inversions & Cadences", meta: "a, b, c & Ic–V–I" },
      { href: "/reference/italian-french-german-terms.html", label: "139 Terms & Signs Dictionary", meta: "Filter by Grade 5" },
    ],
  },
];

export const GRADE_GUIDES: GradeSyllabusGuide[] = GRADE_META.map((meta) => {
  const strandGroups = loadGradeLessons(meta.grade);
  const lessonCount = strandGroups.reduce((sum, g) => sum + g.lessons.length, 0);
  const newTermsCount = GLOSSARY_ENTRIES.filter((e) => e.grade === meta.grade && e.cat !== "note").length;

  return {
    ...meta,
    slug: `grade-${meta.grade}-syllabus`,
    title: `ABRSM Grade ${meta.grade} Music Theory Syllabus Guide`,
    metaTitle: `ABRSM Grade ${meta.grade} Music Theory Syllabus & Topic Checklist | Chromaticly`,
    description: `Complete ABRSM Grade ${meta.grade} Music Theory syllabus guide: ${meta.highlights} Includes ${lessonCount} structured topic breakdowns and ${newTermsCount} new terms & signs.`,
    eyebrow: `Grade ${meta.grade} Syllabus • Cumulative`,
    lessonCount,
    newTermsCount,
    strandGroups,
  };
});
