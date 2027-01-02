# External reception of the 2026 AI-mathematics releases (DeepMind / Anthropic / OpenAI)

Compiled 2026-12-28. Tags: **[P]** = primary source read directly (arXiv abstract via export.arxiv.org, raw GitHub, or a local clone of the lab repo); **[P-snip]** = primary URL, but only seen through search snippets (host blocked here: quantamagazine.org, terrytao.wordpress.com and blog.computationalcomplexity.org were refused by the proxy); **[S]** = secondary only (news or blog), not verified.

**Access limits.** The GitHub issue trackers could not be read. `gh api` for openai/math, anthropics/formal-math, google-deepmind/alphaevolve_results and the others returned 403, because these repos are not attached to the session. github.com HTML also returned 403. Point 5 therefore has no direct issue-level audit, including alphaevolve_results issue #9. Repo *contents* were read from the local clones in `scratchpad/src/` (openai_math, anthropics_formal-math, anthropics_fermats-last-theorem, erdosproblems).

---

## 1. Confirmed / refereed, disputed, withdrawn

### Withdrawn
- **OpenAI, three Hodge-type manuscripts withdrawn (Oct 6/7 2026). [P]** `openai/math/history.md`, section "October 7, 2026 — Withdrawals": "In 'Algebraicity of Weil classes on split abelian eightfolds' a sign error invalidates a stabilization-trace cancellation argument and the construction used by two dependent papers." The withdrawn papers are:
  - Weil classes on split abelian eightfolds;
  - Algebraicity of Kuga–Satake correspondences for K3 surfaces;
  - The rational Hodge conjecture for products of K3 surfaces.

  The per-paper READMEs say "Withdrawn on October 6, 2026 … This withdrawal concerns the proof; it does not assert that the mathematical statement is false." The same entry says 14 other manuscripts were revised with proof repairs or corrected statements: Lipschitz heights / Ashkin–Teller (4), Kähler MMP / abundance (6), taming / hypersymplectic (2, including a corrected cone-equality claim), box transport, and the BSD low-Selmer citation. URL: https://github.com/openai/math/blob/main/history.md. Coverage: Retraction Watch https://retractionwatch.com/2026/10/08/openai-withdraws-preprints-722-manuscripts-unsolved-math-problems/ [S].
- **OpenAI, other corrections. [P]** history.md:
  - Dec 25: a one-sentence correction to Prop. 18.3 of "Finiteness of Tate–Shafarevich groups…". The statement is unchanged.
  - Oct 29: "Formalization fix" for the *rational Hodge conjecture for CM abelian varieties*: "Diverging namespaces in the Comparator challenge and solution were adjusted." This means the Comparator setup was misconfigured when first released (see §4).
  - Oct 26: "Some Comparator configurations were fixed."
- **VP≠VNP (OpenAI): superseded rather than withdrawn. [P]** The Nov 23 paper's README says the Nov 24 family-379 papers "subsume" it. "The original manuscript remains available unchanged."
- No withdrawals were found for Anthropic or DeepMind.

### Disputed / criticised (no refutation of a headline result found)
- **Quality of the OpenAI Oct 6 drop.** Two guest posts on Terence Tao's blog [P-snip]:
  - "AHM statement on OpenAI's October 6 release" (Association for Human Mathematics), https://terrytao.wordpress.com/2026/10/07/ahm-statement-on-openais-october-6-release-of-mathematical-documents/. It says the Lean part "is probably correct" but the natural-language portions need review, and it flagged a possible fatal error in one manuscript (snippet only).
  - Sophie Huiberts, "This is normal bad work": the PDFs are "easy rejects" on exposition. Reported in https://officechai.com/ai/openais-300-proofs-are-quality-of-work-easy-rejects-mathematician-sophie-huiberts-in-a-post-shared-by-terence-tao/ [S].
  - TechCrunch, "OpenAI's math solutions aren't meeting the field's standards yet", https://techcrunch.com/2026/10/08/openais-math-solutions-arent-meeting-the-fields-standards-yet/ [S].
  - An Oct 24 Tao-blog guest post launched a community review effort [S].
  - Ryan Williams called an earlier drop a "DDOS attack on mathematicians" (Washington Times) [S].
