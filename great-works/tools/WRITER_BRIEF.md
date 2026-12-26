# Brief for content writers

You are writing bilingual (English + Simplified Chinese) content for 5-slide
PowerPoint decks about significant works in human history. You own ONE
category of 50 works in `data/master_list.json` (field `category`).

## Output
Write 5 files `data/parts/<CATEGORY>_1.json` ... `_5.json`, each a JSON array
of 10 entries, in master-list order. Write one file at a time, then run
`python tools/validate_part.py data/parts/<CATEGORY>_*.json` and fix every
problem it reports. Finish only when all 50 entries validate. Touch no other files.

## Entry schema
```json
{
 "id": "W001",
 "wiki": "Exact English Wikipedia article title for this work",
 "en": {
  "title": "Display title (may tidy the master-list title, keep it recognisable)",
  "creator": "Author / artist / builder / tradition",
  "date": "e.g. c. 2100-1200 BCE",
  "origin": "Place or culture, e.g. Mesopotamia (modern Iraq)",
  "form": "2-5 words, e.g. Epic poem; Oil painting; Scientific paper",
  "summary": "60-90 words. What it is, what it contains or shows, why it matters.",
  "context": ["3 bullets, each <= 24 words: who made it, when, why, under what circumstances"],
  "highlights": ["4 bullets, each <= 24 words: the key ideas, contents, structure or features"],
  "legacy": ["3 bullets, each <= 24 words: concrete influence on later people, fields, works"],
  "did_you_know": "One striking, well-established fact, <= 35 words"
 },
 "zh": { same keys, in natural Simplified Chinese }
}
```
Chinese limits: summary 100-160 characters; each bullet <= 48 characters;
did_you_know <= 75 characters. Use the standard established Chinese title and
names (e.g. 《伊利亚特》, 荷马); put book/artwork titles in 《》 inside running
text, but NOT in the `title` field itself. Chinese text is written as original
Chinese prose conveying the same facts, not a stiff word-for-word translation.

## Quality rules
- Accuracy first. State only well-established facts. Where scholars disagree
  or dates are uncertain, say "c.", "attributed to", "traditionally". Never
  invent quotations, numbers, dates or anecdotes. If unsure of a detail, leave
  it out and say something you are sure of.
- Concrete over generic: names, dates, places, specific ideas. No filler such
  as "a timeless masterpiece that continues to inspire".
- Bullets are complete, self-contained statements, no trailing full stop
  needed in English; Chinese bullets end without 。
- Neutral, encyclopedic tone, including for religious texts and for works
  with a troubling legacy (say plainly what the controversy is).
- `wiki` must be the title of the English Wikipedia article about the work
  itself (not the creator) wherever one exists, e.g. "Mona Lisa",
  "Symphony No. 5 (Beethoven)", "Epic of Gilgamesh". It is used to look up an
  illustration, so prefer the article whose lead image shows the work.
- Plain ASCII quotes inside JSON strings must be escaped; prefer typographic
  quotes or none. No markdown, no newlines inside strings.
- Do not use the network. Write from your own knowledge.
