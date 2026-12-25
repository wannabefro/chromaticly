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
          "smartTip": "Two semitones, always in the same places: 3 to 4, and 7 to 8. Everything else is a tone.",
          "conceptTitle": "Tone, tone, semitone",
          "conceptBody": "A major scale is not just eight notes in a row. It is a fixed pattern of steps, and the pattern is what makes it sound major. A tone is two semitones — on a keyboard, a step with a note in between. A semitone is the smallest step there is, with nothing in between. Going up from the keynote, a major scale steps tone, tone, semitone, tone, tone, tone, semitone. That puts a semitone between the 3rd and 4th notes and another between the 7th and 8th, and the other five steps are tones. Because the pattern never changes, every major key sounds the same shape from its own keynote. That is also how the key signature gets decided: the sharps or flats are whatever it takes to make the pattern come out right starting from that note.",
          "didYouKnow": "The 7th note is called the leading note because the semitone below the keynote pulls the ear upward. Take that semitone away and the scale stops sounding finished."
        },
        {
          "title": "Naming key signatures",
          "strand": "scales_keys",
          "objectives": [
            "The key signatures for C, G, D and F major",
            "That the key signature applies right through the piece",
            "The order sharps and flats are written in"
          ],
          "smartTip": "One sharp is G major and one flat is F major — the two quickest to name at a glance.",
          "conceptTitle": "Grade 1 key signatures",
          "conceptBody": "A key signature is the group of sharps or flats printed just after the clef, and it applies to every bar that follows until the music says otherwise — you do not have to keep writing the accidental in. Grade 1 asks for four keys. C major has nothing at all. G major has one sharp, F sharp. D major has two sharps, F sharp and C sharp. F major has one flat, B flat. Count the symbols first, then decide: one sharp is G major, two sharps is D major, one flat is F major, and none is C major.",
          "didYouKnow": "Sharps are always written in the same order — F, C, G, D, A, E, B — each a fifth above the last. Grade 1 never needs more than the first two."
        },
        {
          "title": "Degrees of the scale",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in C, G, D and F"
          ],
          "smartTip": "The keynote is the 1st degree, not the 0th. Count letter names from it, including it.",
          "conceptTitle": "Counting from the keynote",
          "conceptBody": "Every note of a scale has a number. The keynote is the *1st degree*, the note above it the 2nd, and so on up to the 7th. Count letter names, and always start the count on the keynote itself — that is the mistake to avoid, because the keynote is 1, not 0. In C major, C is the 1st degree, D the 2nd, E the 3rd. Change key and the numbers stay put: in G major, G is now the 1st degree and A the 2nd. The number describes a note's **position** in its scale, not its letter, which is why the same note is a different degree in a different key.",
          "didYouKnow": "Numbering degrees instead of naming notes is what lets a tune be described once and played in any key. A folk musician calling a phrase '1-3-5' has said something true in every key at once."
        },
        {
          "title": "The tonic triad",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of a major key in root position",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "Root position means the keynote is the lowest note"
          ],
          "smartTip": "Stack the 1st, 3rd and 5th degrees. Skip a letter each time, starting on the keynote.",
          "conceptTitle": "Three notes that fix the key",
          "conceptBody": "A *triad* is three notes stacked in 3rds. The *tonic triad* is the one built on the 1st degree, the keynote. Take the keynote, skip a letter, take the next, skip again, take the next: in C major that is C, E and G — the 1st, 3rd and 5th degrees. It is called root position when the keynote is at the bottom. Every major key has one, and it is the chord a piece in that key most often begins and ends on, which is why it sounds settled.",
          "didYouKnow": "The tonic triad is why a piece can 'sound like' its key within a bar. Three notes are enough to point at it strongly, which is what a composer relies on when a piece opens with a chord rather than a tune."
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
          "smartTip": "Read a time signature downwards, never as a fraction: top says how many, bottom says which note. 3/4 is three crotchets, not three quarters of anything.",
          "conceptTitle": "How long each note lasts",
          "conceptBody": "Music is divided into bars by thin vertical lines called bar-lines, and each bar holds the same amount of time. The time signature at the start says how much. Read it as two separate numbers, not as a fraction: the top number is how many beats are in each bar, and the bottom number says which note value gets one beat. A 4 on the bottom means the crotchet, so 3/4 is three crotchet beats in every bar. A double bar-line marks the end of a section, and a thin line followed by a thick one marks the end of the piece.\n\nEach note value lasts twice as long as the next one down, so the whole family halves step by step: a semibreve is four crotchet beats, a minim two, a crotchet one, a quaver half a beat and a semiquaver a quarter of one. A dot placed after a note adds **half** of that note again — a dotted minim is two beats plus one, so three. The crotchet is the beat here because Grade 1 counts in crotchets; in other time signatures a different note takes the beat, which is why the values are described as ratios rather than as seconds.",
          "didYouKnow": "‘Semibreve’ means ‘half-short’ — it was one of the shorter notes in use centuries ago, before faster values arrived."
        },
        {
          "title": "Rests",
          "strand": "rhythm",
          "objectives": [
            "Every note value has a matching rest — a silence that lasts exactly as long as the note",
            "A rest fills time in a bar just like a note, so a bar's notes and rests together add up to the full bar",
            "A whole silent bar is written as a semibreve rest, whatever the time signature"
          ],
          "smartTip": "Count the beats already used, take that from the bar, and the rest you need is the silence of whatever is left.",
          "conceptTitle": "Silence has a length too",
          "conceptBody": "A rest is a measured silence, and every note value has a matching rest of the same length: a semibreve rest, a minim rest, a crotchet rest, a quaver rest and a semiquaver rest. Silence is counted, not skipped — the bar still has to add up. To find the rest that completes a bar, do it in three steps. Add up the beats already written. Take that away from the number of beats the time signature asks for. Then choose the rest worth exactly the beats left over.",
          "didYouKnow": "The semibreve rest hangs down from a line, the minim rest sits on top of one — a tiny difference worth a second look, since they are easy to mix up."
        },
        {
          "title": "Ties and dots",
          "strand": "rhythm",
          "objectives": [
            "A tie joins two notes into one sound, and their values add",
            "A dot adds half the value again to the note or rest it follows",
            "Work out both in beats, counted against the time signature"
          ],
          "smartTip": "A dot adds half, never double. Halve the note it follows, then add that on.",
          "conceptTitle": "Two ways to make a note longer",
          "conceptBody": "Not every length has a note of its own, so there are two ways to write a longer one. A tie is a curved line joining two notes of the **same** pitch. You play the first and hold through the second, so a minim tied to a crotchet is one sound lasting three beats. Do not confuse it with a slur, which curves between **different** pitches and means play them smoothly. A dot does a similar job in less space: a dot after a note or a rest adds half of that value again. A dotted minim is two beats plus one, which is three; a dotted crotchet is one beat plus half, which is one and a half. The dot always takes its half from the note it sits beside, so a dotted quaver is worth three semiquavers, not three of anything else. Rests are dotted exactly the same way.",
          "didYouKnow": "The tie exists because a bar line cannot be crossed by a single note. A sound that runs from one bar into the next has to be written as two notes tied together."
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
          "smartTip": "Beam within a beat, break between beats. Count the beat first, then draw the beams.",
          "conceptTitle": "Beams show the beat",
          "conceptBody": "Quavers and shorter notes are joined by a beam instead of being written with separate tails. The beam is not decoration: it tells the reader where each beat begins. In 2/4, 3/4 and 4/4 the beat is a crotchet, so two quavers are beamed together and the next pair starts a fresh beam. Six quavers in 3/4 are written as three joined pairs, never as one long run of six, because a reader has to see three beats. Change the beams and you change what the bar looks like it is in, which is why grouping is part of writing music correctly rather than a matter of taste.\n\nThat is also how you put the bar-lines IN. Work along the rhythm adding up beats, and the moment you reach a full bar, a bar-line goes there — between two notes, never through one. Then start counting again at one. Because the beams already show the beats, you can often see where a bar ends without counting note by note. The double bar at the very end is printed for you.",
          "didYouKnow": "Before beams, everything was written with separate tails. Beaming spread with printed music in the 1500s and made rhythm readable at speed."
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
          "smartTip": "The four spaces spell the word FACE from the bottom up — the quickest notes to recall.",
          "conceptTitle": "Reading the treble stave",
          "conceptBody": "The treble clef curls around the second line up, which fixes that line as G — everything else is counted from there. The five **lines**, bottom to top, spell E, G, B, D, F: Every Good Boy Deserves Football. The four **spaces**, bottom to top, spell F, A, C, E, which is just the word face. Notes step through the alphabet as they climb, line, space, line, space, and after G it starts again at A. To name a note you do not recognise, find the nearest landmark you do know and count up or down from it one step at a time. Three more notes sit just outside the five lines. D hangs in the space below the bottom line, and G sits in the space above the top line. Middle C is lower still, and it needs a short ledger line of its own — the only ledger line Grade 1 asks for.",
          "didYouKnow": "The treble clef is a stylised letter G — its curl loops right around the G line."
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
          "smartTip": "The bass clef is the F clef — its two dots hug the F line, top and bottom.",
          "conceptTitle": "Reading the bass stave",
          "conceptBody": "The bass clef is the F clef: its two dots sit either side of the fourth line up, which fixes that line as F. The five **lines**, bottom to top, spell G, B, D, F, A — Good Boys Deserve Football Always. The four **spaces** spell A, C, E, G — All Cows Eat Grass. The letters climb through the alphabet exactly as they do in the treble, so the method is the same: find a landmark and count. The lines and spaces sit **lower** than the treble ones, which is the point of a second clef — it saves writing ledger lines for every low note. Notes also sit just outside the five lines. F hangs in the space below the bottom line, and B sits in the space above the top line. Above B comes middle C on a short ledger line, and D in the space above that. Middle C is the note the two staves share: it is one ledger line above the bass and one below the treble.",
          "didYouKnow": "Middle C sits just above the bass stave and just below the treble — one note shared between the two clefs."
        },
        {
          "title": "Sharps and flats",
          "strand": "pitch",
          "objectives": [
            "What a sharp, a flat and a natural each do",
            "That a sharp raises and a flat lowers a note by a semitone",
            "How an accidental lasts to the end of its bar"
          ],
          "smartTip": "An accidental only lasts to the next bar-line — the bar-line wipes the slate clean.",
          "conceptTitle": "Sharps, flats and naturals",
          "conceptBody": "An accidental changes a note by a semitone, the smallest step in Western music. A sharp raises the note by a semitone, a flat lowers it by a semitone, and a natural cancels either one and returns the note to its plain letter. The sign is always written **before** the note it changes, even though you say it after — you write the sharp then the F, but you call it F sharp. An accidental lasts for the rest of the bar and applies only to that line or space; the next bar-line clears it. The one exception is a note tied across that bar-line, which keeps the accidental for as long as the tie holds it.",
          "didYouKnow": "On a keyboard a sharp and the flat above it can be the same key — C♯ and D♭ are one black note."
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
          "smartTip": "Count the lower note as ‘one’ — intervals include both ends, not just the gaps between.",
          "conceptTitle": "Counting intervals",
          "conceptBody": "An interval is the distance between two notes, and at Grade 1 it is named by a number alone. Count the **letter names** from the lower note to the upper, and count both ends. C up to G is C, D, E, F, G — five letters, so a 5th. The commonest mistake is counting the gaps instead of the notes, which gives an answer one too small. Two names are special: the same note twice is a unison, and eight letters apart, where the letter comes round again, is an octave. Accidentals do not change the number — only the letters count. At Grade 1 the lower note is always the keynote, so every interval you are asked for is measured up from it. Later grades ask for the distance between any two notes.",
          "didYouKnow": "An octave spans eight notes because the eighth note repeats the first — the letter names come back around."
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
          "smartTip": "Read the letters, not the words: one p or f is quiet or loud, two is very, and an m in front moves it toward the middle.",
          "conceptTitle": "How loud to play",
          "conceptBody": "Dynamics are the words that say how loud. Six of them form one scale, quietest to loudest: pianissimo (pp) very quiet, piano (p) quiet, mezzo piano (mp) moderately quiet, mezzo forte (mf) moderately loud, forte (f) loud, fortissimo (ff) very loud. Only two Italian words are really at work there — piano and forte — and mezzo means \"half\", so it pulls whichever word it sits with back toward the middle. Three more ask for a gradual change rather than a level: crescendo gets gradually louder, while diminuendo and decrescendo both mean gradually quieter. Each also has a hairpin, drawn under the stave: the one that opens to the right is a crescendo, the one that closes is a diminuendo.",
          "didYouKnow": "The instrument is named after the dynamics. A harpsichord plays at one volume however you strike it; the \"pianoforte\" answers the finger, soft or loud."
        },
        {
          "title": "How fast: tempo",
          "strand": "terms_signs",
          "objectives": [
            "The five speed words in order, from adagio to allegro",
            "The words that change the speed rather than set it",
            "How a metronome mark states a speed as a number"
          ],
          "smartTip": "Andante is a walking pace — if you can walk to it, that is roughly the speed.",
          "conceptTitle": "How fast to play",
          "conceptBody": "Tempo is the speed. Five words set it, and they belong in order from slowest to fastest: adagio slow, andante at a walking pace, moderato at a moderate speed, allegretto fairly quick, allegro quick and lively. Three more change a speed already running: accelerando gets gradually faster, while rallentando and ritardando both mean gradually slower. After either of those, a tempo says go back to the original speed. A metronome mark states the speed exactly instead of describing it — a crotchet followed by = 120 means 120 crotchet beats a minute.",
          "didYouKnow": "Allegro literally means \"cheerful\" in Italian rather than \"fast\" — the speed came from the mood, not the other way round."
        },
        {
          "title": "Marks on the page",
          "strand": "terms_signs",
          "objectives": [
            "The marks that change how a note is played — legato, staccato, accent",
            "The difference between a slur and a tie, which look identical",
            "The marks that tell you where to go — repeats, D.C. and Fine"
          ],
          "smartTip": "Slur or tie? Look at the two noteheads. Same pitch is a tie and you play one note; different pitches is a slur and you play them all, smoothly.",
          "conceptTitle": "The marks on the page",
          "conceptBody": "Some marks change how a note sounds. Legato means smoothly, and a slur — a curved line over notes of **different** pitch — asks for exactly that. Staccato means short and detached, written as a dot above or below the notehead. An accent is a small wedge asking for extra emphasis. Cantabile means in a singing style and dolce means sweetly. A tie looks exactly like a slur but joins two notes of the **same** pitch, and it makes one longer note rather than two. A pause holds a note longer than written. Repeat marks send you back to the opening repeat sign, or to the very beginning if there is no opening repeat sign; D.C. (da capo) means go back to the beginning, and Fine marks where to stop. One more sign sets the metre rather than the sound: common time is the C printed where a time signature belongs, and it means four crotchet beats in a bar, the same as 4/4.",
          "didYouKnow": "Fine is Italian for \"end\" and is said FEE-nay — nothing to do with the English word."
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
          "smartTip": "Highest and lowest mean the position on the stave, not how loud a note is.",
          "conceptTitle": "Reading a passage bar by bar",
          "conceptBody": "A passage is read a bar at a time. Bars are numbered from the first full bar, and questions point at one of them: which bar holds the highest note, the lowest note, or the longest note. Work along the stave and compare the bars against each other rather than trying to judge one on its own. Highest and lowest mean position on the stave, not volume — a quiet note high up is still the highest. Longest means the note held for the most beats, which is a question about note **value**, not about pitch.",
          "didYouKnow": "Bar numbers are a fairly modern habit — they spread in the 1800s as scores grew long enough that players needed a way to say where to restart."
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
          "smartTip": "Count them: three sharps is A major; two flats is B♭ major, three flats is E♭ major.",
          "conceptTitle": "Counting the signature",
          "conceptBody": "Grade 1 gave you two sharp keys and one flat key. Three more follow the same rule. A major has three sharps: F♯, C♯ and G♯. B♭ major has two flats, B♭ and E♭; E♭ major has three, adding A♭. The sharps always arrive in the order F♯ C♯ G♯ and the flats as B♭ E♭ A♭, never in a different order and never skipping one, so the count alone names the key. Read the signature left to right, count what you see, and stop. Notice that the second flat, E♭, is also the name of the key that has three of them.",
          "didYouKnow": "Flats are written in the order B, E, A, D, G, C, F — exactly the sharp order (F, C, G, D, A, E, B) reversed."
        },
        {
          "title": "Major scales with sharps and flats",
          "strand": "scales_keys",
          "objectives": [
            "Build A, B♭ and E♭ major from the same tone-and-semitone pattern",
            "The key signature holds exactly the accidentals the pattern needs — no more",
            "Semitones still fall between the 3rd and 4th notes and between the 7th and 8th"
          ],
          "smartTip": "Work the letters up from the keynote first, then ask what each one needs to keep the pattern. The key signature is the answer, not the question.",
          "conceptTitle": "The pattern does not change; the accidentals do",
          "conceptBody": "Grade 1 built C, G, D and F major. The three new keys are built the same way, because the pattern is what makes a scale major: tone, tone, semitone, tone, tone, tone, semitone. What changes is how many accidentals it takes to get that pattern from a new starting note. A major needs three sharps, B♭ major two flats and E♭ major three. Those are not arbitrary — each one is forced. Start on E♭ and step a tone to F, a tone to G, then a semitone: the next letter is A, and only A♭ is a semitone above G. The key signature is simply the list of what the pattern demanded, written once at the front so you do not have to keep writing it.",
          "didYouKnow": "This is why key signatures grow in a fixed order. Each new key a 5th up needs exactly one more sharp, and it is always the next letter in the F, C, G, D order."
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
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic and you'll land on the relative minor, two letter-names lower: C down to A, G down to E, F down to D.",
          "conceptTitle": "Grade 2 relative minor keys",
          "conceptBody": "Every major key has a relative minor that shares its key signature exactly. C major and A minor both have no sharps or flats; G major and E minor both have one sharp, F♯; F major and D minor both have one flat, B♭. To find the relative minor of a major key, count a minor 3rd down from its tonic — three semitones, which is always two letter names lower. C down to A, G down to E, F down to D. The key signature alone cannot tell you which of the two a piece is in, because the pair share it. What tells you is where the music settles. A piece in A minor keeps returning to A and usually ends there, and it will usually show a G♯ the key signature does not account for, because a minor key raises its 7th with an accidental where the music calls for it.",
          "didYouKnow": "A relative major and its natural minor share every note, yet sound completely different — because their home note, the tonic, is different."
        },
        {
          "title": "The harmonic minor scale",
          "strand": "scales_keys",
          "objectives": [
            "Harmonic minor is the natural minor with the 7th note raised",
            "Where the scale's semitones fall — three of them, plus the augmented 2nd between the 6th and 7th notes",
            "The raised 7ths for A, E and D minor: G♯, D♯ and C♯"
          ],
          "smartTip": "The 7th is raised with an accidental, written note by note — it is never written in the key signature.",
          "conceptTitle": "Grade 2 harmonic minor",
          "conceptBody": "Harmonic minor is the natural minor scale — the one the key signature gives you — with a single change: the 7th note is raised a semitone. A minor's raised 7th is G♯, E minor's is D♯, and D minor's is C♯. That one accidental changes the shape of the scale. Semitones now fall between the 2nd and 3rd, between the 5th and 6th, and between the 7th and 8th, and a gap of three semitones opens between the 6th and 7th. Three semitones written as a 2nd is called an augmented 2nd, and it is the interval that gives harmonic minor its distinctive sound. It is a name for a feature of this scale rather than something you are asked to work out at this grade — Grade 2 still names intervals by number alone, and interval qualities arrive at Grade 3. The raised 7th is written note by note, never in the key signature, because the key signature spells the natural form of the scale.",
          "didYouKnow": "The augmented-2nd gap between the 6th and 7th notes is what gives harmonic minor its distinctive, almost exotic sound."
        },
        {
          "title": "Degrees in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in A, B♭ and E♭"
          ],
          "smartTip": "Read the key signature, find the keynote, then count letter names up from it.",
          "conceptTitle": "Counting from the keynote",
          "conceptBody": "The rule you learned at Grade 1 does not change with the key. The keynote is the 1st degree and the numbers count up the letter names from it. What changes is which notes those numbers land on. In B♭ major the 1st degree is B♭, the 2nd is C, the 3rd is D. In A major the 1st is A and the 3rd is C♯. Read the key signature first, decide the keynote, then count. Minor keys number the same way from their own keynote.",
          "didYouKnow": "This is why a singer can be told 'you are flat on the 3rd' without anyone naming a note. The degree number is the same instruction in every key."
        },
        {
          "title": "Tonic triads in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of a major key in root position",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "Root position means the keynote is the lowest note"
          ],
          "smartTip": "Keynote, skip, skip. The key signature supplies the accidentals; you supply the letters.",
          "conceptTitle": "Three notes that fix the key",
          "conceptBody": "The tonic triad is still the 1st, 3rd and 5th degrees of the scale stacked on top of each other, whatever the key. In B♭ major that gives B♭, D and F; in E♭ major, E♭, G and B♭; in A major, A, C♯ and E. Build it by letter name first — the keynote, then skip a letter, then skip another — and let the key signature supply every sharp or flat. That is why you rarely need to write an accidental in a tonic triad. Root position means the keynote is the lowest of the three, which is how the triad is always written at this grade. A minor key builds its tonic triad the same way from its own keynote, using the notes of the natural minor scale.",
          "didYouKnow": "Because the pattern is always 1-3-5, a player can find the tonic triad of an unfamiliar key without knowing a single one of its notes by name."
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
          "smartTip": "Read the bottom number first. It tells you what to count; the top number tells you how many.",
          "conceptTitle": "The bottom number chooses the beat",
          "conceptBody": "Every signature so far had a 4 underneath, so the beat was a crotchet. The bottom number is what picks the beat, and 2 means a minim. So 3/2 is three minim beats in a bar, counted exactly like 3/4 but written in longer notes. 4/2 is four. The music does not go slower — the note values are simply larger, which is why 2/2 is often written as a C with a line through it and called cut time. 8 underneath means the beat is a quaver: 3/8 holds three quaver beats, and only at speed is the whole bar felt as one.",
          "didYouKnow": "The C used for 4/4 is not an abbreviation of 'common'. It is a broken circle: medieval scribes drew a full circle for triple time, which they thought perfect, and a broken one for duple."
        },
        {
          "title": "Triplets",
          "strand": "rhythm",
          "objectives": [
            "A triplet plays three notes in the time of two of the same value",
            "Three triplet notes last as long as two ordinary notes of the same value",
            "A rest inside the group still takes up one of its three places"
          ],
          "smartTip": "Count the beat, not the notes. Three triplet quavers take exactly as long as two ordinary ones.",
          "conceptTitle": "Three in the time of two",
          "conceptBody": "A beat normally splits in two. A triplet splits it in three instead, and the small 3 above the group is what tells you. The three notes together last as long as two ordinary notes of the same value, so three quavers under a triplet bracket fill the crotchet that would otherwise hold two quavers. Whatever the note value, the rule is the same: three in the time of two. In 2/4, 3/4 and 4/4 that group is exactly one crotchet beat; in 2/2 the beat is a minim, so the same group fills half of it. A triplet can also contain a rest. The bracket still covers three places, but one of them is silent, so only two notes sound.",
          "didYouKnow": "Playing a triplet against a duplet in the other hand is called a cross-rhythm. Brahms wrote whole movements on it, and pianists still count them out loud."
        },
        {
          "title": "Grouping in the new time signatures",
          "strand": "rhythm",
          "objectives": [
            "The beat, not the bottom number, decides where beams break",
            "A minim beat holds four quavers under one beam",
            "In 3/8 the quaver is the beat, so semiquavers beam in pairs"
          ],
          "smartTip": "Work out the beat from the bottom number first. Then beam one beat at a time.",
          "conceptTitle": "The beat decides the beams",
          "conceptBody": "Grouping follows the beat, and the new time signatures move the beat. In 2/2 and 3/2 the beat is a minim, so four quavers fit inside one beat and are beamed as one group; writing them as two pairs would show a crotchet beat that is not there. In 3/8 the beat moves the other way: the quaver is the beat, so quavers are beamed in threes across the bar and semiquavers beam in pairs, two to each quaver beat. The notes on the page can be identical in two metres. The time signature names the beat, and the beams are what make it visible bar by bar.",
          "didYouKnow": "Copyists call a wrongly beamed bar a \"false grouping\". It is the fastest way to make a simple rhythm unreadable at sight."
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
          "smartTip": "Ledger lines keep the pattern going: line, space, line. Count in 3rds from a note you know.",
          "conceptTitle": "One more line out",
          "conceptBody": "Grade 1 allowed a single ledger line — middle C below the treble stave, middle C above the bass. Grade 2 allows a second, and opens the first ledger line at the other end of each stave too. The reliable way to read them is to count outward in 3rds from a landmark you already know, because a ledger line and the space beyond it alternate exactly as they do on the stave.\n\nAbove the treble stave the top line is F5. G5 sits in the space above it, then comes the first ledger line, A5, then the space B5, then the second ledger line, C6. Below the treble stave, middle C is the first ledger line; B3 is the space under it and A3 is the second ledger line.\n\nThe bass stave works the same way. Its bottom line is G2, F2 is the space below, and then come the first ledger line E2, the space D2, and the second ledger line C2. Above the bass stave, middle C is again the first ledger line, D4 the space above it, and E4 the second ledger line.",
          "didYouKnow": "Before ledger lines were invented, a scribe who ran out of stave simply drew another line onto the stave itself, making it six or seven lines deep. Ledger lines were the tidier answer, and they arrived around 1500."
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
          "smartTip": "Count letter names, not lines and spaces, and never leave out the note you started on.",
          "conceptTitle": "The same count, six new keys",
          "conceptBody": "Counting an interval above the tonic does not change when the key does. Start on the tonic, count the letter names up to the higher note, and count both ends: tonic to the next letter is a 2nd, and tonic to the same letter an octave higher is an 8th. Grade 2 adds A, B flat and E flat major, and A, E and D minor, so the tonic is now often a note carrying a sharp or a flat from the key signature. That accidental belongs to the key and does not add or remove a letter, so the number is unaffected. In a minor key the count works identically.",
          "didYouKnow": "The word interval comes from the Latin for \"between the walls\". Medieval theorists thought of pitches as fixed posts with space between them."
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
          "smartTip": "Più mosso and meno mosso adjust a speed you already have. Neither sets one on its own.",
          "conceptTitle": "Filling in the speeds",
          "conceptBody": "Grade 1 gave you a ladder from adagio to allegro. Grade 2 fills in the rungs at both ends. *Largo* is slow and stately, *lento* simply slow, and *grave* slower and heavier still; at the other end *presto* is fast and *vivace* (or *vivo*) is lively. The rest change a speed rather than set one. *Con moto* asks for movement, *meno mosso* is less movement and *più mosso* is more. Two pull the speed back in different ways: *allargando* broadens gradually, while *ritenuto* holds back at once. That last pair is the one to keep apart, because only one of them is gradual.",
          "didYouKnow": "Ritenuto and rallentando are often confused even by players. Rallentando slows gradually; ritenuto drops the speed immediately, like a handbrake rather than a gentle brake."
        },
        {
          "title": "Words that colour a passage",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 2 words for character, degree and joining",
            "Poco, molto, meno, più and non troppo almost never stand alone",
            "fp is one instruction, not two: loud, then immediately quiet"
          ],
          "smartTip": "Read the pair, not the word. Meno mosso and più mosso are these same two words doing the job to a speed.",
          "conceptTitle": "How much, and in what mood",
          "conceptBody": "Three kinds of word here. The first names a character: *espressivo* expressive, *grazioso* graceful, *alla marcia* in the style of a march. The second says **how much** of something else — *poco* a little, *poco a poco* little by little, *molto* very, *meno* less, *più* more, *non troppo* not too much. None of those appears alone; each attaches to another word and adjusts it, so allegro non troppo is fast but not too fast. The small joining words work the same way: *con* (or *col*) is with, *e* (or *ed*) is and, *ma* is but, *senza* is without, so allegro ma non troppo reads straight across. One dynamic joins them: *fortepiano* (fp) is loud, then immediately quiet, on the note it marks.",
          "didYouKnow": "Non troppo exists because players kept overdoing it. Allegro non troppo is a composer saying 'yes, fast — but I have heard what you do with allegro, and not that fast.'"
        },
        {
          "title": "Marks and signs on the page",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 2 articulation marks and navigation signs",
            "Tenuto, portato, staccatissimo and marcato each shape how one note is played",
            "Dal segno and the time bars tell you where to go next"
          ],
          "smartTip": "Staccato dot, staccatissimo wedge, tenuto line, marcato wedge — four marks above one notehead, four different lengths and weights.",
          "conceptTitle": "Shaping a note, and finding your way",
          "conceptBody": "These do two jobs. Four shape how a note is played: *tenuto* holds it for its full value, the *marcato* wedge gives it a strong accent, *staccatissimo* makes it very short, and *portato* — dots under a slur — detaches it only slightly. The rest are directions. *Dal segno* (D.S.) sends you back to the sign, and a *first-time bar* and *second-time bar* tell you which ending to take on a repeat. *8va* moves a passage an octave from where it is written. A *multi-bar rest* counts whole bars of silence in one symbol, and *cut common time* (¢) means two minim beats in a bar, the same as 2/2.",
          "didYouKnow": "Writing 8va above a passage saves a copyist from drawing a stack of ledger lines on every note. It survived into print because it is genuinely easier to read."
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
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time.",
          "conceptTitle": "Putting it together",
          "conceptBody": "Everything in Grade 2 has been one fact at a time: a key signature, a triplet, a term. A real piece asks for all of them at once, and asks you to find the answer yourself rather than pointing at it. So a passage is put in front of you and the questions are the ones an examiner asks: which bar holds the highest note, which holds the longest, what time is it in. Nothing here is new. What is new is that nobody tells you which fact to reach for. Read the clef first, then the key signature, then the time signature, and only then look at the notes — the same order every time, so that nothing is missed under pressure.",
          "didYouKnow": "Examiners write the general-observation question last, after the rest of the paper is set, so that it uses only what the paper has already asked about."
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
          "smartTip": "Four sharps is E major; four flats is A♭ major.",
          "conceptTitle": "The fourth accidental",
          "conceptBody": "Grade 2 took the sharp keys as far as A major's three and the flat keys as far as E♭ major's three. One more of each completes the set for this grade. E major has four sharps, adding D♯ after F♯ C♯ G♯. A♭ major has four flats, adding D♭ after B♭ E♭ A♭. Nothing new is happening — the order never varies and no accidental is ever skipped — so the count alone still names the key. Read the signature left to right, count what you see, and stop: four sharps is E major, four flats is A♭ major.",
          "didYouKnow": "The last sharp in a signature is always the seventh note of the key, a semitone below the keynote — so E major's final D♯ sits just under E. Spotting that last sharp names the key without counting."
        },
        {
          "title": "Building E and A♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build E major and A♭ major, four sharps and four flats",
            "Every letter is used once, in order, whatever accidentals it takes",
            "The semitone positions are the same as in every other major scale"
          ],
          "smartTip": "Letters first, accidentals second. Seven letters, each used once, in order — then make each one fit the pattern.",
          "conceptTitle": "Four accidentals, one unchanged pattern",
          "conceptBody": "E major has four sharps and A♭ major four flats, and both are built by the rule you already have. Write the seven letters up from the keynote first — E F G A B C D for E major, A♭ B C D E F G for A♭ major — and only then decide what each letter needs. That order matters more here than it did at Grade 1, because with four accidentals it is easy to reach for a note that sounds right and spell it wrong. A scale steps through every letter exactly once, so E major's third note is a kind of G and can never be an A♭, however similar they sound.",
          "didYouKnow": "E major and A♭ major sit at opposite ends of the key signatures taught here, four sharps against four flats, yet a listener cannot tell which is which from the sound alone. The pattern is identical; only the starting pitch moves."
        },
        {
          "title": "New minor keys",
          "strand": "scales_keys",
          "objectives": [
            "The six new relative pairs: B minor with D major, G minor with B♭ major, F♯ minor with A major, C minor with E♭ major, C♯ minor with E major, F minor with A♭ major",
            "Two new major keys arrive alongside these pairs: E major (4 sharps) and A♭ major (4 flats)",
            "How to count a minor 3rd down from a major tonic to find its relative minor"
          ],
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic and you'll land on the relative minor, two letter-names lower: D down to B, B♭ down to G, A down to F♯, E♭ down to C, E down to C♯, A♭ down to F.",
          "conceptTitle": "Grade 3 minor keys",
          "conceptBody": "Six more minor keys join the syllabus, each sharing a key signature with a major key. B minor pairs with D major, G minor with B♭ major, F♯ minor with A major, C minor with E♭ major, C♯ minor with E major, and F minor with A♭ major. E major and A♭ major are new this grade too — E major has four sharps (F♯, C♯, G♯, D♯), and A♭ major has four flats (B♭, E♭, A♭, D♭). As before, the relative minor's tonic sits a minor 3rd below its major partner's.",
          "didYouKnow": "C♯ minor and F♯ minor are this course's first minor keys with a sharp in their own name — their key signatures still work exactly the same way as any other minor key."
        },
        {
          "title": "Degrees up to four sharps and flats",
          "strand": "scales_keys",
          "objectives": [
            "Name any note of a major scale by its degree number",
            "The keynote is the 1st degree, so the count starts at one, not zero",
            "The rule is the same in every key up to four accidentals"
          ],
          "smartTip": "The degree number and the interval above the keynote are the same count. Find the keynote and count letters.",
          "conceptTitle": "Counting from the keynote",
          "conceptBody": "Nothing new happens to the rule. The keynote is the 1st degree, and the numbers count letter names up from it in whatever key the signature names. With four sharps and flats now in scope the keynote may be E, A♭, F♯ or C♯, and the degrees follow it exactly as they followed C at Grade 1. Grade 3 also asks for intervals above the tonic by number **and** type, and those two ideas fit together: the interval from the 1st degree to the 5th is a 5th, so the degree number and the interval number are the same count.",
          "didYouKnow": "Degrees are the reason a chord chart written in Roman numerals transposes for free. The numbers are positions, so they survive a key change untouched."
        },
        {
          "title": "Tonic triads, major and minor",
          "strand": "scales_keys",
          "objectives": [
            "Build the tonic triad of any key set for this grade, major or minor",
            "The tonic triad is the 1st, 3rd and 5th degrees stacked",
            "A minor key gives a minor triad, because its 3rd degree is a semitone lower"
          ],
          "smartTip": "Letters first, signature second — in either mode. E-G-B reads as E, G♯, B in E major and B-D-F reads as B, D, F♯ in B minor, without writing a single accidental.",
          "conceptTitle": "Three notes that fix the key",
          "conceptBody": "The tonic triad is the 1st, 3rd and 5th degrees, and that holds in E major and A♭ major exactly as it held in C. The signature supplies the accidentals: E major's triad is E, G♯ and B, and every one of those sharps is already in the signature, so nothing is written on the note. Build from the letters, check the signature, and only add an accidental if the key does not already give it to you.\n\nThe same method builds a minor tonic triad, and the signature does the same work. B minor gives B, D and F♯; C minor gives C, E♭ and G. The difference you hear is the 3rd: it sits a semitone lower than in the major key of the same letter, which is what makes the chord minor. The 7th degree is not in the triad at all, so the raised 7th of the harmonic minor never appears here.",
          "didYouKnow": "This is why a key signature is worth having at all. Without one, E major's tonic triad would need a sharp written on the G every time it appeared."
        },
        {
          "title": "Harmonic minor in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "Harmonic minor is still the natural (key-signature) minor with the 7th note raised a semitone — now in six more keys",
            "Two of the new raised 7ths spell unusual accidentals: F♯ minor's is E♯ (not F), and C♯ minor's is B♯ (not C)",
            "C minor's raised 7th is B♮ and F minor's is E♮ — raising a flatted degree can land back on a natural"
          ],
          "smartTip": "Always spell the raised 7th on the 7th letter of the scale, never on a different letter — that's why F♯ minor's raised 7th is written E♯, not F natural.",
          "conceptTitle": "Harmonic minor in the new keys",
          "conceptBody": "The same rule as before — raise the natural minor's 7th note a semitone — now applies to six more keys. Most of the new raised 7ths look as you'd expect: B minor's is A♯, G minor's is F♯. But the two sharp-tonic keys spell their raised 7th on the 7th letter even when that means an enharmonic-of-natural spelling: F♯ minor's raised 7th is E♯ (not F), and C♯ minor's is B♯ (not C). Meanwhile C minor's raised 7th is B♮ and F minor's is E♮ — raising a flatted note can land you back on a natural.",
          "didYouKnow": "E♯ and B♯ look unusual on the stave, but they're the correct, exam-expected spellings — writing F natural or C natural instead would name the wrong letter of the scale entirely."
        },
        {
          "title": "The melodic minor scale",
          "strand": "scales_keys",
          "objectives": [
            "Melodic minor is directional: it raises the 6th and 7th notes going up, but reverts to natural minor coming down",
            "The ascending and descending forms genuinely differ — the note you play going up is not always the note you play coming down",
            "Melodic minor applies to every minor key you know so far, not just the six new ones"
          ],
          "smartTip": "Check the direction before you check the notes — a melodic minor scale's ascending and descending forms are genuinely different, not a memory slip.",
          "conceptTitle": "The melodic minor scale",
          "conceptBody": "Melodic minor is the only minor form that changes with direction. Going up, it raises the 6th and 7th notes a semitone above the key signature, smoothing over the augmented 2nd that harmonic minor leaves between them. Coming down, both revert to natural minor — the plain key-signature 6th and 7th. So E melodic minor ascends E F♯ G A B C♯ D♯ E, but descends E D♮ C♮ B A G F♯ E: the raised C♯ and D♯ of the ascent return to C♮ and D♮ on the way down. This directional form applies to every minor key in this course, including A, E and D minor from Grade 2.",
          "didYouKnow": "Melodic minor's ascending form was designed to smooth out the awkward augmented-2nd leap of harmonic minor, which makes melodies harder to sing — the descending form then reverts to natural minor, because a melody falling away from the tonic has no need of the leading note."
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
          "smartTip": "Feel 6/8 as a gentle two, not a fast six — like the swing of \"merri-ly, merri-ly\".",
          "conceptTitle": "Simple time and compound time",
          "conceptBody": "Every time signature belongs to one of two families, and the top number tells you which. A top number of 2, 3 or 4 is simple time: each beat splits into two equal halves, so 3/4 is three crotchet beats and each one divides into two quavers. A top number of 6, 9 or 12 is compound time: each beat splits into three, and the beat itself is a dotted note. So 6/8 is not six beats — it is six quavers grouped into two dotted-crotchet beats, counted 1 2 3 · 4 5 6. In the same way 9/8 has three dotted-crotchet beats and 12/8 has four.",
          "didYouKnow": "Many famous lullabies and jigs are in 6/8 — its lilting two-in-a-bar sway is why it feels like rocking."
        },
        {
          "title": "Compound metres — 9/8 and 12/8",
          "strand": "rhythm",
          "objectives": [
            "How 9/8 and 12/8 extend the dotted-crotchet beat to three and four beats a bar",
            "Counting the dotted-crotchet beats in a hidden-signature bar to work out which compound metre it's in"
          ],
          "smartTip": "Count the dotted-crotchet beats, not the quavers — three beats means 9/8, four means 12/8.",
          "conceptTitle": "Counting 9/8 and 12/8",
          "conceptBody": "9/8 and 12/8 work the same way as 6/8 — the beat is still a dotted crotchet, made of three quavers. 9/8 groups its nine quavers into three dotted-crotchet beats; 12/8 groups its twelve quavers into four. To find which one you're looking at, add up the dotted-crotchet beats in the bar rather than counting quavers one by one.",
          "didYouKnow": "Demisemiquavers are rare outside fast, decorative passages — composers reach for them to write a flourish, not a steady pulse."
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
          "smartTip": "Count the hooks: one hook is a quaver rest, two a semiquaver, three a demisemiquaver — the same order as the notes' tails. A dot beside any of them adds half again.",
          "conceptTitle": "The shorter rests, and the dot",
          "conceptBody": "The smaller note values each have a matching rest. A quaver rest lasts half a crotchet, a semiquaver rest a quarter of one and a demisemiquaver rest an eighth. Read them against the crotchet, not against the beat: in compound time the beat is a dotted crotchet, so a quaver rest is a third of it. Their symbols echo the notes: as the note gains a tail, the rest gains a hook — one for the quaver rest, two for the semiquaver, three for the demisemiquaver. A rest may also carry a dot, and the dot does the same job it does on a note: it adds half the value again. A dotted crotchet rest lasts a crotchet plus a quaver, so one and a half crotchets — which is one whole beat in 6/8. To complete a bar, find how much time is missing and pick the rest of exactly that length.",
          "didYouKnow": "The demisemiquaver rest packs three hooks onto a tiny symbol — beyond it lie the hemidemisemiquaver rest and its four hooks, rarely seen outside virtuoso flourishes."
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
          "smartTip": "Count the beamed groups, not the quavers. Each group is one dotted beat.",
          "conceptTitle": "Threes, not twos",
          "conceptBody": "A compound beat is a dotted crotchet, which divides into three quavers rather than two. So 6/8 beams its six quavers as two groups of three, 9/8 as three groups, and 12/8 as four. This is the clearest difference between 6/8 and 3/4 on the page: both bars hold the same six quavers, but 3/4 beams them in twos for three crotchet beats and 6/8 in threes for two dotted beats. Once the time signature has named the metre, the beams are what show it note by note. Count the groups and you have counted the beats.\n\nRests follow the same beat as the beams do. A rest never runs past the end of a dotted crotchet beat, however long the silence is. A beat that is silent the whole way through is written as one dotted crotchet rest, not as three quaver rests and not as a crotchet rest plus a quaver rest. Where the silence starts partway through a beat, finish that beat with its own rest first, then write the next beat as one rest. The reader can then see every beat without counting, which is the only reason grouping rules exist.",
          "didYouKnow": "The 6/8 and 3/4 pairing is the whole joke of \"America\" in West Side Story, which alternates the two on identical notes."
        },
        {
          "title": "Anacrusis — starting on an upbeat",
          "strand": "rhythm",
          "objectives": [
            "What an anacrusis (upbeat) is — one or more notes that lead into the first full bar",
            "Why the first partial bar and the final bar normally add up to one complete bar",
            "How to count the beats in the upbeat from the stave"
          ],
          "smartTip": "Count backwards from the first barline to the very first note — however many beats that takes is the length of the upbeat.",
          "conceptTitle": "Starting before the first full bar",
          "conceptBody": "An anacrusis — an upbeat — is a run-up of notes before the first full bar, landing on the first strong beat. Because that opening bar is short, it has \"borrowed\" beats from a full bar's worth; the piece normally pays them back with a matching short bar at the very end, so the first bar and the last bar together add up to one whole bar. To find how many beats are in the upbeat, count the beats from the start of the piece to the first barline.",
          "didYouKnow": "Plenty of familiar songs start on an upbeat — \"Hap-py birth-day to you\" begins on the third beat of the bar — which is why the word anacrusis comes from the Greek for \"striking up\"."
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
          "smartTip": "Count in 3rds from a landmark you already know, not a step at a time — line to line, or space to space, gets you there in half the counts.",
          "conceptTitle": "Reading ledger-line notes",
          "conceptBody": "Ledger lines are short extra lines that continue the stave, one at a time, above or below it. Rather than counting every ledger line from scratch, count outward in 3rds — line to the next line, space to the next space — from a landmark you already know: middle C sits on its own ledger line, just below the treble stave and just above the bass stave. Working outward this way now reaches one ledger line further than Grade 2 — down to F3 and up to E6 in the treble clef, and down to A1 and up to G4 in the bass clef.",
          "didYouKnow": "Ledger lines have no upper limit — orchestral parts for piccolo or double bass sometimes stack five or six of them, though this course never asks for more than one beyond Grade 2's range."
        },
        {
          "title": "Octave transposition — treble to bass and back",
          "strand": "pitch",
          "objectives": [
            "What octave transposition means — the same melody, rewritten a perfect octave away, in the opposite clef",
            "Why every letter name stays exactly the same — only the octave number moves, never the letter",
            "The fixed direction for each clef pair: treble down an octave into the bass clef, bass up an octave into the treble clef"
          ],
          "smartTip": "Keep the letter name and just move it one octave — a G stays a G, never becomes an A or an F, even though it lands on a different line or space on the new stave.",
          "conceptTitle": "Rewriting a melody an octave away",
          "conceptBody": "Octave transposition means rewriting a melody a perfect octave away, in the opposite clef, while keeping every letter name and rhythm exactly the same. A melody given in the treble clef is rewritten one octave **lower** in the bass clef; a melody given in the bass clef is rewritten one octave **higher** in the treble clef. Every note keeps its letter name — only its octave number changes, so a treble G4 becomes a bass G3, never a different letter. Copy the rhythm note for note too: same durations, same dots, same barlines — only the pitches move.",
          "didYouKnow": "Octave transposition is the simplest kind of transposition, because the letter names never change — later grades add transposing to a different key altogether, like a clarinet in B♭ reading its part a tone higher than it actually sounds."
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
          "smartTip": "Check the key signature first — above a major tonic every 2nd, 3rd, 6th and 7th is major; above a minor tonic the 3rd, 6th and 7th shrink to minor while the 2nd stays major.",
          "conceptTitle": "Naming interval quality",
          "conceptBody": "Every interval above the tonic has a number and a quality. 4ths, 5ths and octaves are always perfect — there's no major or minor version of them. 2nds, 3rds, 6ths and 7ths take a major or minor label. Above a major-key tonic they are all major; above a minor-key tonic the 3rd, 6th and 7th shrink by a semitone to minor, while the 2nd stays major. Compare a 3rd in both key types and you'll hear the difference: a major 3rd sounds bright, a minor 3rd sounds darker.",
          "didYouKnow": "Perfect intervals (unison, 4th, 5th, octave) get their name because their simple, pure ratios sounded \"perfect\" to early theorists — they never take a major or minor label."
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
          "smartTip": "Apart from animato, none of these touches the speed. Allegro energico is allegro, played with more bite.",
          "conceptTitle": "How it should feel, not how fast",
          "conceptBody": "Most of what Grade 3 adds describes character rather than speed. This half is about drive. *Agitato* is agitated and *energico* energetic; *animato* is animated, and is the one that can also imply a little more movement. Some are attitudes rather than energies: *risoluto* bold, *maestoso* majestic, *giocoso* playful. One comes as a noun you meet with 'con': *con forza* is with force — the word after 'con' is a thing, not a description, which is why it needs the 'con' at all. A tempo marking says how fast; these say what it should sound like at that speed.",
          "didYouKnow": "Animato and agitato look alike and are not. Animato is lively and willing; agitato is unsettled, and the same notes played that way sound anxious rather than eager."
        },
        {
          "title": "Words for weight and mood",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 3 words for weight, touch and mood",
            "These describe how the music should feel, not how fast it goes",
            "Semplice asks for a plain, unaffected manner rather than any of them"
          ],
          "smartTip": "None of these alters the speed. Andante tranquillo is andante, played calmly.",
          "conceptTitle": "How heavy, and how it feels",
          "conceptBody": "This half of the Grade 3 vocabulary is about weight and mood. *Leggiero* is light and nimble, *pesante* heavy, *sostenuto* sustained. The moods run from *tranquillo* calm to *triste* (or *tristamente*) sad to *scherzando* joking. And *semplice* asks for plainness itself — play the passage simply and unaffectedly. None of these changes the tempo. A piece marked andante tranquillo goes at exactly the speed andante asks for; the second word tells you what it should sound like when it gets there.",
          "didYouKnow": "Semplice is the rarest instruction of the group, and the hardest to follow. Playing something plainly and still making it live takes more discipline than any amount of added expression."
        },
        {
          "title": "Extremes, and words that qualify",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 3 tempo extremes and the words that qualify another word",
            "-issimo pushes a word to its extreme",
            "Sempre, ben and subito never stand alone"
          ],
          "smartTip": "Sempre, ben and subito attach to the word beside them. Read the pair.",
          "conceptTitle": "The far ends, and the words that qualify",
          "conceptBody": "*Prestissimo* pushes a tempo word to its limit, the *-issimo* ending doing the same job it does in fortissimo. *Andantino* sits beside andante and is the awkward one: most editions read it as slightly faster, some as slightly slower, so the safe answer names andante and says slightly faster (or slower) than it. The rest qualify something else. *Sempre* is always, *ben* is well, *subito* is suddenly — so subito piano is an instant drop. *Simile* says carry on in the same way, so a pattern already marked need not be re-marked on every note. *Marcato* emphasises a note and *sforzando* (sf) forces one out. *Prima* (or *primo*) simply means first, which is why it also labels the upper part of a piano duet.",
          "didYouKnow": "Andantino has been argued over for two centuries. Beethoven wrote to his publisher in 1813 asking whether an andantino should be faster or slower than an andante, and admitted he was not sure himself."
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
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time.",
          "conceptTitle": "One passage, several questions",
          "conceptBody": "The passage grows with the grade. At Grade 3 it can reach further above and below the stave, and it can be in compound time, so the metre question is no longer a choice between three simple signatures. The method does not change. Read the clef, then the key signature, then the time signature, and work out whether the beat divides in two or in three before you count anything. A question about the highest note is a reading question; a question about the longest note is a note-value question; a question about the metre is a counting question. Recognising which kind of question you have been asked is most of the work.",
          "didYouKnow": "Examiners write the general-observation question last, after the rest of the paper is set, so that it uses only what the paper has already asked about."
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
          "smartTip": "Count three semitones — a minor 3rd — down from the major tonic to find the relative minor: B down to G♯, D♭ down to B♭.",
          "conceptTitle": "Grade 4 keys",
          "conceptBody": "Two more major keys arrive, each with five accidentals, and each brings its relative minor. B major has five sharps (F♯, C♯, G♯, D♯, A♯) and pairs with G♯ minor; D♭ major has five flats (B♭, E♭, A♭, D♭, G♭) and pairs with B♭ minor. The relative minor's tonic still sits a minor 3rd below its major partner — count down from B to G♯, and from D♭ to B♭.",
          "didYouKnow": "B major and D♭ major sit a semitone apart on the piano, and B is the same key as C♭ — yet their key signatures are opposites: five sharps versus five flats."
        },
        {
          "title": "Five sharps, five flats",
          "strand": "scales_keys",
          "objectives": [
            "Name a major key by counting the sharps or flats in its signature",
            "B major has five sharps; D♭ major has five flats",
            "Five is one more than the four you met at Grade 3 — the count is the whole difference"
          ],
          "smartTip": "Count first, then decide: five sharps is B major, four is E major; five flats is D♭ major, four is A♭ major.",
          "conceptTitle": "Counting to five",
          "conceptBody": "Grade 3 took you to four accidentals: E major with four sharps, A♭ major with four flats. Grade 4 adds one more of each. B major has five sharps; D♭ major has five flats. Telling sharps from flats is only half the job — you have to count them exactly, because a single accidental is the whole difference between B major and E major, or between D♭ major and A♭ major. The order never varies, so the fifth symbol is always the one that tells you which of the pair you are looking at.",
          "didYouKnow": "The order the sharps appear in is always the same — F♯ C♯ G♯ D♯ A♯ — so B major's fifth sharp is A♯, and reading that last sharp is a quick way to confirm the key."
        },
        {
          "title": "Building B and D♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build B major and D♭ major, five sharps and five flats",
            "Five of the seven letters carry an accidental, and two do not",
            "Naming which two are unaltered is faster than checking all seven"
          ],
          "smartTip": "Name the two unaltered letters first: B and E in B major, F and C in D♭ major. Everything else takes the accidental.",
          "conceptTitle": "Five accidentals, and the two that are left alone",
          "conceptBody": "B major has five sharps and D♭ major five flats. With five of the seven letters altered, it is quicker to remember the exceptions than the rule. In B major the two plain letters are B and E; every other letter is sharpened. In D♭ major the plain letters are F and C; every other letter is flattened. Build the scale the same way as always — the seven letters in order from the keynote, then the accidental each one needs — and use the exceptions as a check at the end rather than as the method.",
          "didYouKnow": "B major and C♭ major are the same sounds written two ways, but C♭ major needs seven flats to B major’s five sharps. Composers pick the spelling that costs fewer accidentals, which is why you meet B major and not C♭ major."
        },
        {
          "title": "Harmonic and melodic minor in the new keys",
          "strand": "scales_keys",
          "objectives": [
            "The harmonic and melodic minor rules you know now apply to G♯ minor and B♭ minor",
            "G♯ harmonic minor's raised 7th is F𝄪 (F double-sharp) — the first double-sharp in the course",
            "B♭ harmonic minor's raised 7th is A♮ — raising a flatted 7th can land back on a natural"
          ],
          "smartTip": "Always raise on the same letter. G♯ minor's 7th letter is F, so its raised 7th must stay an F — an F♯ raised a semitone is F double-sharp, not G.",
          "conceptTitle": "Harmonic and melodic minor in the new keys",
          "conceptBody": "The same rules apply: harmonic minor raises the natural minor's 7th a semitone; melodic minor raises the 6th and 7th going up and reverts coming down. Spelling the raised 7th on the 7th letter forces a double-sharp in G♯ minor — its natural 7th is F♯, so raising it a semitone gives F double-sharp (F𝄪), written with the 𝄪 sign, never G natural. B♭ minor is gentler: its natural 7th is A♭, so the raised 7th is simply A♮.",
          "didYouKnow": "A double-sharp (𝄪) raises a note by two semitones — a whole tone — from its natural pitch, so F𝄪 sounds the same as G, but naming it F keeps every letter of the G♯ minor scale distinct."
        },
        {
          "title": "The chromatic scale",
          "strand": "scales_keys",
          "objectives": [
            "A chromatic scale moves entirely in semitones, using every pitch between its tonic and the octave",
            "That is twelve semitone steps — thirteen notes counting both the tonic and its octave",
            "The usual ascending spelling uses sharps: a sharpened letter fills each whole-tone gap, and none is added where letters are already a semitone apart (E–F, B–C)"
          ],
          "smartTip": "Going up, reach for sharps first. Every whole-tone gap gets a sharpened note wedged in; the two natural semitones, E–F and B–C, are left alone.",
          "conceptTitle": "The chromatic scale",
          "conceptBody": "A chromatic scale climbs entirely by semitones, touching every note between the tonic and its octave — twelve steps, thirteen notes. Ascending, it is usually written with sharps: between two letters a whole tone apart you insert the lower letter sharpened (C, C♯, D, D♯, E …), and where two letters are already only a semitone apart — E to F, and B to C — you add nothing. The key signature plays no part: a chromatic scale carries no key of its own.",
          "didYouKnow": "‘Chromatic’ comes from the Greek chroma, meaning colour — the extra notes between the scale steps were heard as adding colour to the plain diatonic scale."
        },
        {
          "title": "Technical names of scale degrees",
          "strand": "scales_keys",
          "objectives": [
            "Every degree of a scale has a technical name, not just a number",
            "In order: tonic (1st), supertonic (2nd), mediant (3rd), subdominant (4th), dominant (5th), submediant (6th), leading note (7th)",
            "The tonic and dominant are the two strongest degrees; the leading note sits a semitone below the tonic and pulls up to it"
          ],
          "smartTip": "Anchor on tonic (1) and dominant (5). Subdominant is the 4th — think of it as the dominant measured a 5th *below* the tonic instead of above.",
          "conceptTitle": "Technical names of scale degrees",
          "conceptBody": "Each note of a scale has a technical name describing its role. Counting up from the tonic: tonic (1st), supertonic (2nd), mediant (3rd), subdominant (4th), dominant (5th), submediant (6th), and leading note (7th). The tonic is home and the dominant — a 5th above — is its strongest relation. ‘Mediant’ sits midway between tonic and dominant; ‘subdominant’ is a 5th below the tonic (the ‘sub’ mirroring the dominant below rather than above), and ‘submediant’ midway between tonic and subdominant going down. The leading note lies a semitone under the tonic and leads the ear back up to it.",
          "didYouKnow": "The leading note earns its name from its pull: sitting just a semitone below the tonic, it sounds unfinished until it steps up to resolve — which is exactly why the harmonic minor raises it."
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
          "smartTip": "A breve is two semibreves joined — eight crotchet beats in all, twice the length of a semibreve.",
          "conceptTitle": "The breve",
          "conceptBody": "The breve is the longest note value you'll meet — worth two semibreves, or eight crotchet beats. It is drawn as an open (hollow) notehead flanked by a short vertical line on each side, sometimes as a square notehead instead. Because it lasts so long, it only fits bars with room for it — you'll see it in slow, broad music rather than busy passages.",
          "didYouKnow": "‘Breve’ comes from the Latin brevis, ‘short’ — it was once one of the shortest notes in medieval music, before quicker values pushed it all the way to the long end of the scale."
        },
        {
          "title": "The breve rest",
          "strand": "rhythm",
          "objectives": [
            "The breve rest is the longest rest — a silence lasting eight beats, as long as the breve note",
            "It is drawn as a solid block filling the space between the middle two lines of the stave",
            "A breve rest lasts twice as long as a semibreve rest, just as a breve lasts twice a semibreve"
          ],
          "smartTip": "Two semibreve rests make a breve rest — eight beats of silence. The block fills the middle space; the semibreve rest only hangs beneath a line.",
          "conceptTitle": "The longest silence",
          "conceptBody": "Just as the breve is the longest note, the breve rest is the longest rest — eight crotchet beats, twice the four of a semibreve rest. It sits as a solid block between the middle two lines of the stave, filling the whole space rather than hanging from a line like the semibreve rest. To complete a long bar, count the beats already used and match the gap: a full eight-beat gap calls for the breve rest.",
          "didYouKnow": "The breve rest is so rare that many musicians go years without writing one — it turns up mostly in slow music with very long bars."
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
          "smartTip": "First dot = half the note; second dot = half the first dot (a quarter of the note). Add them up: 1 + ½ + ¼ = 1¾ of the plain value — for a rest just as for a note.",
          "conceptTitle": "Double dots, on notes and on rests",
          "conceptBody": "A single dot adds half the note's value. A second dot adds half again — but half of the **first** dot, not the note. So a double-dotted note lasts one and three-quarter times its plain value. A double-dotted minim is minim + crotchet + quaver (2 + 1 + ½ = 3½ crotchet beats); a double-dotted crotchet is crotchet + quaver + semiquaver. Each dot is worth half of whatever sits immediately to its left. Rests take dots on the same terms: a double-dotted minim rest is three and a half beats of silence, and a double-dotted crotchet rest is one and three-quarter beats.",
          "didYouKnow": "Double dots make a dotted rhythm crisper — the following short note becomes even shorter and snappier. Baroque overtures and marches lean on this for their dignified, pointed feel."
        },
        {
          "title": "Duplets",
          "strand": "rhythm",
          "objectives": [
            "A duplet is two notes played in the time of three of the same value",
            "It belongs to compound time, where the beat normally divides into three",
            "A duplet fills one compound beat (a dotted crotchet) with two equal notes instead of three"
          ],
          "smartTip": "A duplet is a triplet turned inside out: two-in-the-time-of-three in compound time, where a triplet is three-in-the-time-of-two in simple time.",
          "conceptTitle": "Duplets",
          "conceptBody": "In compound time the beat divides into three. A duplet borrows one beat for **two** equal notes instead — two played in the time of three. It is written with a bracket and a small ‘2’ over the group. So in 6/8, a duplet fills one dotted-crotchet beat with two notes where three quavers would normally go. It is the mirror image of the triplet you'd meet in simple time.",
          "didYouKnow": "A duplet lets a composer slip a momentary ‘simple-time’ feel into a compound-time bar — two even beats where the metre expects a lilting three — without changing the time signature."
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
          "smartTip": "Top number first: 2/3/4 is simple, 6/9/12 is compound (divide by three for the beat count). The bottom number is only which note is counted — in compound time it takes three of them to make a beat.",
          "conceptTitle": "Reading any time signature",
          "conceptBody": "To classify a time signature, read the top number first. 2, 3 or 4 means simple time — that many beats, each dividing into two. 6, 9 or 12 means compound time — group the beats in threes, so 6/8 is **two** dotted-crotchet beats, not six. The bottom number only says which note is being counted: 8 the quaver, 4 the crotchet, 16 the semiquaver. In simple time that note is the beat; in compound time three of them make one dotted beat, so 6/16 is two dotted-quaver beats and 6/4 two dotted-minim beats. It never changes simple versus compound — 6/4, 6/8 and 6/16 are all compound duple, just written in bigger or smaller note values. The same reading works when the minim is the beat. 2/2, 3/2 and 4/2 put two, three and four minim beats in a bar, so they are simple duple, triple and quadruple — the family is decided by the top number here exactly as it is everywhere else.",
          "didYouKnow": "Fast movements are sometimes written in 6/16 so the page looks less crowded, while slow, broad music may use 6/4 — but both are still a lilting compound duple, exactly like 6/8."
        },
        {
          "title": "Grouping in the wider metres",
          "strand": "rhythm",
          "objectives": [
            "The rule never changes: one beamed group per beat",
            "In 2/8 and 4/8 the quaver is the beat, so semiquavers beam in pairs",
            "In the /4 and /16 compound metres the beat is a dotted note, so the group is three of the division"
          ],
          "smartTip": "Find the beat, then beam exactly one beat at a time. The denominator alone never tells you.",
          "conceptTitle": "One rule, any denominator",
          "conceptBody": "Grade 4 opens metres with quaver and minim beats, and the grouping rule survives all of them unchanged: one beamed group per beat. In 2/8 and 4/8 the beat is a quaver, so semiquavers beam in pairs and each pair is a beat. In 6/4 the beat is a dotted minim, three crotchets long, so a bar of quavers beams as two groups of six. The groups get longer or shorter, but a reader still counts beats by counting beams. Work out the beat from the time signature, then beam that much and break. The bottom number changes which value is written, never the rule. In 9/4 and 12/4 the beat is a dotted minim, so quavers beam in sixes; in 6/16, 9/16 and 12/16 the beat is a dotted quaver, so semiquavers beam in threes. In 4/2 the beat is a minim, and quavers beam in fours.",
          "didYouKnow": "6/4 was standard in Renaissance dance music and came back through Holst and Stravinsky, who liked its long, slow-turning beat."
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
          "smartTip": "The two curved arms of the alto clef point straight at the middle line — and that line is middle C. Count every other note from there.",
          "conceptTitle": "The alto clef",
          "conceptBody": "The alto clef — also called the C clef — centres on middle C: its middle line IS middle C (C4). It is the viola's everyday clef, keeping that instrument's music on the stave without a forest of ledger lines. Read it like any clef: find middle C on the centre line, then count lines and spaces up or down. The bottom line is F3 and the top line is G4.",
          "didYouKnow": "The alto clef is a movable ‘C clef’: the same symbol shifted up one line becomes the tenor clef (for high cello and bassoon). Sitting on the middle line, it is the alto clef the viola reads."
        },
        {
          "title": "The alto clef in a key signature",
          "strand": "pitch",
          "objectives": [
            "Name a note in the alto clef when a key signature is printed",
            "A sharp or flat in the signature alters every note of that letter, in every octave",
            "Find the letter first, then apply the signature — the count from middle C never changes"
          ],
          "smartTip": "Count to the letter, then check the signature. Doing it the other way round is how a note ends up sharp in the wrong octave.",
          "conceptTitle": "Letter first, signature second",
          "conceptBody": "Everything you learned about counting from middle C on the middle line still holds. A key signature does not move a single note; it decides what the letters you count to actually sound.\n\nSo read in two steps. Step one: count lines and spaces from middle C and get the letter. Step two: look back at the signature and ask whether that letter carries a sharp or a flat. If it does, the note is sharp or flat — in every octave, not only the one the signature prints.\n\nThe signature itself is printed at the alto clef's own positions. An F sharp sits on the alto clef's F line, which is the bottom line, not where your eye expects it from the treble. That is the one thing that catches people out, and reading the letter first makes it harmless.",
          "didYouKnow": "A viola part in five sharps looks alarming and is not. The player still reads the same nine lines and spaces; the signature simply tells the left hand where to sit."
        },
        {
          "title": "Octave transposition to and from the alto clef",
          "strand": "pitch",
          "objectives": [
            "Rewrite a melody an octave higher or lower, moving between clefs so it stays on the stave",
            "Every letter name stays the same — only the octave (and the clef) changes",
            "The clef is chosen to keep the transposed melody on the stave, not to decide its direction"
          ],
          "smartTip": "Same letters, new octave. Read the direction from the question, then pick the clef that keeps the result on the stave: alto → treble going up, alto → bass going down.",
          "conceptTitle": "Octave transposition to and from the alto clef",
          "conceptBody": "Octave transposition rewrites a melody an octave away while keeping every letter name the same — only the octave changes. The question gives the direction; a different clef is what lets the rewritten melody stay comfortably on the stave: a melody in the alto clef can be written an octave higher in the treble, or an octave lower in the bass. The notes look different on the page, but they are the same letters, just an octave apart.",
          "didYouKnow": "Rewriting the same music in another clef and octave is how a viola line might be shared with a violinist or cellist — the clef and octave move, but the tune stays unmistakably the same."
        },
        {
          "title": "The same pitch in different clefs",
          "strand": "pitch",
          "objectives": [
            "One sounding pitch is written at a different line or space in each clef",
            "Middle C sits below the treble stave, above the bass stave, and on the middle line of the alto clef — three positions, one note",
            "To rewrite a note in another clef, keep the pitch exactly and find where it lives on the new stave"
          ],
          "smartTip": "The note does not move — you do. Keep the exact pitch and ask “where does this sound live on the new clef?”",
          "conceptTitle": "One pitch, three staves",
          "conceptBody": "A clef fixes which pitch each line and space stands for, so the **same** sounding note lands in a different place depending on the clef. Middle C is the clearest case: it hangs on a ledger line just below the treble stave, on a ledger line just above the bass stave, and squarely on the middle line of the alto clef — one pitch, three positions. Rewriting a melody from one clef to another does not change a single sound; you keep every pitch and rhythm exactly, and only re-read where each note sits on the new stave.",
          "didYouKnow": "This is why an orchestral score stacks different clefs: a cellist reading bass clef and a violist reading alto clef can play the very same note, each written where it sits most cleanly on their own stave."
        },
        {
          "title": "Enharmonic equivalents",
          "strand": "pitch",
          "objectives": [
            "Two notes are enharmonic when they sound the same pitch but are spelled with different letters",
            "Every black key on the keyboard has two common names — one sharp, one flat",
            "F♯ and G♭ are the same sound written two ways; so are C♯/D♭, D♯/E♭, G♯/A♭ and A♯/B♭"
          ],
          "smartTip": "Keep the pitch, change the letter: an enharmonic equivalent always uses the neighbouring letter name — F♯ becomes G♭, never F♭.",
          "conceptTitle": "The same pitch, two spellings",
          "conceptBody": "On a keyboard the black key between F and G can be called F♯ (a semitone above F) or G♭ (a semitone below G). Same key, same sound — two names. Notes related this way are called enharmonic equivalents. Which spelling you use depends on what the note is doing: sharp keys lean on sharps and flat keys on flats, but the scale degree decides, which is why G♯ minor needs an F𝄪 rather than a G. The five black keys give the five common pairs: C♯/D♭, D♯/E♭, F♯/G♭, G♯/A♭ and A♯/B♭.",
          "didYouKnow": "On a piano the two spellings are the exact same key, but a string or voice can bend them apart a hair — many musicians play a G♭ a touch lower than an F♯, so the two names carry a subtly different feel."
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
          "smartTip": "Keep the letter name and add the words: a double sharp on F is still an F — “F double sharp” — even though it sounds like G.",
          "conceptTitle": "Raising and lowering by a whole tone",
          "conceptBody": "You already met a double sharp inside a scale: the raised 7th of G♯ harmonic minor is F𝄪. A double sharp (written 𝄪, sometimes an ×) raises the letter by two semitones — F𝄪 sounds the same as G, but it is still spelled as an F because the key needs it that way. A double flat (written 𝄫) lowers by two semitones, so B𝄫 sounds like A. Keep the letter, name the accidental: F𝄪 is “F double sharp”, never “G”. A double accidental holds for the rest of the bar, exactly as a single one does, and a later sign on the same note replaces it rather than adding to it. A natural cancels the whole thing: after F double sharp, a natural gives plain F. A single sharp cancels only half of it, leaving F sharp. Older printing sometimes wrote a natural beside the new sign to make the change plain, but the sign alone is enough.",
          "didYouKnow": "Double sharps appear whenever a key already full of sharps needs to raise a note further — like the F𝄪 leading note of G♯ minor. Composers keep the letter so the note still reads as the seventh degree of the scale, not a stray G."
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
          "smartTip": "Key signature first, then number (count letter names), then quality (count semitones). Bigger than perfect or major is augmented; smaller than perfect or minor is diminished.",
          "conceptTitle": "Augmented and diminished intervals",
          "conceptBody": "Two new qualities join perfect, major and minor. Widen a perfect or major interval by a semitone and it becomes *augmented*; narrow a perfect or minor interval by a semitone and it becomes *diminished*. Find the number first by counting letter names (F–G–A–B is a 4th), then the quality by the semitones. The most common examples are the augmented 4th (F up to B, six semitones) and the diminished 5th (B up to F, also six semitones) — the same distance on the keyboard, named differently by how the notes are spelled. You can now name intervals between any two notes, not just from the key's tonic. The interval may sit in any key set for this grade, so read the key signature first. The same pair of letters can be two different intervals: F up to A is a major 3rd in C major, but in D major the signature sharpens the F, and F♯ up to A is a minor 3rd.",
          "didYouKnow": "The augmented 4th and diminished 5th — the ‘tritone’ — was once nicknamed diabolus in musica, ‘the devil in music’, for its restless sound that seems to demand resolution."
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
          "smartTip": "Read the key signature, then look at the chord's lowest note — in root position that is the root. If it is the key's 1st degree the chord is I, the 4th degree IV, the 5th degree V.",
          "conceptTitle": "Primary triads: I, IV and V",
          "conceptBody": "A triad is a three-note chord: a root, the note a 3rd above it, and the note a 5th above. The three *primary* triads are built on the most important degrees of the scale — I on the tonic (1st), IV on the subdominant (4th), and V on the dominant (5th). In a major key all three are major triads. Every chord at this grade is in root position, so its lowest note is its root. To name a chord you see, find that lowest note and work out which scale degree it lands on in the given key: root on the tonic is I, on the subdominant IV, on the dominant V. In C major that makes I = C–E–G, IV = F–A–C, and V = G–B–D.",
          "didYouKnow": "I, IV and V are called the primary triads because between them they use every note of the major scale — which is why so much music can be harmonised with just these three chords."
        },
        {
          "title": "Primary chords in a minor key",
          "strand": "chords",
          "objectives": [
            "I, IV and V are built on the same three degrees in a minor key",
            "I and IV come out minor; V comes out major, because of the raised 7th",
            "The sharp or natural that raises the 7th is written on the note, never in the key signature"
          ],
          "smartTip": "Check the middle note of V. If it carries an accidental the key signature did not give it, that is the raised 7th, and the chord is major.",
          "conceptTitle": "Two minor, one major",
          "conceptBody": "The primary triads sit on the same degrees in a minor key as in a major one: I on the keynote, IV on the 4th, V on the 5th. What changes is how they sound. Build them from the key signature alone and I and IV come out minor, which is what you would expect. V does not. Its middle note is the 7th degree of the scale, and a minor key raises that 7th — the harmonic form — so V comes out major. That is the whole reason V can lead back to the keynote: the raised 7th is a semitone below it and pulls. In A minor the raised 7th is G♯, so V is E, G♯, B rather than E, G, B. The accidental is written against the note, because the key signature spells the natural form.",
          "didYouKnow": "This is why so much minor-key music has one stray accidental appearing again and again. It is almost always the raised 7th, arriving with the dominant chord."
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
          "smartTip": "A mordent flicks once (up = upper, down = lower); a turn curls both ways around the note; a trill shakes on and on. The two grace notes sit before the main note — the slashed acciaccatura is the quicker.",
          "conceptTitle": "Ornaments",
          "conceptBody": "Ornaments decorate a note with extra, faster notes, written as small signs. A *trill* (tr) shakes rapidly between the written note and the one above it. A *turn* curls around the note — the note above, the note, the note below, and back. An *upper mordent* flicks quickly up to the note above and back; a *lower mordent* flicks down to the note below and back. Two are grace notes, printed small just before the main note: an *acciaccatura* (with a slash through its stem) is crushed in as fast as possible, while an *appoggiatura* (no slash) leans on the beat and borrows time from the main note.",
          "didYouKnow": "‘Acciaccatura’ comes from the Italian acciaccare, ‘to crush’ — it is crushed against the main note so fast the two almost sound at once, then instantly released."
        },
        {
          "title": "The four orchestral families",
          "strand": "terms_signs",
          "objectives": [
            "The orchestra is grouped into four families: strings, woodwind, brass, and percussion",
            "What puts an instrument in its family is how it makes its sound, not where it sits",
            "Every instrument named here belongs to one of the four, and you can place any of them"
          ],
          "smartTip": "Four families, four ways of starting a sound: bowed or plucked, blown, buzzed through the lips, struck.",
          "conceptTitle": "The four families",
          "conceptBody": "Orchestral instruments fall into four families, and what decides the family is how the sound starts. *Strings* (violin, viola, cello, double bass) are bowed or plucked. *Woodwind* (flute, oboe, clarinet, bassoon) are blown. *Brass* (trumpet, horn, trombone, tuba) sound from the player's vibrating lips against a mouthpiece — cupped on the trumpet and trombone, funnel-shaped on the horn. *Percussion* (such as the timpani) are struck. Learn the four sound-makers and you can place an instrument you have never met, which is what the exam asks.",
          "didYouKnow": "‘Pizzicato’ is Italian for ‘pinched’ — the player plucks the string with a fingertip instead of drawing the bow across it, giving a short, bright, detached note."
        },
        {
          "title": "The clefs instruments read, and how to play",
          "strand": "terms_signs",
          "objectives": [
            "Instruments read the clef that fits their range — the viola reads the alto clef you just learned",
            "Playing directions tell the player how to sound a note, not how fast to go",
            "Arco and pizzicato are a pair, and so are con sordino and senza sordino"
          ],
          "smartTip": "Arco cancels pizzicato and senza sordino cancels con sordino. Each direction has an undo.",
          "conceptTitle": "Which clef, and how to play",
          "conceptBody": "Each instrument reads the clef that keeps its notes on the stave with the fewest ledger lines. The violin and flute read treble. The cello and double bass read bass. The viola reads the alto clef — which is exactly why that clef was worth learning, since the viola is the only common instrument that lives in it.\n\nComposers also write directions telling the player how to sound a note. *Arco* means with the bow and *pizzicato* means plucked, so one cancels the other on a string part. *Con sordino* asks for the mute and *senza sordino* takes it off again. These say how to play, never how fast — a tempo word does that.",
          "didYouKnow": "'Pizzicato' is Italian for 'pinched' — the player plucks the string with a fingertip instead of drawing the bow across it, giving a short, bright, detached note."
        },
        {
          "title": "Italian words for character",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 4 Italian words for mood and attitude",
            "A character word never changes the tempo",
            "Con brio pairs 'with' to a noun, the same way con forza does"
          ],
          "smartTip": "If a word names a feeling, it is not the tempo. Find the tempo word separately.",
          "conceptTitle": "The mood, named in Italian",
          "conceptBody": "Grade 4 adds fifteen Italian words, and this is the half that names a mood. *Affettuoso* asks for tenderness, *amabile* for a pleasant, amiable manner, *appassionato* for passion. Against those sit the darker ones: *mesto* is sad and mournful, *misterioso* mysterious. Two are about attack rather than feeling: *deciso* is with determination and *con brio* with vigour — 'con' again followed by a noun, exactly as in con forza. *Ritmico* asks for the rhythm itself to be brought out. None of these touches the speed: allegro con brio is allegro, played with more edge.",
          "didYouKnow": "Beethoven headed both the Third and the Fifth Symphony \"Allegro con brio\". It is the difference between the right notes and the right performance, and the only part a metronome cannot help with."
        },
        {
          "title": "Italian words for speed and time",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 4 Italian words that set or change a speed",
            "Stringendo drives forward; rubato bends the time without changing it",
            "Alla breve sets the beat, not the speed"
          ],
          "smartTip": "The -etto ending softens a word. Larghetto is less slow than largo.",
          "conceptTitle": "Speed, and freedom with it",
          "conceptBody": "The other half of the Grade 4 Italian is about time. *Larghetto* is rather slow — the *-etto* ending softens largo, so larghetto is less slow than largo, not more. *Comodo* (or *tempo comodo*) asks for a comfortable speed and *come prima* for the speed you had at first. *Stringendo* drives gradually forward. *Rubato* (or *tempo rubato*) is different in kind: it gives the player freedom with the time — literally 'stolen time', taken from one note and paid back to another. *Assai* means very and qualifies whatever it follows, so allegro assai is very fast. *Alla breve* is not a speed at all: it says the beat is a minim, two in a bar.",
          "didYouKnow": "Rubato means stolen. One old rule held that time borrowed from one note had to be repaid to another, so the bar still lasted exactly as long — the freedom was inside the bar, not on top of it."
        },
        {
          "title": "French words in the score",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the six French words the syllabus sets at this grade",
            "Lent is slow, vite is quick, modéré is a moderate speed",
            "Retenu holds the speed back"
          ],
          "smartTip": "Each French word here has an Italian twin you already know. Retenu is ritenuto, douce is dolce, lent is lento.",
          "conceptTitle": "Speed, in French",
          "conceptBody": "From Grade 4 the paper can mark a piece in French, and six words are set. Four of them are speeds and read straight across: *lent* is slow, *modéré* a moderate speed, *vite* quick, and *animé* animated. *Retenu* pulls the speed back — the Italian equivalent is ritenuto, and the two even look alike. *Douce* is the odd one out, naming a manner rather than a speed: soft and sweet, the French for dolce. Several are participles rather than plain adjectives — animé, modéré and retenu each describe a state the music has been brought into, which is why they carry the -é.",
          "didYouKnow": "Debussy and Ravel both marked their scores in French rather than Italian. Debussy went further and wrote whole performance sentences, not single words."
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
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time.",
          "conceptTitle": "More on the page, same method",
          "conceptBody": "Grade 4 adds double dots, duplets, new metres and a wider set of keys, and a passage may use any of them. That makes the page busier rather than the questions harder, and the danger is reading in the wrong order: a learner who looks at the notes before the key signature will name the wrong pitch every time an accidental is implied. Keep the order. Clef, key signature, time signature, then notes. If a question asks about a bar, count the bars from the beginning rather than estimating — an examiner's answer is always exact, and an anacrusis is not counted as bar 1 — the first complete bar is.",
          "didYouKnow": "Examiners write the general-observation question last, after the rest of the paper is set, so that it uses only what the paper has already asked about."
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
          "smartTip": "Six sharps is F# major; six flats is Gb major. Count them — nothing else in the course has six.",
          "conceptTitle": "The end of the road",
          "conceptBody": "Grade 4 took the signatures as far as five. One more each way finishes the set this syllabus asks for. F# major has six sharps, adding E# after F# C# G# D# A#. Gb major has six flats, adding Cb after Bb Eb Ab Db Gb. Both look odd at first: E# is played where F sits, and Cb where B sits, but the letter has to be right or the scale would use one letter twice. Count the signature exactly as before — six sharps is F# major, six flats is Gb major.",
          "didYouKnow": "Play F# major and Gb major on a piano and you press the same keys. They are *enharmonic*: the same sounds spelled differently. Composers choose whichever spelling makes the page easier to read."
        },
        {
          "title": "Building F♯ and G♭ major",
          "strand": "scales_keys",
          "objectives": [
            "Build F♯ major and G♭ major, six sharps and six flats",
            "The two are enharmonic — the same sounds spelled two different ways",
            "G♭ major needs a C♭, which is the note C written a semitone lower"
          ],
          "smartTip": "If a note looks wrong, check the letter rather than the sound. E♯ and C♭ are correct here precisely because F and B are already taken.",
          "conceptTitle": "The same scale, spelled twice",
          "conceptBody": "F♯ major has six sharps and G♭ major six flats, and on a keyboard they are the same seven sounds. Only the spelling differs, and it differs because a scale must use each letter once. F♯ major runs F♯ G♯ A♯ B C♯ D♯ E♯ — the seventh letter is a kind of E, so it is E♯ rather than F. G♭ major runs G♭ A♭ B♭ C♭ D♭ E♭ F, and the fourth letter is a kind of C, so it is C♭ rather than B. Both spellings look strange and both are forced by the same rule: seven letters, each used once, in order from the keynote.",
          "didYouKnow": "Six sharps against six flats is where the two directions round the key signatures meet. One more step either way and the spellings would need double accidentals, which is why this course stops here."
        },
        {
          "title": "Their relative minors",
          "strand": "scales_keys",
          "objectives": [
            "Name the relative minor of a six-sharp or six-flat major key",
            "D# minor shares F# major's six sharps; Eb minor shares Gb major's six flats",
            "The relative-minor rule has not changed — count down a minor 3rd from the major tonic"
          ],
          "smartTip": "Down a minor 3rd from the major tonic: F# major to D# minor, Gb major to Eb minor. Same signature, different home note.",
          "conceptTitle": "Two more relatives",
          "conceptBody": "A minor key borrows its signature from the major key a minor 3rd above it. That rule has held since Grade 2 and it still holds here. Down a minor 3rd from F# is D#, so D# minor carries the same six sharps. Down a minor 3rd from Gb is Eb, so Eb minor carries the same six flats. These two are enharmonic with each other, exactly as their relative majors are. With them the course now covers every major and minor key up to six sharps and six flats.",
          "didYouKnow": "Eb minor is the key of Bach's eighth prelude and fugue in the first book of the Well-Tempered Clavier. Six flats sound forbidding on paper and sit very comfortably under the hand."
        },
        {
          "title": "Harmonic and melodic minor at six accidentals",
          "strand": "scales_keys",
          "objectives": [
            "Build the harmonic and melodic minor scales of D# minor and Eb minor",
            "The raised 7th of D# harmonic minor is C double sharp, not D",
            "A scale uses each letter once, which is what forces the double sharp"
          ],
          "smartTip": "Write the seven letters first, in order, then add accidentals. That is what stops you writing D instead of Cx.",
          "conceptTitle": "When a sharp is not enough",
          "conceptBody": "Harmonic minor raises the 7th degree by a semitone. In D# minor the 7th is C#, and raising it gives C *double sharp* — written with an x. It sounds like D, but calling it D would use the letter D twice and skip C, and a scale must step through all seven letters in order. The same rule gives Eb melodic minor its C natural and D natural going up. Work the letters out first, then decide what accidental each one needs. The pattern is the one you already know; only the spelling looks unfamiliar.",
          "didYouKnow": "A double sharp exists because notation tracks **letters**, not sounds. Cx and D sound identical on a keyboard, but a violinist reading Cx in D# minor treats it as a leading note straining up to D#, and may shade the pitch a little for that reason."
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
          "smartTip": "Same pitches, same order — just re-value. Into compound: three halves, which on undotted notes means adding a dot. Back to simple: two thirds. The beats stay lined up.",
          "conceptTitle": "Same beats, re-valued notes",
          "conceptBody": "Simple and compound time can describe the **same** number of beats — 2/4 and 6/8 are both duple. The difference is how the beat divides (in two for simple, in three for compound) and how the beat is written: a simple beat is a plain crotchet, a compound beat is a **dotted** crotchet. To rewrite a bar from simple into compound time you scale every note value by three halves, and going the other way by two thirds. Where every note is undotted, scaling up is simply adding a dot to each — a crotchet becomes a dotted crotchet and a quaver a dotted quaver — and scaling down takes it off again. The pitches never change — a metre rewrite re-values the rhythm, it does not re-pitch the melody. The note values you write in the two metres are **different**, even though the beats line up.",
          "didYouKnow": "6/8 and 3/4 use the exact same six quavers per bar, but group them differently — 6/8 as two dotted-crotchet beats, 3/4 as three crotchet beats. The time signature tells the player how to **feel** the bar, not just how to count it."
        },
        {
          "title": "Irregular time signatures",
          "strand": "rhythm",
          "objectives": [
            "Recognise 5/4, 7/4, 5/8 and 7/8 as irregular time signatures",
            "Five or seven equal units split into no equal groups, so the metre is neither simple nor compound",
            "The beaming shows how the bar is grouped — usually 3+2 for five, 3+2+2 for seven"
          ],
          "smartTip": "Count the beats. Five or seven means irregular — then look at the beams to see how they group.",
          "conceptTitle": "When the beats do not divide evenly",
          "conceptBody": "Every metre so far has split into two, three or four equal beats. Five and seven do not. A bar of 5/8 cannot be two equal halves or three equal thirds, so it is neither simple nor compound — it is *irregular*. What replaces the even split is a grouping, and the beaming on the page is what shows it. Five is usually written 3+2, and seven as 3+2+2, though a composer may choose 2+3 or another order and beam it that way. So read the beams first: they tell you how the bar is meant to be felt, which no time signature on its own can.",
          "didYouKnow": "Irregular metres are the normal case in Balkan dance music, where a 7/8 grouped 2+2+3 has been danced for centuries. Western notation only needed a name for them once composers started borrowing them."
        },
        {
          "title": "Grouping in irregular time",
          "strand": "rhythm",
          "objectives": [
            "An irregular bar has no equal beats, so the beams define the groups",
            "Five groups as 3 + 2 and seven as 3 + 2 + 2, in 5/4 and 7/4 as well as 5/8 and 7/8",
            "Regrouping the same notes changes how the bar is felt"
          ],
          "smartTip": "Read the beams before you play. In an irregular metre they are the only thing that fixes the accents.",
          "conceptTitle": "The beams are the metre",
          "conceptBody": "Five and seven do not divide into equal beats, so an irregular bar has to say how it is grouped, and the beams are how it says it. A bar of 5/8 is normally written as a group of three quavers followed by a group of two, and 7/8 as three then two then two. The same shape holds when the beat is a crotchet: this grade sets 5/4 and 7/4 alongside them, grouped 3 + 2 and 3 + 2 + 2 in crotchets. Other readings exist, and a composer who wants 2 + 3 writes the beams that way. That is the point: in irregular time the grouping is not implied by the time signature the way it is in 3/4, so nothing but the beaming tells a player where the accents fall.",
          "didYouKnow": "Bulgarian and Greek dance music is full of 7/8. Players name the groups aloud, calling them long-short-short rather than counting to seven."
        },
        {
          "title": "Irregular divisions: quintuplets and beyond",
          "strand": "rhythm",
          "objectives": [
            "Name a quintuplet, sextuplet and septuplet from the number in the bracket",
            "Each squeezes that many equal notes into the time the bracket replaces",
            "A beat that normally holds four semiquavers holds five, six or seven instead"
          ],
          "smartTip": "The bracket number is how many you play. Here they replace one beat — four semiquavers — so check what the bracket spans first.",
          "conceptTitle": "Squeezing extra notes into a beat",
          "conceptBody": "A triplet puts three notes where two would go. The same trick works with any number. In simple time a crotchet beat normally holds four semiquavers; write five under a bracket marked 5 and you have a *quintuplet*, six a *sextuplet*, seven a *septuplet*. The bracket number says how many notes are squeezed in, not what they replace. At this grade they replace one crotchet beat, so a quintuplet and a septuplet both last exactly one beat and the septuplet's notes are simply faster. Elsewhere a bracket can cover more than a beat, so read what it spans before you count it.",
          "didYouKnow": "Chopin wrote runs of eleven, thirteen and even thirty-five notes over a single beat. The bracket number stops being a rhythm to count and becomes an instruction to play the flourish in the time available."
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
          "smartTip": "Sounds lower → write higher. B♭ clarinet up a major 2nd, A clarinet up a minor 3rd, horn in F up a perfect 5th. Change the key signature to the transposed key and let it spell the notes.",
          "conceptTitle": "Transposing instruments",
          "conceptBody": "Some instruments do not sound the note they read. A B♭ clarinet reads a written C but **sounds** the B♭ a tone (major 2nd) below it; an A clarinet sounds a minor 3rd below; a horn in F sounds a perfect 5th below. Because the instrument sounds **lower** than written, you must write its part **higher** than concert pitch by that same interval — so a concert-pitch line for a B♭ clarinet is written up a major 2nd. The written part sits in a new key, a major 2nd (or minor 3rd, or perfect 5th) higher than the concert key, and you notate it with **that** key's signature — the accidentals come from the key signature, not from marking each note. Concert C major written for a B♭ clarinet becomes D major.",
          "didYouKnow": "Composers write for transposing instruments so a clarinettist can switch between the B♭ and A clarinet reading the **same** fingerings — the part is rewritten, but the hands do not have to relearn a thing."
        },
        {
          "title": "The tenor clef",
          "strand": "pitch",
          "objectives": [
            "Read notes in the tenor clef",
            "The tenor clef is a C clef whose middle C sits on the 4th line",
            "It is the alto clef moved up one line, so every note reads a 3rd lower"
          ],
          "smartTip": "Find the 4th line — that is middle C. Count from there, never from the bottom of the stave.",
          "conceptTitle": "The C clef moves up a line",
          "conceptBody": "The tenor clef is the same C-clef symbol you met at Grade 4, printed one line higher. Its two curls point at the 4TH line, and that line is middle C. Everything follows from that. The bottom line is D3 and the top line is E4, so the whole stave sits lower than the alto clef reads. If you already know the alto clef, shift every note down a 3rd and you have the tenor. Find middle C on the 4th line first, every time, then count up or down from it. Cellists, bassoonists and trombonists all read this clef for their higher passages, which is exactly why it exists — it keeps those notes on the stave instead of stranding them on ledger lines.",
          "didYouKnow": "A cello part can switch bass, tenor and treble clef within a single phrase. The clef changes so the notes stay on the stave; the player is not changing instrument, only changing the ruler they are reading against."
        },
        {
          "title": "Any clef, any key signature",
          "strand": "pitch",
          "objectives": [
            "Name a note in the tenor clef when a key signature is printed",
            "Grade 5 keys reach six sharps and six flats, so almost every letter can be altered",
            "Find the letter first, then apply the signature — the count from the 4th line never changes"
          ],
          "smartTip": "Name the letter before you look at the signature. The signature answers \"sharp, flat or neither\", and nothing else.",
          "conceptTitle": "The signature never moves a note",
          "conceptBody": "Read the tenor clef the way you already do: find middle C on the 4th line, then count. A key signature changes nothing about that count. It only decides what the letter you land on sounds.\n\nAt Grade 5 the keys run out to six sharps and six flats, so nearly every letter you name can be altered. That makes the two-step habit worth keeping: get the letter, then check the signature for that letter. A sharp or flat applies to every octave of it, not only the octave printed at the start of the stave.\n\nThe signature is printed at the tenor clef’s own positions, so it looks unfamiliar even in a key you know well. Ignore its shape and read its letters.",
          "didYouKnow": "A cellist can meet bass, tenor and treble clef in one line of music, all under the same key signature. The signature is redrawn at each clef change, in that clef’s positions — same key, different picture."
        },
        {
          "title": "Transposing between any two clefs",
          "strand": "pitch",
          "objectives": [
            "Rewrite a melody at the octave from any clef into any other",
            "The pitch letters never change — only the clef and the octave do",
            "The question gives the direction; the clef decides only where those notes sit on the stave"
          ],
          "smartTip": "Read the direction from the question first. Then order the clefs by how high they read — bass, tenor, alto, treble — and pick the one that keeps the notes on the stave.",
          "conceptTitle": "The same tune, a different ruler",
          "conceptBody": "You have transposed at the octave between treble and bass, and to and from the alto clef. With the tenor clef there are four clefs and any pair of them can be asked for. Nothing new happens. Write the same letter names in the new clef, an octave above or below, and keep every note value exactly as it was. The question tells you the direction — an octave up or an octave down. The clef is what keeps the result on the stave, so it follows the direction rather than setting it: bass reads lowest, then tenor, then alto, then treble, and a melody written an octave up usually moves to a higher-reading clef. Work out the first note, check it against the key signature, then let the shape of the melody carry the rest.",
          "didYouKnow": "This is exactly what a copyist did by hand before software. Getting the direction wrong put a cello line an octave under the double basses, which is the kind of mistake that is heard immediately and fixed in the first rehearsal."
        },
        {
          "title": "SATB: name the voice",
          "strand": "pitch",
          "objectives": [
            "Four-part (SATB) writing splits into Soprano, Alto, Tenor and Bass, written here as a two-stave short score, treble stave above bass",
            "The treble stave carries the two upper voices (Soprano stem up, Alto stem down); the bass stave carries the two lower voices (Tenor stem up, Bass stem down)",
            "Stem direction tells you which voice you are reading even when two voices share a stave — up-stems are the higher voice of the pair, down-stems the lower"
          ],
          "smartTip": "Stave first, then stem: treble stave = Soprano or Alto, bass stave = Tenor or Bass. Stem up = the higher voice of that pair (Soprano, Tenor); stem down = the lower voice (Alto, Bass).",
          "conceptTitle": "Four voices, one grand stave",
          "conceptBody": "Choral and keyboard writing in four parts is named for its voices from top to bottom: *Soprano*, *Alto*, *Tenor*, *Bass*. At this grade they are written as a two-stave short score, braced together on a *grand stave* — the treble stave above, the bass stave below. Each stave carries two voices, told apart by stem direction: on the treble stave, Soprano's stems point **up** and Alto's point **down**; on the bass stave, Tenor's stems point **up** and Bass's point **down**. So the stave tells you treble pair or bass pair, and the stem tells you which of that pair — the higher voice always stems up, the lower voice always stems down. The lowest-**sounding** voice overall is always the Bass, on the bass stave with its stem pointing down.",
          "didYouKnow": "SATB writing comes from choral music, where the four voice types sit in that same top-to-bottom order — but the same layout works just as well for four-part keyboard harmony with no singers at all."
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
          "smartTip": "Name it as if it fitted in an octave, then add 7 to the number. Quality stays; only the number grows.",
          "conceptTitle": "Adding the octave",
          "conceptBody": "Every interval so far has fitted inside an octave. Wider ones are called *compound*. Work one out in two steps. First ignore the extra octave and name the interval as if the upper note were brought down: C up to E is a major 3rd. Then put the octave back by adding 7 to the number, keeping the quality unchanged: a major 3rd becomes a *major 10th*. The quality never changes, because moving a note by a whole octave does not alter how it sounds against the other note. Both names are correct — major 10th and compound major 3rd — and a Grade 5 paper prints the number form. The notes can come from any key at this grade, which reaches six sharps and six flats. Read the signature before you count the semitones: an accidental it applies to either note changes the quality, and it changes the compound name in exactly the same way it changes the simple one.",
          "didYouKnow": "Compound intervals are how chord symbols get their names. The 9th, 11th and 13th in a jazz chord are a 2nd, a 4th and a 6th moved up an octave — stacked above the 7th so they colour the chord rather than crowd it."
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
          "smartTip": "The lowest note names the position, not the numeral. Find the root by stacking the notes in 3rds first, then check which member is in the bass: root = a, 3rd = b, 5th = c.",
          "conceptTitle": "Chord inversions: a, b and c",
          "conceptBody": "The same triad can be built up from any of its three notes. When the root is the lowest note the chord is in *root position* (a). When the 3rd is the lowest note it is in *1st inversion* (b). When the 5th is the lowest note it is in *2nd inversion* (c). The notes are the same — only which one sits at the bottom changes. To name an inverted chord, first find the root by stacking the notes in 3rds, name the triad from the key (I, II, IV or V — remember II is minor in a major key), then look at the lowest note to name the position. A IV chord with its 3rd in the bass reads as IVb.",
          "didYouKnow": "The little letters a, b and c are the ABRSM way of writing inversions. Elsewhere you may meet figured bass instead — IVb is the same chord a musician of Bach's day would have marked with a small 6 under the bass note."
        },
        {
          "title": "Inversions in a minor key",
          "strand": "chords",
          "objectives": [
            "The same four chords — i, ii, iv and V — in any minor key set for the grade",
            "In a minor key ii is a *diminished* triad, not a minor one",
            "V is major in a minor key, because the harmonic form raises the 7th"
          ],
          "smartTip": "i and iv minor, V major, ii diminished. Only ii has two minor 3rds stacked on each other.",
          "conceptTitle": "The same four chords, three different qualities",
          "conceptBody": "Everything about position carries over unchanged. The bass note still names it: root in the bass is a, the 3rd in the bass is b, the 5th in the bass is c. Find the root by stacking the notes in 3rds, then look at the bottom note.\n\nWhat changes is quality. In A minor: i is A C E, a minor triad. iv is D F A, minor as well. V is E G# B — major, because the harmonic form of the scale raises the 7th, and that raised 7th IS the 3rd of the dominant. That is the whole reason V works as a dominant in a minor key.\n\nii is the one worth remembering. In A minor it is B D F: a minor 3rd, then another minor 3rd. Two minor 3rds stacked make a *diminished* triad, and it is the only diminished chord in this set. Written out in an exam it is still ii, ii*b* or ii*c* like any other, but it will never sound like a minor chord, because it is not one.",
          "didYouKnow": "The diminished ii chord is why a minor-key cadence so often goes ii-b then V. In first inversion its bass note is the 4th degree, which is the same bass note a iv chord would give — so it slips into the same place with a sharper edge."
        },
        {
          "title": "Cadences: perfect, plagal, imperfect",
          "strand": "chords",
          "objectives": [
            "Name the perfect, plagal and imperfect cadences from the two chords that make them",
            "A cadence is named by where it **ends** and by what comes before it"
          ],
          "smartTip": "Ends on V? Imperfect. Ends on I? Then look at the chord before: V makes it perfect, IV makes it plagal.",
          "conceptTitle": "How a phrase closes",
          "conceptBody": "A cadence is the pair of chords that closes a musical phrase, like punctuation. Three are needed at this grade. A *perfect* cadence is V to I: the dominant falls home to the tonic and the phrase sounds finished, a full stop. A *plagal* cadence is IV to I: it also lands on the tonic but arrives from below, the 'Amen' at the end of a hymn. An *imperfect* cadence ends on V instead, so it does not resolve — a comma, not a full stop. Notice that perfect and plagal both **end** on the tonic. What separates them is the chord before it, so always work out both chords, never just the last.",
          "didYouKnow": "The plagal cadence is called the 'Amen cadence' because it is what generations of hymn books put under that word. Its softer arrival is why it feels like a benediction rather than a conclusion."
        },
        {
          "title": "Choosing the chord at a cadence",
          "strand": "chords",
          "objectives": [
            "Choose a suitable chord at a cadential point in C, G, D or F major",
            "Name the cadence you are asked for first, then work out which chord is missing",
            "The chord **before** the tonic is what separates a perfect cadence from a plagal one"
          ],
          "smartTip": "Write out both chords of the named cadence before you look at the options. Then the missing one is obvious.",
          "conceptTitle": "Working backwards from the name",
          "conceptBody": "Naming a cadence you can see is one skill. Supplying a chord that is not there yet is another, and the exam asks for both.\n\nThe question always names the cadence, so start there and work out both of its chords before you look at the options. A *perfect* cadence is V then I. A *plagal* cadence is IV then I. An *imperfect* cadence ends on V, and can be approached from I or from IV — so it is the one cadence with more than one right approach chord.\n\nThe half worth practising is the approach chord. Perfect and plagal both end on the tonic, so knowing \"it finishes at home\" answers nothing. What comes before the tonic is the whole difference between them.",
          "didYouKnow": "An imperfect cadence is the only one of the three named by its ending alone. That is why it accepts more than one approach chord, while perfect and plagal each accept exactly one."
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
          "smartTip": "Con dolore and con spirito are both con plus a noun. Learn the noun and the pair follows.",
          "conceptTitle": "How it should sound at Grade 5",
          "conceptBody": "Grade 5 adds fifteen Italian words on top of everything below it, and this group names a manner. *Cantando* asks for singing, *sonoro* for a resonant, rich tone, *sotto voce* for an undertone. Two name grief: *doloroso* is sorrowful and *con dolore* is with grief. Against them *con spirito* asks for spirit. *Quasi* means 'as if' or 'almost' and never stands alone, so quasi allegretto is almost allegretto. *Attacca* is the only one that is not a description at all: it tells the player to go straight on into the next movement without a break.",
          "didYouKnow": "Attacca usually sits at the join between two movements, and tells the player to carry straight on. In a concert hall it also settles the question of whether to clap."
        },
        {
          "title": "Fading, and freedom",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the Grade 5 words for fading away",
            "Morendo, smorzando, perdendosi and a niente all fade; each names the fading differently",
            "Rinforzando is a sudden accent, not a gradual change"
          ],
          "smartTip": "Learn each by its own image: morendo dying, smorzando damping, perdendosi losing itself.",
          "conceptTitle": "Four ways to fade",
          "conceptBody": "Four of these fade, and each names the fading with its own image. *Morendo* is dying, the plainest of the four. *Smorzando* muffles and damps the tone. *Perdendosi* loses itself, and usually slows as it goes. *A niente* goes the whole way to nothing, to silence. They overlap in practice, so a score may use any of them where another would do. Against them, *rinforzando* (rf, rfz or rinf) is the opposite in shape: a sudden accent on one note or chord, not a gradual change at all. *Largamente* asks for broad playing, and *ad libitum* (ad lib.) leaves the manner of a passage to the player, to be taken freely.",
          "didYouKnow": "A niente is usually printed with a hairpin that closes to a point. Composers write it when a diminuendo is not enough — the note has to arrive at silence, not merely at quiet."
        },
        {
          "title": "German words in the score",
          "strand": "terms_signs",
          "objectives": [
            "Recognise the six German words the syllabus sets at this grade",
            "Langsam is slow, schnell is fast, mässig is a moderate speed",
            "Ruhig and traurig name a mood, not a speed"
          ],
          "smartTip": "Four speeds and two moods. Sort a German word into one of those two groups before translating it.",
          "conceptTitle": "Speed and mood, in German",
          "conceptBody": "Grade 5 sets six German words. Four are speeds: *langsam* slow, *mässig* a moderate speed, *lebhaft* lively, *schnell* fast. Two name a mood: *ruhig* peaceful and *traurig* sad. A longer German marking is usually built from pieces like these, so it can often be read by finding the word you know inside it. The paper prints a German marking in the same place it would print an Italian one, so read the language first and the word second.",
          "didYouKnow": "Mahler kept the usual Italian terms and added German instructions on top of them, often as short sentences. One of them is simply 'Nicht eilen' — do not hurry."
        },
        {
          "title": "Ornaments: written out to sign",
          "strand": "terms_signs",
          "objectives": [
            "An ornament sign is shorthand for a fixed pattern of notes — read the written-out pattern and you can name the sign that stands for it",
            "A mordent is a single quick flick to a neighbour and back; a turn wraps above and below the note; a trill is a longer measured wobble with the note above",
            "A grace note leaning into the main note is an acciaccatura (crushed, very short) or an appoggiatura (on the beat, taking half an undotted main note and two thirds of a dotted one)"
          ],
          "smartTip": "Count the notes and their shape. Three notes flicking to a neighbour = a mordent; five notes winding above **and** below = a turn; a long even wobble = a trill; one small note leaning in = a grace note (slashed = acciaccatura, half-value = appoggiatura).",
          "conceptTitle": "From the notes to the sign",
          "conceptBody": "Every ornament sign is just a shorthand for notes a composer could have written out in full. An *upper mordent* is the note, the note above, and back — a single quick flick; a *lower mordent* flicks to the note below instead. A *turn* winds around the note: up to the note above, back to the note, down to the note below, and back again. A *trill* is a longer, measured alternation between the note and the note above it. Grace notes lean into the main note: an *acciaccatura* is crushed in as fast as possible (written as a tiny slashed note), while an *appoggiatura* leans on the beat and takes half the main note, or two thirds of it when the main note is dotted. Read the written-out pattern, work out which of these it is, and pick its sign.",
          "didYouKnow": "Baroque composers often left ornaments as signs precisely because the exact notes were a matter of taste — the same trill sign could be played a dozen ways depending on the player and the tempo."
        },
        {
          "title": "The instruments that read the tenor clef",
          "strand": "terms_signs",
          "objectives": [
            "The cello, the bassoon and the trombone each read a second clef for their higher passages",
            "That second clef is the tenor clef you learned to read earlier in this grade",
            "A clef change keeps the notes on the stave; it never changes the instrument or the pitch"
          ],
          "smartTip": "Bass clef most of the time, tenor clef when the notes climb. Cello, bassoon and trombone all do it.",
          "conceptTitle": "Why the tenor clef exists",
          "conceptBody": "The cello, the bassoon and the trombone all live in the bass clef most of the time. All three also climb, and up there the bass clef runs out — the notes pile up on ledger lines above the stave and become slow to read.\n\nSo the part changes clef. The tenor clef puts middle C on the 4th line, which lifts the whole stave and brings those high notes back on to it. Nothing about the sound changes. The player is not transposing and not changing instrument; only the ruler being read against has moved.\n\nThe viola is the exception to remember. It reads the *alto* clef all the time rather than as a second clef, which is why the alto clef is the one you met at Grade 4.",
          "didYouKnow": "A cello part can move through bass, tenor and treble clef inside one phrase. The publisher picks whichever clef needs the fewest ledger lines at that moment."
        },
        {
          "title": "Voices, and how instruments sound",
          "strand": "terms_signs",
          "objectives": [
            "Six voice types: soprano, mezzo-soprano and contralto; tenor, baritone and bass",
            "Every instrument sets something vibrating, and the family follows from what",
            "A reed can be single or double, which separates clarinet from oboe"
          ],
          "smartTip": "Ask what vibrates. The answer names the mechanism and the family in one go.",
          "conceptTitle": "What is actually vibrating",
          "conceptBody": "Grade 5 asks two things about performers. The first is the voice types, three to a group and named from the top down: soprano, mezzo-soprano and contralto for the higher voices, tenor, baritone and bass for the lower ones. The second is how an instrument makes its sound, which is also what puts it in a family. A string is set going by a bow or a finger. A woodwind sounds either through a reed, single on the clarinet and double on the oboe and bassoon, or through air directed across an edge, as on the flute, which is why the flute has no reed at all. Brass sounds from the player's own lips buzzing into a mouthpiece. Percussion is struck, and on the timpani what vibrates is a stretched skin.",
          "didYouKnow": "The flute counts as woodwind although modern ones are silver. Family is decided by how the sound is made, not by what the tube is made of."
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
          "smartTip": "Clef, key signature, time signature, then notes. The same order every time.",
          "conceptTitle": "The last question on the paper",
          "conceptBody": "The general-observation question comes near the end of a Grade 5 paper and it draws on everything before it. The passage may sit in any key to six sharps or flats, in an irregular metre, on any of the four clefs, and it may carry German terms as readily as Italian ones. No single fact is beyond what you have already met. What is being tested is whether you can find the relevant one without being told which it is. Read in the fixed order, answer the question that was actually asked, and check the answer against the page rather than against what you remember the rule to be.",
          "didYouKnow": "Examiners write the general-observation question last, after the rest of the paper is set, so that it uses only what the paper has already asked about."
        }
      ]
    }
  ]
};
