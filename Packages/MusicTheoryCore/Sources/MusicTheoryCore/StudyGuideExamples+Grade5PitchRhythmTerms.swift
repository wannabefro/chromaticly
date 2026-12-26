import Foundation

extension StudyGuideExamples {
    static func grade5PitchRhythmTermsExamples(for lessonID: String) -> [GuideVisualExample]? {
        switch lessonID {
        // MARK: Grade 5 — Pitch, Clefs, Transposition & SATB
        case "transposing-instruments-5":
            return [
                GuideVisualExample(id: "g5ti-bb", title: "B♭ clarinet / trumpet", caption: "Written D4 sounds Concert C4 — always write a major 2nd higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.d, .natural, 4), 2.0, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "clarinet"), takeaway: "B♭: write up a major 2nd"),
                GuideVisualExample(id: "g5ti-f", title: "Horn / cor anglais in F", caption: "Written G4 sounds Concert C4 — write a perfect 5th higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.g, .natural, 4), 2.0, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "horn"), takeaway: "F: write up a perfect 5th"),
                GuideVisualExample(id: "g5ti-eb", title: "E♭ alto saxophone", caption: "Written A4 sounds Concert C4 — sounds a major 6th lower, so write higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.a, .natural, 4), 2.0, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "clarinet"), takeaway: "E♭ alto sax: write up M6 (E♭ clarinet: down m3)"),
            ]
        case "melody-transposition-enharmonics-5":
            return [
                GuideVisualExample(id: "g5mt-g", title: "Original (G major)", caption: "Starting triad melody G4 – B4 – D5 in G major (1♯).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [note(p(.g, .natural, 4), 1.0), note(p(.b, .natural, 4), 1.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 96), takeaway: "Original key: G major (1♯)"),
                GuideVisualExample(id: "g5mt-a", title: "Up M2 (A major)", caption: "Add 2 sharps (+2) to reach A major (3♯): A4 – C♯5 – E5.", stave: StaveScore(clef: .treble, keySignature: key("A_major"), notes: [note(p(.a, .natural, 4), 1.0), note(p(.c, .sharp, 5), 1.0), note(p(.e, .natural, 5), 2.0)], tempoBPM: 96), takeaway: "Up M2 = +2 sharps (A major)"),
                GuideVisualExample(id: "g5mt-en", title: "Enharmonic pairs", caption: "F𝄪 = G♮, B𝄫 = A♮, and E♯ = F♮.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .doubleSharp, 4), 1.5, acc: .doubleSharp), note(p(.g, .natural, 4), 1.5, acc: .natural), note(p(.e, .sharp, 4), 1.5, acc: .sharp), note(p(.f, .natural, 4), 1.5, acc: .natural)], tempoBPM: 96), takeaway: "Same sound, different spelling"),
            ]
        case "tenor-reading-5":
            return [
                GuideVisualExample(id: "g5tr-lines", title: "Tenor clef lines", caption: "Lines read D3 – F3 – A3 – C4 – E4, with Middle C on line 4.", stave: StaveScore(clef: .tenor, notes: [note(p(.d, .natural, 3)), note(p(.f, .natural, 3)), note(p(.a, .natural, 3)), note(p(.c, .natural, 4), highlighted: true), note(p(.e, .natural, 4))], tempoBPM: 420), takeaway: "Tenor line 4 = Middle C (C4)"),
                GuideVisualExample(id: "g5tr-spaces", title: "Tenor clef spaces", caption: "Spaces read E3 – G3 – B3 – D4 cleanly around the C4 anchor.", stave: StaveScore(clef: .tenor, notes: [note(p(.e, .natural, 3)), note(p(.g, .natural, 3)), note(p(.b, .natural, 3)), note(p(.d, .natural, 4), highlighted: true)], tempoBPM: 360), takeaway: "Top space = D4 (just above line 4)"),
                GuideVisualExample(id: "g5tr-step", title: "Ledgers above tenor", caption: "F4 sits in the space above line 5; G4 sits on the first ledger line above.", stave: StaveScore(clef: .tenor, notes: [note(p(.e, .natural, 4), 2.0), note(p(.f, .natural, 4), 2.0), note(p(.g, .natural, 4), 2.0, highlighted: true)], tempoBPM: 180), takeaway: "1 ledger above tenor = G4"),
            ]
        case "tenor-keyed-5":
            return [
                GuideVisualExample(id: "g5tk-dmaj", title: "D major (2♯, tenor)", caption: "First sharp (F♯3) sits on line 2; second sharp (C♯4) sits in space 4.", stave: scaleScore(key: key("D_major"), clef: .tenor, form: .major, tonicOctave: 3), takeaway: "Read letter first, then key sig"),
                GuideVisualExample(id: "g5tk-bm", title: "B harmonic minor (tenor)", caption: "Applies 2♯ plus raised 7th (A♯3) right in the middle of the stave.", stave: scaleScore(key: key("B_minor"), clef: .tenor, form: .harmonicMinor, tonicOctave: 3), takeaway: "Raised 7th = A♯3 (line 3)"),
                GuideVisualExample(id: "g5tk-eb", title: "E♭ major (3♭, tenor)", caption: "Flats read B♭3 (space 3), E♭4 (space 4), and A♭3 (line 3).", stave: scaleScore(key: key("Eb_major"), clef: .tenor, form: .major, tonicOctave: 3), takeaway: "Track flat order B–E–A in tenor"),
            ]
        case "tenor-transposition-5":
            return [
                GuideVisualExample(id: "g5tt-same", title: "C4: treble vs tenor", caption: "1 ledger line below treble equals line 4 on tenor — exact same pitch.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .tenor, secondaryNotes: [note(p(.c, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Line 4 in tenor = Middle C"),
                GuideVisualExample(id: "g5tt-bass", title: "G3: bass vs tenor", caption: "Top space bass (G3) sits on space 2 in tenor clef.", stave: StaveScore(clef: .tenor, notes: [note(p(.g, .natural, 3), highlighted: true)], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 3), highlighted: true)], grandStaffBrace: true), takeaway: "Always match exact octave numbers"),
                GuideVisualExample(id: "g5tt-alto", title: "A3: alto vs tenor", caption: "Alto line 2 (A3) drops onto tenor line 3 — one line difference!", stave: StaveScore(clef: .alto, notes: [note(p(.a, .natural, 3), highlighted: true)], tempoBPM: 80, secondaryClef: .tenor, secondaryNotes: [note(p(.a, .natural, 3), highlighted: true)], grandStaffBrace: true), takeaway: "Tenor sits one line higher than alto"),
            ]
        case "satb-voice-5":
            return [
                GuideVisualExample(id: "g5sa-c", title: "SATB in C major", caption: "Treble carries Soprano (up) & Alto (down); bass carries Tenor (up) & Bass (down).", stave: StaveScore(clef: .treble, notes: [chord([p(.e, .natural, 4), p(.c, .natural, 5)], 4.0, label: "S / A")], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.c, .natural, 3), p(.g, .natural, 3)], 4.0, label: "T / B")], grandStaffBrace: true), takeaway: "Higher voice stems up · lower down"),
                GuideVisualExample(id: "g5sa-g", title: "SATB in G major", caption: "Same four voices laid out cleanly in a 2-stave short score.", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.d, .natural, 4), p(.b, .natural, 4)], 4.0, label: "S / A")], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.g, .natural, 2), p(.g, .natural, 3)], 4.0, label: "T / B")], grandStaffBrace: true), takeaway: "Bass stave bottom = Bass voice"),
                GuideVisualExample(id: "g5sa-am", title: "SATB in A minor (V)", caption: "Raised leading note G♯ stands out inside the Alto or Tenor voice.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.g, .sharp, 4), p(.b, .natural, 4)], 4.0, highlighted: true, label: "S / A")], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.e, .natural, 2), p(.e, .natural, 3)], 4.0, label: "T / B")], grandStaffBrace: true), takeaway: "Check every accidental in inner voices"),
            ]

        // MARK: Grade 5 — Rhythm & Metre
        case "metre-rewrite-5":
            return [
                GuideVisualExample(id: "g5mr-24", title: "Simple 2/4", caption: "Crotchet beat + two equal quavers (1 + ½ + ½).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 96), takeaway: "Simple beat splits in 2"),
                GuideVisualExample(id: "g5mr-68", title: "Compound 6/8 rewrite", caption: "Crotchet → dotted crotchet; two equal quavers → duplet!", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 1.5), note(p(.a, .natural, 4), 0.75, tuplet: 2), note(p(.b, .natural, 4), 0.75, tuplet: 2)], tempoBPM: 96), takeaway: "Main beat gains dot · 2 quavers → duplet"),
                GuideVisualExample(id: "g5mr-98", title: "3/4 → 9/8 (triplets become plain)", caption: "Triplet quavers in 3/4 drop their bracket and become ordinary quavers in 9/8.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [note(p(.g, .natural, 4), 1.5), note(p(.a, .natural, 4), 0.5, highlighted: true), note(p(.b, .natural, 4), 0.5, highlighted: true), note(p(.c, .natural, 5), 0.5, highlighted: true), note(p(.b, .natural, 4), 1.5)], tempoBPM: 100), takeaway: "Triplets in simple → normal notes in compound"),
            ]
        case "irregular-time-5":
            return [
                GuideVisualExample(id: "g5ir-58", title: "5/8 (3 + 2)", caption: "Three beamed quavers followed by two beamed quavers.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 120), takeaway: "Beams show 3 + 2 grouping"),
                GuideVisualExample(id: "g5ir-78", title: "7/8 (3 + 2 + 2)", caption: "One long group of 3 followed by two groups of 2.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(7, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.d, .natural, 5), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 120), takeaway: "Beams show 3 + 2 + 2 grouping"),
                GuideVisualExample(id: "g5ir-54", title: "5/4 (3 + 2 crotchets)", caption: "Dotted minim (3) + minim (2) divides 5/4 naturally.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 4), notes: [note(p(.g, .natural, 4), 3.0), note(p(.b, .natural, 4), 2.0)], tempoBPM: 112), takeaway: "3 + 2 accents in 5/4"),
            ]
        case "grouping-5":
            return [
                GuideVisualExample(id: "g5gr-58", title: "5/8 (2 + 3)", caption: "Short group of 2 first, followed by a long group of 3.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: [note(p(.g, .natural, 4), 0.5, highlighted: true), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5, highlighted: true), note(p(.c, .natural, 5), 0.5), note(p(.d, .natural, 5), 0.5)], tempoBPM: 120), takeaway: "2 + 3 accents beats 1 and 3"),
                GuideVisualExample(id: "g5gr-74", title: "7/4 (4 + 3 crotchets)", caption: "Semibreve (4) + dotted minim (3) clearly splits the irregular bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(7, 4), notes: [note(p(.g, .natural, 4), 4.0), note(p(.a, .natural, 4), 3.0)], tempoBPM: 112), takeaway: "Divide 7/4 into 4+3 or 3+4"),
                GuideVisualExample(id: "g5gr-44", title: "4/4 mid-bar boundary", caption: "Always break quaver beams between beats 2 and 3 — never across the middle.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.d, .natural, 5), 0.5, highlighted: true), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 108), takeaway: "Break beams cleanly at beat 3 in 4/4"),
            ]
        case "irregular-divisions-5":
            return [
                GuideVisualExample(id: "g5id-4", title: "Quadruplet (4 in 3)", caption: "In 6/8, four equal quavers fill one dotted-crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.375, tuplet: 4), note(p(.a, .natural, 4), 0.375, tuplet: 4), note(p(.b, .natural, 4), 0.375, tuplet: 4), note(p(.c, .natural, 5), 0.375, tuplet: 4), note(p(.d, .natural, 5), 1.5)], tempoBPM: 88), takeaway: "Quadruplet = 4 in time of 3"),
                GuideVisualExample(id: "g5id-5", title: "Quintuplet (5 in 4)", caption: "In 2/4, five equal semiquavers fill one crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 0.2, tuplet: 5), note(p(.a, .natural, 4), 0.2, tuplet: 5), note(p(.b, .natural, 4), 0.2, tuplet: 5), note(p(.c, .natural, 5), 0.2, tuplet: 5), note(p(.d, .natural, 5), 0.2, tuplet: 5), note(p(.c, .natural, 5), 1.0)], tempoBPM: 88), takeaway: "Bracket number = notes you play"),
                GuideVisualExample(id: "g5id-6", title: "Sextuplet (6 in 4)", caption: "Six equal semiquavers compress smoothly into a single crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 1.0/6.0, tuplet: 6), note(p(.a, .natural, 4), 1.0/6.0, tuplet: 6), note(p(.b, .natural, 4), 1.0/6.0, tuplet: 6), note(p(.c, .natural, 5), 1.0/6.0, tuplet: 6), note(p(.b, .natural, 4), 1.0/6.0, tuplet: 6), note(p(.a, .natural, 4), 1.0/6.0, tuplet: 6), note(p(.g, .natural, 4), 1.0)], tempoBPM: 88), takeaway: "Sextuplet = 6 in time of 4"),
            ]
        case "rhythm-beaming-barlines-5":
            return [
                GuideVisualExample(id: "g5rb-68", title: "6/8 vs 3/4 beaming", caption: "Six quavers group 3 + 3 in 6/8 to reveal two dotted beats.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "Beam strictly to show the beat"),
                GuideVisualExample(id: "g5rb-58", title: "5/8 barlines", caption: "Count 5 quavers per bar: dotted crotchet + crotchet, then quaver + crotchet + crotchet.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: [note(p(.g, .natural, 4), 1.5), note(p(.b, .natural, 4), 1.0), note(p(.a, .natural, 4), 0.5, bar: true), note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 1.0)], tempoBPM: 112), takeaway: "Convert everything to quaver units"),
                GuideVisualExample(id: "g5rb-br", title: "Breve & double dot", caption: "A breve fills 4/2 (8 crotchets); double-dotted minim + quaver = 4 crotchets.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 2), notes: [note(p(.g, .natural, 4), 8.0), note(p(.g, .natural, 4), 3.5, bar: true), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 4.0)], tempoBPM: 180), takeaway: "Breve = 8 crotchets · double dot = 1¾×"),
            ]

        // MARK: Grade 5 — Terms, Ornaments, Instruments & Context
        case "ornaments-to-sign-5":
            return [
                GuideVisualExample(id: "g5or-tr", title: "Trill (tr)", caption: "Alternates rapidly with the note above (shown here written out).", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.7)], tempoBPM: 132), takeaway: "Long alternation = trill"),
                GuideVisualExample(id: "g5or-tn", title: "Turn (~)", caption: "Upper → main → lower → main wraps around the principal note.", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), 0.4), note(p(.g, .natural, 4), 0.4), note(p(.f, .natural, 4), 0.4), note(p(.g, .natural, 4), 0.8)], tempoBPM: 120), takeaway: "Above, main, below, main = turn"),
                GuideVisualExample(id: "g5or-gr", title: "Acciaccatura vs appoggiatura", caption: "Slashed grace note is crushed fast; unslashed takes half the main note.", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), 0.16), note(p(.g, .natural, 4), 1.2), note(p(.a, .natural, 4), 0.75, bar: true), note(p(.g, .natural, 4), 0.75)], tempoBPM: 132), takeaway: "Slash = crushed · no slash = on the beat"),
            ]
        case "italian-expression-5":
            return [
                GuideVisualExample(id: "g5ie-cant", title: "Cantando & sonoro", caption: "Rich, singing legato phrasing shaped with full warm resonance.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.e, .natural, 4), 1.5, art: .tenuto, dyn: "mf"), note(p(.g, .natural, 4), 0.5), note(p(.b, .natural, 4), 1.0, art: .tenuto)], tempoBPM: 82, tempoText: "Cantando, sonoro"), takeaway: "Cantando = singing · sonoro = resonant"),
                GuideVisualExample(id: "g5ie-dol", title: "Con dolore vs con spirito", caption: "Mournful minor tone contrasted with lively accented energy.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), timeSignature: TimeSignature(4, 4), notes: [note(p(.a, .natural, 4), 2.0, art: .tenuto, dyn: "p"), note(p(.e, .natural, 5), 1.0, bar: true, art: .accent, dyn: "f"), note(p(.c, .natural, 5), 1.0, art: .staccato)], tempoBPM: 96, tempoText: "Con dolore"), takeaway: "con dolore = grief · con spirito = spirit"),
                GuideVisualExample(id: "g5ie-sot", title: "Sotto voce & attacca", caption: "Hushed, restrained undertone continuing directly without pause.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 2.0, dyn: "pp"), note(p(.f, .natural, 4), 2.0, highlighted: true)], tempoBPM: 76, tempoText: "Sotto voce"), takeaway: "sotto voce = hushed · attacca = no pause"),
            ]
        case "italian-dynamics-5":
            return [
                GuideVisualExample(id: "g5id-fade", title: "Morendo / smorzando", caption: "Dying away gradually from rich forte tone down through p to pp.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, dyn: "f"), note(p(.f, .natural, 4), 1.0, dyn: "mf"), note(p(.e, .natural, 4), 1.0, dyn: "p"), note(p(.d, .natural, 4), 1.0, dyn: "pp")], tempoBPM: 76, tempoText: "Morendo"), takeaway: "Morendo · smorzando · perdendosi · a niente"),
                GuideVisualExample(id: "g5id-rfz", title: "Rinforzando (rfz)", caption: "Marks a sharp, sudden reinforcement rather than a gradual fade.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.c, .natural, 5), 1.0, art: .accent, dyn: "rfz"), note(p(.g, .natural, 4), 1.0, dyn: "p")], tempoBPM: 88, tempoText: "Con spirito"), takeaway: "rfz = sudden reinforcing accent"),
                GuideVisualExample(id: "g5id-cal", title: "Perdendosi to a niente", caption: "Losing volume and momentum down into near-silence.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.e, .natural, 5), 1.0, dyn: "mp"), note(p(.c, .natural, 5), 1.0, dyn: "p"), note(p(.b, .natural, 4), 1.0, dyn: "pp"), note(p(.a, .natural, 4), 1.0, dyn: "ppp")], tempoBPM: 72, tempoText: "Perdendosi"), takeaway: "a niente = fade to nothing"),
            ]
        case "german-terms-5":
            return [
                GuideVisualExample(id: "g5ge-slow", title: "Langsam & ruhig", caption: "Slow, peaceful phrasing — spot the core tempo and mood words.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.e, .natural, 4), 1.5), note(p(.g, .natural, 4), 0.5), note(p(.f, .natural, 4), 1.0), note(p(.e, .natural, 4), 3.0, bar: true)], tempoBPM: 66, tempoText: "Langsam, ruhig"), takeaway: "Langsam = slow · ruhig = peaceful"),
                GuideVisualExample(id: "g5ge-fast", title: "Schnell & kräftig", caption: "Fast, strong, energetic articulation.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.c, .natural, 5), 0.5, art: .accent), note(p(.g, .natural, 4), 0.5), note(p(.e, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5)], tempoBPM: 132, tempoText: "Schnell, kräftig"), takeaway: "Schnell = fast · kräftig = strong"),
                GuideVisualExample(id: "g5ge-mod", title: "Mässig & mit Ausdruck", caption: "Moderate speed played warmly with deep expression.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, art: .tenuto), note(p(.a, .natural, 4), 1.0, art: .tenuto), note(p(.c, .natural, 5), 2.0, highlighted: true)], tempoBPM: 88, tempoText: "Mässig, mit Ausdruck"), takeaway: "mässig = moderate · Ausdruck = expression"),
            ]
        case "instrument-clefs-5":
            return [
                GuideVisualExample(id: "g5ic-ten", title: "Cello / bassoon in tenor", caption: "High passage written cleanly on tenor clef (Middle C on line 4).", stave: StaveScore(clef: .tenor, notes: [note(p(.g, .natural, 3), 1.0), note(p(.a, .natural, 3), 1.0), note(p(.c, .natural, 4), 1.0, highlighted: true), note(p(.e, .natural, 4), 1.0)], tempoBPM: 96, instrumentProgram: "cello"), takeaway: "Cello, bassoon & trombone read tenor clef"),
                GuideVisualExample(id: "g5ic-alt", title: "Viola in alto clef", caption: "Middle C sits on line 3 so viola phrases avoid ledger lines.", stave: StaveScore(clef: .alto, notes: [note(p(.f, .natural, 3), 1.0), note(p(.a, .natural, 3), 1.0), note(p(.c, .natural, 4), 1.0, highlighted: true), note(p(.g, .natural, 4), 1.0)], tempoBPM: 96, instrumentProgram: "cello"), takeaway: "Viola's home clef is alto"),
                GuideVisualExample(id: "g5ic-bas", title: "Double bass in bass clef", caption: "Sounds an octave lower than written to keep low notes readable.", stave: StaveScore(clef: .bass, notes: [note(p(.e, .natural, 2), 1.0), note(p(.g, .natural, 2), 1.0), note(p(.a, .natural, 2), 1.0), note(p(.c, .natural, 3), 1.0)], tempoBPM: 88, instrumentProgram: "cello"), takeaway: "Double bass sounds 1 octave lower"),
            ]
        case "instruments-5":
            return [
                GuideVisualExample(id: "g5in-cl", title: "B♭ clarinet (single reed)", caption: "Single-reed woodwind sounding a major 2nd lower than written.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 1.0), note(p(.e, .natural, 4), 1.0), note(p(.g, .natural, 4), 1.0), note(p(.c, .natural, 5), 1.0)], tempoBPM: 100, instrumentProgram: "clarinet"), takeaway: "Single reed = clarinet · double = oboe/bassoon"),
                GuideVisualExample(id: "g5in-fl", title: "Flute (air column)", caption: "Even built from metal, an open air column makes the flute woodwind.", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 5), 1.0), note(p(.a, .natural, 5), 1.0), note(p(.b, .natural, 5), 1.0), note(p(.c, .natural, 6), 1.0)], tempoBPM: 108, instrumentProgram: "flute"), takeaway: "Sound source decides the instrument family"),
                GuideVisualExample(id: "g5in-hn", title: "French horn in F (brass)", caption: "Lip-reed brass instrument sounding a perfect 5th lower than written.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 1.0), note(p(.e, .natural, 4), 1.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 92, instrumentProgram: "horn"), takeaway: "Lip-reed = brass · bow/pluck = strings"),
            ]
        case "music-in-context-5":
            return [
                repertoireExample(id: "g5x-1", title: "Reading a full score", caption: "Scan clef, key sig, time sig, bar numbers, and markings in order.", takeaway: "Follow the 4-step score checklist", excerptIndex: 8),
                repertoireExample(id: "g5x-2", title: "Comparing clefs & dynamics", caption: "Watch for ties, accidentals, and dynamic shifts across bars.", takeaway: "Apply key signature to every bar", excerptIndex: 9),
                repertoireExample(id: "g5x-3", title: "Spotting ornaments & metre", caption: "Combine bar comparison, intervals, and expressive terms calmly.", takeaway: "Verify bar numbers before answering", excerptIndex: 14),
            ]
        default:
            return nil
        }
    }
}
