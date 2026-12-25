export interface GlossaryEntry {
  term: string;
  label: string;
  cat: "note" | "italian" | "french" | "german" | "sign";
  meaning: string;
  grade: 1 | 2 | 3 | 4 | 5;
  group: "note" | "dynamics" | "tempo" | "other" | "sign";
}

export interface ConfusableTermGroup {
  terms: string;
  difference: string;
  grades: string;
}

export const CONFUSABLE_TERM_GROUPS: ConfusableTermGroup[] = [
  {
    "terms": "adagio, lento, largo, larghetto, grave, lent (FR), langsam (DE)",
    "difference": "All indicate slow tempos: adagio/lento/lent/langsam = slow; largo = slow and stately; larghetto = rather slow (slightly quicker than largo); grave = very slow and solemn.",
    "grades": "Grades 1–5"
  },
  {
    "terms": "ritardando (rit.), rallentando (rall.), ritenuto (riten.), retenu (FR)",
    "difference": "Ritardando and rallentando mean gradually getting slower; ritenuto and French retenu mean held back (immediately slower).",
    "grades": "Grades 1–4"
  },
  {
    "terms": "mesto, triste/tristamente, doloroso, con dolore, traurig (DE)",
    "difference": "All describe sadness: triste/traurig = sad; mesto = sad, mournful; doloroso = sorrowful; con dolore = with grief.",
    "grades": "Grades 3–5"
  },
  {
    "terms": "morendo, smorzando (smorz.), perdendosi, a niente",
    "difference": "Grade 5 fading terms: morendo = dying away; smorzando = muffling/damping the tone; perdendosi = losing itself (fading and slowing); a niente = fading to nothing.",
    "grades": "Grade 5"
  },
  {
    "terms": "animato, animé (FR), lebhaft (DE), vivace / vivo",
    "difference": "Animato and French animé = animated/lively; German lebhaft = lively; vivace/vivo = lively, quick.",
    "grades": "Grades 2–5"
  },
  {
    "terms": "moderato, modéré (FR), mässig (DE), comodo / tempo comodo",
    "difference": "Moderato, French modéré, and German mässig all mean at a moderate speed; comodo means at a comfortable speed.",
    "grades": "Grades 1–5"
  },
  {
    "terms": "dolce vs. douce (FR)",
    "difference": "Italian dolce = sweet; French douce = soft, sweet (Grade 4).",
    "grades": "Grades 1 & 4"
  },
  {
    "terms": "cantabile vs. cantando",
    "difference": "Both relate to singing: cantabile (Grade 1) = in a singing style; cantando (Grade 5) = singing.",
    "grades": "Grades 1 & 5"
  },
  {
    "terms": "prima / primo vs. come prima",
    "difference": "Prima/primo (Grade 3) = first; come prima (Grade 4) = as at first (return to the original speed/style).",
    "grades": "Grades 3 & 4"
  },
  {
    "terms": "molto vs. assai",
    "difference": "Both mean very (molto = very, much; assai = very), commonly qualifying tempo words such as allegro assai or molto allegro.",
    "grades": "Grades 2 & 4"
  },
  {
    "terms": "allargando vs. largamente",
    "difference": "Allargando (Grade 2) = broadening (getting slightly slower and fuller); largamente (Grade 5) = broadly.",
    "grades": "Grades 2 & 5"
  },
  {
    "terms": "accelerando (accel.) vs. stringendo",
    "difference": "Both speed up: accelerando (Grade 1) = gradually getting quicker; stringendo (Grade 4) = gradually getting faster (literally pressing forward).",
    "grades": "Grades 1 & 4"
  },
  {
    "terms": "sforzando (sf / sfz) vs. rinforzando (rf / rfz / rinf.)",
    "difference": "Sforzando = forced/accented on a single note or chord; rinforzando = reinforcing with more emphasis across a short phrase or chord.",
    "grades": "Grades 3 & 5"
  }
];

