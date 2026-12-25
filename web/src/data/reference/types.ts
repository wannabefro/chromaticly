export type ReferenceBlockStyle =
  | "cards"
  | "key-ladder"
  | "formula-cards"
  | "specimen"
  | "ladder"
  | "pairs"
  | "metre-families"
  | "harmony-keys"
  | "family-groups"
  | "compact-grid"
  | "semitone-ruler"
  | "degree-list"
  | "transposer-rows"
  | "vocal-ladder";

export type ReferenceCustomBlock =
  | "clef-cheat-sheet"
  | "musical-signs"
  | "note-values";

export interface ReferenceTable {
  caption?: string;
  display?: ReferenceBlockStyle;
  headers: string[];
  rows: string[][];
}

export interface ReferenceStave {
  caption: string;
  abc: string;
  note?: string;
  staffwidth?: number;
}

export interface ReferenceSection {
  id: string;
  heading: string;
  customBlock?: ReferenceCustomBlock;
  paragraphs?: string[];
  bullets?: string[];
  tables?: ReferenceTable[];
  staves?: ReferenceStave[];
  workedExample?: {
    title: string;
    steps: string[];
    answer: string;
  };
  tip?: string;
}

export interface ReferenceFaq {
  question: string;
  answer: string;
}

export interface RelatedLink {
  href: string;
  label: string;
  meta: string;
}

export interface ReferenceQuizItem {
  question: string;
  choices: {
    label: string;
    correct: boolean;
    explain: string;
  }[];
}

export type ReferenceVisualKind =
  | "circle-of-fifths"
  | "scales"
  | "clefs"
  | "transposition"
  | "rhythm"
  | "intervals"
  | "chords"
  | "ornaments"
  | "orchestra-satb";

export interface ReferenceTopic {
  slug: string;
  title: string;
  metaTitle: string;
  description: string;
  eyebrow: string;
  eyebrowTone?: "cobalt" | "amber" | "forest";
  strand: string;
  grades: string;
  heroImage: string;
  visualKind: ReferenceVisualKind;
  featureTag: string;
  lead: string;
  quickAnswer: string;
  cardSummary: string;
  educationalLevel: string;
  sections: ReferenceSection[];
  miniQuiz: ReferenceQuizItem[];
  pitfalls: string[];
  faqs: ReferenceFaq[];
  related: RelatedLink[];
}

export interface GradeScopeRow {
  area: string;
  added: string;
  cumulative?: string;
}

export interface GradeLessonSummary {
  title: string;
  strand: string;
  objectives: string[];
  smartTip: string;
  conceptTitle: string;
  conceptBody: string;
  didYouKnow: string;
}

export interface GradeStrandGroup {
  strandKey: string;
  strandLabel: string;
  lessons: GradeLessonSummary[];
}

export interface GradeSyllabusGuide {
  grade: 1 | 2 | 3 | 4 | 5;
  slug: string;
  title: string;
  metaTitle: string;
  description: string;
  eyebrow: string;
  eyebrowTone?: "cobalt" | "amber" | "forest";
  lead: string;
  quickAnswer: string;
  highlights: string;
  maxAccidentals: string;
  clefsSummary: string;
  lessonCount: number;
  newTermsCount: number;
  scopeRows: GradeScopeRow[];
  strandGroups: GradeStrandGroup[];
  pitfalls: string[];
  faqs: ReferenceFaq[];
  related: RelatedLink[];
}
