import { PITCH_TOPICS } from "./topics-pitch";
import { RHYTHM_HARMONY_TOPICS } from "./topics-rhythm-harmony";
import { TERMS_CONTEXT_TOPICS } from "./topics-terms-context";
import { GRADE_GUIDES } from "./grades";
import type { ReferenceTopic } from "./types";

export const REFERENCE_TOPICS: ReferenceTopic[] = [
  ...PITCH_TOPICS,
  ...RHYTHM_HARMONY_TOPICS,
  ...TERMS_CONTEXT_TOPICS,
];

export const TERMS_GUIDE_META = {
  slug: "italian-french-german-terms",
  href: "/reference/italian-french-german-terms",
  title: "Italian, French & German Musical Terms Dictionary (139 Entries)",
  strand: "Terms & Signs",
  grades: "Grades 1–5",
  heroImage: "/images/reference/chromaticly-ref-terms.webp",
  featureTag: "Flashcards & Filters",
  cardSummary: "Search and filter all 101 Italian, 6 French, 6 German terms, 19 signs, and 7 UK/US note values by grade—plus flashcard study mode and exam traps.",
};

export { GRADE_GUIDES };
export * from "./types";
