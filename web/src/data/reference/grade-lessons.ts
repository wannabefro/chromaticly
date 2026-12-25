import type { GradeStrandGroup } from "./types";

export const GRADE_STRAND_GROUPS: Record<number, GradeStrandGroup[]> = {
  "1": [
    {
      "strandKey": "scales_keys",
      "strandLabel": "Keys & Scales",
      "lessons": [
        {
          "title": "Building a major scale",
          "strand": "scales_keys",
          "objectives": [
            "The major scale is built from tones and semitones in a fixed order",
            "Semitones fall between the 3rd and 4th notes, and between the 7th and 8th",
            "Every major key uses the same pattern, which is why they all sound alike"
          ],
          "smartTip": "Two semitones, always in the same places: 3 to 4, and 7 to 8. Everything else is a tone."
        },
        {
          "title": "Naming key signatures",
          "strand": "scales_keys",
          "objectives": [
            "The key signatures for C, G, D and F major",
            "That the key signature applies right through the piece",
            "The order sharps and flats are written in"
          ],
          "smartTip": "One sharp is G major and one flat is F major — the two quickest to name at a glance."
        },
        {
          "title": "Degrees of the scale",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in C, G, D and F"
          ],
          "smartTip": "The keynote is the 1st degree, not the 0th. Count letter names from it, including it."
        },
        {
          "title": "The tonic triad",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of a major key in root position",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "Root position means the keynote is the lowest note"
          ],
          "smartTip": "Stack the 1st, 3rd and 5th degrees. Skip a letter each time, starting on the keynote."
        }
      ]
    },
    {
      "strandKey": "rhythm",
      "strandLabel": "Rhythm & Time Signatures",
      "lessons": [
        {
          "title": "Note values and rhythm sums",
          "strand": "rhythm",
          "objectives": [
            "How many crotchet beats each note lasts",
            "What the two numbers of a time signature mean",
            "How note values add up to fill one bar, between two bar-lines",
            "How a dot adds half a note's value again"
          ],
          "smartTip": "Read a time signature downwards, never as a fraction: top says how many, bottom says which note. 3/4 is three crotchets, not three quarters of anything."
        },
        {
          "title": "Rests",
          "strand": "rhythm",
          "objectives": [
            "Every note value has a matching rest — a silence that lasts exactly as long as the note",
            "A rest fills time in a bar just like a note, so a bar's notes and rests together add up to the full bar",
            "A whole silent bar is written as a semibreve rest, whatever the time signature"
          ],
          "smartTip": "Count the beats already used, take that from the bar, and the rest you need is the silence of whatever is left."
        },
        {
          "title": "Ties and dots",
          "strand": "rhythm",
          "objectives": [
            "A tie joins two notes into one sound, and their values add",
            "A dot adds half the value again to the note or rest it follows",
            "Work out both in beats, counted against the time signature"
          ],
          "smartTip": "A dot adds half, never double. Halve the note it follows, then add that on."
        },
        {
          "title": "Grouping notes, and where the bar-lines go",
          "strand": "rhythm",
          "objectives": [
            "Beams join notes shorter than a crotchet into one beat",
            "A new beat always starts a new beam",
            "The same notes beamed differently show a different beat",
            "Add the bar-lines to a rhythm that has none, counting beats from the start"
          ],
          "smartTip": "Beam within a beat, break between beats. Count the beat first, then draw the beams."
        }
      ]
    },
    {
      "strandKey": "pitch",
      "strandLabel": "Pitch, Clefs & Transposition",
      "lessons": [
        {
          "title": "Reading notes on the treble stave",
          "strand": "pitch",
          "objectives": [
            "The notes on the treble lines — E, G, B, D, F",
            "The notes in the treble spaces — F, A, C, E",
            "How the treble clef fixes G on the second line",
            "The three notes just outside the stave — middle C on its ledger line, D below the stave, G above it"
          ],
          "smartTip": "The four spaces spell the word FACE from the bottom up — the quickest notes to recall."
        },
        {
          "title": "Reading notes on the bass stave",
          "strand": "pitch",
          "objectives": [
            "The notes on the bass lines — G, B, D, F, A",
            "The notes in the bass spaces — A, C, E, G",
            "How the bass clef fixes F on the fourth line",
            "The notes just outside the stave — F below it, B above it, and middle C on its ledger line"
          ],
          "smartTip": "The bass clef is the F clef — its two dots hug the F line, top and bottom."
        },
        {
          "title": "Sharps and flats",
          "strand": "pitch",
          "objectives": [
            "What a sharp, a flat and a natural each do",
            "That a sharp raises and a flat lowers a note by a semitone",
            "How an accidental lasts to the end of its bar"
          ],
          "smartTip": "An accidental only lasts to the next bar-line — the bar-line wipes the slate clean."
        }
      ]
    },
    {
      "strandKey": "intervals",
      "strandLabel": "Intervals",
      "lessons": [
        {
          "title": "Naming intervals above the tonic",
          "strand": "intervals",
          "objectives": [
            "How to name an interval by its number",
            "That you count both the lower and upper notes",
            "The intervals from a 2nd up to an octave",
            "At this grade the lower note is always the keynote of the scale"
          ],
          "smartTip": "Count the lower note as ‘one’ — intervals include both ends, not just the gaps between."
        }
      ]
    },
    {
      "strandKey": "terms_signs",
      "strandLabel": "Terms, Signs & Instruments",
      "lessons": [
        {
          "title": "How loud: dynamics",
          "strand": "terms_signs",
          "objectives": [
            "The six volume levels, from pianissimo to fortissimo",
            "That mezzo means \"half\", so it pulls the word it sits with toward the middle",
            "The words and hairpins that ask for a **gradual** change"
          ],
          "smartTip": "Read the letters, not the words: one p or f is quiet or loud, two is very, and an m in front moves it toward the middle."
        },
        {
          "title": "How fast: tempo",
          "strand": "terms_signs",
          "objectives": [
            "The five speed words in order, from adagio to allegro",
            "The words that change the speed rather than set it",
            "How a metronome mark states a speed as a number"
          ],
          "smartTip": "Andante is a walking pace — if you can walk to it, that is roughly the speed."
        },
        {
          "title": "Marks on the page",
          "strand": "terms_signs",
          "objectives": [
            "The marks that change how a note is played — legato, staccato, accent",
            "The difference between a slur and a tie, which look identical",
            "The marks that tell you where to go — repeats, D.C. and Fine"
          ],
          "smartTip": "Slur or tie? Look at the two noteheads. Same pitch is a tie and you play one note; different pitches is a slur and you play them all, smoothly."
        }
      ]
    },
    {
      "strandKey": "context",
      "strandLabel": "Music in Context",
      "lessons": [
        {
          "title": "Music in context — reading a passage",
          "strand": "context",
          "objectives": [
            "How to read a whole passage bar by bar",
            "How to find the highest and lowest notes in a melody",
            "How to compare note lengths across bars"
          ],
          "smartTip": "Highest and lowest mean the position on the stave, not how loud a note is."
        }
      ]
    }
  ],
  "2": [
    {
      "strandKey": "scales_keys",
      "strandLabel": "Keys & Scales",
      "lessons": [
        {
          "title": "New key signatures",
          "strand": "scales_keys",
          "objectives": [
            "Name a major key by counting the sharps or flats in its signature",
            "A major has three sharps; B♭ major has two flats and E♭ major three",
            "Sharps and flats each arrive in a fixed order, so the count alone names the key"
          ],
          "smartTip": "Count them: three sharps is A major; two flats is B♭ major, three flats is E♭ major."
        },
        {
          "title": "Major scales with sharps and flats",
          "strand": "scales_keys",
          "objectives": [
            "Build A, B♭ and E♭ major from the same tone-and-semitone pattern",
            "The key signature holds exactly the accidentals the pattern needs — no more",
            "Semitones still fall between the 3rd and 4th notes and between the 7th and 8th"
          ],
          "smartTip": "Work the letters up from the keynote first, then ask what each one needs to keep the pattern. The key signature is the answer, not the question."
        },
        {
          "title": "Relative minor keys",
          "strand": "scales_keys",
          "objectives": [
            "The three relative pairs: A minor with C major, E minor with G major, D minor with F major",
            "A key and its relative minor or major always share the same key signature",
            "How to count a minor 3rd down from a major tonic to find its relative minor",
            "The key signature fits both keys of a pair — where the music settles is what tells them apart"
          ],
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic and you'll land on the relative minor, two letter-names lower: C down to A, G down to E, F down to D."
        },
        {
          "title": "The harmonic minor scale",
          "strand": "scales_keys",
          "objectives": [
            "Harmonic minor is the natural minor with the 7th note raised",
            "Where the scale's semitones fall — three of them, plus the augmented 2nd between the 6th and 7th notes",
            "The raised 7ths for A, E and D minor: G♯, D♯ and C♯"
          ],
          "smartTip": "The 7th is raised with an accidental, written note by note — it is never written in the key signature."
        },
        {
          "title": "Degrees in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in A, B♭ and E♭"
          ],
          "smartTip": "Read the key signature, find the keynote, then count letter names up from it."
        },
        {
          "title": "Tonic triads in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of a major key in root position",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "Root position means the keynote is the lowest note"
          ],
          "smartTip": "Keynote, skip, skip. The key signature supplies the accidentals; you supply the letters."
        }
      ]
    },
    {
      "strandKey": "rhythm",
      "strandLabel": "Rhythm & Time Signatures",
      "lessons": [
        {
          "title": "Minim beats, and 3/8",
          "strand": "rhythm",
          "objectives": [
            "Read a time signature whose beat is a minim, not a crotchet",
            "The top number counts beats; the bottom number says which note is the beat",
            "3/8 counts three quaver beats, and at speed the whole bar can be felt as one"
          ],
          "smartTip": "Read the bottom number first. It tells you what to count; the top number tells you how many."
        },
        {
          "title": "Triplets",
          "strand": "rhythm",
          "objectives": [
            "A triplet plays three notes in the time of two of the same value",
            "Three triplet notes last as long as two ordinary notes of the same value",
            "A rest inside the group still takes up one of its three places"
          ],
          "smartTip": "Count the beat, not the notes. Three triplet quavers take exactly as long as two ordinary ones."
        },
        {
          "title": "Grouping in the new time signatures",
          "strand": "rhythm",
          "objectives": [
            "The beat, not the bottom number, decides where beams break",
            "A minim beat holds four quavers under one beam",
            "In 3/8 the quaver is the beat, so semiquavers beam in pairs"
          ],
          "smartTip": "Work out the beat from the bottom number first. Then beam one beat at a time."
        }
      ]
    },
    {
      "strandKey": "pitch",
      "strandLabel": "Pitch, Clefs & Transposition",
      "lessons": [
        {
          "title": "A second ledger line",
          "strand": "pitch",
          "objectives": [
            "Read notes on a first and second ledger line above and below each stave",
            "Count outward in 3rds from a landmark rather than line by line",
            "The new notes: A3 and B3 below the treble, A5, B5 and C6 above it; E2, D2 and C2 below the bass, E4 above it"
          ],
          "smartTip": "Ledger lines keep the pattern going: line, space, line. Count in 3rds from a note you know."
        }
      ]
    },
    {
      "strandKey": "intervals",
      "strandLabel": "Intervals",
      "lessons": [
        {
          "title": "Intervals in the new keys",
          "strand": "intervals",
          "objectives": [
            "An interval above the tonic is counted the same way in every key",
            "Count both notes: tonic to the note itself, inclusive",
            "The key signature changes the sound, not the number"
          ],
          "smartTip": "Count letter names, not lines and spaces, and never leave out the note you started on."
        }
      ]
    },
    {
      "strandKey": "terms_signs",
      "strandLabel": "Terms, Signs & Instruments",
      "lessons": [
        {
          "title": "More words for speed",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 2 tempo words and the words that change a speed",
            "Largo, lento and grave are three shades of slow; presto and vivace two of fast",
            "Allargando broadens gradually; ritenuto holds back at once"
          ],
          "smartTip": "Più mosso and meno mosso adjust a speed you already have. Neither sets one on its own."
        },
        {
          "title": "Words that colour a passage",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 2 words for character, degree and joining",
            "Poco, molto, meno, più and non troppo almost never stand alone",
            "fp is one instruction, not two: loud, then immediately quiet"
          ],
          "smartTip": "Read the pair, not the word. Meno mosso and più mosso are these same two words doing the job to a speed."
        },
        {
          "title": "Marks and signs on the page",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 2 articulation marks and navigation signs",
            "Tenuto, portato, staccatissimo and marcato each shape how one note is played",
            "Dal segno and the time bars tell you where to go next"
          ],
          "smartTip": "Staccato dot, staccatissimo wedge, tenuto line, marcato wedge — four marks above one notehead, four different lengths and weights."
        }
      ]
    },
    {
      "strandKey": "context",
      "strandLabel": "Music in Context",
      "lessons": [
        {
          "title": "Reading a passage",
          "strand": "context",
          "objectives": [
            "Read a short passage for its highest and lowest notes",
            "Work out the time signature from the passage itself",
            "Find the bar that holds the longest note"
          ],
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time."
        }
      ]
    }
  ],
  "3": [
    {
      "strandKey": "scales_keys",
      "strandLabel": "Keys & Scales",
      "lessons": [
        {
          "title": "Major keys with four sharps or flats",
          "strand": "scales_keys",
          "objectives": [
            "Name a major key with four sharps or four flats",
            "E major has four sharps; A♭ major has four flats",
            "Every major key up to four accidentals is now within reach"
          ],
          "smartTip": "Four sharps is E major; four flats is A♭ major."
        },
        {
          "title": "Building E and A♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build E major and A♭ major, four sharps and four flats",
            "Every letter is used once, in order, whatever accidentals it takes",
            "The semitone positions are the same as in every other major scale"
          ],
          "smartTip": "Letters first, accidentals second. Seven letters, each used once, in order — then make each one fit the pattern."
        },
        {
          "title": "New minor keys",
          "strand": "scales_keys",
          "objectives": [
            "The six new relative pairs: B minor with D major, G minor with B♭ major, F♯ minor with A major, C minor with E♭ major, C♯ minor with E major, F minor with A♭ major",
            "Two new major keys arrive alongside these pairs: E major (4 sharps) and A♭ major (4 flats)",
            "How to count a minor 3rd down from a major tonic to find its relative minor"
          ],
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic and you'll land on the relative minor, two letter-names lower: D down to B, B♭ down to G, A down to F♯, E♭ down to C, E down to C♯, A♭ down to F."
        },
        {
          "title": "Degrees up to four sharps and flats",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in every key up to four accidentals"
          ],
          "smartTip": "The degree number and the interval above the keynote are the same count. Find the keynote and count letters."
        },
        {
          "title": "Tonic triads, major and minor",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of any key set for this grade, major or minor",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "A minor key gives a minor triad, because its 3rd degree is a semitone lower"
          ],
          "smartTip": "Letters first, signature second — in either mode. E-G-B reads as E, G♯, B in E major and B-D-F reads as B, D, F♯ in B minor, without writing a single accidental."
        },
        {
          "title": "Harmonic minor in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Harmonic minor is still the natural (key-signature) minor with the 7th note raised a semitone — now in six more keys",
            "Two of the new raised 7ths spell unusual accidentals: F♯ minor's is E♯ (not F), and C♯ minor's is B♯ (not C)",
            "C minor's raised 7th is B♮ and F minor's is E♮ — raising a flatted degree can land back on a natural"
          ],
          "smartTip": "Always spell the raised 7th on the 7th letter of the scale, never on a different letter — that's why F♯ minor's raised 7th is written E♯, not F natural."
        },
        {
          "title": "The melodic minor scale",
          "strand": "scales_keys",
          "objectives": [
            "Melodic minor is directional: it raises the 6th and 7th notes going up, but reverts to natural minor coming down",
            "The ascending and descending forms genuinely differ — the note you play going up is not always the note you play coming down",
            "Melodic minor applies to every minor key you know so far, not just the six new ones"
          ],
          "smartTip": "Check the direction before you check the notes — a melodic minor scale's ascending and descending forms are genuinely different, not a memory slip."
        }
      ]
    },
    {
      "strandKey": "rhythm",
      "strandLabel": "Rhythm & Time Signatures",
      "lessons": [
        {
          "title": "Compound time — 6/8",
          "strand": "rhythm",
          "objectives": [
            "How to tell a simple time signature from a compound one",
            "Why 6/8 has six quavers but only two beats",
            "The dotted crotchet as the compound beat"
          ],
          "smartTip": "Feel 6/8 as a gentle two, not a fast six — like the swing of \"merri-ly, merri-ly\"."
        },
        {
          "title": "Compound metres — 9/8 and 12/8",
          "strand": "rhythm",
          "objectives": [
            "How 9/8 and 12/8 extend the dotted-crotchet beat to three and four beats a bar",
            "Counting the dotted-crotchet beats in a hidden-signature bar to work out which compound metre it's in"
          ],
          "smartTip": "Count the dotted-crotchet beats, not the quavers — three beats means 9/8, four means 12/8."
        },
        {
          "title": "Smaller and dotted rests",
          "strand": "rhythm",
          "objectives": [
            "The quaver, semiquaver and demisemiquaver rests match the quaver, semiquaver and demisemiquaver notes",
            "Each smaller rest is written with one more hook than the one above it, just as each smaller note gains a tail",
            "A dot after a rest adds half its value, exactly as a dot after a note does",
            "Fill a gap by matching its exact length, counted in crotchets rather than in beats"
          ],
          "smartTip": "Count the hooks: one hook is a quaver rest, two a semiquaver, three a demisemiquaver — the same order as the notes' tails. A dot beside any of them adds half again."
        },
        {
          "title": "Grouping notes and rests in compound time",
          "strand": "rhythm",
          "objectives": [
            "Compound time beams its quavers in threes, one group per dotted beat",
            "6/8 and 3/4 hold the same six quavers and differ only in the beams",
            "The number of beamed groups equals the number of beats",
            "A rest never runs past the end of a dotted beat, and a wholly silent beat is one rest"
          ],
          "smartTip": "Count the beamed groups, not the quavers. Each group is one dotted beat."
        },
        {
          "title": "Anacrusis — starting on an upbeat",
          "strand": "rhythm",
          "objectives": [
            "What an anacrusis (upbeat) is — one or more notes that lead into the first full bar",
            "Why the first partial bar and the final bar normally add up to one complete bar",
            "How to count the beats in the upbeat from the stave"
          ],
          "smartTip": "Count backwards from the first barline to the very first note — however many beats that takes is the length of the upbeat."
        }
      ]
    },
    {
      "strandKey": "pitch",
      "strandLabel": "Pitch, Clefs & Transposition",
      "lessons": [
        {
          "title": "Ledger lines — notes beyond the stave",
          "strand": "pitch",
          "objectives": [
            "How ledger lines extend the stave one line at a time, above and below",
            "Counting outward in 3rds — line to line, space to space — from a landmark note you already know",
            "The newly reachable notes: F3 up to E6 in the treble clef, A1 up to G4 in the bass clef"
          ],
          "smartTip": "Count in 3rds from a landmark you already know, not a step at a time — line to line, or space to space, gets you there in half the counts."
        },
        {
          "title": "Octave transposition — treble to bass and back",
          "strand": "pitch",
          "objectives": [
            "What octave transposition means — the same melody, rewritten a perfect octave away, in the opposite clef",
            "Why every letter name stays exactly the same — only the octave number moves, never the letter",
            "The fixed direction for each clef pair: treble down an octave into the bass clef, bass up an octave into the treble clef"
          ],
          "smartTip": "Keep the letter name and just move it one octave — a G stays a G, never becomes an A or an F, even though it lands on a different line or space on the new stave."
        }
      ]
    },
    {
      "strandKey": "intervals",
      "strandLabel": "Intervals",
      "lessons": [
        {
          "title": "Interval quality — major, minor, perfect",
          "strand": "intervals",
          "objectives": [
            "Every interval above the tonic has both a number (2nd, 3rd... octave) and a quality — perfect, major, or minor",
            "4ths, 5ths and octaves are always perfect; 2nds, 3rds, 6ths and 7ths take a major or minor label",
            "A minor key's 3rd, 6th and 7th above the tonic are a semitone smaller than a major key's; its 2nd is not"
          ],
          "smartTip": "Check the key signature first — above a major tonic every 2nd, 3rd, 6th and 7th is major; above a minor tonic the 3rd, 6th and 7th shrink to minor while the 2nd stays major."
        }
      ]
    },
    {
      "strandKey": "terms_signs",
      "strandLabel": "Terms, Signs & Instruments",
      "lessons": [
        {
          "title": "Words for energy",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 3 words for energy and attitude",
            "A character word says how the music should sound, not how fast it goes",
            "Con forza pairs 'with' to a noun, which is why the 'con' is needed"
          ],
          "smartTip": "Apart from animato, none of these touches the speed. Allegro energico is allegro, played with more bite."
        },
        {
          "title": "Words for weight and mood",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 3 words for weight, touch and mood",
            "These describe how the music should feel, not how fast it goes",
            "Semplice asks for a plain, unaffected manner rather than any of them"
          ],
          "smartTip": "None of these alters the speed. Andante tranquillo is andante, played calmly."
        },
        {
          "title": "Extremes, and words that qualify",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 3 tempo extremes and the words that qualify another word",
            "-issimo pushes a word to its extreme",
            "Sempre, ben and subito never stand alone"
          ],
          "smartTip": "Sempre, ben and subito attach to the word beside them. Read the pair."
        }
      ]
    },
    {
      "strandKey": "context",
      "strandLabel": "Music in Context",
      "lessons": [
        {
          "title": "Reading a passage — Grade 3",
          "strand": "context",
          "objectives": [
            "Read a passage that uses the wider Grade 3 range",
            "Identify the metre when it may be compound",
            "Answer several different questions about one passage"
          ],
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time."
        }
      ]
    }
  ],
  "4": [
    {
      "strandKey": "scales_keys",
      "strandLabel": "Keys & Scales",
      "lessons": [
        {
          "title": "New keys",
          "strand": "scales_keys",
          "objectives": [
            "Two new relative pairs: B major with G♯ minor, and D♭ major with B♭ minor",
            "B major has five sharps (F♯, C♯, G♯, D♯, A♯); D♭ major has five flats (B♭, E♭, A♭, D♭, G♭)",
            "G♯ minor completes the sharp minor keys and B♭ minor the flat minor keys at this grade"
          ],
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic to find the relative minor: B down to G♯, D♭ down to B♭."
        },
        {
          "title": "Five sharps, five flats",
          "strand": "scales_keys",
          "objectives": [
            "Name a major key by counting the sharps or flats in its signature",
            "B major has five sharps; D♭ major has five flats",
            "Five is one more than the four you met at Grade 3 — the count is the whole difference"
          ],
          "smartTip": "Count first, then decide: five sharps is B major, four is E major; five flats is D♭ major, four is A♭ major."
        },
        {
          "title": "Building B and D♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build B major and D♭ major, five sharps and five flats",
            "Five of the seven letters carry an accidental, and two do not",
            "Naming which two are unaltered is faster than checking all seven"
          ],
          "smartTip": "Name the two unaltered letters first: B and E in B major, F and C in D♭ major. Everything else takes the accidental."
        },
        {
          "title": "Harmonic and melodic minor in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "The harmonic and melodic minor rules you know now apply to G♯ minor and B♭ minor",
            "G♯ harmonic minor's raised 7th is F𝄪 (F double-sharp) — the first double-sharp in the course",
            "B♭ harmonic minor's raised 7th is A♮ — raising a flatted 7th can land back on a natural"
          ],
          "smartTip": "Always raise on the same letter. G♯ minor's 7th letter is F, so its raised 7th must stay an F — an F♯ raised a semitone is F double-sharp, not G."
        },
        {
          "title": "The chromatic scale",
          "strand": "scales_keys",
          "objectives": [
            "A chromatic scale moves entirely in semitones, using every pitch between its tonic and the octave",
            "That is twelve semitone steps — thirteen notes counting both the tonic and its octave",
            "The usual ascending spelling uses sharps: a sharpened letter fills each whole-tone gap, and none is added where letters are already a semitone apart (E–F, B–C)"
          ],
          "smartTip": "Going up, reach for sharps first. Every whole-tone gap gets a sharpened note wedged in; the two natural semitones, E–F and B–C, are left alone."
        },
        {
          "title": "Technical names of scale degrees",
          "strand": "scales_keys",
          "objectives": [
            "Every degree of a scale has a technical name, not just a number",
            "In order: tonic (1st), supertonic (2nd), mediant (3rd), subdominant (4th), dominant (5th), submediant (6th), leading note (7th)",
            "The tonic and dominant are the two strongest degrees; the leading note sits a semitone below the tonic and pulls up to it"
          ],
          "smartTip": "Anchor on tonic (1) and dominant (5). Subdominant is the 4th — think of it as the dominant measured a 5th *below* the tonic instead of above."
        }
      ]
    },
    {
      "strandKey": "rhythm",
      "strandLabel": "Rhythm & Time Signatures",
      "lessons": [
        {
          "title": "The breve",
          "strand": "rhythm",
          "objectives": [
            "The breve is the longest note value at this grade — worth two semibreves, or eight crotchet beats",
            "It is drawn as an open notehead with a short vertical line on each side (or a square notehead)",
            "You meet it in broad, slow passages; it is rare but worth recognising"
          ],
          "smartTip": "A breve is two semibreves joined — eight crotchet beats in all, twice the length of a semibreve."
        },
        {
          "title": "The breve rest",
          "strand": "rhythm",
          "objectives": [
            "The breve rest is the longest rest — a silence lasting eight beats, as long as the breve note",
            "It is drawn as a solid block filling the space between the middle two lines of the stave",
            "A breve rest lasts twice as long as a semibreve rest, just as a breve lasts twice a semibreve"
          ],
          "smartTip": "Two semibreve rests make a breve rest — eight beats of silence. The block fills the middle space; the semibreve rest only hangs beneath a line."
        },
        {
          "title": "Double-dotted notes and rests",
          "strand": "rhythm",
          "objectives": [
            "A first dot adds half the note's value; a second dot adds half again — half of the first dot",
            "A double-dotted note therefore lasts one and three-quarter times its plain value",
            "Example: a double-dotted minim = minim + crotchet + quaver = three and a half crotchet beats",
            "A rest takes both dots the same way, and lasts exactly as long as the note it silences"
          ],
          "smartTip": "First dot = half the note; second dot = half the first dot (a quarter of the note). Add them up: 1 + ½ + ¼ = 1¾ of the plain value — for a rest just as for a note."
        },
        {
          "title": "Duplets",
          "strand": "rhythm",
          "objectives": [
            "A duplet is two notes played in the time of three of the same value",
            "It belongs to compound time, where the beat normally divides into three",
            "A duplet fills one compound beat (a dotted crotchet) with two equal notes instead of three"
          ],
          "smartTip": "A duplet is a triplet turned inside out: two-in-the-time-of-three in compound time, where a triplet is three-in-the-time-of-two in simple time."
        },
        {
          "title": "New time signatures",
          "strand": "rhythm",
          "objectives": [
            "The top number decides the family; the bottom number names the note being counted",
            "6, 9 and 12 on top mean compound time — group the beats in threes",
            "The bottom number never decides simple versus compound: 6/4, 6/8 and 6/16 are all compound duple",
            "The minim can be the beat too: 2/2, 3/2 and 4/2 are simple duple, triple and quadruple"
          ],
          "smartTip": "Top number first: 2/3/4 is simple, 6/9/12 is compound (divide by three for the beat count). The bottom number is only which note is counted — in compound time it takes three of them to make a beat."
        },
        {
          "title": "Grouping in the wider metres",
          "strand": "rhythm",
          "objectives": [
            "The rule never changes: one beamed group per beat",
            "In 2/8 and 4/8 the quaver is the beat, so semiquavers beam in pairs",
            "In the /4 and /16 compound metres the beat is a dotted note, so the group is three of the division"
          ],
          "smartTip": "Find the beat, then beam exactly one beat at a time. The denominator alone never tells you."
        }
      ]
    },
    {
      "strandKey": "pitch",
      "strandLabel": "Pitch, Clefs & Transposition",
      "lessons": [
        {
          "title": "The alto clef",
          "strand": "pitch",
          "objectives": [
            "The alto (C) clef is a third clef, alongside treble and bass",
            "Its middle line is middle C (C4) — everything else is read from there",
            "It is the viola's everyday clef, keeping that instrument's music on the stave"
          ],
          "smartTip": "The two curved arms of the alto clef point straight at the middle line — and that line is middle C. Count every other note from there."
        },
        {
          "title": "The alto clef in a key signature",
          "strand": "pitch",
          "objectives": [
            "Name a note in the alto clef when a key signature is printed",
            "A sharp or flat in the signature alters every note of that letter, in every octave",
            "Find the letter first, then apply the signature — the count from middle C never changes"
          ],
          "smartTip": "Count to the letter, then check the signature. Doing it the other way round is how a note ends up sharp in the wrong octave."
        },
        {
          "title": "Octave transposition to and from the alto clef",
          "strand": "pitch",
          "objectives": [
            "Rewrite a melody an octave higher or lower, moving between clefs so it stays on the stave",
            "Every letter name stays the same — only the octave (and the clef) changes",
            "The clef is chosen to keep the transposed melody on the stave, not to decide its direction"
          ],
          "smartTip": "Same letters, new octave. Read the direction from the question, then pick the clef that keeps the result on the stave: alto → treble going up, alto → bass going down."
        },
        {
          "title": "The same pitch in different clefs",
          "strand": "pitch",
          "objectives": [
            "One sounding pitch is written at a different line or space in each clef",
            "Middle C sits below the treble stave, above the bass stave, and on the middle line of the alto clef — three positions, one note",
            "To rewrite a note in another clef, keep the pitch exactly and find where it lives on the new stave"
          ],
          "smartTip": "The note does not move — you do. Keep the exact pitch and ask “where does this sound live on the new clef?”"
        },
        {
          "title": "Enharmonic equivalents",
          "strand": "pitch",
          "objectives": [
            "Two notes are enharmonic when they sound the same pitch but are spelled with different letters",
            "Every black key on the keyboard has two common names — one sharp, one flat",
            "F♯ and G♭ are the same sound written two ways; so are C♯/D♭, D♯/E♭, G♯/A♭ and A♯/B♭"
          ],
          "smartTip": "Keep the pitch, change the letter: an enharmonic equivalent always uses the neighbouring letter name — F♯ becomes G♭, never F♭."
        },
        {
          "title": "Double sharps, double flats, and cancelling them",
          "strand": "pitch",
          "objectives": [
            "A double sharp (𝄪) raises a note by two semitones — a whole tone above the natural",
            "A double flat (𝄫) lowers a note by two semitones — a whole tone below the natural",
            "Name one by its letter plus “double sharp” or “double flat”: F𝄪 is “F double sharp”, not G",
            "A natural cancels a double sharp or a double flat outright; a single sharp or flat cancels only half of it"
          ],
          "smartTip": "Keep the letter name and add the words: a double sharp on F is still an F — “F double sharp” — even though it sounds like G."
        }
      ]
    },
    {
      "strandKey": "intervals",
      "strandLabel": "Intervals",
      "lessons": [
        {
          "title": "Augmented and diminished intervals",
          "strand": "intervals",
          "objectives": [
            "Name the interval between **any** two notes now, not only above the tonic",
            "A perfect or major interval made a semitone wider is augmented; a perfect or minor interval made a semitone narrower is diminished",
            "The augmented 4th (e.g. F up to B) and diminished 5th (B up to F) are the classic examples — both span six semitones",
            "Read the key signature before you count: it may sharpen or flatten one of the two notes and change the quality"
          ],
          "smartTip": "Key signature first, then number (count letter names), then quality (count semitones). Bigger than perfect or major is augmented; smaller than perfect or minor is diminished."
        }
      ]
    },
    {
      "strandKey": "chords",
      "strandLabel": "Chords & Cadences",
      "lessons": [
        {
          "title": "Primary triads: I, IV and V",
          "strand": "chords",
          "objectives": [
            "The three primary triads — I, IV and V — are built on the 1st, 4th and 5th degrees of a major scale",
            "In a major key all three are major triads: a root, the note a 3rd above it, and the note a 5th above",
            "Every chord here is in root position, so its lowest note is its root: tonic → I, subdominant → IV, dominant → V"
          ],
          "smartTip": "Read the key signature, then look at the chord's lowest note — in root position that is the root. If it is the key's 1st degree the chord is I, the 4th degree IV, the 5th degree V."
        },
        {
          "title": "Primary chords in a minor key",
          "strand": "chords",
          "objectives": [
            "I, IV and V are built on the same three degrees in a minor key",
            "I and IV come out minor; V comes out major, because of the raised 7th",
            "The sharp or natural that raises the 7th is written on the note, never in the key signature"
          ],
          "smartTip": "Check the middle note of V. If it carries an accidental the key signature did not give it, that is the raised 7th, and the chord is major."
        }
      ]
    },
    {
      "strandKey": "terms_signs",
      "strandLabel": "Terms, Signs & Instruments",
      "lessons": [
        {
          "title": "Ornaments",
          "strand": "terms_signs",
          "objectives": [
            "Ornaments are small signs that decorate a note with extra, quicker notes",
            "Six to recognise: trill, turn, upper mordent, lower mordent, acciaccatura, appoggiatura",
            "A trill shakes rapidly with the note above; a mordent flicks once; a turn curls around the note; grace notes (acciaccatura, appoggiatura) are tiny notes printed before the main one"
          ],
          "smartTip": "A mordent flicks once (up = upper, down = lower); a turn curls both ways around the note; a trill shakes on and on. The two grace notes sit before the main note — the slashed acciaccatura is the quicker."
        },
        {
          "title": "The four orchestral families",
          "strand": "terms_signs",
          "objectives": [
            "The orchestra is grouped into four families: strings, woodwind, brass, and percussion",
            "What puts an instrument in its family is how it makes its sound, not where it sits",
            "Every instrument named here belongs to one of the four, and you can place any of them"
          ],
          "smartTip": "Four families, four ways of starting a sound: bowed or plucked, blown, buzzed through the lips, struck."
        },
        {
          "title": "The clefs instruments read, and how to play",
          "strand": "terms_signs",
          "objectives": [
            "Instruments read the clef that fits their range — the viola reads the alto clef you just learned",
            "Playing directions tell the player how to sound a note, not how fast to go",
            "Arco and pizzicato are a pair, and so are con sordino and senza sordino"
          ],
          "smartTip": "Arco cancels pizzicato and senza sordino cancels con sordino. Each direction has an undo."
        },
        {
          "title": "Italian words for character",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 4 Italian words for mood and attitude",
            "A character word never changes the tempo",
            "Con brio pairs 'with' to a noun, the same way con forza does"
          ],
          "smartTip": "If a word names a feeling, it is not the tempo. Find the tempo word separately."
        },
        {
          "title": "Italian words for speed and time",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 4 Italian words that set or change a speed",
            "Stringendo drives forward; rubato bends the time without changing it",
            "Alla breve sets the beat, not the speed"
          ],
          "smartTip": "The -etto ending softens a word. Larghetto is less slow than largo."
        },
        {
          "title": "French words in the score",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the six French words the syllabus sets at this grade",
            "Lent is slow, vite is quick, modéré is a moderate speed",
            "Retenu holds the speed back"
          ],
          "smartTip": "Each French word here has an Italian twin you already know. Retenu is ritenuto, douce is dolce, lent is lento."
        }
      ]
    },
    {
      "strandKey": "context",
      "strandLabel": "Music in Context",
      "lessons": [
        {
          "title": "Reading a passage — Grade 4",
          "strand": "context",
          "objectives": [
            "Read a passage drawn from the full Grade 4 vocabulary",
            "Keep the reading order steady when there is more on the page",
            "Answer questions that mix pitch, rhythm and metre"
          ],
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time."
        }
      ]
    }
  ],
  "5": [
    {
      "strandKey": "scales_keys",
      "strandLabel": "Keys & Scales",
      "lessons": [
        {
          "title": "Six sharps, six flats",
          "strand": "scales_keys",
          "objectives": [
            "Name a major key with six sharps or six flats",
            "F# major has six sharps; Gb major has six flats",
            "F# and Gb are the same sounding key written two ways, so the signature is what tells them apart"
          ],
          "smartTip": "Six sharps is F# major; six flats is Gb major. Count them — nothing else in the course has six."
        },
        {
          "title": "Building F♯ and G♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build F♯ major and G♭ major, six sharps and six flats",
            "The two are enharmonic — the same sounds spelled two different ways",
            "G♭ major needs a C♭, which is the note C written a semitone lower"
          ],
          "smartTip": "If a note looks wrong, check the letter rather than the sound. E♯ and C♭ are correct here precisely because F and B are already taken."
        },
        {
          "title": "Their relative minors",
          "strand": "scales_keys",
          "objectives": [
            "Name the relative minor of a six-sharp or six-flat major key",
            "D# minor shares F# major's six sharps; Eb minor shares Gb major's six flats",
            "The relative-minor rule has not changed — count down a minor 3rd from the major tonic"
          ],
          "smartTip": "Down a minor 3rd from the major tonic: F# major to D# minor, Gb major to Eb minor. Same signature, different home note."
        },
        {
          "title": "Harmonic and melodic minor at six accidentals",
          "strand": "scales_keys",
          "objectives": [
            "Build the harmonic and melodic minor scales of D# minor and Eb minor",
            "The raised 7th of D# harmonic minor is C double sharp, not D",
            "A scale uses each letter once, which is what forces the double sharp"
          ],
          "smartTip": "Write the seven letters first, in order, then add accidentals. That is what stops you writing D instead of Cx."
        }
      ]
    },
    {
      "strandKey": "rhythm",
      "strandLabel": "Rhythm & Time Signatures",
      "lessons": [
        {
          "title": "Rewriting between simple and compound time",
          "strand": "rhythm",
          "objectives": [
            "Simple and compound time have the same number of beats — 2/4 and 6/8 are both two-beat (duple) metres",
            "To rewrite from simple into compound, each beat's note values grow by half: a crotchet beat becomes a dotted-crotchet beat, and every note inside gains a dot",
            "To rewrite from compound back into simple, scale every value by two thirds — which takes the dot off a dotted note"
          ],
          "smartTip": "Same pitches, same order — just re-value. Into compound: three halves, which on undotted notes means adding a dot. Back to simple: two thirds. The beats stay lined up."
        },
        {
          "title": "Irregular time signatures",
          "strand": "rhythm",
          "objectives": [
            "Recognise 5/4, 7/4, 5/8 and 7/8 as irregular time signatures",
            "Five or seven equal units split into no equal groups, so the metre is neither simple nor compound",
            "The beaming shows how the bar is grouped — usually 3+2 for five, 3+2+2 for seven"
          ],
          "smartTip": "Count the beats. Five or seven means irregular — then look at the beams to see how they group."
        },
        {
          "title": "Grouping in irregular time",
          "strand": "rhythm",
          "objectives": [
            "An irregular bar has no equal beats, so the beams define the groups",
            "Five groups as 3 + 2 and seven as 3 + 2 + 2, in 5/4 and 7/4 as well as 5/8 and 7/8",
            "Regrouping the same notes changes how the bar is felt"
          ],
          "smartTip": "Read the beams before you play. In an irregular metre they are the only thing that fixes the accents."
        },
        {
          "title": "Irregular divisions: quintuplets and beyond",
          "strand": "rhythm",
          "objectives": [
            "Name a quintuplet, sextuplet and septuplet from the number in the bracket",
            "Each squeezes that many equal notes into the time the bracket replaces",
            "A beat that normally holds four semiquavers holds five, six or seven instead"
          ],
          "smartTip": "The bracket number is how many you play. Here they replace one beat — four semiquavers — so check what the bracket spans first."
        }
      ]
    },
    {
      "strandKey": "pitch",
      "strandLabel": "Pitch, Clefs & Transposition",
      "lessons": [
        {
          "title": "Transposing instruments",
          "strand": "pitch",
          "objectives": [
            "A transposing instrument sounds at a different pitch from the note it reads — a B♭ clarinet, A clarinet and horn in F all **sound lower** than they are written",
            "To make the instrument sound at concert pitch, write its part **higher** than the concert note — up a major 2nd for a B♭ clarinet, a minor 3rd for an A clarinet, a perfect 5th for a horn in F",
            "The written part takes the key signature of its transposed key, so the spelling comes from that key — not accidentals added against the concert key"
          ],
          "smartTip": "Sounds lower → write higher. B♭ clarinet up a major 2nd, A clarinet up a minor 3rd, horn in F up a perfect 5th. Change the key signature to the transposed key and let it spell the notes."
        },
        {
          "title": "The tenor clef",
          "strand": "pitch",
          "objectives": [
            "Read notes in the tenor clef",
            "The tenor clef is a C clef whose middle C sits on the 4th line",
            "It is the alto clef moved up one line, so every note reads a 3rd lower"
          ],
          "smartTip": "Find the 4th line — that is middle C. Count from there, never from the bottom of the stave."
        },
        {
          "title": "Any clef, any key signature",
          "strand": "pitch",
          "objectives": [
            "Name a note in the tenor clef when a key signature is printed",
            "Grade 5 keys reach six sharps and six flats, so almost every letter can be altered",
            "Find the letter first, then apply the signature — the count from the 4th line never changes"
          ],
          "smartTip": "Name the letter before you look at the signature. The signature answers \"sharp, flat or neither\", and nothing else."
        },
        {
          "title": "Transposing between any two clefs",
          "strand": "pitch",
          "objectives": [
            "Rewrite a melody at the octave from any clef into any other",
            "The pitch letters never change — only the clef and the octave do",
            "The question gives the direction; the clef decides only where those notes sit on the stave"
          ],
          "smartTip": "Read the direction from the question first. Then order the clefs by how high they read — bass, tenor, alto, treble — and pick the one that keeps the notes on the stave."
        },
        {
          "title": "SATB: name the voice",
          "strand": "pitch",
          "objectives": [
            "Four-part (SATB) writing splits into Soprano, Alto, Tenor and Bass, written here as a two-stave short score, treble stave above bass",
            "The treble stave carries the two upper voices (Soprano stem up, Alto stem down); the bass stave carries the two lower voices (Tenor stem up, Bass stem down)",
            "Stem direction tells you which voice you are reading even when two voices share a stave — up-stems are the higher voice of the pair, down-stems the lower"
          ],
          "smartTip": "Stave first, then stem: treble stave = Soprano or Alto, bass stave = Tenor or Bass. Stem up = the higher voice of that pair (Soprano, Tenor); stem down = the lower voice (Alto, Bass)."
        }
      ]
    },
    {
      "strandKey": "intervals",
      "strandLabel": "Intervals",
      "lessons": [
        {
          "title": "Intervals wider than an octave",
          "strand": "intervals",
          "objectives": [
            "Name an interval wider than an octave",
            "A compound interval keeps the quality of its simple form and adds 7 to the number",
            "A major 3rd plus an octave is a major 10th, also called a compound major 3rd",
            "The two notes may be any notes in any key set for this grade, so read the signature before you count"
          ],
          "smartTip": "Name it as if it fitted in an octave, then add 7 to the number. Quality stays; only the number grows."
        }
      ]
    },
    {
      "strandKey": "chords",
      "strandLabel": "Chords & Cadences",
      "lessons": [
        {
          "title": "Chord inversions: a, b and c",
          "strand": "chords",
          "objectives": [
            "A triad can be arranged with any of its three notes in the bass — this is its position, or inversion",
            "Root position (a) has the root in the bass; 1st inversion (b) has the 3rd in the bass; 2nd inversion (c) has the 5th in the bass",
            "Name a chord in two steps: work out the triad (I, II, IV or V) by finding its root, then read the bass note to name the position — so a IV chord with its 3rd in the bass is IVb"
          ],
          "smartTip": "The lowest note names the position, not the numeral. Find the root by stacking the notes in 3rds first, then check which member is in the bass: root = a, 3rd = b, 5th = c."
        },
        {
          "title": "Inversions in a minor key",
          "strand": "chords",
          "objectives": [
            "The same four chords — i, ii, iv and V — in any minor key set for the grade",
            "In a minor key ii is a *diminished* triad, not a minor one",
            "V is major in a minor key, because the harmonic form raises the 7th"
          ],
          "smartTip": "i and iv minor, V major, ii diminished. Only ii has two minor 3rds stacked on each other."
        },
        {
          "title": "Cadences: perfect, plagal, imperfect",
          "strand": "chords",
          "objectives": [
            "Name the perfect, plagal and imperfect cadences from the two chords that make them",
            "A cadence is named by where it **ends** and by what comes before it"
          ],
          "smartTip": "Ends on V? Imperfect. Ends on I? Then look at the chord before: V makes it perfect, IV makes it plagal."
        },
        {
          "title": "Choosing the chord at a cadence",
          "strand": "chords",
          "objectives": [
            "Choose a suitable chord at a cadential point in C, G, D or F major",
            "Name the cadence you are asked for first, then work out which chord is missing",
            "The chord **before** the tonic is what separates a perfect cadence from a plagal one"
          ],
          "smartTip": "Write out both chords of the named cadence before you look at the options. Then the missing one is obvious."
        }
      ]
    },
    {
      "strandKey": "terms_signs",
      "strandLabel": "Terms, Signs & Instruments",
      "lessons": [
        {
          "title": "Italian words for manner",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 5 Italian words for manner and tone",
            "Quasi means 'as if' and always qualifies the word beside it",
            "Attacca is an instruction to the player, not a description"
          ],
          "smartTip": "Con dolore and con spirito are both con plus a noun. Learn the noun and the pair follows."
        },
        {
          "title": "Fading, and freedom",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 5 words for fading away",
            "Morendo, smorzando, perdendosi and a niente all fade; each names the fading differently",
            "Rinforzando is a sudden accent, not a gradual change"
          ],
          "smartTip": "Learn each by its own image: morendo dying, smorzando damping, perdendosi losing itself."
        },
        {
          "title": "German words in the score",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the six German words the syllabus sets at this grade",
            "Langsam is slow, schnell is fast, mässig is a moderate speed",
            "Ruhig and traurig name a mood, not a speed"
          ],
          "smartTip": "Four speeds and two moods. Sort a German word into one of those two groups before translating it."
        },
        {
          "title": "Ornaments: written out to sign",
          "strand": "terms_signs",
          "objectives": [
            "An ornament sign is shorthand for a fixed pattern of notes — read the written-out pattern and you can name the sign that stands for it",
            "A mordent is a single quick flick to a neighbour and back; a turn wraps above and below the note; a trill is a longer measured wobble with the note above",
            "A grace note leaning into the main note is an acciaccatura (crushed, very short) or an appoggiatura (on the beat, taking half an undotted main note and two thirds of a dotted one)"
          ],
          "smartTip": "Count the notes and their shape. Three notes flicking to a neighbour = a mordent; five notes winding above **and** below = a turn; a long even wobble = a trill; one small note leaning in = a grace note (slashed = acciaccatura, half-value = appoggiatura)."
        },
        {
          "title": "The instruments that read the tenor clef",
          "strand": "terms_signs",
          "objectives": [
            "The cello, the bassoon and the trombone each read a second clef for their higher passages",
            "That second clef is the tenor clef you learned to read earlier in this grade",
            "A clef change keeps the notes on the stave; it never changes the instrument or the pitch"
          ],
          "smartTip": "Bass clef most of the time, tenor clef when the notes climb. Cello, bassoon and trombone all do it."
        },
        {
          "title": "Voices, and how instruments sound",
          "strand": "terms_signs",
          "objectives": [
            "Six voice types: soprano, mezzo-soprano and contralto; tenor, baritone and bass",
            "Every instrument sets something vibrating, and the family follows from what",
            "A reed can be single or double, which separates clarinet from oboe"
          ],
          "smartTip": "Ask what vibrates. The answer names the mechanism and the family in one go."
        }
      ]
    },
    {
      "strandKey": "context",
      "strandLabel": "Music in Context",
      "lessons": [
        {
          "title": "Reading a passage — Grade 5",
          "strand": "context",
          "objectives": [
            "Read a passage using the full Grade 5 range and vocabulary",
            "Answer general questions about a piece, as the exam paper asks",
            "Work from the page, not from memory of the rules"
          ],
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time."
        }
      ]
    }
  ]
};
