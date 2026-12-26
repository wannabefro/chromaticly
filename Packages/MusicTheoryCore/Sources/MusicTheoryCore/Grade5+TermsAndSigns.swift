import Foundation

// MARK: - Terms, signs & instruments (10 marks)

extension Grade5QuestionGenerator {
    /// Same-category distractor meanings that are never synonyms of the target (confusable groups are excluded).
    static func termDistractors(for target: DeckTerm, in deck: [DeckTerm], rng: inout SeededRNG, key: (DeckTerm) -> String) -> [String] {
        let targetGroups = Set(target.confusableGroupIndices)
        let safe = deck.filter { candidate in
            candidate.meaning.lowercased() != target.meaning.lowercased()
                && candidate.term != target.term
                && targetGroups.isDisjoint(with: candidate.confusableGroupIndices)
        }
        let sameCategory = safe.filter { $0.category == target.category }.shuffled(using: &rng)
        let rest = safe.filter { $0.category != target.category }.shuffled(using: &rng)
        return (sameCategory + rest).map(key)
    }

    private static func termPool(_ ctx: GenContext, _ rng: inout SeededRNG, slug: String?, maxGrade: Int?) -> (DeckTerm, [DeckTerm])? {
        let all = CurriculumStore.shared.allTerms.filter { $0.grade <= (maxGrade ?? 5) }
        guard !all.isEmpty else { return nil }
        if let slug, let exact = all.last(where: { $0.slug == slug }) { return (exact, all) }
        // A meaning that repeats the term ("accent" → "accent the note") would give the answer away.
        let promptable = all.filter { !$0.meaning.lowercased().contains($0.term.lowercased()) }
        let newest = maxGrade ?? 5
        let pool = ctx.foundation
            ? promptable.filter { $0.grade <= 4 }
            : (rng.chance(0.6) ? promptable.filter { $0.grade == newest } : promptable)
        return (rng.pick(pool.nilIfEmpty ?? promptable.nilIfEmpty ?? all), all)
    }

