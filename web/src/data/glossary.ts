export interface GlossaryEntry {
  term: string;
  label: string;
  cat: string;
  meaning: string;
}

export const GLOSSARY_ENTRIES: GlossaryEntry[] = [
  {
    "term": "Breve",
    "label": "Double whole note",
    "cat": "note",
    "meaning": "8 beats (in 4/4)"
  },
  {
    "term": "Semibreve",
    "label": "Whole note",
    "cat": "note",
    "meaning": "4 beats (in 4/4)"
  },
  {
    "term": "Minim",
    "label": "Half note",
    "cat": "note",
    "meaning": "2 beats (in 4/4)"
  },
  {
    "term": "Crotchet",
    "label": "Quarter note",
    "cat": "note",
    "meaning": "1 beat (in 4/4)"
  },
  {
    "term": "Quaver",
    "label": "Eighth note",
    "cat": "note",
    "meaning": "1/2 beat (in 4/4)"
  },
  {
    "term": "Semiquaver",
    "label": "Sixteenth note",
    "cat": "note",
    "meaning": "1/4 beat (in 4/4)"
  },
  {
    "term": "Demisemiquaver",
    "label": "Thirty-second note",
    "cat": "note",
    "meaning": "1/8 beat (in 4/4)"
  },
  {
    "term": "fortissimo (ff)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very loud"
  },
  {
    "term": "forte (f)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "loud"
  },
  {
    "term": "mezzo forte (mf)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "moderately loud"
  },
  {
    "term": "mezzo piano (mp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "moderately quiet"
  },
  {
    "term": "piano (p)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "quiet"
  },
  {
    "term": "pianissimo (pp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very quiet"
  },
  {
    "term": "crescendo (cresc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting louder"
  },
  {
    "term": "decrescendo (decresc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quieter"
  },
  {
    "term": "diminuendo (dim.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quieter"
  },
  {
    "term": "allegro",
    "label": "Italian",
    "cat": "italian",
    "meaning": "quick"
  },
  {
    "term": "allegretto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "fairly quick"
  },
  {
    "term": "moderato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a moderate speed"
  },
  {
    "term": "andante",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a walking pace"
  },
  {
    "term": "adagio",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow"
  },
  {
    "term": "accelerando (accel.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting quicker"
  },
  {
    "term": "rallentando (rall.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting slower"
  },
  {
    "term": "ritardando (ritard. / rit.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting slower"
  },
  {
    "term": "a tempo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in time (resume the original speed)"
  },
  {
    "term": "cantabile",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in a singing style"
  },
  {
    "term": "da capo (D.C.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "repeat from the beginning"
  },
  {
    "term": "dolce",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sweet"
  },
  {
    "term": "fine",
    "label": "Italian",
    "cat": "italian",
    "meaning": "the end (al fine = up to the end)"
  },
  {
    "term": "legato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "smoothly"
  },
  {
    "term": "staccato (stacc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "detached"
  },
  {
    "term": "crescendo hairpin",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "gradually getting louder"
  },
  {
    "term": "diminuendo hairpin",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "gradually getting quieter"
  },
  {
    "term": "slur",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "perform smoothly"
  },
  {
    "term": "tie",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "hold for the value of both notes"
  },
  {
    "term": "staccato dot",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "detached"
  },
  {
    "term": "accent",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "accent the note (play with emphasis)"
  },
  {
    "term": "pause",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "pause on the note or rest"
  },
  {
    "term": "metronome mark",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play at this many beats per minute"
  },
  {
    "term": "repeat marks",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "repeat the section between the two signs"
  },
  {
    "term": "common time (C)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "four crotchet beats in a bar, as 4/4"
  },
  {
    "term": "fortepiano (fp)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "loud, then immediately quiet"
  },
  {
    "term": "allargando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "broadening"
  },
  {
    "term": "con moto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with movement"
  },
  {
    "term": "grave",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very slow, solemn"
  },
  {
    "term": "largo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow and stately"
  },
  {
    "term": "lento",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow"
  },
  {
    "term": "meno mosso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "less movement, slower"
  },
  {
    "term": "più mosso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "more movement, quicker"
  },
  {
    "term": "presto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "fast"
  },
  {
    "term": "ritenuto (riten. / rit.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "held back (immediately slower)"
  },
  {
    "term": "vivace / vivo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "lively, quick"
  },
  {
    "term": "alla marcia",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in the style of a march"
  },
  {
    "term": "con / col",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with"
  },
  {
    "term": "dal segno (D.S.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "repeat from the sign"
  },
  {
    "term": "e / ed",
    "label": "Italian",
    "cat": "italian",
    "meaning": "and"
  },
  {
    "term": "espressivo (espress.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "expressive"
  },
  {
    "term": "grazioso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "graceful"
  },
  {
    "term": "ma",
    "label": "Italian",
    "cat": "italian",
    "meaning": "but"
  },
  {
    "term": "meno",
    "label": "Italian",
    "cat": "italian",
    "meaning": "less"
  },
  {
    "term": "molto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very, much"
  },
  {
    "term": "non troppo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "not too much"
  },
  {
    "term": "più",
    "label": "Italian",
    "cat": "italian",
    "meaning": "more"
  },
  {
    "term": "poco (a poco)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "little (by little)"
  },
  {
    "term": "senza",
    "label": "Italian",
    "cat": "italian",
    "meaning": "without"
  },
  {
    "term": "marcato accent",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "a strong accent on the note"
  },
  {
    "term": "portato",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "slightly detached, under a slur"
  },
  {
    "term": "staccatissimo",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "very short and detached"
  },
  {
    "term": "tenuto (ten.)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "held for its full value"
  },
  {
    "term": "8va",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "perform an octave higher/lower than written"
  },
  {
    "term": "cut common time (¢)",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "two minim beats in a bar, as 2/2"
  },
  {
    "term": "multi-bar rest",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "rest for this number of whole bars"
  },
  {
    "term": "first-time bar",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play this bar the first time only"
  },
  {
    "term": "second-time bar",
    "label": "Musical Sign",
    "cat": "sign",
    "meaning": "play this bar on the repeat instead"
  },
  {
    "term": "sforzando / sforzato (sf / sfz)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "forced, accented"
  },
  {
    "term": "andantino",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slightly faster (or slower) than andante"
  },
  {
    "term": "animato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "animated, lively"
  },
  {
    "term": "prestissimo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as fast as possible"
  },
  {
    "term": "agitato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "agitated"
  },
  {
    "term": "ben",
    "label": "Italian",
    "cat": "italian",
    "meaning": "well"
  },
  {
    "term": "con forza",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with force"
  },
  {
    "term": "energico",
    "label": "Italian",
    "cat": "italian",
    "meaning": "energetic"
  },
  {
    "term": "giocoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "playful, merry"
  },
  {
    "term": "leggiero",
    "label": "Italian",
    "cat": "italian",
    "meaning": "light, nimble"
  },
  {
    "term": "maestoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "majestic"
  },
  {
    "term": "marcato (marc.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "emphatic, accented"
  },
  {
    "term": "pesante",
    "label": "Italian",
    "cat": "italian",
    "meaning": "heavy"
  },
  {
    "term": "prima / primo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "first"
  },
  {
    "term": "risoluto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "bold, strong"
  },
  {
    "term": "scherzando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "playful, joking"
  },
  {
    "term": "semplice",
    "label": "Italian",
    "cat": "italian",
    "meaning": "simple, plain"
  },
  {
    "term": "sempre",
    "label": "Italian",
    "cat": "italian",
    "meaning": "always"
  },
  {
    "term": "simile (sim.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "continue in the same way"
  },
  {
    "term": "sostenuto (sost.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sustained"
  },
  {
    "term": "subito (sub.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "suddenly"
  },
  {
    "term": "tranquillo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "calm"
  },
  {
    "term": "triste / tristamente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sad, sorrowful"
  },
  {
    "term": "come prima",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as at first"
  },
  {
    "term": "comodo / tempo comodo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a comfortable speed"
  },
  {
    "term": "larghetto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "rather slow"
  },
  {
    "term": "rubato / tempo rubato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with some freedom of time"
  },
  {
    "term": "stringendo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "gradually getting faster"
  },
  {
    "term": "animé",
    "label": "Italian",
    "cat": "italian",
    "meaning": "animated"
  },
  {
    "term": "lent",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow"
  },
  {
    "term": "modéré",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a moderate speed"
  },
  {
    "term": "retenu",
    "label": "Italian",
    "cat": "italian",
    "meaning": "held back"
  },
  {
    "term": "vite",
    "label": "Italian",
    "cat": "italian",
    "meaning": "quick"
  },
  {
    "term": "affettuoso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with tenderness"
  },
  {
    "term": "alla breve",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with a minim beat, two beats in a bar"
  },
  {
    "term": "amabile",
    "label": "Italian",
    "cat": "italian",
    "meaning": "pleasant, amiable"
  },
  {
    "term": "appassionato",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with passion"
  },
  {
    "term": "assai",
    "label": "Italian",
    "cat": "italian",
    "meaning": "very"
  },
  {
    "term": "con brio",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with vigour"
  },
  {
    "term": "deciso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with determination"
  },
  {
    "term": "mesto",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sad, mournful"
  },
  {
    "term": "misterioso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "mysterious"
  },
  {
    "term": "ritmico",
    "label": "Italian",
    "cat": "italian",
    "meaning": "rhythmically"
  },
  {
    "term": "douce",
    "label": "Italian",
    "cat": "italian",
    "meaning": "soft, sweet"
  },
  {
    "term": "a niente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "to nothing"
  },
  {
    "term": "morendo",
    "label": "Italian",
    "cat": "italian",
    "meaning": "dying"
  },
  {
    "term": "rinforzando (rf / rfz / rinf)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "reinforcing, with more emphasis"
  },
  {
    "term": "smorzando (smorz.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "muffling, damping the tone"
  },
  {
    "term": "largamente",
    "label": "Italian",
    "cat": "italian",
    "meaning": "broadly"
  },
  {
    "term": "langsam",
    "label": "Italian",
    "cat": "italian",
    "meaning": "slow"
  },
  {
    "term": "lebhaft",
    "label": "Italian",
    "cat": "italian",
    "meaning": "lively"
  },
  {
    "term": "mässig",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at a moderate speed"
  },
  {
    "term": "schnell",
    "label": "Italian",
    "cat": "italian",
    "meaning": "fast"
  },
  {
    "term": "ad libitum (ad lib.)",
    "label": "Italian",
    "cat": "italian",
    "meaning": "at choice, freely"
  },
  {
    "term": "attacca",
    "label": "Italian",
    "cat": "italian",
    "meaning": "go straight on without a break"
  },
  {
    "term": "cantando",
    "label": "Italian",
    "cat": "italian",
    "meaning": "singing"
  },
  {
    "term": "con dolore",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with grief"
  },
  {
    "term": "con spirito",
    "label": "Italian",
    "cat": "italian",
    "meaning": "with spirit"
  },
  {
    "term": "doloroso",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sorrowful"
  },
  {
    "term": "perdendosi",
    "label": "Italian",
    "cat": "italian",
    "meaning": "losing itself, fading and slowing"
  },
  {
    "term": "quasi",
    "label": "Italian",
    "cat": "italian",
    "meaning": "as if, almost"
  },
  {
    "term": "sonoro",
    "label": "Italian",
    "cat": "italian",
    "meaning": "resonant, with a rich tone"
  },
  {
    "term": "sotto voce",
    "label": "Italian",
    "cat": "italian",
    "meaning": "in an undertone"
  },
  {
    "term": "ruhig",
    "label": "Italian",
    "cat": "italian",
    "meaning": "peaceful"
  },
  {
    "term": "traurig",
    "label": "Italian",
    "cat": "italian",
    "meaning": "sad"
  }
];
