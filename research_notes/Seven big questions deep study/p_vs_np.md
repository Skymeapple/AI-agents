# P versus NP: status as of late December 2026

Research date: 26 December 2026. Evidence labels used throughout:

- **[PRIMARY]** = I opened the primary source (arXiv abstract page) in this session.
- **[TERTIARY]** = I opened a Wikipedia page (edited through late Dec 2026) that reports it, citing press/primary sources I could not open.
- **[SEARCH-ONLY]** = seen only in search-result summaries of pages I could not open; treat as unverified leads.
- **[MEMORY]** = standard textbook background from my own knowledge, not source-checked this session (kept in Gaps sections).

Network note: this session could open `arxiv.org`, `en.wikipedia.org` and `aiweekly.co`. These hosts failed to resolve (blocked by the session's network settings) and so could NOT be opened: `people.csail.mit.edu` (Ryan Williams's note), `eccc.weizmann.ac.il` (ECCC), `scottaaronson.blog`, `www.heise.de`, `ai-tldr.dev`. Not attempted because of the block pattern: claymath.org, quantamagazine.org, newscientist.com, scientificamerican.com, nature.com, github.com, blog.computationalcomplexity.org. Every claim that rests on those is marked accordingly.

## 1. Precise statement and why it matters

### Takeaway
P vs NP asks whether every decision problem whose "yes" answers can be verified in polynomial time can also be solved in polynomial time; P ⊆ NP is trivial and the question is whether the inclusion is strict. As of the Wikipedia article's last edit (23 Dec 2026) it is still described as open, and it remains a US$1M Clay Millennium Prize Problem.

### Cited Findings
- Statement: "If any 'yes' answer to a yes-no problem can be verified in polynomial time, must the problem be solvable in polynomial time?"; P = problems solvable in polynomial time, NP = problems whose yes-answers are verifiable in polynomial time; P ⊆ NP is clear. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- One of the seven Clay Millennium Prize Problems, US$1,000,000 for the first correct solution. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- The page (last edited 23 Dec 2026) reports no resolution; it says the problem remains open. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Structural consequence: P = NP iff P = PH (the polynomial hierarchy collapses); on finite ordered structures P = NP corresponds to FO(LFP) = ESO (a descriptive-complexity form). [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Practical threat of P = NP to cryptography depends on the exponent: a quadratic algorithm with a reasonable constant would be "disastrous"; an Ω(N^100) one would not be an immediate danger. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- A universal-search style algorithm exists that runs in polynomial time on yes-instances of NP-complete problems iff P = NP, but is impractical: with a shortest correct program of b bits it tries at least 2^b − 1 other programs first. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)

### Inferences
- The cross-disciplinary reading ("is finding as easy as checking?") is a faithful paraphrase of the formal statement, but only at polynomial scale and in the worst case. Cryptography needs more (average-case hardness, see section 5), and practical optimization/learning need less (good heuristics on real instances), so "P ≠ NP" by itself neither guarantees secure cryptography nor forbids useful heuristic search.
- The answer has four practically distinct shapes: (a) P ≠ NP proved; (b) P = NP with a practical algorithm; (c) P = NP non-constructively or with a galactic exponent; (d) independence from a strong axiom system. Only (b) changes engineering practice directly.

### Gaps
- Clay Mathematics Institute's own problem page (official statement by Cook) was not opened in this session (host not tried / likely blocked): https://www.claymath.org/millennium-problems/
- [MEMORY] Standard history not source-checked here: Cook (1971) and Levin (1973) NP-completeness, Karp's 21 problems (1972), Gödel's 1956 letter to von Neumann. The writer should cite Aaronson's survey "P =? NP" or Arora-Barak for these; I could not open either.

## 2. Exact state as of December 2026 and claimed progress in 2025-2026

### Takeaway
P vs NP itself is unresolved, but late 2026 saw an unprecedented cluster of AI-generated, partly Lean-checked claims on neighbouring problems: VP ≠ VNP (Anthropic and OpenAI, 23-24 Nov 2026), a superlinear Boolean circuit lower bound Ω(n (log n)^a) for Element Distinctness found inside an OpenAI matrix-multiplication preprint, and ω = 9/4. None is peer-reviewed; human checking that the formal statements match the classical problems was still under way in mid-December 2026. Even if all hold, the Boolean bound is superlinear by polylog factors only, nowhere near the superpolynomial bound P ≠ NP needs.

### Cited Findings