- **ETH refutation: practical meaning is disputed, correctness is not.**
  - Dias & Lima, arXiv:2611.00517 [P]: OpenAI's preprint states no constants. The extracted constants mean the bound "certifies no speed-up over brute force for any input of bounded density that could ever be written down." The crossover is at log₂(n+m) > 10⁹. They also prove limits of the interpolation scheme (2^{Ω(√n)} on random 3-CNF). They take correctness at face value.
  - arXiv:2610.41622 [P]: lowers the crossover of Anthropic's algorithm to about 2^{8.6·10⁹} variables and notes that it also refutes the Sparse Max-3-SAT hypothesis.
  - MIT Hardness Group (Brunner, Demaine et al.), arXiv:2611.02650 "ETH is Dead, Long Live SH" [P]: treats ETH as false and shows Stearns–Hunt SH ⇔ Weak ETH, which salvages most lower bounds with ε-loss.
  - Kundu et al., arXiv:2612.03668 [P], and Meichanetzidis et al., arXiv:2611.41566 [P]: build on the results but say explicitly "if these bounds hold" / "claim".
  - The review group led by Impagliazzo, Paturi and Williams said its "involvement should not be taken as certification" [S, via thenextweb/popularai]. No verdict had been found by late December.
  - Quanta (Dec 21), "Disproof of a Flagship Hypothesis Leaves Computer Scientists Reeling" [P-snip], treats the refutation as real. https://www.quantamagazine.org/disproof-of-a-flagship-hypothesis-leaves-computer-scientists-reeling-20261221/
  - Status: widely accepted and being built upon. No flaw has been reported. No formal referee verdict yet.
- **VP≠VNP.**
  - Anthropic's own README [P]: "no human mathematician has checked the proof."
  - Emmerich, arXiv:2612.01636 [P], treats Anthropic's VP≠VNP as "in preprint status" and keeps its conclusions conditional.
  - Lance Fortnow, "VP ≠ VNP", https://blog.computationalcomplexity.org/2026/11/vp-vnp.html [P-snip]: explains the scope (algebraic, not Boolean).
  - Gil Kalai, https://gilkalai.wordpress.com/2026/11/24/… [P-snip].
  - Status: unverified by humans, not disputed.
- **ω = 9/4 (OpenAI).**
  - The Oct 2 upper bound was proved over ℂ. Expositions extend or repair it: Doğan–Lysikov–Sakabe–Walter, arXiv:2611.09716 [P], "valid over every field", using a different tool (fractional symmetrized tensor value). arXiv:2610.18914 [P] improves OpenAI's Prop. 3.1 and gives ω ≤ 9/4 in every characteristic.
  - A search snippet reports that one exposition thanks AI for "completing a gap in an earlier proof" [S].
  - Independent re-derivations exist for the upper bound, so it is effectively confirmed. No independent verdict was found for the Nov 24 "exactly 9/4" lower bound.
- **Anthropic, invariant subspace problem (Dec 2).**
  - Follow-ups build on it: arXiv:2612.11974 [P] constructs quasinilpotent, quasidiagonal operators with no invariant subspaces and disproves the Abramovich–Aliprantis–Sirotkin–Troitsky conjecture.
  - Wikipedia says Tao posted an explanation on Dec 14 [S].
  - It conflicts with Enflo's 2023 claimed positive solution, which was never accepted [S].
  - No referee verdict.
