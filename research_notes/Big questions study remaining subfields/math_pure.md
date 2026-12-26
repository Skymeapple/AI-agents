# Seven big questions in pure mathematics (state as of 26 December 2026)

Tags: [opened] = page fetched this session; [summary] = search-result summary only, page not opened; [memory] = background knowledge, no source opened. Inferences are labelled.

Network note: web.stanford.edu failed to resolve (blocked in this session); not retried. Clay (claymath.org), Quanta, Nature, MathWorld, GitHub and the IAS pages were not opened — everything about them below is second-hand via Wikipedia or search summaries. The 2026 Wikipedia text is itself in flux (several passages carry "ambiguous"/"self-contradictory" tags), so treat [opened] Wikipedia items as "what the encyclopedia said on the day", not as settled fact.

Cross-cutting finding the report writer should not miss: the doc's status table (dated 25 Dec 2026) is already incomplete. It omits (a) an OpenAI claim of 4 Dec 2026 that the smooth 4D Poincaré conjecture is false, which bears directly on the doc's topology row, and (b) claimed AI results on function-field Langlands and on Hodge for CM abelian varieties. Its Yang–Mills and BSD wording could only be partly matched.

---

## 1. Number theory — in the Lean proof of the Riemann Hypothesis, which idea is essential?

### Takeaway
The doc's factual claims are verified in outline (20 Nov 2026 release, ~17.4M lines, Lean FRO/Mathlib endorsement, no human has read it all, Clay waiting for human understanding). Since the release the question has moved quickly: a ~300k-line (or ~76k-line; sources conflict) rewrite, several expository papers and a named proof skeleton now exist, so "extract a human-readable proof" is partly under way, while "prove some construction is necessary" has not been attempted by anyone I could find.

### What is asked and why it matters
Not "is RH true" but "what in the proof does the work": which construction is indispensable, and can the argument be compressed to something a person can hold. An answer decides whether the method transfers (Dedekind zeta, Hecke and automorphic L-functions are not covered) and is the test case for whether machine-verified but unread mathematics can seed further mathematics.

