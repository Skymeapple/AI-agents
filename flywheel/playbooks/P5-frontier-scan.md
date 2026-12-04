# P5 Frontier scan ("top N unsolved problems in X" / "what's new this week")

**Use for:** top-10 lists, Science's 125 questions, weekly AI/research breakthroughs.
**Past runs:** top unsolved in math, cosmos, world, human, history, complexity; 125 questions;
AI Frontier Daily; AI App Radar.
**Default output:** ranked page; each item with status, last real progress (dated, sourced),
and the most promising attack.

1. **Selection rule first:** how items are ranked (importance × tractability × recent
   momentum) and the source list each item must appear in.
2. **For each item:** current status, latest dated development with URL, and what would
   change the status. Mark anything older than 12 months as "no recent progress".
3. **Second pass, past 30 days:** search for peer-reviewed papers (Nature, Science, Cell,
   journal sites) in the topic. Journals lag the news, so weekly scans miss them otherwise.
   (Learned 2026-12-04: AutoDNA, 4 Nov, was missed by a 7-day window.)
4. **Diff against last scan** (`knowledge/` findings with the same tag): what moved, what's new.
   The diff is the headline; the list is reference.
5. **Write back:** each "moved" item as a finding; each promising attack as a question.

**Success criterion template:** every item has a dated, retrieved source from the last 12 months
or an explicit "no recent progress".