- **Erdős-problem AI claims in general.** Tao's AI-contributions wiki [P] (raw: https://raw.githubusercontent.com/wiki/teorth/erdosproblems/AI-contributions-to-Erd%C5%91s-problems.md, frozen at 30 Jun 2026) has 23 🔴 "incorrect" entries against about 311 🟢. Examples: #11, #51, #233, #616, #647, #888, #1044 (GPT/Claude/Gemini). Aletheia was incorrect on part of #1040 and gave wrong references on #1105.
- **Riemann Hypothesis / GRH (Alpöge + Claude, about 17M lines of Lean).** Not an Anthropic GitHub repo, but relevant. arXiv:2612.15466 "Proof or Hack?" [P] asks whether it is "a proof or a hack" at a scale beyond human review. OpenAI's history.md [P] says Alpöge shared formal Lean statements for families 383/384 on Dec 7.

### Confirmed / refereed
- **AlphaProof Nexus** (DeepMind, arXiv:2605.22763): 9 of 353 Erdős problems and 44 OEIS conjectures, with Lean proofs public. A Science publication is reported [S, the-decoder] but was not confirmed.
- **Erdős unit-distance disproof** (OpenAI, May 2026): Gowers, Litt and Sawin produced a "human-verified, digested" version, and Sawin improved the exponent (δ = 0.014) [S, via SciAm / OpenAI post]. Alon et al., arXiv:2605.20695, is cited on the Tao wiki "Notable cases" page [P].
- **FLT formalization** (Anthropic, Sept 4): the README [P] reports a from-scratch build on Lean 4.33.1, Comparator v4.33.0 against a Mathlib-only Challenge, and the independent nanoda kernel. Kevin Buzzard said it proves FLT from the axioms alone [S, TechRadar / SiliconANGLE / Anthropic post]. This is the strongest-verified item in the set, but it formalizes a known theorem rather than proving a new one.
- **Erdős #728, #1196, #90** (AI-led): marked "notable" on Tao's wiki, with human write-ups at arXiv:2601.07421, arXiv:2605.00301 and arXiv:2605.20695 [P].

## 2. Rediscoveries (results already in the literature)
- **Aletheia Erdős case study**, arXiv:2601.22401 (Feng et al.) [P abstract]. It covered 700 "Open" problems and settled 13: 5 with "seemingly novel autonomous solutions" and 8 "through identification of previous solutions in the existing literature". It concludes that "the 'Open' status … was through obscurity rather than difficulty" and warns about "subconscious plagiarism". Per the paper's taxonomy (search snippet of arxiv.org/html/2601.22401):
  - literature found: #333, #591, #705, #992, #1105;
  - solved independently, then found to exist already: #397, #659, #1089 (#1089 was settled by a 1981 remark);
  - a strengthened version was already in [EHS82] "by essentially the same argument".

  The companion arXiv:2602.10177 [P] states "autonomous solutions to four open questions" (4, not 5).