### Cited Findings
- On 20 Nov 2026 Levent Alpöge posted a four-page note plus a Lean archive of 175,187 files and 17,374,215 lines, claiming RH and GRH for Dirichlet L-functions, found working with Claude; the note itself contains no proof. Lean FRO and the Mathlib Initiative stated "We hereby certify that both the statement and the proof of the Riemann Hypothesis are correct". Scope excludes Dedekind zeta, Hecke and general automorphic L-functions. [summary] — [TNW](https://thenextweb.com/news/lean-mathlib-certify-riemann-hypothesis-proof-alpoge-claude)
- Wikipedia: development ran 6 Oct–16 Nov 2026; endorsement by Lean FRO/Mathlib came a day after release ("full confidence"); Andrew Sutherland (MIT) and Michael Rubinstein (Waterloo) also checked it in Lean; the proof is "not yet fully understood by mathematicians"; no natural-language proof was released by Alpöge. [opened] — [Wikipedia: Riemann hypothesis](https://en.wikipedia.org/wiki/Riemann_hypothesis)
- Clay Institute called the formal verification a "moment of enormous historic significance" and said reaching "the required state of rigorous human understanding" would be "arduous"; the infobox still lists RH among active Millennium Problems; no prize decision reported. [opened, second-hand] — [Wikipedia: Riemann hypothesis](https://en.wikipedia.org/wiki/Riemann_hypothesis)
- Proof skeleton as summarised on Wikipedia: three theorems (A, B, C) bound a main error term from above and below; the main term cancels, leaving an inequality controlling the prime-counting error; Landau's criterion then excludes zeros off the line. The method uses iterated theta lifts of modular forms with complex multiplication, converting the problem into a one-sided bound on a weighted sum over prime powers inert in an imaginary quadratic field. Alpöge describes an early milestone as a "descendant" of Stepanov's argument for curves over finite fields. [opened] — [Wikipedia: Riemann hypothesis](https://en.wikipedia.org/wiki/Riemann_hypothesis)
- Expert first impressions (via Wikipedia): Tao — the proof "appears to use the full power of modern developments" in Langlands and arithmetic geometry; Filippo Nuccio — it "basically contains all number theory produced in the last 50 years"; Alpöge himself predicts it can be "massively simplified"; Thomas Bloom — more algebraic than OpenAI's analytic proof of the "quasi-Riemann hypothesis". [opened] — [Wikipedia: Riemann hypothesis](https://en.wikipedia.org/wiki/Riemann_hypothesis)
- Shortened versions: Wikipedia says an Anthropic team released a ~76,000-line version on 25 Nov, and also attributes to Luke Sernau "300,000 lines (readable) or 76,000 lines (compact)", with the passage tagged self-contradictory. The Atlas paper gives ~300,000 lines for the Sernau et al. readable rewrite, compiling against Mathlib and proving Mathlib's `RiemannHypothesis` from Lean's three standard axioms. [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Riemann_hypothesis); [arXiv 2612.08225](https://arxiv.org/abs/2612.08225)
- Riemann Proof Atlas (A. B. Hassanat, v1 4 Dec, v2 18 Dec 2026): the rewrite's dependency graph yields 802 source files + 1 unit for the statement = 803 review units in a 16-step reading map; a unit is complete after two independent approvals. As of 18 Dec: nine approvals covering six units from five reviewers; three units at threshold, including the formal statement. The paper says it does not assert RH has been proved or accepted, and is not a second proof. [opened] — [arXiv 2612.08225](https://arxiv.org/abs/2612.08225)
- Vacuity dispute: J. L. Nielsen argued the archive is invalid because geometric/lattice witnesses are vacuously true. Schiller (27 Nov 2026) rebuilt the archive: build succeeds, statement is Mathlib's `RiemannHypothesis`, axioms are propext, Classical.choice, Quot.sound. Over ~1.48M constants, the trivial predicate `anyGeometry` is reached while the non-trivial `geoOf` is not; "no explicit elimination" of the geometric certificate detected. Conclusion: trivially inhabited predicates "do not, by themselves, invalidate a theorem accepted by a sound verification chain"; the paper "is not a certification of the claimed proof" and does not show the certificate is removable. [opened] — [arXiv 2611.37492](https://arxiv.org/abs/2611.37492)
- Expositions: W. D. Banks, "The Alpöge-Claude proof of the Riemann hypothesis" (5 Dec 2026, 39 pp., MPIM-Bonn), an expository account of the Dirichlet-L case. [opened] — [arXiv 2612.09198](https://arxiv.org/abs/2612.09198). Rubinstein: "An outline of the shortened proof of the Riemann Hypothesis" (v1.5.7, 29 Nov 2026, 49 pp.) and a 265-page working-draft guide to the zeta case. [summary] — [search result pointing to Towards AI](https://pub.towardsai.net/nobody-has-read-claudes-proof-of-the-riemann-hypothesis-bb321ba3b592)
- O. Holtz, "The Riemann Hypothesis for humans" (2 Dec 2026, 6 pp.): derives RH from a one-sided average of a weighted inert-prime sum sampled at j⁴ (keeping Mellin poles in Re s > 1/2), with a quadratic large sieve supplying the twist; for the iterated-theta-lift construction the remaining estimate is put on a single space of columns, basis-independently. "The arithmetic bound for its signed finite-place contribution is not derived here." [opened] — [arXiv 2612.03144](https://arxiv.org/abs/2612.03144)
- arXiv 2611.38553, "The Referee Was Right, and So Was Lean: Proof, Peer Review, and the Machine, 1665–2026" exists as a history/philosophy treatment. [summary; not opened] — [arXiv 2611.38553](https://arxiv.org/abs/2611.38553)

### Where it is stuck (check of the doc)
Doc: "proof too long; verification is not understanding". Confirmed, but already dated in one respect: length fell by a factor of ~60–230 within a week, and a three-theorem skeleton is public. Doc's bottleneck class would be "adjudication too expensive" (human reading cost). Inference: that fits the readable-proof half. The necessity half is closer to "concept undefined": there is no agreed formal notion of an idea being "essential" to a proof (reverse mathematics and proof-mining give partial notions, none standard for this purpose) [memory].

### What would count as an answer; routes
The doc's criterion (a human-readable proof, or an argument that some construction cannot be omitted) is sound, but the two halves differ greatly in difficulty. Routes:
1. Compression plus exposition (Sernau rewrite → Rubinstein/Banks/Holtz) until the conditional kernel (Holtz's finite-place bound; Theorems A–C) has a short human proof.
2. Dependency ablation in Lean: Schiller's traversal already shows one "geometric" predicate is trivially inhabited and never eliminated — direct evidence that parts of the 17.4M lines are scaffolding. Systematic ablation gives an empirical, not logical, notion of necessity.
3. Transfer tests: whether iterated CM theta lifts extend to L-functions outside the Dirichlet family is the practical test of which idea is doing the work.

### Inferences
- The fact that Holtz can isolate a single unproved estimate in 6 pages suggests the load-bearing content is the one-sided inert-prime bound from theta lifts; everything else (Landau criterion, Mellin analysis, large sieve) is classical. This is inference from abstracts, not from reading the proof.
- The formal-statement unit has two human approvals, so "wrong statement" risk is now low relative to "nobody understands why".

### Gaps
- Could not open the Lean FRO statement, Clay's page, or Rubinstein's PDFs; quotations are second-hand.
- 76k vs 300k line count is unresolved in sources.
- No source found that attempts a necessity/lower-bound argument for any construction.
- Outcome of Nielsen's critique beyond Schiller's narrow rebuttal is unknown.

### Candid assessment
The verification half is as solid as formal mathematics gets; the understanding half is progressing faster than the doc implies and a readable proof within a year or two looks plausible. An "argument of necessity" is a much less well-posed target, and may never be delivered in the form the doc imagines. The doc's disclosure that Claude wrote the doc and co-produced the proof applies to these notes too.

---

## 2. Arithmetic geometry — can the Langlands correspondence be fully established over number fields?

### Takeaway
No. Functoriality for general reductive groups over number fields remains conjectural with no announced route; the 2024 geometric proof (and a 2026 AI-claimed function-field result) live on the side of the dictionary where a curve exists, and that geometry is exactly what number fields lack.

### What is asked and why it matters
Reciprocity (Galois representations ↔ automorphic representations) and functoriality (transfer of automorphic representations along L-group homomorphisms) for all reductive G over number fields. It would subsume Artin's conjecture, Sato–Tate-type statements and generalised Ramanujan, and turn many separate conjectures on L-functions into corollaries [memory].

### Cited Findings
- Status per Wikipedia: GL(1) is class field theory; archimedean local case is Langlands' classification; Wiles' modularity is an instance of reciprocity, yet "the full Langlands conjecture for GL(2,ℚ) remains unproved"; for functoriality, "Attempts to specify a direct construction have only produced some conditional results." [opened] — [Wikipedia: Langlands program](https://en.wikipedia.org/wiki/Langlands_program)
- Function fields: L. Lafforgue (1998) global correspondence for GL(n); V. Lafforgue (2018) automorphic → Galois direction for all connected reductive groups; Ngô (2008) fundamental lemma. [opened] — [Wikipedia: Langlands program](https://en.wikipedia.org/wiki/Langlands_program)
- Geometric Langlands: a nine-person team led by Gaitsgory announced in 2024 a proof of the categorical, unramified geometric conjecture (Arinkin et al. 2024; Gaitsgory & Raskin 2025). [opened] — [Wikipedia: Langlands program](https://en.wikipedia.org/wiki/Langlands_program); Quanta coverage 19 Jul 2024 [summary] — [Quanta](https://www.quantamagazine.org/monumental-proof-settles-geometric-langlands-conjecture-20240719/)
- Fargues–Scholze geometrise local Langlands via the Fargues–Fontaine curve; this "is thus not a complete proof of the local Langlands correspondence for all reductive groups". [opened] — [Wikipedia: Langlands program](https://en.wikipedia.org/wiki/Langlands_program)
- 2026: Hansen & Mann, "The categorical local Langlands conjecture" (arXiv 2606.00983, 31 May 2026) — local, not global. [summary] — [arXiv 2606.00983](https://arxiv.org/abs/2606.00983)
- 2026: IAS ran a "Seminar on OpenAI's 722 Manuscripts"; on 19 Oct 2026 Joakim Faergeman spoke on "The Unramified Langlands Conjecture for Function Fields" (problem #014), noting that the characteristic-0 geometric proof led to "substantial progress towards the geometric Langlands conjecture in characteristic p, which is the same as the unramified version over function fields", and giving an overview of "OpenAI's proof". IAS language is "proposed"/"claimed". [summary] — [IAS listing](https://www.ias.edu/node/324101)
- Lue Pan named 2026 David Goss Prize recipient for work touching symmetric-power functoriality. [summary] — [citation PDF](https://www.math.columbia.edu/~goldfeld/CitationLuePan.pdf)
- Known number-field cases [memory, no source opened]: Arthur's endoscopic classification for classical groups; base change (Arthur–Clozel); symmetric-power functoriality for holomorphic modular forms (Newton–Thorne 2021); potential automorphy techniques (Taylor et al.); "beyond endoscopy" (Langlands, Sakellaridis) remains a programme rather than a proof.

### Where it is stuck (check of the doc)
Doc: "the geometric tools of function fields do not carry over". Confirmed and can be sharpened [memory + inference]: (i) over a number field there is no curve whose moduli of G-bundles (Bun_G) carries sheaves, and no Frobenius to pass from sheaves to functions; (ii) the 2024 theorem is categorical, unramified and over characteristic 0 — it is an equivalence of categories, not a statement about automorphic functions, and does not directly give even the function-field arithmetic statement (hence the separate char-p work); (iii) non-algebraic automorphic forms (Maass forms) have no Galois side at all; (iv) the trace formula reaches only endoscopic-type transfers. Classification: "methods blocked" — correct.

### What would count as an answer; routes
Doc's criterion, "functoriality for general reductive groups", is the standard one and is appropriate; note reciprocity is a second, not-implied target. Routes: (1) Fargues–Scholze-style geometrisation extended from local to global (an "arithmetic curve"/analytic stacks programme of Scholze et al.) [memory]; (2) beyond endoscopy / relative Langlands (Ben-Zvi–Sakellaridis–Venkatesh) to get transfers the stable trace formula cannot [memory]; (3) automorphy lifting and potential automorphy pushed group by group (the Newton–Thorne line).

### Inferences
- The 2026 function-field claim, if it stands, widens rather than narrows the gap in standing between function fields and number fields; it does not touch the doc's question.
- No evidence was found that the Lean RH proof's "full power of the Langlands program" produced new functoriality cases; unverified either way.

### Gaps
- Status of the OpenAI function-field manuscript (#014) after the IAS talk: no write-up found.
- No 2026 survey opened giving experts' own list of what fails to transfer; the list above is from memory.

### Candid assessment
This is the least time-bounded of the seven: there is no candidate strategy for general functoriality over number fields, only programmes. Progress in 2024–2026 has been real but almost entirely on the geometric, local and function-field sides. The doc's diagnosis is right.

---

## 3. Algebraic geometry — the Hodge conjecture

### Takeaway
Still open in general (doc's "仍未解决" verified). The notable 2025 progress is specific: Markman's work makes Weil classes algebraic on all abelian fourfolds of Weil type, giving Hodge for abelian varieties of dimension ≤ 5; 2026 adds unverified AI and non-specialist claims but nothing accepted.

### What is asked and why it matters
On a smooth complex projective variety, is every rational (p,p) cohomology class a rational combination of classes of algebraic subvarieties? A proof would make "algebraic" detectable by linear-algebraic/analytic data and underpin the theory of motives; a counterexample would break the expected dictionary between Hodge structures and geometry [memory].

### Cited Findings
- Status: main conjecture unresolved and a Clay problem; integral version false (Atiyah–Hirzebruch 1961); Totaro (1997) gave many more non-algebraic torsion classes via cobordism; Voisin (2002) showed the Kähler-manifold formulations fail; the generalized Hodge conjecture in Grothendieck's corrected form "is open". The article (last edited 20 Dec 2026) lists no 2024–2026 developments. [opened] — [Wikipedia: Hodge conjecture](https://en.wikipedia.org/wiki/Hodge_conjecture)
- Markman proved algebraicity of Hodge–Weil classes for abelian fourfolds of Weil type with discriminant 1 via hyper-Kähler geometry; Floccari–Fu (18 Apr 2025) gave a new proof via OG6-type varieties, also covering all powers. [summary] — [arXiv 2504.13607](https://arxiv.org/abs/2504.13607)
- Markman (Sept 2025, an ICM 2026 contribution) states algebraicity of Weil classes on all abelian fourfolds of Weil type; with Moonen–Zarhin's reduction, the Hodge conjecture for abelian varieties of dimension ≤ 5 follows. Preprint; refereed status not confirmed. [summary] — [arXiv 2509.23403](https://arxiv.org/abs/2509.23403)
- van Geemen–Rapagnetta (arXiv 2607.18341, 2026): "there are now several proofs" for the general abelian fourfold of Weil type with trivial discriminant, and another is offered. [summary] — [arXiv 2607.18341](https://arxiv.org/abs/2607.18341)
- 2026 preprints that are structural, not resolutions: Mostaed (2602.06865, explicitly does not show its class is non-algebraic); Diamond (2603.29157, sextic fourfolds with involution); Shen et al. (2602.13951, variational Hodge / deformation of (p,p)-classes). [summary] — [arXiv 2602.06865](https://arxiv.org/abs/2602.06865), [arXiv 2603.29157](https://arxiv.org/abs/2603.29157), [arXiv 2602.13951](https://arxiv.org/abs/2602.13951)
- A third-party write-up says OpenAI "Family 032" claims the rational Hodge conjecture for every complex abelian variety with complex multiplication; the write-up itself says review status is unchecked and it ran no Lean verification. Weak source. [summary] — [kingy.ai](https://kingy.ai/?p=932457)
- Zenodo/preprints.org "proofs" of the full conjecture exist and are unrefereed; a DataCamp article states the general conjecture is open as of Dec 2026 and Clay lists it unsolved. [summary] — [DataCamp](https://www.datacamp.com/blog/ai-and-the-hodge-conjecture)

### Where it is stuck (check of the doc)
Doc: "lack of a way to construct algebraic cycles". Confirmed: every known case (Lefschetz (1,1), abelian varieties of low dimension, Markman's via moduli of sheaves on hyper-Kähler varieties) works by finding a geometric source of cycles specific to the variety [memory + the Markman items]. Classification "methods blocked" is right. Inference: there is a second, under-stated obstacle — little idea where a counterexample would come from either, since the failures known (integral, Kähler) exploit torsion or non-projectivity that the rational projective statement excludes.

### What would count as an answer; routes
Doc: "a proof, or a counterexample" — correct, and unusually clean. Routes: (1) extend the hyper-Kähler/secant-sheaf technique of Markman to Weil-type abelian varieties of higher dimension (abelian varieties are the recognised test bed; CM case links to the claimed Family 032); (2) variational Hodge conjecture + Hodge loci (Cattani–Deligne–Kaplan algebraicity, André–Voisin programme) [memory]; (3) searching for counterexamples among Weil-type classes in dimension ≥ 6, where no construction is known.

### Inferences
- Because Hodge classes and cycles are both hard to formalise (Mathlib lacks much of the needed Hodge theory) [memory], Hodge is a poor near-term target for the Lean-first approach that produced RH; a claimed AI proof for the CM abelian case would be the first test.

### Gaps
- Could not confirm Markman's all-discriminant result has been refereed, or the content/status of OpenAI Family 032.
- No authoritative 2026 survey opened.

### Candid assessment
Real, specialist progress (dimension ≤ 5 abelian varieties) but no change in the general picture; the conjecture remains open with no consensus on its truth in high dimension. Of the Millennium problems in this cluster it is the one least touched by the 2026 wave.

---

## 4. Topology — can smooth 4-manifolds be classified?

### Takeaway
The doc's row is out of date: on 4 Dec 2026 OpenAI (with Alpöge named by Wikipedia as a claimant) posted a claimed disproof of the smooth 4D Poincaré conjecture, i.e. an exotic 4-sphere, "pending independent verification". Even if confirmed it answers one question (SPC4) and makes classification look harder, not closer.

### What is asked and why it matters
Is there a complete set of invariants distinguishing smooth structures on (simply connected, closed) 4-manifolds, or a proof that none can exist? Dimension 4 is the only dimension where the smooth Poincaré conjecture was open and where ℝⁿ has exotic structures; a classification would say whether gauge-theoretic invariants see everything [memory].

### Cited Findings
- Wikipedia: smooth (=PL) case in dimension 4 unresolved; standard methods "fail due to the failure of the Whitney trick in dimension 4"; for S⁴ the usual invariants vanish (b₂ = 0). It then states: "In 2026, artificial intelligence company OpenAI, as well as Turkish-American mathematician Levent Alpöge, claimed a counterexample for the case n=4, pending independent verification", citing an OpenAI GitHub preprint "Exotic four-spheres detected by Khovanov homology" (4 Dec 2026), Nature (Castelvecchi, 5 Dec 2026, "OpenAI claims another maths breakthrough as Poincaré conjecture falls to AI") and the Guardian (8 Dec 2026). [opened] — [Wikipedia: Generalized Poincaré conjecture](https://en.wikipedia.org/wiki/Generalized_Poincar%C3%A9_conjecture)
- The preprint sits in OpenAI's math repository, which describes its contents as output of an unnamed internal model, at varying stages of verification, best read as raw research data. Main paper 177 pages, depending on a 90-page companion on derived Khovanov skein lasagna modules. [summary] — [Stanford blog (Q. Ren), not opened: host blocked](https://web.stanford.edu/~qren18/blog/s4pc/2026-12-05-initial-thoughts.html)
- Formal checking: three independent checkers reportedly accepted a Lean proof that an exotic four-sphere exists, but that Lean proof follows a different, monopole-based argument; the 177-page Khovanov argument and the "infinitely many" claim are unverified, and the formalisation does not cover the broader geometric results. Topologists say review has just begun. [summary] — [Magica](https://magica.com/news/openai-khovanov-exotic-four-spheres-claim); [letsdatascience](https://letsdatascience.com/blog/software-accepts-openai-exotic-four-sphere-465-pages)
- Before the claim: a January 2026 survey "From knots to four-manifolds" still treats SPC4 as open, with gauge theory as the main source of progress. [summary] — [arXiv 2601.05425](https://arxiv.org/abs/2601.05425)
- Khovanov/skein-lasagna invariants detecting exotic 4-manifolds predate the claim (Ren–Willis, "Khovanov homology and exotic 4-manifolds", 2024). [summary] — [arXiv 2402.10452](https://arxiv.org/abs/2402.10452)
- Background [memory]: Freedman (1982) classified simply connected topological 4-manifolds; Donaldson and Seiberg–Witten invariants show many topological manifolds carry infinitely many smooth structures; no closed simply connected 4-manifold is known to have only finitely many; the Freedman–Gompf–Morrison–Walker (2010) strategy proposed using Khovanov/Rasmussen invariants on Cappell–Shaneson spheres; Manolescu–Piccirillo (2021) proposed zero-surgery pairs as candidates, later ruled out.

### Where it is stuck (check of the doc)
Doc: "dimension 4 lacks the tools of both higher and lower dimensions". Confirmed (Whitney trick fails; geometrisation-type tools are 3-dimensional). Class "methods blocked" is right. Inference: add that the existing invariants are known not to be complete in any proved sense and vanish on the hardest cases (homotopy spheres), which is why a non-gauge invariant (Khovanov) is the story of 2024–2026.

### What would count as an answer; routes
Doc: "a complete set of invariants, or a proof of unclassifiability" — reasonable, but note that for non-simply-connected 4-manifolds unclassifiability is already a theorem (Markov: every finitely presented group is a fundamental group, so the homeomorphism problem is undecidable) [memory]; the criterion needs restricting to simply connected manifolds. Routes: (1) verify the Dec 2026 exotic-sphere claim (human reading of the Khovanov route; reconcile it with the monopole-based Lean proof); (2) skein lasagna / Khovanov-type invariants as a second family alongside Seiberg–Witten; (3) the "geography/botany" programme and exotic small manifolds (CP², S²×S²) [memory].

### Inferences
- If exotic 4-spheres exist — and infinitely many — then connected sum with them could multiply smooth structures on every 4-manifold unless they are shown to act trivially; classification becomes strictly harder. This is inference.
- A Lean proof that follows a different argument from the paper it accompanies repeats the Navier–Stokes pattern (formal artefact ≠ the prose proof); the same faithful-translation critique applies.

### Gaps
- OpenAI preprint, Nature and Guardian pieces not opened; the Lean statement's faithfulness to "exotic S⁴" has not been independently assessed in any source found.
- Alpöge's role (co-claimant per Wikipedia, "co-author" per a blog) is unclear.

### Candid assessment
If the December claim survives, the most famous sub-question is settled in the negative within weeks of the doc being written, yet the doc's actual question (classification) moves further away. Until topologists have read the Khovanov argument, the correct status is "claimed, partly machine-checked, unconfirmed".

---

## 5. Analysis and PDE — when do 3D fluids form singularities?

### Takeaway
The doc's two claims are verified in substance: (a) OpenAI's 8 Sept 2026 forced Navier–Stokes blow-up has a Lean formalisation whose faithfulness to the written proof is disputed (Bastounis–Circelli–Hansen, 6 Oct); (b) Alpöge–Buckmaster's 20 Nov 2026 unforced blow-up is, per Wikipedia, not yet confirmed. Clay's problem remains listed as unsolved.

### What is asked and why it matters
Do smooth, finite-energy solutions of 3D incompressible Navier–Stokes (and Euler) stay smooth forever, or can they blow up in finite time, and under what data/forcing? Blow-up would bound the validity of the continuum model and change turbulence theory; regularity would need a new coercive quantity [memory].

### Cited Findings
- 8 Sept 2026: OpenAI claimed finite-time blow-up with a smooth external force plus a Lean formalisation, using a swarm of about 10,000 AI agents; solution reportedly reached 5 Sept after 88 hours; OpenAI said it would not claim the prize. [opened] — [Wikipedia: Navier–Stokes existence and smoothness](https://en.wikipedia.org/wiki/Navier%E2%80%93Stokes_existence_and_smoothness)
- Priority dispute: shortly before, Buckmaster and Alpöge reported related advances on Euler; Buckmaster said OpenAI adopted their methods; OpenAI denied it and on 10 Sept said his Codex prompts "could not have influenced the system in any way, including through training". [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Navier%E2%80%93Stokes_existence_and_smoothness)
- 17 Sept 2026: Constantin, Ignatova and Vicol argued OpenAI's method does not extend to real-analytic forcing — which also excludes the unforced case, zero force being real-analytic. [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Navier%E2%80%93Stokes_existence_and_smoothness)
- 6 Oct 2026: Bastounis, Circelli, Hansen, "Navier-Stokes lost in translation": the Lean proof "does not correspond" to the natural-language blow-up proof; they argue faithful autoformalisation is very high in the Solvability Complexity Index hierarchy (harder than the halting problem). [opened] — [arXiv 2610.08144](https://arxiv.org/abs/2610.08144). A summary says the mismatch concerns the bound (10.19) of the report, where the Lean estimate depends on an extra quantity. [summary] — [aiweekly](https://aiweekly.co/node/17452)
- 20 Nov 2026: Alpöge and Buckmaster published a proof of blow-up without external force; "its correctness has not yet been confirmed". The real-analytic-force and no-force versions are described as still unsolved; Clay's status page lists the problem as active. [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Navier%E2%80%93Stokes_existence_and_smoothness)
- A GitHub README describes "Finite-time blow-up for the Navier–Stokes equations" by L. Alpöge and T. Buckmaster with an accompanying Lean 4 formalisation, version of 20 Nov 2026; in September Buckmaster had said the Lean verification of a hypo-dissipative result was unfinished. Build status not checked. [summary] — [GitHub README](https://raw.githubusercontent.com/tristanbuckmaster/navier-stokes/main/README.md)
- Forcing is explicitly allowed in Clay's breakdown alternatives (C) and (D), per commentary; independent review of OpenAI's 166-page report was incomplete. [summary] — [Computational Complexity blog, 9 Sept 2026](https://blog.computationalcomplexity.org/2026/09/navier-stokes-and-lean.html)
- Background [memory]: Leray weak solutions (1934); Caffarelli–Kohn–Nirenberg partial regularity; Tao's averaged Navier–Stokes blow-up (2016); Elgindi C^{1,α} Euler blow-up (2021); Chen–Hou computer-assisted Euler blow-up with boundary (2022–23); DeepMind/Buckmaster et al. unstable self-similar singularities found by ML (2025).

### Where it is stuck (check of the doc)
Doc: "energy estimates and scaling do not match" — the standard supercriticality diagnosis; correct for the regularity direction [memory]. Class "methods blocked". Inference: after 2026 the live bottleneck has shifted to "adjudication too expensive": there are two long, machine-assisted blow-up claims whose checking (prose vs Lean correspondence; a 166-page report; an unconfirmed unforced proof) exceeds current refereeing capacity. The doc should record both.

### What would count as an answer; routes
Doc: "independently confirmed blow-up, or global regularity". Good, and "independently confirmed" is the right qualifier given the dispute. It should specify unforced (or the exact Clay alternative), since CIV show the forced construction cannot reach it. Routes: (1) independent human + formal audit of the Alpöge–Buckmaster unforced proof, with a human-checked Lean statement; (2) computer-assisted self-similar profiles (Hou, Buckmaster/DeepMind line) from Euler to Navier–Stokes; (3) statement-level audits in the style of the RH Atlas to settle faithfulness.

### Inferences
- Whether OpenAI's forced result "solves" Clay alternative (C)/(D) depends on the force class Clay requires; OpenAI declining the prize and CIV's real-analytic obstruction suggest the community does not treat it as the Millennium problem. Inference from secondary sources.
- The doc's wording "Lean verification disputed" is accurate but slightly loose: what is disputed is the correspondence between Lean and prose, not that Lean accepted something.

### Gaps
- Clay's own statement and the two primary manuscripts not opened.
- No expert assessment of the unforced proof found beyond "not yet confirmed".

### Candid assessment
This is the question most likely to be settled soon and the one with the messiest evidence. A confirmed unforced blow-up would end the Millennium problem; as of 26 Dec 2026 no independent confirmation exists for either result, and the forced one has a specific, published objection.

---

## 6. Probability — why are critical phenomena universal (rigorous scaling limits beyond 2D)?

### Takeaway
No rigorous scaling limit of any 3D critical lattice model exists; 2026 brought certified numerics (first claimed fully rigorous conformal-bootstrap bounds on 3D Ising exponents) that still assume the limit exists and is conformal. The doc's row stands.

### What is asked and why it matters
Why do microscopically different systems share critical exponents, and can one prove that critical 3D models (Ising, percolation, O(n)) converge to a specific limiting field theory? A proof would turn renormalisation-group universality from a heuristic into a theorem and give the first non-trivial rigorous 3D CFT [memory].

### Cited Findings
- Reehorst (14 Oct 2026, 105 pp.): closes four rigour gaps in the numerical bootstrap (pointwise vs region positivity, truncated conformal blocks, finite spin lists, floating point) using exact arithmetic in Q(√2) and Bernstein certificates; for Δσ ∈ [0.505, 0.5405] excludes all Δε ∈ (1/2, 3] except a small rectangle around the 3D Ising island, giving two-sided rigorous bounds on η and ν under "explicitly stated spectrum assumptions" (a spin-2 gap); certificates on Zenodo. [opened] — [arXiv 2610.20701](https://arxiv.org/abs/2610.20701)
- The same paper's part (iii) adds "the unproven — but universally assumed — hypothesis that the scaling limit of the critical 3d Ising model is a conformal (and not merely scale-invariant) field theory". [summary] — [arXiv 2610.20701](https://arxiv.org/pdf/2610.20701)
- A paper on the critical Ising model on the periodic cubic lattice (Z/LZ)³ (Oct 2026; a December 2026 summary) states a rigorous construction of the scaling limit remains open. [summary] — [arXiv 2610.21326](https://arxiv.org/abs/2610.21326)
- Certified intervals for β, ν, η, ω combining bootstrap, resummation and interval Monte Carlo (EPJ B, Jan 2026) — numerical certification, not a construction. [summary] — [EPJ B](https://epjb.epj.org/articles/epjb/abs/2026/01/10051_2025_Article_1109/10051_2025_Article_1109.html)
- Seven- and eight-loop ε-expansion estimates of η, ν, ω (Shapoval et al., arXiv 2607.07776; PRD Nov 2026). [summary] — [arXiv 2607.07776](https://arxiv.org/abs/2607.07776)
- A Dec 2026 preprint (2612.31314) claims an exact 3D Ising solution with Lean 4 verification; no independent confirmation; conflicts with the above. Treat as unverified. [summary] — [alphaXiv 2612.31314](https://www.alphaxiv.org/id/abs/2612.31314)
- Background [memory]: 2D — Smirnov (percolation on the triangular lattice, Ising fermionic observable), Chelkak–Smirnov universality on isoradial graphs, SLE/CLE; d ≥ 4 — Aizenman, Fröhlich triviality, Aizenman–Duminil-Copin (2021) marginal triviality in d = 4; 3D — continuity of the Ising phase transition (Aizenman–Duminil-Copin–Sidoravicius 2015) and inequalities on exponents, no existence of exponents; rigorous RG (Bauerschmidt–Brydges–Slade) handles d = 4 and long-range models near the upper critical dimension.

### Where it is stuck (check of the doc)
Doc: "beyond 2D there are no conformal tools". Confirmed: in 2D conformal invariance is infinite-dimensional and discrete holomorphicity gives exact observables; in 3D the conformal group is finite-dimensional and no discrete analogue is known [memory]. Class "methods blocked" — right. Inference: even 2D universality is only proved for restricted families (site percolation on one lattice), so "beyond 2D" slightly flatters the 2D state of the art.

### What would count as an answer; routes
Doc: "rigorous scaling limit of a 3D critical model". Correct as a milestone, but it is narrower than the question: one scaling limit does not explain universality across models; one needs the same limit for a family, or a rigorous RG fixed-point statement. Routes: (1) rigorous RG extended down from d = 4−ε / long-range models; (2) bootstrap-to-probability bridge — prove existence + conformal invariance of the limit so that Reehorst-type certified bounds become theorems about the lattice model; (3) random-current / random-cluster geometric methods (Duminil-Copin school) to prove existence of exponents first.

### Inferences
- The field is converging on a "conditional theorem" shape: given existence and conformality of the limit, exponents are rigorously bracketed. The unconditional half is entirely probabilistic and has seen no 2026 breakthrough in sources found.

### Gaps
- Numerical intervals for η, ν in Reehorst not in the abstract; not extracted.
- No 2026 probability-side survey opened; the background list is from memory.

### Candid assessment
Among the seven this has the clearest gap between what physics knows to many digits and what mathematics can prove at all. There is no visible route to a 3D scaling limit; expect certified conditional results to keep improving while the core problem stays open.

---

## 7. Combinatorics — Ramsey number growth rates

### Takeaway
Diagonal bounds stand at √2^k ≲ R(k,k) ≲ c^k with c lowered from 4 to (4−2⁻⁷) (2023), ≈3.7992 (2024) and, in a Sept 2026 preprint with Lean formalisation, 3.69507; the lower base √2 is unchanged since 1947. The exact base is nowhere near determined.

### What is asked and why it matters
What is lim R(k,k)^{1/k} (does it exist; is it √2, 4, or between)? It is the benchmark for how much disorder is possible: the lower bound measures how well random colourings do, the upper bound how much structure is forced; a determination would say whether random constructions are optimal [memory].

### Cited Findings
- Campos, Griffiths, Morris, Sahasrabudhe: R(k,k) ≤ (4−ε)^k, the first exponential improvement on Erdős–Szekeres (1935); ε = 2⁻⁷; method uses "book" graphs. [opened] — [Wikipedia: Ramsey's theorem](https://en.wikipedia.org/wiki/Ramsey%27s_theorem); [arXiv 2303.09521](https://arxiv.org/abs/2303.09521) [summary]
- The CGMS paper is published in Annals of Mathematics, vol. 203 no. 3 (2026). [summary] — [Annals](https://annals.math.princeton.edu/2026/203-3/p04) (Wikipedia still labels it a preprint.)
- Gupta, Ndiaye, Norin, Wei (July 2024): simpler inductive proof replacing the book algorithm, R(k,k) ≤ 3.7992^{k+o(k)} (search summaries say "3.8"). [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Ramsey%27s_theorem); [arXiv 2407.19026](https://arxiv.org/abs/2407.19026) [summary]
- Lu and Wang, "Retained-Set Descent for Diagonal Ramsey Numbers" (13 Sept 2026, v1 only, 20 pp.): "R(k,k) ≤ 3.69507^k for all sufficiently large k"; builds on the Gupta et al. framework; states the infimum of the diagonal exponent over all finite derivations of their scheme lies in [1.305, 1.307]; Lean 4 formalisation and Python certificate checks in a GitHub repository. [opened] — [arXiv 2609.14525](https://arxiv.org/abs/2609.14525)
- Lower bound: base √2 unimproved since Erdős's 1947 probabilistic argument (Spencer's improvement is a constant factor); no explicit construction gives an exponential lower bound. [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Ramsey%27s_theorem)
- Off-diagonal: R(3,k) = Θ(k²/log k) with constants 1/4 and 1 as listed; Mattheus–Verstraete (2024) R(4,k) = Ω(k³/log⁴k) against O(k³/log²k). Small cases: R(5,5) ≤ 46 (Angeltveit–McKay, Sept 2024); formal proofs of R(4,5) = 25 (HOL4, 2024) and certificates for R(3,8), R(3,9) (2025). The page has no entries dated 2026 and no LLM-derived results. [opened] — [Wikipedia](https://en.wikipedia.org/wiki/Ramsey%27s_theorem)
- [memory, no source opened]: 2025 preprints improved the R(3,k) lower constant beyond 1/4 (Campos–Jenssen–Michelen–Sahasrabudhe to 1/3; Hefty–Horn–King–Pfender to 1/2), and Ma–Shen–Xie (2025) gave an exponential improvement to lower bounds for R(ℓ, Cℓ) with C > 1 via a geometric random-graph construction — which does not improve the diagonal case. Wikipedia's constants above may therefore be stale.

### Where it is stuck (check of the doc)
Doc: "upper- and lower-bound methods are far apart". Confirmed numerically: bases √2 ≈ 1.414 vs ≈ 3.70. Class "methods blocked" fits. Inference: the two sides are blocked differently — the upper bound has been moving (three improvements in 3.5 years) via book/induction arguments, while the lower bound is stuck on the absence of anything better than uniformly random colourings; Lu–Wang's own statement that their scheme's exponent infimum is ≈1.306 (e^{1.306} ≈ 3.69) indicates the current upper-bound framework is nearly exhausted.

### What would count as an answer; routes
Doc: "the exact base of the Ramsey growth rate" — correct end state, but a nearer criterion deserves naming: any improvement of the lower base above √2, or an explicit exponential construction. Routes: (1) new upper-bound ideas beyond the CGMS/GNNW framework; (2) structured-random constructions (the Ma–Shen–Xie geometric idea) pushed to the diagonal; (3) machine search and formalised certificates — so far effective for small cases and for checking optimisation-style proofs (Lu–Wang ship Lean), not for new asymptotic ideas.

### Inferences
- ln 3.69507 ≈ 1.307, matching the upper end of Lu–Wang's [1.305, 1.307] interval; so the claimed bound is essentially the limit of their method. (Arithmetic inference; the abstract does not define "diagonal exponent".)
- Lu–Wang is a three-month-old, unrefereed preprint with no visible follow-up in sources found; its Lean artefact lowers error risk in the inequality-chasing but not in the modelling of the source bound.

### Gaps
- No 2026 result on the lower bound found; could not open primary sources for the 2025 R(3,k) improvements.
- No expert commentary located on Lu–Wang.

### Candid assessment
Steady, verifiable progress on one side and none on the other. The exact base is not a near-term prospect; the scientifically decisive event would be the first move of the lower bound off √2, which nobody appears close to.

---

## 8. Check of the doc's other dated status claims (Yang–Mills, BSD, table as a whole)

### Takeaway
Both rows are roughly right but imprecise, and the table omits a major December claim (exotic 4-sphere). The Yang–Mills "Lean version" could not be verified; the BSD entry understates what Wikipedia reports.

### Cited Findings
- Yang–Mills: Wikipedia says OpenAI announced on 26 Oct 2026 (its own reference is dated 6 Oct — inconsistency in the article) an AI-generated proof of the existence part, not the mass gap; "The existence proof was verified by an independent team led by David Gross", citing a 9 Nov 2026 statement of a shepherding committee (Douglas, Gross, Jaffe, Klebanov, Nekrasov). "The mass gap problem remains unproven." Clay lists it unsolved ("partial proof"). The article does not mention a Lean formalisation or the phrase "short-distance construction". [opened] — [Wikipedia: Yang–Mills existence and mass gap](https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap)
- BSD: Wikipedia says OpenAI released on 19 Dec 2026 a Lean-formalised proof and preprint of weak BSD for elliptic curves over ℚ (rank = order of vanishing at s = 1) together with finiteness of Sha(E/ℚ), via height and period bounds from "arithmetic tensor geometry"; Jack McCarthy and Andrew Sutherland independently compiled the Lean under standard axioms; human checks of the Lean definitions and peer review are in progress; a Clay update of 23 Dec 2026 called it comparable in importance to the RH announcement; the problem remains in the "Active" group. MathWorld is only linked, not quoted. [opened] — [Wikipedia: Birch and Swinnerton-Dyer conjecture](https://en.wikipedia.org/wiki/Birch_and_Swinnerton-Dyer_conjecture)
- Navier–Stokes, RH, Hodge: see sections 5, 1, 3 — verified in substance.
- Omitted from the doc: the 4 Dec 2026 exotic 4-sphere claim (section 4).

### Inferences
- Doc's "Yang–Mills: short-distance construction has a Lean version, mass gap open": mass-gap half verified; "Lean version" unverified (Wikipedia credits human verification by a Gross-led team). Possibly the doc conflated sources, or a Lean artefact exists that I did not find.
- Doc's "BSD: rank-equality part verified in Lean per MathWorld; Clay lists unsolved": consistent with Wikipedia's account (weak BSD = rank equality; Lean compiled independently; Clay active), but the MathWorld attribution itself was not checked, and Wikipedia adds Sha finiteness and a 23 Dec Clay statement the doc does not mention.

### Gaps
- MathWorld and claymath.org not opened; the OpenAI Yang–Mills and BSD manuscripts not opened.
- Whether "existence" in the Yang–Mills claim meets the Wightman/Osterwalder–Schrader axioms required by the Clay statement is not stated in the sources read.

### Candid assessment
The doc's table was a fair snapshot for five of six rows but was written while claims were landing weekly; anything in it should be re-dated and re-checked before reuse. The common pattern across RH, Navier–Stokes, 4D Poincaré, Yang–Mills and BSD is identical: a machine-accepted artefact exists, human confirmation of what it means does not yet.