export const GLOSSARY_ENTRIES: GlossaryEntry[] = [
  {
    "term": "Breve",
    "label": "Double whole note",
    "cat": "note",
    "meaning": "8 beats (in 4/4)",
    "grade": 4,
    "group": "note"
  },
  {
    "term": "Semibreve",
    "label": "Whole note",
    "cat": "note",
    "meaning": "4 beats (in 4/4)",
    "grade": 1,
    "group": "note"
  },
  {
    "term": "Minim",
    "label": "Half note",
    "cat": "note",
    "meaning": "2 beats (in 4/4)",
    "grade": 1,
    "group": "note"
  },
  {
    "term": "Crotchet",
    "label": "Quarter note",
    "cat": "note",
    "meaning": "1 beat (in 4/4)",
    "grade": 1,
    "group": "note"
  },
  {
    "term": "Quaver",
    "label": "Eighth note",
    "cat": "note",
    "meaning": "1/2 beat (in 4/4)",
    "grade": 1,
    "group": "note"
  },
  {
    "term": "Semiquaver",
    "label": "Sixteenth note",
    "cat": "note",
    "meaning": "1/4 beat (in 4/4)",
    "grade": 1,
    "group": "note"
  },
  {
    "term": "Demisemiquaver",
    "label": "Thirty-second note",
    "cat": "note",
    "meaning": "1/8 beat (in 4/4)",
    "grade": 3,
    "group": "note"
  },
  {
    "term": "fortissimo (ff)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very loud",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "forte (f)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "loud",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "mezzo forte (mf)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "moderately loud",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "mezzo piano (mp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "moderately quiet",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "piano (p)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "quiet",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "pianissimo (pp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very quiet",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "crescendo (cresc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting louder",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "decrescendo (decresc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quieter",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "diminuendo (dim.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quieter",
    "grade": 1,
    "group": "dynamics"
  },
  {
    "term": "allegro",
    "label": "Italian",
    "cat": "italian",
    "meaning": "quick",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "allegretto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "fairly quick",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "moderato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a moderate speed",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "andante",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a walking pace",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "adagio",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "accelerando (accel.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quicker",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "rallentando (rall.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting slower",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "ritardando (ritard. / rit.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting slower",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "a tempo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in time (resume the original speed)",
    "grade": 1,
    "group": "tempo"
  },
  {
    "term": "cantabile",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in a singing style",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "da capo (D.C.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "repeat from the beginning",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "dolce",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sweet",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "fine",
    "label": "Italian",
    "cat": "italian",
    "meaning": "the end (al fine = up to the end)",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "legato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "smoothly",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "staccato (stacc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "detached",
    "grade": 1,
    "group": "other"
  },
  {
    "term": "crescendo hairpin",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "gradually getting louder",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "diminuendo hairpin",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "gradually getting quieter",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "slur",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "perform smoothly",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "tie",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "hold for the value of both notes",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "staccato dot",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "detached",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "accent",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "accent the note (play with emphasis)",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "pause",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "pause on the note or rest",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "metronome mark",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play at this many beats per minute",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "repeat marks",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "repeat the section between the two signs",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "common time (C)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "four crotchet beats in a bar, as 4/4",
    "grade": 1,
    "group": "sign"
  },
  {
    "term": "fortepiano (fp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "loud, then immediately quiet",
    "grade": 2,
    "group": "dynamics"
  },
  {
    "term": "allargando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "broadening",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "con moto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with movement",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "grave",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very slow, solemn",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "largo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow and stately",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "lento",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "meno mosso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "less movement, slower",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "più mosso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "more movement, quicker",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "presto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "fast",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "ritenuto (riten. / rit.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "held back (immediately slower)",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "vivace / vivo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "lively, quick",
    "grade": 2,
    "group": "tempo"
  },
  {
    "term": "alla marcia",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in the style of a march",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "con / col",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "dal segno (D.S.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "repeat from the sign",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "e / ed",
    "label": "Italian",
    "cat": "italian",
    "meaning": "and",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "espressivo (espress.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "expressive",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "grazioso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "graceful",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "ma",
    "label": "Italian",
    "cat": "italian",
    "meaning": "but",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "meno",
    "label": "Italian",
    "cat": "italian",
    "meaning": "less",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "molto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very, much",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "non troppo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "not too much",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "più",
    "label": "Italian",
    "cat": "italian",
    "meaning": "more",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "poco (a poco)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "little (by little)",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "senza",
    "label": "Italian",
    "cat": "italian",
    "meaning": "without",
    "grade": 2,
    "group": "other"
  },
  {
    "term": "marcato accent",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "a strong accent on the note",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "portato",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "slightly detached, under a slur",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "staccatissimo",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "very short and detached",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "tenuto (ten.)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "held for its full value",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "8va",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "perform an octave higher/lower than written",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "cut common time (¢)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "two minim beats in a bar, as 2/2",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "multi-bar rest",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "rest for this number of whole bars",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "first-time bar",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play this bar the first time only",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "second-time bar",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play this bar on the repeat instead",
    "grade": 2,
    "group": "sign"
  },
  {
    "term": "sforzando / sforzato (sf / sfz)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "forced, accented",
    "grade": 3,
    "group": "dynamics"
  },
  {
    "term": "andantino",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slightly faster (or slower) than andante",
    "grade": 3,
    "group": "tempo"
  },
  {
    "term": "animato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "animated, lively",
    "grade": 3,
    "group": "tempo"
  },
  {
    "term": "prestissimo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as fast as possible",
    "grade": 3,
    "group": "tempo"
  },
  {
    "term": "agitato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "agitated",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "ben",
    "label": "Italian",
    "cat": "italian",
    "meaning": "well",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "con forza",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with force",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "energico",
    "label": "Italian",
    "cat": "italian",
    "meaning": "energetic",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "giocoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "playful, merry",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "leggiero",
    "label": "Italian",
    "cat": "italian",
    "meaning": "light, nimble",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "maestoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "majestic",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "marcato (marc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "emphatic, accented",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "pesante",
    "label": "Italian",
    "cat": "italian",
    "meaning": "heavy",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "prima / primo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "first",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "risoluto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "bold, strong",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "scherzando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "playful, joking",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "semplice",
    "label": "Italian",
    "cat": "italian",
    "meaning": "simple, plain",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "sempre",
    "label": "Italian",
    "cat": "italian",
    "meaning": "always",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "simile (sim.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "continue in the same way",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "sostenuto (sost.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sustained",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "subito (sub.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "suddenly",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "tranquillo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "calm",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "triste / tristamente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sad, sorrowful",
    "grade": 3,
    "group": "other"
  },
  {
    "term": "come prima",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as at first",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "comodo / tempo comodo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a comfortable speed",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "larghetto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "rather slow",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "rubato / tempo rubato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with some freedom of time",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "stringendo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting faster",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "animé",
    "label": "French",
    "cat": "french",
    "meaning": "animated",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "lent",
    "label": "French",
    "cat": "french",
    "meaning": "slow",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "modéré",
    "label": "French",
    "cat": "french",
    "meaning": "at a moderate speed",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "retenu",
    "label": "French",
    "cat": "french",
    "meaning": "held back",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "vite",
    "label": "French",
    "cat": "french",
    "meaning": "quick",
    "grade": 4,
    "group": "tempo"
  },
  {
    "term": "affettuoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with tenderness",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "alla breve",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with a minim beat, two beats in a bar",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "amabile",
    "label": "Italian",
    "cat": "italian",
    "meaning": "pleasant, amiable",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "appassionato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with passion",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "assai",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "con brio",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with vigour",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "deciso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with determination",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "mesto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sad, mournful",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "misterioso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "mysterious",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "ritmico",
    "label": "Italian",
    "cat": "italian",
    "meaning": "rhythmically",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "douce",
    "label": "French",
    "cat": "french",
    "meaning": "soft, sweet",
    "grade": 4,
    "group": "other"
  },
  {
    "term": "a niente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "to nothing",
    "grade": 5,
    "group": "dynamics"
  },
  {
    "term": "morendo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "dying",
    "grade": 5,
    "group": "dynamics"
  },
  {
    "term": "rinforzando (rf / rfz / rinf)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "reinforcing, with more emphasis",
    "grade": 5,
    "group": "dynamics"
  },
  {
    "term": "smorzando (smorz.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "muffling, damping the tone",
    "grade": 5,
    "group": "dynamics"
  },
  {
    "term": "largamente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "broadly",
    "grade": 5,
    "group": "tempo"
  },
  {
    "term": "langsam",
    "label": "German",
    "cat": "german",
    "meaning": "slow",
    "grade": 5,
    "group": "tempo"
  },
  {
    "term": "lebhaft",
    "label": "German",
    "cat": "german",
    "meaning": "lively",
    "grade": 5,
    "group": "tempo"
  },
  {
    "term": "mässig",
    "label": "German",
    "cat": "german",
    "meaning": "at a moderate speed",
    "grade": 5,
    "group": "tempo"
  },
  {
    "term": "schnell",
    "label": "German",
    "cat": "german",
    "meaning": "fast",
    "grade": 5,
    "group": "tempo"
  },
  {
    "term": "ad libitum (ad lib.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at choice, freely",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "attacca",
    "label": "Italian",
    "cat": "italian",
    "meaning": "go straight on without a break",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "cantando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "singing",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "con dolore",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with grief",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "con spirito",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with spirit",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "doloroso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sorrowful",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "perdendosi",
    "label": "Italian",
    "cat": "italian",
    "meaning": "losing itself, fading and slowing",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "quasi",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as if, almost",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "sonoro",
    "label": "Italian",
    "cat": "italian",
    "meaning": "resonant, with a rich tone",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "sotto voce",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in an undertone",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "ruhig",
    "label": "German",
    "cat": "german",
    "meaning": "peaceful",
    "grade": 5,
    "group": "other"
  },
  {
    "term": "traurig",
    "label": "German",
    "cat": "german",
    "meaning": "sad",
    "grade": 5,
    "group": "other"
  }
];