- **#397** reportedly appeared as Problem 3 of the 2012 Chinese IMO TST [S].
- **GPT-5, October 2025 precedent:** Bloom pointed out that the claimed "solutions" were literature retrieval [S].
- **Tao wiki section 2(a), "Literature search"** [P]: many entries show the AI contribution was finding an existing proof. It also records 🔴 cases where the AI *claimed* a proof but the literature proof was missed (#333, #330).
- **OpenAI Erdős claims in openai/math.** The erdosproblems-forum post "Erdős problems in the OpenAI proofs" could not be fetched (host blocked). Secondary reports say Bloom covered 23 (later 25) claims, called them "claims", and noted that 21 of 25 were Lean-formalised [S: officechai, papex]. teorth/erdosproblems `data/problems.yaml` (local clone, commit 9c09064, 27 Dec 2026) [P] lists OpenAI Lean proofs for #3, #138, #184, #371, #431, #952, #968, #970 and #1150 with status "open (Lean)". The note reads "Linked as the formal proof … (formal-conjectures #6898). Not yet digested by a human reader, so the informal status remains open." #146, #180 and #183 are linked to openai/ten-proofs Lean files. So the community records the formal proof as valid but has not yet accepted these as informal solutions.
- **Anthropic zeta23** formalizes Alpöge–Furman, arXiv:2608.13637 (a human paper). **3sum-apsp** formalizes Alman–Vassilevska Williams, arXiv:2610.06783, which is listed as "Claude-discovered" on fortnow/AI-Papers [P]. These are formalizations of results that already exist, not new claims.

## 3. Results claimed by two labs
| Result | OpenAI | Anthropic | First? | Same method? |
|---|---|---|---|---|
| ETH false (subexponential #k-SAT) | Preprint "The ETH is False", dated Oct 17 and revised Oct 25 [S]; public Oct 26 (history.md [P]) | `eth/`, about 49 pp. plus Lean; public Oct 26/27 "within hours" (Quanta [P-snip]); internal date Oct 16 claimed [S] | OpenAI announced first by hours. Both claim discovery around Oct 16 [S] | **Different main routes, same bound class.** Anthropic: tensor-network contraction with a SWAP = I − 2·singlet rank decomposition and recursive regrouping (README key idea [P]). OpenAI: interpolation / "shared linear summaries" in the body, with the headline bound proved by tensor contraction in Appendix D (arXiv:2611.00517 [P]; dev.to / cellcog [S]). Jelani Nelson reportedly says both give about 2^{O(n/√log n)} at bounded density [S]. Anthropic's general bound is 2^{O(n log log n/√log n)} [P] |
| VP ≠ VNP | "VP and VNP are different", Nov 23; obtained Nov 6 per history.md [P]; bound exp(Ω((log n)^{5/4})) for border circuits [P README] | `vp-vnp/`, Nov 23; bound m^{c(log m)^{1/3}} = 2^{Ω((log m)^{4/3})} over every field (Hamiltonian cycle polynomial; permanent for char ≠ 2), including approximating circuits [P paper] | Anthropic posted first, OpenAI "a few hours later" (Quanta "Dual proofs…" [P-snip]) | **Quantitatively different.** Anthropic's exponent 4/3 is stronger than OpenAI's 5/4 on Nov 23. OpenAI's Nov 24 "Circuit lower bounds…" and "Paths, trees and grids…" strengthen it through its "Euclidean geometry of tensors" framework [P]. No published side-by-side comparison of the methods was found |
| Permanent / Hamiltonian-cycle lower bounds | Nov 24 circuit lower bounds paper [P] | Same theorem as above [P] | — | See above |
| Lattice algorithms | OpenAI: none found matching. Related: Hair–Sahai PKE from NP-hardness, arXiv:2612.40922 (ChatGPT/Codex) [P-snip, fortnow list] | `lattices/`: galactic quasi-polynomial quantum algorithms for module lattices. Not submitted to Palomar; CI manual-only [P README] | — | No duplicate confirmed |
| Matrix multiplication / ETH-style hardness | ω = 9/4 is OpenAI-only. Anthropic's adjacent results are 3SUM/APSP refutations (arXiv:2610.06783) and SAT time-space n^{1.9087} (anthropics/crypto-notes) [P-snip, fortnow list] | — | — | Different results |
| RH / ERH | OpenAI, "Extended RH for Dedekind zeta", Dec 11 [P] | Alpöge + Claude (RH/GRH; announced Dec 7; Lean at math.mit.edu/~drew/grh) [P-snip] | OpenAI's own history.md acknowledges Alpöge's Dec 7 announcement came first [P] | OpenAI says its approach is different (arithmetic tensor geometry) [P] |

## 4. Trust gaps in the Lean formalizations
- **Statement fidelity is stated, not machine-checked.** Anthropic `eth/README` [P]: "Lean checks the proofs, but no machine checks that this file says what the paper says". The paper's Appendix E lists the differences between the Lean and printed statements. `vp-vnp/README` [P] says the same, with Appendix Q / Table 3. ETH is stated over *Mathlib's Turing machines*, and VP/VNP over a model defined in `Statement.lean`. Both import only Mathlib, but a reader still has to audit the custom definitions of circuits, classes and time.
- **Comparator / Palomar.** The anthropics/formal-math README [P] says CI passes only if `lake build` succeeds with no `sorry` outside Challenge files *and* Palomar's acceptance check (leanprover/comparator + lean4export + the independent nanoda kernel + the landrun sandbox) prints "Your solution is okay!". `lattices/` is excluded: it has no formalization.yaml, runs manual-only CI and uses its own pins. Palomar's own documentation says it is not peer review, not a priority or novelty judgment, and requires a named human author or maintainer [S summary of https://github.com/PalomarRegistry/PalomarDatabase].
- **OpenAI Comparator misconfigurations.** history.md [P] says Comparator configurations were fixed (Oct 26) and the CM-Hodge challenge and solution namespaces "diverged" (Oct 29 fix). So the initial claims were not checked against the intended challenge.
- **Coverage.** OpenAI states 300/719 ≈ 42% of top-line results are formalized [P history.md]. Secondary reports dispute the count: about 173 papers in the machine-readable catalogue, or "only main results of 162 papers" [S]. A tracker cites Fortnow saying OpenAI's ETH Lean statement is "weaker than its paper" [S, carlostoledo.co], not verified.
- **Kernel soundness (2026).**
  - CVE-2026-72844, nested-inductive projection: lean4#14576, fixed in #14577 and v4.32.2 (release notes https://lean-lang.org/doc/reference/latest/releases/v4.32.2/ [P-snip]; oss-security https://www.openwall.com/lists/oss-security/2026/08/02/1 [P-snip]).
  - CVE-2026-72711, opaque-declaration cache poisoning: lean4#14484, fixed in #14498 [P-snip, seclists].
  - Further fixes in 4.33.1 (#14806, #14807, #14838, #14833, the last a GMP bug in Linux binaries) and three more in 4.34.0. One of these was reportedly found with an OpenAI model [S].
  - Anthropic's FLT README [P] says the build used "Lean 4.33.1 (which includes the 2026 kernel soundness fixes)" plus the nanoda second kernel.
  - Toolchain pins: anthropics `eth/`, `vp-vnp/` and `3sum-apsp/` use v4.33.1; `lattices/` and `isp/` use v4.34.1; **`zeta23/` is pinned to v4.33.0-rc2**, which may predate the 4.33.1 fixes. nanoda re-checking reduces that risk.
  - Anything built before v4.32.2 (late July 2026) should be re-checked with `--trust=0`. OpenAI's August ten-proofs and early openai/math Lean would need this; their pins were not checked here.
- **Tao, "What mathematicians should know about the Lean theorem prover: questions of reliability and AI"** (Oct 9), https://terrytao.wordpress.com/2026/10/09/… [P-snip]: a proof should not be accepted until a human audit of statement fidelity; Comparator helps.
- **arXiv:2612.15466** [P]: proposes a test that measures whether a candidate proof's techniques transfer across unrelated tasks, to detect verifier exploits in giant AI proofs (RH, 17M lines).

## 5. Community audits / repo issues
- **Not accessible here** (API 403). There is no direct evidence on google-deepmind/alphaevolve_results issue #9, or on issues in openai/math and anthropics/formal-math. Re-run `gh api 'repos/<repo>/issues?state=all&per_page=100'` in a session where these repos are attached.
- Indirect evidence of audits:
  - OpenAI's own audit produced the Oct 7 withdrawals and the 14 revisions [P].
  - Community review effort (Tao blog, Oct 24) [S].
  - Mining paper arXiv:2610.17090 [P] extracted "instruments", antecedents and caveats for 38 OpenAI families.
  - The AlphaEvolve verifier-exploit problem (degenerate solutions passing lenient scorers) is documented in DeepMind / Tao et al. arXiv:2511.02864 [S summary].
  - Fortnow's curated list https://github.com/fortnow/AI-Papers/blob/main/2026-results.md [P, raw fetched] links expositions that are effectively independent checks: O'Donnell for ETH, Moshkovitz (ECCC 2026/353) for UGC, Fortnow for L=RL=BPL and 2-to-1 games, Doğan et al. for ω ≤ 9/4, Oum for the cycle double cover, Tao for Sendov.