**VP vs VNP (algebraic analogue of P vs NP)**
- Wikipedia's P vs NP page: VP vs VNP is "a similar problem" in algebraic complexity; "As of 2026, like P vs. NP, the answer is unknown"; in November 2026 OpenAI and Anthropic each published AI-aided proofs of VP ≠ VNP, "neither having been independently verified". Cited there: heise online (24 Nov 2026) and the repos https://github.com/anthropics/formal-math/tree/main/vp-vnp and https://github.com/openai/math (not opened by me). [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Wikipedia's arithmetic-circuit page: Anthropic and OpenAI "independently released AI-generated preprints and Lean proofs establishing VP≠VNP" on 23 Nov 2026 (citing Quanta, 3 Dec 2026). Anthropic's claimed bound: 2^Ω((log n)^{4/3}) circuit size for the n×n permanent in characteristic ≠ 2. OpenAI's: exp(Ω((log n)^{5/4})) for an explicit VNP family over every field. As of a 17 Dec 2026 interview (Harvard SEAS), "human experts were still checking that the Lean definitions matched the classical problem"; Valiant reportedly said "all signs pointed toward a valid resolution". [TERTIARY] — [Wikipedia: Arithmetic circuit complexity](https://en.wikipedia.org/wiki/Arithmetic_circuit_complexity)
- Conflict to flag: the two Wikipedia pages disagree in tone ("answer is unknown / not independently verified" vs "establishing VP≠VNP / Lean-verified"). Search summaries also conflict on which lab's result is "over every field" (one says Anthropic's paper is titled "VP ≠ VNP over every field"; the Wikipedia page attributes the all-fields claim to OpenAI and characteristic ≠ 2 to Anthropic) and on whether Anthropic posted on 23 or 24 Nov. [SEARCH-ONLY] — [fourweekmba follow-up](https://fourweekmba.com/ai-two-vp-vnp-proofs-checked-whats-verified-a-week-on/); [letsdatascience](https://letsdatascience.com/news/anthropic-and-openai-publish-rival-ai-proofs-that-vp-vnp-c371500a)
- Anthropic's disclosure reportedly says AI models wrote both the paper and the formalization, no human mathematician had checked the proof, and that Lean checks proofs while judging whether the statement says what is claimed is a separate task; coverage states the result does not solve P vs NP. [SEARCH-ONLY] — [fourweekmba follow-up](https://fourweekmba.com/ai-two-vp-vnp-proofs-checked-whats-verified-a-week-on/); [interestingengineering](https://interestingengineering.com/ai-robotics/claude-proves-vp-not-vnp-valiant-conjecture)
- Prior state of the art in general arithmetic circuits per the same page: for decades the strongest general bound was Strassen's Ω(n log d) for x_1^d + … + x_n^d (via Bézout and Baur-Strassen). So the claimed quasi-polynomial bounds are a jump from barely superlinear to superpolynomial. [TERTIARY] — [Wikipedia: Arithmetic circuit complexity](https://en.wikipedia.org/wiki/Arithmetic_circuit_complexity)

**Boolean circuit lower bounds**
- Before late 2026, the best lower bounds for an explicit NP function over the full binary basis were linear: Blum (1984) 3n − o(n); Find-Golovnev-Hirsch-Kulikov (2016) (3 + 1/86)n − o(n); Li-Yang (STOC 2022) 3.1n − o(n). [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Claimed break: the Circuit complexity page (Dec 2026) reports a superlinear bound Ω(n (log n)^a), some constant a > 0, for Element Distinctness, following from a "tensor-network volume theorem" in an OpenAI preprint of November 2026; sources cited are New Scientist (Sparkes, 2026) and OpenAI. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Detail from a relay of the New Scientist story (page opened; it is an aggregator): the OpenAI preprint "The matrix multiplication exponent is nine fourths" was written by an unreleased model; Or Zamir (Tel Aviv) and Ryan Williams (MIT) found, while reading it, that the proof first establishes a superlinear Boolean-circuit lower bound for Element Distinctness as a lemma. OpenAI did not flag the lemma. Parts of the matrix-multiplication claim were checked in Lean; **the circuit lower bound lemma was not checked in Lean**; no clean write-up existed at article time (5 Dec 2026). Quotes: Williams, the problem "was considered essentially a black hole for research since the early 70s"; Zamir, the paper is "poorly written, long and obfuscated" and "We don't know if anybody actually looked at it before release." Original: https://www.newscientist.com/article/2602472-openai-solved-a-huge-problem-in-computer-science-and-didnt-even-notice/ (not opened). — [AI Weekly relay, 5 Dec 2026](https://aiweekly.co/alerts/zamir-and-williams-say-openais-matrix-multiplication-paper-hides-first)
- A note by Ryan Williams dated 13 Dec 2026 ("A Simpler Superlinear Circuit Lower Bound for Linear Space" per search summary) reportedly states an internal OpenAI model proved Element Distinctness has no circuits of size O(n (log n)^α), calls it the first superlinear circuit lower bound for a function in P, and credits simplified proofs to Claude and ChatGPT. I could NOT open it (host blocked). [SEARCH-ONLY] — [Williams note (unopened)](https://people.csail.mit.edu/rrw/ai-findings/superlinear-circuits-simpler.pdf)
- A non-peer-reviewed Preprints.org manuscript (Nov 2026) claims an Ω(N log N) wire bound for a language in E^NP and an Ω(N (log N)^σ) bound for Element Distinctness. Low evidential weight; not opened. [SEARCH-ONLY] — [Preprints.org 202611.0576](https://www.preprints.org/manuscript/202611.0576/v4)
- Ordinary (human, peer-track) 2026 progress, verified on arXiv:
  - Ren and Williams, "Near-Maximum Circuit Lower Bounds for Exponential Time with Merlin-Arthur Queries" (10 Jul 2026): circuit lower bound 2^n/n for E^{prMA}/1, using the iterative win-win paradigm (Chen-Lu-Oliveira-Ren-Santhanam, FOCS'23), the Range Avoidance to circuit lower bound reduction (Jeřábek; Korten), and the PCP theorem. [PRIMARY] — [arXiv:2607.09963](https://arxiv.org/abs/2607.09963)
  - Chukhin, "Exhaustive Search Is Hard to Beat in Constant Depth for Hyperclique and Orthogonal Vectors" (4 Nov 2026): depth-h circuits need n^{Ω(k)} gates for k-Clique when k ≤ n^{1/(h−1) − ε} (extending Rossman 2008's n^{k/4} from constant k), and n^{k−ε} gates for k-OV at every fixed depth in polylog dimension. No mention of AI assistance. [PRIMARY] — [arXiv:2611.06231](https://arxiv.org/abs/2611.06231)
  - Atserias and Müller, "From Gödel incompleteness to the consistency of circuit lower bounds" (28 Apr 2026): the bounded arithmetic theory S^1_2 is consistent with EXP ⊄ P/poly; includes magnification results on the hardness of proving almost-everywhere lower bounds. (Proof-complexity / bounded-arithmetic frontier.) [PRIMARY] — [arXiv:2604.25251](https://arxiv.org/abs/2604.25251)

**Matrix multiplication (adjacent, shows the same AI pattern)**
- Wikipedia: best conventionally established bound in its table is ω ≤ 2.371177 (Dupont et al., 2026, "Improving the Matrix Multiplication Exponent with Modern Optimization and AlphaEvolve", arXiv:2608.16884). OpenAI posted a preprint and Lean proof in October 2026 claiming ω ≤ 9/4 over C; "other researchers soon extended that upper bound to all fields"; a second OpenAI preprint (Nov 2026) claimed the matching lower bound ω ≥ 9/4. As of December 2026 "mathematicians are still checking the formal statements and neither paper has been peer-reviewed." [TERTIARY] — [Wikipedia: Computational complexity of matrix multiplication](https://en.wikipedia.org/wiki/Computational_complexity_of_matrix_multiplication)
- One account says the published Lean formalization proves ω = 9/4 only for circuits without division, narrower than the headline. [SEARCH-ONLY] — [braindetox analysis](https://braindetox.kr/en/posts/scott_aaronson_scale_of_what_is_happening.html)

**Meta-complexity / Liu-Pass**
- Liu and Pass (arXiv 24 Sep 2020): one-way functions exist iff time-bounded Kolmogorov complexity K^t is mildly hard on average (no PPT algorithm computes K^t on more than a 1 − 1/p(n) fraction of n-bit strings), for polynomial t(n) ≥ (1+ε)n; presented as the first natural, well-studied problem characterizing the feasibility of private-key cryptography. [PRIMARY] — [arXiv:2009.11514](https://arxiv.org/abs/2009.11514)
- Follow-ups surfaced by search: Liu-Pass 2023 worst-case promise version conditioned on small computational depth; Hirahara-Lu-Oliveira pK^t complexity (TCC 2024) strengthening the OWF characterizations. [SEARCH-ONLY] — [ePrint 2023/1086](https://eprint.iacr.org/2023/1086); [ePrint 2024/1388](https://eprint.iacr.org/2024/1388)
- Hardness magnification: a strong separation (e.g. EXP ⊄ NC^1) would follow from weak-looking lower bounds for a natural problem Q against restricted circuits; Chen-Hirahara-Oliveira-Pich-Rajgopal-Santhanam (2019) ask whether magnification evades natural proofs and whether known techniques can reach the required bounds. [PRIMARY] — [arXiv:1911.08297](https://arxiv.org/abs/1911.08297)

**GCT**
- GCT (Mulmuley-Sohoni) aims at P ≠ NP via algebraic geometry and representation theory; milestone is showing the permanent does not reduce efficiently to the determinant; described by some as "the only viable currently active program"; Mulmuley estimates "about 100 years" if viable; it may avoid relativization and natural proofs. The page has no 2025-2026 update. [TERTIARY] — [Wikipedia: Geometric complexity theory](https://en.wikipedia.org/wiki/Geometric_complexity_theory)

### Inferences
- Distance check on the Boolean side: before Nov 2026 the best general-circuit bound for explicit NP functions was 3.1n; the claimed new bound is n·polylog(n). P ≠ NP needs n^{ω(1)} for an NP function (in fact against uniform algorithms, where circuits are the usual route). The gap between "n (log n)^a" and "superpolynomial" is the same in kind as the gap that stood for 40 years; what changed is that the linear ceiling may have been broken.
- If VP ≠ VNP stands, it is the algebraic analogue falling first. It does not imply P ≠ NP; the Boolean world lacks the algebraic structure (degree, partial derivatives, symmetries) these methods use. The claimed bounds are quasi-polynomial (2^{(log n)^{4/3}}), not exponential.
- The verification bottleneck moved: Lean kernel checking is settled quickly; what remains slow is (i) confirming the formal statement equals the classical one and (ii) human understanding. This is itself an instance of the theme "checking a proof is cheap, and the remaining expensive parts are specification and comprehension."
- Notably the single result most relevant to P vs NP (the Element Distinctness lemma) is the one NOT formalized in Lean, was unflagged by its producer, and was found by human readers.

### Gaps
- I found no 2025-2026 result on MCSP NP-hardness, Liu-Pass-style characterizations, or hardness magnification that changes the picture; the targeted search returned only work up to 2024. ECCC (the natural venue) was unreachable, so absence of evidence here is weak.
- The Wikipedia page "Minimum circuit size problem" returned 404; I could not source the status of MCSP (in NP, NP-completeness unknown, Hirahara's 2022 NP-hardness of partial MCSP under randomized reductions is [MEMORY], unverified this session).
- I could not open: the Anthropic/OpenAI repos or papers, Quanta's 3 Dec 2026 piece, heise, New Scientist, Nature's 14 Dec 2026 piece, Williams's note. All VP/VNP and Element Distinctness claims are therefore second-hand at best.
- [MEMORY] GCT negative results (Bürgisser-Ikenmeyer-Panova 2016: occurrence obstructions cannot separate permanent from determinant) and constant-depth algebraic lower bounds (Limaye-Srinivasan-Tavenas 2021) are not on the Wikipedia pages I opened; unverified this session.
- Whether the AI-generated VP ≠ VNP techniques relativize/algebrize/naturalize in an algebraic sense, and whether they suggest a Boolean analogue, I found no source on.

## 3. The three barriers: what they rule out and what evades them

### Takeaway
Relativization (1975), natural proofs (1993) and algebrization (2008) each show that a whole family of proof techniques cannot resolve P vs NP; a successful proof must simultaneously be non-relativizing, non-algebrizing and (if strong pseudorandom functions exist) non-natural. Known techniques evade one or two at a time, not all three at the needed strength.

### Cited Findings
- Relativization: Baker, Gill, Solovay (1975) showed P = NP relative to some oracles and P ≠ NP relative to others, so any proof technique that holds relative to every oracle (e.g. plain diagonalization/simulation) cannot settle the question. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Natural proofs: Razborov and Rudich (1993). A property of Boolean functions is natural if it contains one that is *constructive* (decidable in quasi-polynomial time in the 2^n-size truth table) and *large* (holds for a sufficiently large fraction of all functions); it is *useful* against class C if every function sequence having it lies outside C. Assuming pseudorandom functions of the exponential hardness specified in their theorem exist, no natural proof can separate P from NP. [TERTIARY] — [Wikipedia: Natural proof](https://en.wikipedia.org/wiki/Natural_proof)
- Scope of the natural-proofs barrier at low levels: it is believed to block lower bounds already for TC^0, because exponentially hard pseudorandom functions computable in TC^0 follow from factoring-type conjectures; the AC^0 parity techniques are natural and do not extend. Suggested escape: "super-natural" properties that are hard/complete for exponential space (i.e. violating constructivity). [TERTIARY] — [Wikipedia: Natural proof](https://en.wikipedia.org/wiki/Natural_proof)
- The barrier is conditional on one-way functions, which most researchers believe exist but which is unproven. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Algebrization: Aaronson and Wigderson (2008) showed that arithmetization, the key non-relativizing tool behind IP = PSPACE, is also insufficient for P vs NP. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Evasion examples from sources opened: Williams's NEXP ⊄ ACC^0 (2010/2011) is a non-natural, non-relativizing lower bound obtained from a faster-than-brute-force algorithm. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity). GCT is claimed to possibly avoid relativization and natural proofs. [TERTIARY] — [Wikipedia: Geometric complexity theory](https://en.wikipedia.org/wiki/Geometric_complexity_theory). Hardness magnification was proposed as a way around natural proofs; Chen et al. (2019) examine whether it actually does. [PRIMARY] — [arXiv:1911.08297](https://arxiv.org/abs/1911.08297)

### Inferences
- A compact map for the writer (first two columns sourced above; the "evades" column partly [MEMORY]):
  - Relativization: rules out pure diagonalization/simulation. Evaded by arithmetization (IP = PSPACE), PCP-type arguments, circuit-analysis algorithms (Williams).
  - Natural proofs: rules out constructive + large combinatorial properties against classes that contain PRFs. Evaded by dropping largeness (diagonalization-based arguments, Williams's algorithmic method, symmetry-specific GCT properties) or constructivity.
  - Algebrization: rules out arithmetization plus relativizing arguments. Evaded by techniques that use the computation's local structure non-algebraically (some PCP/MIP-type results, Williams's method).
- The barriers are about techniques, not truth: none gives evidence that P = NP; natural proofs in fact ties the difficulty of proving P ≠ NP to the hardness that P ≠ NP-like assumptions provide (self-referential obstruction, the origin of meta-complexity).

### Gaps
- I could not open the primary papers (Baker-Gill-Solovay; Razborov-Rudich; Aaronson-Wigderson on ECCC) or Aaronson's "P =? NP" survey. Exact formal statements (e.g. algebrization uses low-degree extensions of oracles; NEXP ⊄ P/poly requires non-algebrizing techniques) are [MEMORY], unverified this session.
- [MEMORY] The "locality barrier" (Chen et al. 2019: existing lower-bound proofs for magnification problems extend to circuits with small-fan-in oracle gates, for which the magnification theorem's target problems become easy) is in the paper body, not the abstract I could read.
- No source found on whether a fourth "barrier" has been formalized in 2025-2026.

## 4. Best known unconditional lower bounds and distance to the goal

### Takeaway
Unconditional bounds are strong only for restricted models (AC^0, AC^0[p], monotone, ACC^0 vs NEXP) or for very large classes (E^{prMA}/1 at 2^n/n). For explicit NP functions on general Boolean circuits the proven bound was 3.1n until a claimed n·(log n)^a in late 2026; P ≠ NP (via P/poly) needs superpolynomial.

### Cited Findings
- Shannon (1949): almost all n-variable Boolean functions need circuits of size Θ(2^n/n) (counting, non-explicit). [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Explicit NP functions, full binary basis: 3n − o(n) (Blum 1984); (3 + 1/86)n − o(n) (Find et al. 2016); 3.1n − o(n) (Li-Yang 2022). Linear for four decades. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Claimed (unreviewed, Dec 2026): Ω(n (log n)^a) for Element Distinctness. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Constant depth: parity ∉ AC^0 (Ajtai 1983; Furst-Saxe-Sipser 1984); exponential size for parity (Håstad 1987); extension to mod-p gates (Smolensky 1987). [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Monotone circuits: superpolynomial for k-clique (Razborov 1985), exponential (Alon-Boppana 1987). Constant-depth k-clique: Ω(n^{k/4}) (Rossman 2008), extended to polynomial-size cliques by Chukhin (Nov 2026). [TERTIARY]/[PRIMARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity); [arXiv:2611.06231](https://arxiv.org/abs/2611.06231)
- ACC^0: NEXP ⊄ ACC^0 (Williams). Uniform TC^0 ⊊ PP (Allender). Fixed-polynomial bounds: classes such as PP and MA/1 are not in SIZE(n^k) for each fixed k. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Near-maximum bounds for high classes: 2^n/n for E^{prMA}/1 (Ren-Williams, July 2026). [PRIMARY] — [arXiv:2607.09963](https://arxiv.org/abs/2607.09963)
- Time-space tradeoffs: SAT cannot be solved in n^{2cos(π/7) − o(1)} ≈ n^{1.801} time with n^{o(1)} space (Williams), improving Lipton-Viglas n^{√2} and Fortnow-van Melkebeek n^{φ}; Buss-Williams show limits of the alternation-trading framework that produced it. [SEARCH-ONLY] — [Williams PhD thesis](https://www.csd.cmu.edu/sites/default/files/phd-thesis/CMU-CS-07-147.pdf); [Buss-Williams slides](https://mathweb.ucsd.edu/~sbuss/ResearchWeb/npProofLimits/talkslides.pdf)
- Connection between derandomization and lower bounds: Kabanets-Impagliazzo, P = BPP (for PIT) implies NEXP ⊄ P/poly or the permanent lacks polynomial arithmetic circuits. [TERTIARY] — [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
- Algebraic side: Strassen/Baur-Strassen Ω(n log d) was the best general arithmetic circuit bound for decades; claimed quasi-polynomial bounds in Nov 2026 (section 2). [TERTIARY] — [Wikipedia: Arithmetic circuit complexity](https://en.wikipedia.org/wiki/Arithmetic_circuit_complexity)

### Inferences
- "Distance to goal" in one line for each route: general circuits, from 3.1n (proved) or n·polylog n (claimed) to n^{ω(1)}; restricted depth, from ACC^0 (only against NEXP/NQP-scale classes) to TC^0 and NC^1 against NP; time-space, from n^{1.801} with n^{o(1)} space to any polynomial (which would give NP ⊄ L-like separations), with a proven ceiling for the current method.
- The frontier class for which nothing is known against NP is very low: depth-2 threshold circuits / TC^0, exactly where natural proofs starts to bite.

### Gaps
- [MEMORY] Not on pages I opened, so unverified this session: formula-size lower bounds (Håstad ~n^{3−o(1)} for Andreev's function over De Morgan basis; Tal's refinement); Murray-Williams NQP ⊄ ACC^0 (2018); best depth-3 bounds 2^{Ω(√n)}; Chen-Lu-Oliveira-Ren-Santhanam / Li 2023-24 results giving 2^n/n bounds for Σ_2E-type classes via Range Avoidance. The writer should source these from Arora-Barak or ECCC before using numbers.
- The exact exponent a in the claimed Element Distinctness bound is not given in any source I could open.

## 5. Links to cryptography: one-way functions, five worlds, average vs worst case

### Takeaway
Cryptography needs more than P ≠ NP: it needs average-case hard problems with samplable hard instances (one-way functions). OWF existence implies P ≠ NP but not conversely; Impagliazzo's five worlds chart the gap, and Liu-Pass recast "do OWFs exist?" as an average-case meta-complexity question about Kolmogorov complexity.

### Cited Findings
- Existence of one-way functions "would prove that the complexity classes P and NP are not equal"; conversely "P ≠ NP does not imply the existence of one-way functions"; OWF existence is an open conjecture. [TERTIARY] — [Wikipedia: One-way function](https://en.wikipedia.org/wiki/One-way_function)
- One-wayness is average-case hardness of inversion, not worst-case; NP-completeness of a problem does not imply one-wayness of a related function. [TERTIARY] — [Wikipedia: One-way function](https://en.wikipedia.org/wiki/One-way_function)
- Candidates (none proven): multiplication/factoring, Rabin squaring (one-way iff factoring is hard), discrete log (mod p, elliptic curves), hash functions such as SHA-256, decoding random linear codes, lattice problems, subset sum. [TERTIARY] — [Wikipedia: One-way function](https://en.wikipedia.org/wiki/One-way_function)
- Impagliazzo's five worlds (1995, "A Personal View of Average-Case Complexity"): Algorithmica (P = NP), Heuristica (P ≠ NP but NP easy on average), Pessiland (NP hard on average but no OWFs), Minicrypt (OWFs but no public-key crypto), Cryptomania (public-key crypto exists). Which world is real is open. Quanta coverage: Klarreich, "Which Computational Universe Do We Live In?" (18 Apr 2022). [TERTIARY] — [Wikipedia: Russell Impagliazzo](https://en.wikipedia.org/wiki/Russell_Impagliazzo)
- Liu-Pass: OWFs exist iff K^t is mildly hard on average; OWFs underpin private-key encryption, digital signatures, PRGs/PRFs, commitments. [PRIMARY] — [arXiv:2009.11514](https://arxiv.org/abs/2009.11514)
- The natural-proofs barrier is itself a crypto link: strong pseudorandom functions (which follow from OWFs) are what block natural lower-bound proofs. [TERTIARY] — [Wikipedia: Natural proof](https://en.wikipedia.org/wiki/Natural_proof)
- Skeptical note recorded on the P vs NP page, John Nash on cipher hardness: "The nature of this conjecture is that I cannot prove it, even for a simple type of cipher." [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- 2026 context: Aaronson's 25 Nov 2026 post reportedly says he is "almost certain"/"virtually certain" AI labs have made one or more startling discoveries bearing on deployed cryptosystems. This is his speculation as relayed by aggregators; I could not open the post. [SEARCH-ONLY] — [officechai](https://officechai.com/ai/virtually-certain-that-ai-labs-are-sitting-on-bombshells-on-algorithms-that-could-break-currently-deployed-cryptosystems-computer-scientist-scott-aaronson/); [xenospectrum](https://xenospectrum.com/en/ai-math-proofs-cryptography-aaronson/)

### Inferences
- The chain is: Cryptomania ⇒ Minicrypt (OWF) ⇒ average-case hardness of NP ⇒ P ≠ NP, with no known reverse arrow at any step. Resolving P ≠ NP would leave three of the five worlds open; resolving "OWFs exist" (the Liu-Pass target) would settle more for practice.
- AI systems that find algorithms are a new, non-asymptotic threat channel to specific cryptosystems (factoring, lattices) independent of P vs NP: concrete breaks need no complexity-class collapse.

### Gaps
- Aaronson's post unverified at source (scottaaronson.blog blocked). No primary evidence of any AI-found cryptanalytic result was found; treat the claim as speculation.
- [MEMORY] Worst-case to average-case reductions for lattice problems (Ajtai 1996; Regev's LWE) and the Bogdanov-Trevisan/Akavia et al. limits on basing OWFs on NP-hardness were not sourced this session.
- Impagliazzo's original paper and the Quanta article were not opened directly.

## 6. The user doc's 2026 claims: what could be verified about AI / formal-proof progress, and has AI touched complexity lower bounds?

### Takeaway
The doc's core claim is corroborated by multiple independent sources I opened (three arXiv papers plus two Wikipedia articles), with one date correction: the Lean proof (by Levent Alpöge with Claude) was released on 20 November 2026 and the Lean FRO / Mathlib Initiative statement came on 21 November 2026. What is verified is the kernel-checked formal proof of Mathlib's `RiemannHypothesis`; human understanding and the Clay prize process are not complete. I could not open the joint statement itself. AI-generated work has reportedly touched complexity lower bounds directly (VP ≠ VNP; Element Distinctness), but those are unreviewed.

### Cited Findings
- arXiv (Fukui, 28 Nov 2026): "On 20 November 2026, a proof of the Riemann Hypothesis appeared as seventeen million lines of Lean code, written by Levent Alpöge with Claude", with a four-page note instead of a paper; "within a day, a public process had certified it" without journal refereeing. Author is a self-described outsider (forensic psychiatrist); this is commentary, not a mathematical verification. [PRIMARY] — [arXiv:2611.38553](https://arxiv.org/abs/2611.38553)
- arXiv (Hassanat, v1 4 Dec, v2 18 Dec 2026): Alpöge announced the proof in Nov 2026 with a ~17.4M-line Lean formalisation; Luke Sernau and colleagues at Anthropic published a ~300,000-line readable version that compiles against Mathlib and proves Mathlib's `RiemannHypothesis` using only Lean's three standard axioms; the author reproduced the build and axiom checks. "The formal proof is Lean kernel-checked"; the structured human audit is pending: 803 review units, and as of 18 Dec 2026 nine approvals of six units by five named reviewers, three units meeting the two-approval threshold (including the formal statement unit). [PRIMARY] — [arXiv:2612.08225](https://arxiv.org/abs/2612.08225)
- arXiv (William D. Banks, 5 Dec 2026): "an expository account of the Alpöge-Claude proof, formalized in Lean, of the Riemann hypothesis for Dirichlet L-functions". [PRIMARY] — [arXiv:2612.09198](https://arxiv.org/abs/2612.09198)
- Wikipedia (Riemann hypothesis): Alpöge "posted a formal proof of the hypothesis" on 20 Nov 2026; it "was accepted by the Lean Focused Research Organization and the Mathlib Initiative", which said "We have full confidence that Alpöge's proof of the Riemann Hypothesis is correct"; Clay called it a "moment of enormous historic significance"; "Alpöge did not release a natural language proof"; "the proof is not yet fully understood by mathematicians". [TERTIARY] — [Wikipedia: Riemann hypothesis](https://en.wikipedia.org/wiki/Riemann_hypothesis)
- Wikipedia (dedicated article) timeline: 20 Nov release of "Remark" (https://alpo.ge/remark.pdf) and Lean code; 20-21 Nov community checks; 21 Nov Lean FRO and Mathlib Initiative state "full confidence"; 25 Nov Sernau's compact (76,000 lines) and readable (300,000 lines: 177,492 known-results library + 122,410 new argument) versions; 26 Nov Sutherland confirms both compile; 4 Dec Clay reaffirms its rule of waiting at least two years; 175,187 modules, ~1 hour on 1,000-1,500 cores. Buzzard's four criteria (statement right, compiles, no malicious redefinitions, no kernel exploit) reportedly checked with several independent kernels. No complete human-readable account in a journal as of Dec 2026; Granville and Radziwiłł criticized lack of human understanding; Maynard said he was confident it is a proof. Alpöge used an internal Claude version; WSJ reported Claude did not work autonomously. [TERTIARY] — [Wikipedia: Alpöge's proof of the Riemann hypothesis](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis)
- Search summaries of press coverage describe the joint statement's four checks (vetting Mathlib's RH statement, compiling, matching the theorem to Mathlib's statement with two tools "comparator" and "con-leche", checking the exported proof with Lean's kernel and other checkers incl. nanoda) and that the statement certifies RH only, not GRH. [SEARCH-ONLY] — [The Next Web](https://thenextweb.com/news/lean-mathlib-certify-riemann-hypothesis-proof-alpoge-claude); [officechai](https://officechai.com/ai/lean-community-certifies-levent-alpoges-claude-assisted-proof-of-the-riemann-hypothesis-as-correct/)
- P vs NP still open per Wikipedia (edited 23 Dec 2026), consistent with the doc. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- AI touching complexity theory:
  - VP ≠ VNP claims by Anthropic and OpenAI models with Lean proofs (23-24 Nov 2026); see section 2. [TERTIARY] — [Wikipedia: Arithmetic circuit complexity](https://en.wikipedia.org/wiki/Arithmetic_circuit_complexity)
  - Superlinear Boolean circuit bound for Element Distinctness inside an OpenAI model-written preprint; not Lean-checked. — [AI Weekly relay](https://aiweekly.co/alerts/zamir-and-williams-say-openais-matrix-multiplication-paper-hides-first); [TERTIARY] [Wikipedia: Circuit complexity](https://en.wikipedia.org/wiki/Circuit_complexity)
  - ω = 9/4 claims (Oct-Nov 2026), unreviewed. [TERTIARY] — [Wikipedia: Computational complexity of matrix multiplication](https://en.wikipedia.org/wiki/Computational_complexity_of_matrix_multiplication)
  - Earlier, smaller-scale: Aaronson-Witteveen (Sept 2025) QMA amplification paper, where a key technical step came from GPT-5 Thinking after initial wrong attempts. [SEARCH-ONLY] — [Aaronson, "The QMA Singularity"](https://scottaaronson.blog/?p=9183); [The Quantum Insider](https://thequantuminsider.com/2025/09/29/gpt-5-serves-as-research-assistant-in-proving-one-of-quantum-computing-theorys-trickiest-theorems/)
  - Aaronson's 25 Nov 2026 post reportedly also cites Yupan Liu's AI-assisted QIP(2) = PSPACE; unverified. [SEARCH-ONLY] — [braindetox analysis](https://braindetox.kr/en/posts/scott_aaronson_scale_of_what_is_happening.html)
- Other 2026 AI-math claims seen only in passing (context, unverified): Jacobian conjecture counterexample credited to Claude (19 Jul 2026); OpenAI releasing hundreds of manuscripts on 6 Oct 2026; Alpöge announcing ERH over number fields and abc (7 Dec 2026); OpenAI's claimed disproof of the smooth 4D Poincaré conjecture (early Dec 2026). [TERTIARY]/[relay] — [Wikipedia: Alpöge's proof](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis); [AI Weekly relay](https://aiweekly.co/alerts/zamir-and-williams-say-openais-matrix-multiplication-paper-hides-first)

### Inferences
- Doc claim scorecard: "Lean proof of RH announced 20 Nov 2026" = corroborated (release date). "Joint Lean FRO / Mathlib Initiative statement" = corroborated second-hand, dated 21 Nov (not 20 Nov); primary text not seen. "P vs NP remains open" = corroborated. "Hodge conjecture remains open" = not checked (out of scope here). "Transformed mathematics" = an evaluative claim; the sources support "rapid, contested change in how proofs are certified", not consensus.
- Caveat on my own verification: every source is either Wikipedia or an arXiv preprint about the event; I did not run Lean, read the joint statement, or see Clay's text. The convergence of independent arXiv authors (Banks, Hassanat, Fukui) makes fabrication of the event itself unlikely, but precise wording and scope (RH vs GRH) remain second-hand, and sources conflict on scope.
- For P vs NP specifically: no source claims any AI system has proved or approached a superpolynomial Boolean lower bound. The reported pattern (algebraic VP ≠ VNP first, a polylog-superlinear Boolean lemma second) matches experts' prior ordering of difficulty.

### Gaps
- Could not open: the Lean FRO / Mathlib Initiative statement (URL unknown), Clay's statements, alpo.ge/remark.pdf, Scientific American, Quanta, Nature, New Scientist, GitHub repos. Recommend the report writer treat the exact quotes as Wikipedia-reported.
- Line-count conflict: Wikipedia's RH article gives 76,000 lines for "a later Anthropic version" while Hassanat's arXiv abstract gives ~300,000 for the readable version; the dedicated article reconciles them as two different versions (compact vs readable).
- No source found on a Lean formalization of any classical complexity lower bound relevant to P vs NP beyond the VP/VNP claims.

## 7. P vs NP and the "verification cheap, search expensive" structure of AI theorem proving

### Takeaway
Formal theorem proving is the canonical NP-style setting: checking a Lean proof is mechanical and fast relative to finding it, while finding a bounded-length proof is NP-complete in general. The 2026 events illustrate both halves: a 17M-line proof was kernel-checked within a day, while search cost was large and human comprehension remains the bottleneck. P ≠ NP says no uniform polynomial method makes search as easy as checking in the worst case; it does not forbid strong heuristic search on the structured instances mathematicians care about.

### Cited Findings
- NP is exactly the class where "yes" answers are verifiable in polynomial time. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Check cost vs search cost in the RH case: the full library (175,187 modules) builds in about an hour on 1,000-1,500 cores and was independently re-checked by multiple kernels within about a day; the search effort included an earlier failed attempt of 31 million tokens across 650 ideas and 60 agents (Aug 2026), about six weeks of human-guided work (6 Oct to 16 Nov), and an estimated order of US$1M in tokens at retail prices (Jared Kaplan's estimate). [TERTIARY] — [Wikipedia: Alpöge's proof of the Riemann hypothesis](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis)
- Once the formal statement is fixed, the checker decides whether the proof establishes it; referee judgment shifts to (before) choosing the formal statement and (after) understanding why the theorem holds. [PRIMARY, commentary] — [arXiv:2611.38553](https://arxiv.org/abs/2611.38553)
- Kernel checking confirms formal correctness but not that definitions capture the intended mathematics, nor human understanding; hence a distributed audit of 803 units with a "vacuity checklist". [PRIMARY] — [arXiv:2612.08225](https://arxiv.org/abs/2612.08225)
- Same caveat in the VP/VNP case: Lean checks proofs; whether the statement says what is claimed is separate, and experts were still checking definitions on 17 Dec 2026. [TERTIARY] — [Wikipedia: Arithmetic circuit complexity](https://en.wikipedia.org/wiki/Arithmetic_circuit_complexity)
- Reported Zamir remark on the Element Distinctness lemma, on AI as a search process without judgment of significance: "it's not a scientist who cares about science, it's a robot answering well-posed questions." — [AI Weekly relay](https://aiweekly.co/alerts/zamir-and-williams-say-openais-matrix-multiplication-paper-hides-first)
- Meta-complexity ties learning, proof search and cryptography together: the natural-proofs property "constructive + large + useful" is an efficient distinguisher of easy functions from random ones, and its nonexistence is what OWFs imply. [TERTIARY] — [Wikipedia: Natural proof](https://en.wikipedia.org/wiki/Natural_proof); OWF ⇔ average-case hardness of K^t [PRIMARY] — [arXiv:2009.11514](https://arxiv.org/abs/2009.11514)

### Inferences
- AI proving exploits the NP structure as an engineering design: an untrusted, expensive, heuristic generator plus a cheap trusted verifier. Trust then needs only the verifier (kernel) and the specification; this is why a 17M-line unread proof could be "certified" in a day.
- What the 2026 episode adds to the P vs NP picture: three costs, not two. Search (expensive, now partly automated), verification (cheap, automated), and specification/understanding (not in NP's model at all, and currently the slow step).
- P ≠ NP is a worst-case statement about all instances; "theorems humans care about" are a tiny, highly structured, compressible subset. Success of AI provers is evidence about the average/structured case (a Heuristica-like regime for mathematics), not about P vs NP.
- Self-reference: a proof of P ≠ NP would be a statement that proof search is hard in general, found (possibly) by proof search. If P = NP with a practical algorithm, short proofs of all theorems with short proofs would be findable mechanically (Gödel's 1956 point, [MEMORY]).

### Gaps
- [MEMORY] "Does a proof of length ≤ n exist?" being NP-complete (for fixed proof systems, n in unary) and Gödel's 1956 letter are standard but not sourced this session.
- No quantitative source comparing search compute to check compute beyond the figures above; the US$1M figure is one executive's estimate relayed by Wikipedia.

## 8. Expert opinion, dissenting views, and what would count as an answer / near-term routes

### Takeaway
Polls show a strong and growing majority for P ≠ NP (61% in 2001, 83% in 2011, 88% in 2018; 99% among experts in 2018). Dissent takes three forms: P = NP but uselessly (Knuth), independence from standard axioms, and "wrong question" (constants and average case matter more). An accepted answer needs either a proof of a superpolynomial lower bound for an NP problem that beats all three barriers, or a polynomial algorithm for an NP-complete problem; realistic near-term progress is on intermediate targets.

### Cited Findings
- Gasarch polls: share believing P ≠ NP was 61% (2001), 83% (2011), 88% (2018), from 100, 151 and 124 responses (published 2002, 2012, 2019); among experts 99% in 2018. Gasarch: "This does not bring us any closer to solving P=?NP". [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Knuth: doubts a proof of P = NP would help in practice because it "will almost surely be nonconstructive." [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Independence: some suggest P vs NP may be "independent of standard axiom systems like ZFC". But if it were unprovable even in suitable extensions of Peano arithmetic, nearly polynomial-time algorithms would exist for all NP problems; so under the usual hardness beliefs, proving independence is no easier than proving lower bounds. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- Bounded-arithmetic version of the independence question is an active 2026 topic: S^1_2 is consistent with EXP ⊄ P/poly (Atserias-Müller). [PRIMARY] — [arXiv:2604.25251](https://arxiv.org/abs/2604.25251)
- "Galactic" caveat: P = NP with exponent like N^100 would have no immediate practical effect. [TERTIARY] — [Wikipedia: P versus NP problem](https://en.wikipedia.org/wiki/P_versus_NP_problem)
- GCT timescale: Mulmuley estimates about 100 years. [TERTIARY] — [Wikipedia: Geometric complexity theory](https://en.wikipedia.org/wiki/Geometric_complexity_theory)
- 2026 expert reaction (relayed): Aaronson's 25 Nov 2026 post reportedly was most surprised by the ω ≥ 9/4 lower-bound claim because he had not expected that kind of lower bound to be much easier than P ≠ NP-type problems, and he said he had not read far into the papers. [SEARCH-ONLY] — [braindetox analysis](https://braindetox.kr/en/posts/scott_aaronson_scale_of_what_is_happening.html); [mindstudio](https://www.mindstudio.ai/blog/ai-labs-math-proofs-matrix-multiplication/)
- Clay process as precedent for "what counts": after the RH Lean proof Clay reaffirmed (4 Dec 2026) waiting at least two years and requiring rigorous human understanding; its president noted "the rules of the prize were drawn up in a pre-AI era." [TERTIARY] — [Wikipedia: Alpöge's proof of the Riemann hypothesis](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis)

### Inferences
- What would count as an answer in late 2026: (i) a Lean-checked proof whose formal statement of P ≠ NP (or P = NP) is community-vetted, the bar the RH episode set; (ii) for Clay, additionally the two-year wait and human understanding. A formal statement of P vs NP is far easier to vet than RH's analytic definitions (Turing machines and polynomial bounds are elementary), so the specification risk is lower than for VP/VNP.
- Realistic near-term routes, ordered by apparent proximity (my assessment from the findings above):
  1. Confirm or refute the claimed Element Distinctness bound and get a clean, formalized proof; then push n·polylog n to n^{1+ε} for an explicit function. This would be the first real movement on general Boolean circuits since 1984.
  2. Human verification of VP ≠ VNP and extraction of the method; test whether any part transfers to Boolean settings (e.g. via arithmetization of Boolean circuits or tau-conjecture-style links).
  3. Hardness magnification targets: slightly superlinear bounds for MCSP-like problems against weak models that would magnify to major separations, if the locality obstacle can be avoided.
  4. Range Avoidance / iterative win-win line (Ren-Williams 2026): pushing near-maximal bounds down from E^{prMA}/1 toward E^NP and below.
  5. Meta-complexity: NP-hardness of MCSP / K^t variants, and excluding Pessiland or Heuristica via Liu-Pass-type equivalences.
  6. Bounded-arithmetic consistency/unprovability results (Atserias-Müller line) as the tractable form of the independence question.
- The Gasarch polls predate the 2026 AI results; no post-2026 poll was found. The polls measure belief, not evidence.

### Gaps
- [MEMORY] Knuth's stated belief that P = NP (2014 "Twenty Questions" interview) and the "galactic algorithm" term (Lipton-Regan) are well known but the Wikipedia extract only confirmed the non-constructive remark; not source-checked this session.
- No 2025-2026 Gasarch-style poll found; Complexity blog (Fortnow/Gasarch) and Lipton-Regan posts not opened.
- Aaronson's and other named theorists' 2026 reactions are known only through aggregators; Wigderson's "Mathematics and Computation" and Aaronson's "P =? NP" survey were not opened.
- Whether the AI labs have attempted P vs NP directly, and with what result, is unknown; I found no source.