    private static func signStave(for slug: String) -> StaveScore? {
        let g4 = Pitch(letter: .g, octave: 4)
        switch slug {
        case "staccato_dot":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 1.0, articulation: .staccato)])
        case "accent":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 1.0, articulation: .accent)])
        case "marcato_accent":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 1.0, articulation: .marcato)])
        case "tenuto":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 1.0, articulation: .tenuto)])
        case "pause":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, articulation: .fermata)])
        case "tie":
            return StaveScore(clef: .treble, notes: [
                StaveNote(pitches: [g4], duration: 1.0, tiedToNext: true),
                StaveNote(pitches: [g4], duration: 1.0),
            ])
        case "common_time":
            return StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4, style: .commonTime), notes: [])
        case "cut_common_time":
            return StaveScore(clef: .treble, timeSignature: TimeSignature(2, 2, style: .cutTime), notes: [])
        case "tr", "trill":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .trill)])
        case "turn":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .turn)])
        case "upper_mordent":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .upperMordent)])
        case "lower_mordent":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .lowerMordent)])
        case "acciaccatura":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .acciaccatura)])
        case "appoggiatura":
            return StaveScore(clef: .treble, notes: [StaveNote(pitches: [g4], duration: 2.0, ornament: .appoggiatura)])
        default:
            return nil
        }
    }

    static func termMeaning(_ ctx: GenContext, _ rng: inout SeededRNG, slug: String? = nil, maxGrade: Int? = nil) -> ExerciseQuestion {
        guard let picked = termPool(ctx, &rng, slug: slug, maxGrade: maxGrade) else { return ornament(ctx, &rng) }
        let (target, deck) = picked
        let engravedSign = target.category == "signs" ? signStave(for: target.slug) : nil
        let prompt: String = if engravedSign != nil {
            "What does this sign tell the performer?"
        } else if target.category == "signs" {
            "What does the sign \"\(target.term)\" tell the performer?"
        } else {
            "What does the \(target.language) term \"\(target.term)\" mean?"
        }
        return QuestionFactory.make(
            id: "g5_terms_\(ctx.seed)",
            section: .termsAndSigns,
            atomID: "term:\(target.slug)",
            prompt: prompt,
            stave: engravedSign,
            correct: target.meaning,
            distractors: termDistractors(for: target, in: deck, rng: &rng, key: \.meaning),
            rng: &rng,
            feedback: .init(
                category: .termConfusion,
                explanation: "\"\(target.term)\"\(target.languageNote) means \"\(target.meaning)\".",
                socratic: "Does \"\(target.term)\" describe speed, volume, or character? Look for a familiar root word.",
                chips: ["Speed, volume or mood?", "Look for a root word", "Walk me through it"]
            ),
            confusableGroupID: target.confusableGroupIndex.map { "terms_group_\($0)" },
            foundation: ctx.foundation,
            reason: ctx.reason
        )
    }

    static func termFromMeaning(_ ctx: GenContext, _ rng: inout SeededRNG, slug: String? = nil, maxGrade: Int? = nil) -> ExerciseQuestion {
        guard let picked = termPool(ctx, &rng, slug: slug, maxGrade: maxGrade) else { return ornament(ctx, &rng) }
        let (target, deck) = picked
        return QuestionFactory.make(
            id: "g5_terms_rev_\(ctx.seed)",
            section: .termsAndSigns,
            atomID: "term:\(target.slug)",
            prompt: "Which \(target.category == "signs" ? "sign" : "term") means \"\(target.meaning)\"?",
            stave: nil,
            correct: target.term,
            distractors: termDistractors(for: target, in: deck, rng: &rng, key: \.term),
            rng: &rng,
            feedback: .init(
                category: .termConfusion,
                explanation: "\"\(target.term)\"\(target.languageNote) means \"\(target.meaning)\".",
                socratic: "Translate each option in your head. Which one matches \"\(target.meaning)\" exactly?",
                chips: ["Translate each option", "Look for a root word", "Walk me through it"],
                perOption: { opt in
                    deck.first { $0.term == opt }.map { "\"\(opt)\" means \"\($0.meaning)\". The term meaning \"\(target.meaning)\" is \"\(target.term)\"." }
                }
            ),
            confusableGroupID: target.confusableGroupIndex.map { "terms_group_\($0)" },
            reason: ctx.reason
        )
    }

    static func ornament(_ ctx: GenContext, _ rng: inout SeededRNG, target: String? = nil, clefs: [Clef] = Clef.allCases) -> ExerciseQuestion {
        // (atom key, name, description, most-confusable partners, ornament enum)
        let ornaments: [(String, String, String, [String], StaveOrnament)] = [
            ("trill", "Trill", "a rapid alternation between the written note and the note above it", ["Upper mordent", "Turn"], .trill),
            ("turn", "Turn", "the note above, the written note, the note below, then the written note again", ["Upper mordent", "Lower mordent"], .turn),
            ("upper_mordent", "Upper mordent", "the written note, the note above, then the written note again, played quickly", ["Lower mordent", "Trill"], .upperMordent),
            ("lower_mordent", "Lower mordent", "the written note, the note below, then the written note again, played quickly", ["Upper mordent", "Turn"], .lowerMordent),
            ("acciaccatura", "Acciaccatura", "a small note with a slash through its stem, squeezed in as quickly as possible before the main note", ["Appoggiatura", "Lower mordent"], .acciaccatura),
            ("appoggiatura", "Appoggiatura", "a small note without a slash that leans on the beat, usually taking half the main note's value", ["Acciaccatura", "Turn"], .appoggiatura),
        ]
        let chosen = ornaments.first { $0.0 == target } ?? rng.pick(ornaments)
        let allNames = ornaments.map(\.1)
        let descriptionFor = Dictionary(uniqueKeysWithValues: ornaments.map { ($0.1, $0.2) })
        let feedback = QuestionFactory.Feedback(
            category: .termConfusion,
            explanation: "\(chosen.1): \(chosen.2).",
            socratic: "Look carefully at the ornament symbol — does it move above or below, and is there a slash through the grace note stem?",
            chips: ["Above or below?", "Slash or no slash?", "Walk me through it"],
            perOption: { opt in
                if let d = descriptionFor[opt] { return "\(opt) is \(d). The ornament shown is the \(chosen.1.lowercased())." }
                if let name = descriptionFor.first(where: { $0.value.prefix(1).uppercased() + $0.value.dropFirst() == opt })?.key {
                    return "That describes the \(name.lowercased()). \(chosen.1): \(chosen.2)."
                }
                return nil
            }
        )
        let clef: Clef = rng.pick(clefs)
        let mainPos = rng.int(in: 2...6)
        let mainPitch = clef.pitch(atPosition: mainPos)
        let noteUp = clef.pitch(atPosition: mainPos + 1)
        let noteDown = clef.pitch(atPosition: mainPos - 1)
        let ornStave = StaveScore(
            clef: clef,
            notes: [StaveNote(pitches: [mainPitch], duration: 2.0, ornament: chosen.4)]
        )
        if rng.chance(0.55) {
            return QuestionFactory.make(
                id: "g5_ornament_\(ctx.seed)",
                section: .termsAndSigns,
                atomID: "ornament:\(chosen.0):written_to_sign",
                prompt: "Name the ornament written on this note.",
                stave: ornStave,
                correct: chosen.1,
                distractors: chosen.3 + allNames.filter { $0 != chosen.1 }.shuffled(using: &rng),
                rng: &rng,
                feedback: feedback,
                confusableGroupID: "ornaments_grade5",
                reason: ctx.reason
            )
        }
        // Written-out realization on the stave -> pick the matching ornament sign/name.
        let realization: [StaveNote] = switch chosen.4 {
        case .trill:
            [mainPitch, noteUp, mainPitch, noteUp, mainPitch, noteUp].map { StaveNote(pitches: [$0], duration: 0.25) }
        case .turn:
            [noteUp, mainPitch, noteDown, mainPitch].map { StaveNote(pitches: [$0], duration: 0.5) }
        case .upperMordent:
            [StaveNote(pitches: [mainPitch], duration: 0.25), StaveNote(pitches: [noteUp], duration: 0.25), StaveNote(pitches: [mainPitch], duration: 1.5)]
        case .lowerMordent:
            [StaveNote(pitches: [mainPitch], duration: 0.25), StaveNote(pitches: [noteDown], duration: 0.25), StaveNote(pitches: [mainPitch], duration: 1.5)]
        case .acciaccatura:
            [StaveNote(pitches: [noteUp], duration: 0.25), StaveNote(pitches: [mainPitch], duration: 1.75)]
        case .appoggiatura:
            [StaveNote(pitches: [noteUp], duration: 1.0), StaveNote(pitches: [mainPitch], duration: 1.0)]
        }
        let partnerSet = Set(chosen.3)
        let partnerTuples = chosen.3.compactMap { name in ornaments.first { $0.1 == name } }
        let remainingTuples = ornaments.filter { $0.0 != chosen.0 && !partnerSet.contains($0.1) }.shuffled(using: &rng)
        let distractorOrnaments = partnerTuples + remainingTuples
        return QuestionFactory.make(
            id: "g5_ornament_desc_\(ctx.seed)",
            section: .termsAndSigns,
            atomID: "ornament:\(chosen.0):written_to_sign",
            prompt: "Which ornament could replace this written-out phrase?",
            stave: StaveScore(clef: clef, notes: realization),
            correct: chosen.1,
            distractors: distractorOrnaments.map(\.1),
            rng: &rng,
            feedback: feedback,
            confusableGroupID: "ornaments_grade5",
            reason: ctx.reason,
            correctStave: ornStave,
            distractorStaves: distractorOrnaments.map { StaveScore(clef: clef, notes: [StaveNote(pitches: [mainPitch], duration: 2.0, ornament: $0.4)]) }
        )
    }

    private struct InstrumentItem {
        let atom: String
        let prompt: String
        let answer: String
        let distractors: [String]
        let explanation: String
    }

    private static let instrumentItems: [InstrumentItem] = [
        .init(atom: "satb_voice:soprano", prompt: "In an SATB short score, which voice is written on the upper stave with stems pointing up?", answer: "Soprano", distractors: ["Alto", "Tenor", "Bass"], explanation: "In short score, soprano and alto share the treble stave (soprano stems up, alto stems down); tenor and bass share the bass stave (tenor up, bass down)."),
        .init(atom: "satb_voice:alto", prompt: "In an SATB short score, which voice is written on the upper stave with stems pointing down?", answer: "Alto", distractors: ["Soprano", "Tenor", "Bass"], explanation: "In short score, soprano and alto share the treble stave (soprano stems up, alto stems down); tenor and bass share the bass stave (tenor up, bass down)."),
        .init(atom: "satb_voice:tenor", prompt: "In an SATB short score, which voice is written on the lower stave with stems pointing up?", answer: "Tenor", distractors: ["Bass", "Alto", "Soprano"], explanation: "In short score, soprano and alto share the treble stave (soprano stems up, alto stems down); tenor and bass share the bass stave (tenor up, bass down)."),
        .init(atom: "satb_voice:bass", prompt: "In an SATB short score, which voice is written on the lower stave with stems pointing down?", answer: "Bass", distractors: ["Tenor", "Alto", "Soprano"], explanation: "In short score, soprano and alto share the treble stave (soprano stems up, alto stems down); tenor and bass share the bass stave (tenor up, bass down)."),
        .init(atom: "voice_type:soprano", prompt: "Which is the highest female voice?", answer: "Soprano", distractors: ["Mezzo-soprano", "Contralto", "Tenor"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "voice_type:mezzo-soprano", prompt: "Which female voice lies between soprano and contralto?", answer: "Mezzo-soprano", distractors: ["Soprano", "Contralto", "Baritone"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "voice_type:contralto", prompt: "Which is the lowest female voice?", answer: "Contralto", distractors: ["Mezzo-soprano", "Soprano", "Tenor"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "voice_type:tenor", prompt: "Which is the highest of the standard male voices?", answer: "Tenor", distractors: ["Baritone", "Bass", "Contralto"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "voice_type:baritone", prompt: "Which male voice lies between tenor and bass?", answer: "Baritone", distractors: ["Tenor", "Bass", "Mezzo-soprano"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "voice_type:bass", prompt: "Which is the lowest male voice?", answer: "Bass", distractors: ["Baritone", "Tenor", "Contralto"], explanation: "From high to low: soprano, mezzo-soprano, contralto (female); tenor, baritone, bass (male)."),
        .init(atom: "instrument_clef_upper:cello", prompt: "Which of these instruments reads the bass clef but switches to the tenor clef for higher notes?", answer: "Cello", distractors: ["Viola", "Violin", "Flute"], explanation: "The cello, bassoon and trombone read the bass clef and use the tenor clef for their higher notes. The viola mainly reads the alto clef."),
        .init(atom: "instrument_clef_upper:bassoon", prompt: "Which woodwind instrument reads the bass clef and uses the tenor clef for higher notes?", answer: "Bassoon", distractors: ["Oboe", "Clarinet", "Flute"], explanation: "The cello, bassoon and trombone read the bass clef and use the tenor clef for their higher notes."),
        .init(atom: "instrument_clef_upper:trombone", prompt: "Which brass instrument reads the bass clef and uses the tenor clef for higher notes?", answer: "Trombone", distractors: ["Trumpet", "Horn", "Cornet"], explanation: "The cello, bassoon and trombone read the bass clef and use the tenor clef for their higher notes."),
        .init(atom: "instrument_sound:violin", prompt: "How does a violin produce its sound?", answer: "Bowed or plucked strings", distractors: ["Blowing through a double reed", "Buzzing the lips into a mouthpiece", "Striking a stretched skin"], explanation: "The violin is a string instrument: its strings are bowed (arco) or plucked (pizzicato)."),
        .init(atom: "instrument_sound:flute", prompt: "How does a flute produce its sound?", answer: "Blowing across an opening, with no reed", distractors: ["Blowing through a single reed", "Blowing through a double reed", "Buzzing the lips into a mouthpiece"], explanation: "The flute has no reed: the player blows across the embouchure hole."),
        .init(atom: "instrument_sound:oboe", prompt: "How does an oboe produce its sound?", answer: "Blowing through a double reed", distractors: ["Blowing through a single reed", "Blowing across an opening, with no reed", "Buzzing the lips into a mouthpiece"], explanation: "The oboe, cor anglais and bassoon are double-reed instruments; the clarinet uses a single reed."),
        .init(atom: "instrument_sound:clarinet", prompt: "How does a clarinet produce its sound?", answer: "Blowing through a single reed", distractors: ["Blowing through a double reed", "Blowing across an opening, with no reed", "Buzzing the lips into a mouthpiece"], explanation: "The clarinet is a single-reed instrument; the oboe and bassoon use double reeds."),
        .init(atom: "instrument_sound:trumpet", prompt: "How does a trumpet produce its sound?", answer: "Buzzing the lips into a mouthpiece", distractors: ["Blowing through a single reed", "Blowing through a double reed", "Bowed or plucked strings"], explanation: "Brass players buzz their lips into a cup-shaped mouthpiece."),
        .init(atom: "instrument_sound:timpani", prompt: "Which statement about the timpani is correct?", answer: "Struck with sticks, and tuned to definite pitches", distractors: ["Struck with sticks, with no definite pitch", "Plucked, and tuned to definite pitches", "Bowed, with no definite pitch"], explanation: "Timpani are struck with sticks and, unlike the side drum or cymbals, are tuned to definite pitches."),
        .init(atom: "instrument:con_sordino", prompt: "What does \"con sordino\" tell an orchestral player to do?", answer: "Play with a mute", distractors: ["Play with the bow", "Pluck the strings", "Remove the mute"], explanation: "Con sordino means \"with a mute\"; senza sordino means \"without a mute\"."),
        .init(atom: "instrument:pizzicato", prompt: "What does \"pizzicato\" tell a string player to do?", answer: "Pluck the strings", distractors: ["Play with the bow", "Play with a mute", "Play near the bridge"], explanation: "Pizzicato means pluck the strings; arco means return to using the bow."),
        .init(atom: "instrument:arco", prompt: "What does \"arco\" tell a string player to do?", answer: "Play with the bow", distractors: ["Pluck the strings", "Play with a mute", "Play very quietly"], explanation: "Arco means play with the bow, usually after a pizzicato passage."),
        .init(atom: "instrument:double_reed", prompt: "Which of these is a double-reed instrument?", answer: "Bassoon", distractors: ["Clarinet", "Flute", "Trumpet"], explanation: "The oboe, cor anglais and bassoon use double reeds; the clarinet uses a single reed and the flute has none."),
        .init(atom: "instrument:transposing", prompt: "Which of these instruments is a transposing instrument?", answer: "Clarinet in B♭", distractors: ["Flute", "Oboe", "Trombone"], explanation: "A clarinet in B♭ sounds a major 2nd lower than written. The flute, oboe and trombone sound at written pitch."),
        .init(atom: "instrument:trombone", prompt: "Which brass instrument sounds at written pitch and normally reads the bass clef?", answer: "Trombone", distractors: ["Horn in F", "Trumpet in B♭", "Cornet in B♭"], explanation: "The trombone is non-transposing and reads the bass (and tenor) clef. Horns, trumpets and cornets are usually transposing."),
        .init(atom: "instrument:double_bass", prompt: "Which string instrument sounds an octave lower than written?", answer: "Double bass", distractors: ["Cello", "Viola", "Violin"], explanation: "The double bass is written an octave higher than it sounds, to avoid lots of ledger lines."),
        .init(atom: "instrument:piccolo", prompt: "Which woodwind instrument sounds an octave higher than written?", answer: "Piccolo", distractors: ["Flute", "Oboe", "Bassoon"], explanation: "The piccolo is written an octave lower than it sounds, to avoid lots of ledger lines."),
        .init(atom: "instrument:viola_clef", prompt: "Which clef does the viola mainly read?", answer: "Alto clef", distractors: ["Tenor clef", "Bass clef", "Treble clef"], explanation: "The viola mainly reads the alto clef, switching to the treble clef for high passages."),
        .init(atom: "instrument:percussion_pitch", prompt: "Which of these percussion instruments plays definite pitches?", answer: "Xylophone", distractors: ["Side drum", "Cymbals", "Bass drum"], explanation: "Tuned percussion like the xylophone, glockenspiel and timpani play definite pitches; drums and cymbals don't."),
        .init(atom: "instrument:harp", prompt: "Which orchestral instrument uses seven foot pedals to alter the pitch of its strings?", answer: "Harp", distractors: ["Cello", "Harpsichord", "Timpani"], explanation: "The concert harp uses seven pedals (one per letter name) to play sharps, naturals, and flats."),
        .init(atom: "instrument:tuba", prompt: "Which is the lowest-pitched instrument of the standard brass family?", answer: "Tuba", distractors: ["Trombone", "Horn in F", "Trumpet"], explanation: "From highest to lowest brass: trumpet, French horn, trombone, tuba."),
        .init(atom: "instrument:cor_anglais", prompt: "Which woodwind instrument is pitched a perfect 5th lower than the oboe and uses a double reed?", answer: "Cor anglais", distractors: ["Clarinet in A", "Bassoon", "Flute"], explanation: "The cor anglais (English horn) is a transposing double-reed instrument sounding a perfect 5th lower than written."),
        .init(atom: "instrument:bass_clarinet", prompt: "Which single-reed woodwind instrument is the lowest-pitched member commonly used in the clarinet family?", answer: "Bass clarinet", distractors: ["Bassoon", "Cor anglais", "Piccolo"], explanation: "The bass clarinet is a single-reed transposing instrument in B♭ sounding an octave (plus a major 2nd) below written pitch."),
        .init(atom: "instrument:pitch_order_strings", prompt: "Which string instrument is higher in pitch than a cello but lower than a violin?", answer: "Viola", distractors: ["Double bass", "Bassoon", "Harp"], explanation: "From highest to lowest orchestral strings: violin, viola, cello, double bass."),
        .init(atom: "instrument:pitch_order_woodwind", prompt: "Which woodwind instrument sounds higher than a bassoon but uses the same double reed?", answer: "Oboe", distractors: ["Flute", "Clarinet", "Horn in F"], explanation: "Oboe, cor anglais, and bassoon are all double-reed instruments; the oboe is the highest of the three."),
        .init(atom: "instrument:md_ms", prompt: "In piano music, what do \"m.d.\" and \"m.s.\" instruct the player to do?", answer: "Right hand (m.d.) and left hand (m.s.)", distractors: ["Slow down (m.d.) and speed up (m.s.)", "Very soft (m.d.) and very loud (m.s.)", "Play muted (m.d.) and unmuted (m.s.)"], explanation: "m.d. stands for mano destra (right hand) and m.s. stands for mano sinistra (left hand)."),
        .init(atom: "instrument:divisi_unis", prompt: "In orchestral string music, what does \"divisi\" followed later by \"unis.\" mean?", answer: "Divide the section into separate parts, then play together again", distractors: ["Play detached, then smoothly", "Play with mutes, then without mutes", "Pluck the strings, then use the bow"], explanation: "Divisi (div.) tells players on a shared part to split between notes; unisono (unis.) brings them back to the same line."),
        .init(atom: "instrument:alto_sax_eb", prompt: "An alto saxophone in E♭ sounds how far below its written pitch?", answer: "A major 6th lower", distractors: ["A major 2nd lower", "A minor 3rd lower", "A perfect 5th lower"], explanation: "When an alto saxophone in E♭ plays a written C, it sounds E♭ — a major 6th lower. (B♭ = major 2nd, A = minor 3rd, F = perfect 5th.)"),
        .init(atom: "instrument:eb_clarinet", prompt: "Unlike B♭ and A clarinets, how does the clarinet in E♭ sound compared with its written note?", answer: "A minor 3rd higher", distractors: ["A major 2nd lower", "A minor 3rd lower", "A perfect 5th lower"], explanation: "The small E♭ clarinet transposes UP: written C sounds E♭, a minor 3rd higher."),
        .init(atom: "voice_type:tenor_clef_8vb", prompt: "When tenor voice music is written in the treble clef with a small 8 underneath, how does it sound?", answer: "An octave lower than written", distractors: ["At the same pitch as written", "An octave higher than written", "A major 2nd lower than written"], explanation: "The sub-octave treble clef (with an 8 below) keeps the tenor voice readable on the treble stave while sounding an octave lower."),
        .init(atom: "voice_type:bass_range_clef", prompt: "Which standard choir voice normally reads the bass clef in both short and open score?", answer: "Bass", distractors: ["Soprano", "Alto", "Mezzo-soprano"], explanation: "Bass (and tenor in short score) uses the bass clef; soprano and alto read the treble clef."),
    ]

    static func instrumentsAndVoices(_ ctx: GenContext, _ rng: inout SeededRNG, atomFamily: String? = nil, target: String? = nil) -> ExerciseQuestion {
        let exact = instrumentItems.filter { item in
            guard let atomFamily, let target else { return false }
            return item.atom == "\(atomFamily):\(target)"
        }
        let family = instrumentItems.filter { item in atomFamily.map { item.atom.hasPrefix("\($0):") } ?? false }
        // SATB short-score questions belong to the pitch strand in the curriculum.
        let general = instrumentItems.filter { !$0.atom.hasPrefix("satb_voice:") }
        let item = rng.pick(!exact.isEmpty ? exact : (!family.isEmpty ? family : general))
        return QuestionFactory.make(
            id: "g5_instrument_\(ctx.seed)",
            section: item.atom.hasPrefix("satb_voice:") ? .pitchAndTransposition : .termsAndSigns,
            atomID: item.atom,
            prompt: item.prompt,
            stave: nil,
            correct: item.answer,
            distractors: item.distractors,
            rng: &rng,
            feedback: .init(
                category: .termConfusion,
                explanation: item.explanation,
                socratic: "Think about the instrument family, how it makes its sound, and which clef it reads.",
                chips: ["Which family?", "How is sound made?", "Walk me through it"]
            ),
            confusableGroupID: "orchestral_instruments",
            reason: ctx.reason
        )
    }
}
