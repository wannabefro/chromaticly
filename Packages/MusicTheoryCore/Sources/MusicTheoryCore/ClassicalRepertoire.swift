import Foundation

/// Curated public-domain 4-bar classical excerpts (Bach, Mozart, Beethoven, Schubert, Schumann, Brahms, Dvořák)
/// used for Grade 5 (and cumulative Grades 1–4) Music in Context questions.
public struct RepertoireExcerpt: Sendable {
    public let composer: String
    public let workTitle: String
    public let clef: Clef
    public let key: KeySignature
    public let timeSignature: TimeSignature
    public let metreKind: String
    public let metreBeats: String
    public let tempoText: String
    public let dynamicMark: String
    public let notes: [StaveNote]
    public let restBar: Int?
    public let tieBar: Int?
    public let tonicTriadBar: Int?
    public let repeatedRhythmPair: (Int, Int)?
    public let hasFermataEnd: Bool

    public var attribution: String { "\(composer), \(workTitle)" }
}

public enum ClassicalRepertoire {
    private static func n(_ letter: NoteLetter, _ acc: Accidental = .natural, _ oct: Int, _ dur: Double, bar: Bool = false, tied: Bool = false, art: StaveArticulation? = nil) -> StaveNote {
        StaveNote(pitches: [Pitch(letter: letter, accidental: acc, octave: oct)], duration: dur, barlineBefore: bar, articulation: art, tiedToNext: tied)
    }

    private static func rest(_ dur: Double, bar: Bool = false) -> StaveNote {
        StaveNote(pitches: [], duration: dur, isRest: true, barlineBefore: bar)
    }

