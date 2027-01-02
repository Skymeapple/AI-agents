# Principles learned across sessions

Each principle is backed by results from more than one session. The loop reads this
before planning, and edits it when new evidence confirms, narrows or refutes a line.
Format: claim, then evidence (session or artifact), then what it changes in how we work.

## About the world (substantive findings)

**K1. 10x is reached in software pipelines, almost never in physical systems.**
Software and compute: cosmology likelihood 13.5x with unchanged science numbers;
paper conversion 9–133x faster than an expert; scalable discovery 21x at 12k works.
Physical: EV concept 3.7x energy per km; reusable rocket ~$145/kg, short of 10x; enterprise
processes 1.1–1.5x (2–3x if redesigned); AI training 2–3x compounded; product development
2–3x in regulated sectors; tensile-test prediction capped at 3–5x by 3% repeatability.
→ When a 10x brief targets hardware, the first deliverable is the bottleneck decomposition,
and the honest ceiling is stated up front.

**K2. The binding constraint is the slow loop, not compute.**
AI-accelerated science needs experiments cut 8x and validation 3x; faster compute barely
matters. Drug discovery acceleration caps at 26% even at infinite speed, while a 20% shorter
clinical phase gives 27%. Manufacturing levers sit in line calibration, not modelling.
→ Every acceleration study must identify the slowest feedback loop and price its shortening.

**K3. AI scores high on verifiable digital work and low on embodied, slow-feedback work.**
Four parallel proficiency studies (26 Nov) agree: ~60–75 (science, digital fields), 75–95
(narrow verifiable industrial tasks), 100+ (math and programming contests), 20–35 (embodied),
25–30 (consumer services). Timelines to 60 cluster in 2027–2031; to 100, 2028–2045+.
→ Use this as the prior for any "where will AI matter" question; update it, don't re-derive it.

**K4. Organisations change slower than tasks.** Agents change tasks faster than org charts;
expect a barbell of a few giant lean firms and many tiny ones, with mid-sized firms squeezed.

**K5. Proof attempts on famous conjectures stall; verification of others' formal work pays.**
The RH (Weil positivity) attempt stalled when the margin went to zero; Langlands produced a
classical proof plus numerics. Verifying 385 theorems of Anthropic's lattice papers with
Comparator and two kernels, and auditing Google and OpenAI math papers, produced checkable
results. → Rank "verify / audit / formalise a known result" above "prove an open conjecture".

**K6. Fresh incidents leave market gaps; established pain points are taken.** (research-lab)
Two of two gated tool launches passed the market gate only on problems days old. Day-30
download rate, not launch week, predicts winners.

## About how we work (process findings)

**W1. Results die in ephemeral containers.** At least 20 sessions ended with "in
/home/user/…", "in scratchpad, not committed" or "download it, the container is temporary".
→ Every run writes findings to this repository and pushes before it reports. Non-negotiable.

**W2. GitHub access blocks more sessions than any technical problem.** Six or more sessions
are stuck on installing the Claude GitHub App for `Langlands-proof`; one on `agi2asi`.
→ Run the access check (PROTOCOL step D0) first; if blocked, say the exact fix once and work
offline on what doesn't need the repo.

**W3. Big fan-outs hit usage limits and stall half-done.** AI-100 started 10 batches; most
paused with drafts unreviewed. The focus mode (10 papers, up to 8 review rounds) finished.
→ Prefer depth on a shortlist over breadth; cap concurrent sessions at 2–3.

**W4. Safety-net check-ins on unreviewed PRs produce nothing.** ~25 scheduled PR re-checks
across PRs #9–#20 found no new event once. None of those PRs has been merged.
→ Don't schedule PR babysitting for draft PRs you don't plan to review. Schedule the
research loop instead, and let it batch PR state into the weekly digest.

**W5. External quota is a single point of failure.** research-lab stopped 8 days on missing
npm/PyPI tokens; Tavily hit its plan limit (HTTP 432) for 5 days.
→ Each playbook names a fallback source (WebSearch, primary docs, local data) and the loop
switches to it on the first failure instead of idling.

**W6. Duplicate sessions waste effort.** Great-power cycles ×2, RH-in-Lean ×2, art and
humanities framework ×3, started minutes apart.
→ `fly.py next` checks `knowledge/` for prior work on a question before a new run starts.

**W7. Preregistering what would count as success makes results believable.**
Frozen baselines (sciscout, weld DOE), preregistered experiments (research-lab E1–E3) and
review rounds with fixed schemas (AI-100) gave the clearest verdicts.
→ Every run states its success criterion before it starts; predictions get a resolve date.