    public static let excerpts: [RepertoireExcerpt] = [
        // 1. Bach — Minuet in G, BWV Anh. 114 (G major, 3/4, Treble)
        RepertoireExcerpt(
            composer: "Bach",
            workTitle: "Minuet in G, BWV Anh. 114",
            clef: .treble,
            key: KeySignature.from(id: "G_major")!,
            timeSignature: TimeSignature(3, 4),
            metreKind: "Simple",
            metreBeats: "triple",
            tempoText: "Moderato",
            dynamicMark: "mf",
            notes: [
                n(.d, .natural, 5, 1), n(.g, .natural, 4, 0.5), n(.a, .natural, 4, 0.5), n(.b, .natural, 4, 0.5), n(.c, .natural, 5, 0.5),
                n(.d, .natural, 5, 1, bar: true), n(.g, .natural, 4, 1), n(.g, .natural, 4, 1),
                n(.e, .natural, 5, 1, bar: true), n(.c, .natural, 5, 0.5), n(.d, .natural, 5, 0.5), n(.e, .natural, 5, 0.5), n(.f, .sharp, 5, 0.5),
                n(.g, .natural, 5, 3, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 2. Bach — Invention No. 1, BWV 772 (C major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Bach",
            workTitle: "Invention No. 1, BWV 772",
            clef: .treble,
            key: KeySignature.from(id: "C_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Allegro",
            dynamicMark: "f",
            notes: [
                rest(0.5), n(.c, .natural, 4, 0.5), n(.d, .natural, 4, 0.5), n(.e, .natural, 4, 0.5), n(.f, .natural, 4, 2),
                n(.g, .natural, 4, 1, bar: true), n(.c, .natural, 5, 1), n(.b, .natural, 4, 1), n(.c, .natural, 5, 1),
                n(.d, .natural, 5, 1, bar: true), n(.g, .natural, 4, 1), n(.e, .natural, 4, 2),
                n(.c, .natural, 4, 4, bar: true),
            ],
            restBar: 1,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: nil,
            hasFermataEnd: false
        ),
        // 3. Bach — Cello Suite No. 1 Prelude, BWV 1007 (G major, 4/4, Bass)
        RepertoireExcerpt(
            composer: "Bach",
            workTitle: "Cello Suite No. 1, BWV 1007",
            clef: .bass,
            key: KeySignature.from(id: "G_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Andante",
            dynamicMark: "mf",
            notes: [
                n(.g, .natural, 2, 1), n(.d, .natural, 3, 1), n(.b, .natural, 3, 1), n(.g, .natural, 3, 1),
                n(.g, .natural, 2, 1, bar: true), n(.e, .natural, 3, 1), n(.c, .natural, 4, 1), n(.a, .natural, 3, 1),
                n(.g, .natural, 2, 1, bar: true), n(.f, .sharp, 3, 1), n(.c, .natural, 4, 1), n(.a, .natural, 3, 1),
                n(.g, .natural, 2, 4, bar: true, art: .fermata),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: 1,
            repeatedRhythmPair: (1, 2),
            hasFermataEnd: true
        ),
        // 4. Mozart — Eine kleine Nachtmusik, K. 525 (G major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Mozart",
            workTitle: "Eine kleine Nachtmusik, K. 525",
            clef: .treble,
            key: KeySignature.from(id: "G_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Allegro",
            dynamicMark: "f",
            notes: [
                n(.g, .natural, 4, 1), rest(0.5), n(.d, .natural, 4, 0.5), n(.g, .natural, 4, 2),
                n(.g, .natural, 4, 0.5, bar: true), n(.b, .natural, 4, 0.5), n(.d, .natural, 5, 1), n(.g, .natural, 4, 2),
                n(.c, .natural, 5, 1, bar: true), rest(0.5), n(.a, .natural, 4, 0.5), n(.f, .sharp, 4, 2),
                n(.g, .natural, 4, 4, bar: true),
            ],
            restBar: 1,
            tieBar: nil,
            tonicTriadBar: 2,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 5. Mozart — Piano Sonata in C, K. 545 (C major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Mozart",
            workTitle: "Sonata in C, K. 545",
            clef: .treble,
            key: KeySignature.from(id: "C_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Allegro",
            dynamicMark: "p",
            notes: [
                n(.c, .natural, 5, 2), n(.e, .natural, 5, 1), n(.g, .natural, 4, 1),
                n(.b, .natural, 4, 1.5, bar: true), n(.c, .natural, 5, 0.5), n(.d, .natural, 5, 0.5), n(.c, .natural, 5, 1.5),
                n(.a, .natural, 5, 2, bar: true), n(.g, .natural, 5, 1), n(.c, .natural, 5, 1),
                n(.c, .natural, 5, 4, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: 1,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 6. Beethoven — Für Elise, WoO 59 (A minor, 3/8, Treble)
        RepertoireExcerpt(
            composer: "Beethoven",
            workTitle: "Für Elise, WoO 59",
            clef: .treble,
            key: KeySignature.from(id: "A_minor")!,
            timeSignature: TimeSignature(3, 8),
            metreKind: "Simple",
            metreBeats: "triple",
            tempoText: "Poco moto",
            dynamicMark: "pp",
            notes: [
                n(.e, .natural, 5, 0.5), n(.d, .sharp, 5, 0.5), n(.e, .natural, 5, 0.5),
                n(.d, .sharp, 5, 0.5, bar: true), n(.e, .natural, 5, 0.5), n(.b, .natural, 4, 0.5),
                n(.d, .natural, 5, 0.5, bar: true), n(.c, .natural, 5, 0.5), rest(0.5),
                n(.a, .natural, 4, 1.5, bar: true),
            ],
            restBar: 3,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: (1, 2),
            hasFermataEnd: false
        ),
        // 7. Beethoven — Ode to Joy, Symphony No. 9 (D major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Beethoven",
            workTitle: "Symphony No. 9",
            clef: .treble,
            key: KeySignature.from(id: "D_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Allegro assai",
            dynamicMark: "f",
            notes: [
                n(.f, .sharp, 4, 1), n(.f, .sharp, 4, 1), n(.g, .natural, 4, 1), n(.a, .natural, 4, 1),
                n(.a, .natural, 4, 1, bar: true), n(.g, .natural, 4, 1), n(.f, .sharp, 4, 1), n(.e, .natural, 4, 1),
                n(.d, .natural, 4, 1, bar: true), n(.d, .natural, 4, 1), n(.e, .natural, 4, 1), n(.f, .sharp, 4, 1),
                n(.d, .natural, 4, 4, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: (1, 2),
            hasFermataEnd: false
        ),
        // 8. Schubert — Piano Quintet in A "Trout", D. 667 (A major, 2/4, Treble)
        RepertoireExcerpt(
            composer: "Schubert",
            workTitle: "The Trout, D. 667",
            clef: .treble,
            key: KeySignature.from(id: "A_major")!,
            timeSignature: TimeSignature(2, 4),
            metreKind: "Simple",
            metreBeats: "duple",
            tempoText: "Andantino",
            dynamicMark: "p",
            notes: [
                n(.a, .natural, 4, 0.5), n(.c, .sharp, 5, 0.5), n(.c, .sharp, 5, 0.5), n(.e, .natural, 5, 0.5),
                n(.e, .natural, 5, 1, bar: true), n(.c, .sharp, 5, 1),
                n(.a, .natural, 4, 0.5, bar: true), n(.c, .sharp, 5, 0.5), n(.b, .natural, 4, 0.5), n(.e, .natural, 4, 0.5),
                n(.a, .natural, 4, 2, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: 1,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 9. Schumann — The Happy Farmer, Op. 68 No. 10 (F major, 4/4, Bass)
        RepertoireExcerpt(
            composer: "Schumann",
            workTitle: "The Happy Farmer, Op. 68",
            clef: .bass,
            key: KeySignature.from(id: "F_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Allegro giocoso",
            dynamicMark: "f",
            notes: [
                n(.f, .natural, 3, 1), n(.a, .natural, 3, 1), n(.c, .natural, 4, 1), n(.a, .natural, 3, 1),
                n(.b, .flat, 3, 1.5, bar: true), n(.a, .natural, 3, 0.5), n(.g, .natural, 3, 2),
                n(.e, .natural, 3, 1, bar: true), n(.g, .natural, 3, 1), n(.b, .flat, 3, 1), n(.g, .natural, 3, 1),
                n(.f, .natural, 3, 4, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: 1,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 10. Schumann — Melody, Op. 68 No. 1 (C major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Schumann",
            workTitle: "Melody, Op. 68 No. 1",
            clef: .treble,
            key: KeySignature.from(id: "C_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Moderato",
            dynamicMark: "p",
            notes: [
                n(.e, .natural, 5, 1), n(.d, .natural, 5, 1), n(.c, .natural, 5, 1), n(.b, .natural, 4, 1),
                n(.c, .natural, 5, 1, bar: true), n(.e, .natural, 5, 1), n(.g, .natural, 5, 2),
                n(.f, .natural, 5, 1, bar: true), n(.e, .natural, 5, 1), n(.d, .natural, 5, 1, tied: true), n(.d, .natural, 5, 1),
                n(.c, .natural, 5, 4, bar: true),
            ],
            restBar: nil,
            tieBar: 3,
            tonicTriadBar: 2,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: false
        ),
        // 11. Brahms — Wiegenlied, Op. 49 No. 4 (E♭ major, 3/4, Treble)
        RepertoireExcerpt(
            composer: "Brahms",
            workTitle: "Wiegenlied, Op. 49 No. 4",
            clef: .treble,
            key: KeySignature.from(id: "Eb_major")!,
            timeSignature: TimeSignature(3, 4),
            metreKind: "Simple",
            metreBeats: "triple",
            tempoText: "Andante",
            dynamicMark: "p",
            notes: [
                n(.g, .natural, 4, 1), n(.g, .natural, 4, 1), n(.b, .flat, 4, 1),
                n(.g, .natural, 4, 1.5, bar: true), n(.g, .natural, 4, 0.5), n(.b, .flat, 4, 1),
                n(.g, .natural, 4, 0.5, bar: true), n(.b, .flat, 4, 0.5), n(.e, .flat, 5, 1), n(.d, .natural, 5, 1),
                n(.e, .flat, 5, 3, bar: true),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: nil,
            hasFermataEnd: false
        ),
        // 12. Dvořák — Symphony No. 9 "Largo" (D♭ major, 4/4, Treble)
        RepertoireExcerpt(
            composer: "Dvořák",
            workTitle: "New World Largo, Op. 95",
            clef: .treble,
            key: KeySignature.from(id: "Db_major")!,
            timeSignature: TimeSignature(4, 4),
            metreKind: "Simple",
            metreBeats: "quadruple",
            tempoText: "Largo",
            dynamicMark: "pp",
            notes: [
                n(.f, .natural, 4, 1.5), n(.a, .flat, 4, 0.5), n(.a, .flat, 4, 2),
                n(.f, .natural, 4, 1.5, bar: true), n(.e, .flat, 4, 0.5), n(.d, .flat, 4, 2),
                n(.e, .flat, 4, 1, bar: true), n(.f, .natural, 4, 1), n(.a, .flat, 4, 1), n(.f, .natural, 4, 1),
                n(.d, .flat, 4, 4, bar: true, art: .fermata),
            ],
            restBar: nil,
            tieBar: nil,
            tonicTriadBar: nil,
            repeatedRhythmPair: (1, 2),
            hasFermataEnd: true
        ),
    ]
}
