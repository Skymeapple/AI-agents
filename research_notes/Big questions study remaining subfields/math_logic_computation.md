# Dynamical systems, logic, set theory, cryptography, quantum computing, learning theory — six open big questions (state as of 26 December 2026)

Evidence tags: [opened] = page fetched in this session; [summary] = search-result summary or arXiv API abstract listing only (for arXiv API listings the abstract text itself was read, but not the paper); [memory] = background knowledge, source not opened in this session. Inferences are labelled.

Network note: therecord.media and newsroom.ibm.com did not resolve in this session (blocked hosts); en.wikipedia.org returned 404 for "Palis_conjecture" (no such article). arxiv.org, export.arxiv.org and anthropic.com were reachable.

Doc check (applies to all six rows): the doc's mathematics table gives each of these rows only a "stuck" cell and an "answer" cell. It makes **no dated 2026 factual claims about any of these six rows**; its dated claims in this section concern the Riemann hypothesis, Navier–Stokes, Yang–Mills, BSD, P vs NP and Hodge, which are outside this assignment. The doc's own caveat says the table cells "come from background knowledge and model judgement, not item-by-item retrieval". Three of the six rows turn out to have material December 2026 developments that the doc does not mention (Palis, Ultimate-L, lattice cryptanalysis); see below.

---

## 1. Dynamical systems: can the long-term behaviour of typical systems be reduced to a few types (Palis conjecture)?

### Takeaway
The conjecture is proved in one dimension and in several restricted higher-dimensional classes, while the general smooth case is blocked by the Newhouse phenomenon (robust coexistence of infinitely many attractors). On 16 December 2026 an AI-generated "proposed proof" of the strong C¹ Palis conjecture in all dimensions was posted to arXiv; it is ten days old, unreviewed and not formally verified, and even if correct it covers only the C¹-generic (topological) version, not the measure-theoretic "finitely many attractors for most systems" version the doc's row describes.

### Cited Findings
**What is asked**
- Palis's finiteness conjecture: for a dense (ideally "typical") set of systems there are finitely many attractors whose basins cover Lebesgue-almost all of phase space, each carrying a physical (SRB) measure and stable under perturbation. Palis's notion of attractor requires a positive-measure basin and transitivity, differing from Milnor's; restated for interval maps in a November 2025 preprint [summary] — [arXiv:2511.09718](https://arxiv.org/pdf/2511.09718)
- A second, "strong" Palis conjecture is a dichotomy rather than a count: every diffeomorphism can be C^r-approximated by one that is either hyperbolic or exhibits a homoclinic tangency or a heterodimensional cycle. Crovisier–Pujals proved "essential hyperbolicity" far from homoclinic bifurcations in the C¹ topology [memory] — [arXiv:1011.3836](https://arxiv.org/abs/1011.3836)

**Where it is stuck**
- One-dimensional case is essentially done: finiteness of attractors for one-dimensional maps with discontinuities was shown by Brandão, Palis and Pinheiro (2013/2016) [summary] — [arXiv:1401.0232](https://arxiv.org/abs/1401.0232); statistical regular-or-stochastic dichotomies for smooth unimodal families [summary, authors from memory: Avila–Moreira] — [arXiv:math/0105221](https://arxiv.org/pdf/math/0105221)
- Higher dimensions, restricted classes: finiteness of partially hyperbolic attractors with one-dimensional centre (Crovisier, Potrie, Sambarino), aimed at the related Bonatti–Palis conjecture in dimension 3 [summary] — [arXiv:1706.08684](https://arxiv.org/pdf/1706.08684). Generic C¹ vector fields have either infinitely many homoclinic classes or finitely many attractors (Carballo–Morales, 2001) [summary] — [arXiv:math/0105143](https://arxiv.org/abs/math/0105143). For vector fields the conjecture involves homoclinic tangencies and singular hyperbolicity; three-dimensional typical flows are "well understood" while higher dimensions are partial [summary] — [arXiv:2001.11724](http://arxiv.org/abs/2001.11724v1)
- The obstruction: the Newhouse phenomenon. Berger constructed generic finite-parameter families in which infinitely many sinks coexist robustly for every parameter, a counterexample to the version of the conjecture that takes "typical" in the Kolmogorov (parametric) sense [memory] — [arXiv:1411.6441](https://arxiv.org/abs/1411.6441)
- Systems with "historic behaviour" (time averages that do not converge) are a second way finiteness fails [summary] — [arXiv:2107.12498](https://arxiv.org/pdf/2107.12498)

**2025–2026 developments**
- 16 December 2026: Fan Yang and Jiagang Yang, "Aperiodic Classes, Newhouse Phenomenon and the Strong Palis Conjecture". The abstract states that "under the guidance of the named authors, ChatGPT 6.3 Astra proposes a proof of the strong C¹ Palis conjecture in any dimension", by combining generic absence of aperiodic classes away from homoclinic tangencies with generic hyperbolicity of homoclinic classes away from tangencies and heterodimensional cycles; it also "proposes proofs" of Pujals' conjecture on the Newhouse phenomenon in arbitrary dimension and generic finiteness of chain recurrence classes for 3-dimensional partially hyperbolic diffeomorphisms with one-dimensional centre. v1 only; no comments field, no formal verification, no peer review listed [opened] — [arXiv:2612.26711](https://arxiv.org/abs/2612.26711)
- 14 October 2026: Costa and Poletti state that partially hyperbolic skew-products over Axiom A diffeomorphisms with circle fibres generically satisfy the Palis conjecture (finitely many physical measures, basins of full volume), and study the non-generic case via "emergence" [summary] — [arXiv:2610.20946](http://arxiv.org/abs/2610.20946v1)

### Inferences
- Bottleneck class: **methods blocked**, with a secondary **concept undefined** component. The doc's "chaos and stable regions interleave" is accurate but understates the point: the interleaving is itself a theorem (Newhouse, Berger), so the question that survives is which notion of "typical" (C¹-generic, C^r-dense, prevalent in parameter families) makes finiteness true. That choice is not settled, so part of the problem is definitional.
- The doc's answer criterion, "a finite classification for general smooth systems", is too strong as written: Berger's result already rules it out for one natural reading of "typical". A sharper criterion: (a) a verified proof of the strong (dichotomy) conjecture in C¹, and (b) for C^r, r ≥ 2, either finiteness for a prevalent set or a theorem that infinitely many attractors persist on a set that is not negligible, with a quantitative replacement (e.g. emergence growth rates).
- Most promising routes: (1) refereeing or formalising the December 2026 C¹ claim, which builds on the Crovisier–Pujals line; (2) the emergence programme, which replaces "finitely many" with a measured complexity of the set of statistical behaviours; (3) extending the partially hyperbolic finiteness results beyond one-dimensional centre.
- Candid assessment: the C¹ topological half of the programme may have just fallen, but nothing can be said about correctness yet, and C¹ genericity is the regime where perturbation tools (connecting lemmas) are available and the physical relevance is weakest. The measure-theoretic, higher-smoothness question the doc actually poses remains open and is likely false in its naive form.

### Gaps
- No independent assessment of arXiv:2612.26711 was found (ten days old). The model name "ChatGPT 6.3 Astra" is taken from the abstract; I did not verify anything about the system.
- I did not open Palis's original 2000 statement; the formulation above is from memory and from secondary abstracts.
- No Wikipedia article exists for the conjecture, so there is no neutral summary to cross-check against.

---

## 2. Mathematical logic: why are the consistency strengths of natural theories well-ordered?

### Takeaway
The phenomenon is real and unexplained; the best current work (Walsh, Montalbán–Walsh) sidesteps the undefined word "natural" by proving well-ordering theorems for robust proxies (reflection strength, ordinal analysis) and by trying to show that consistency operators are canonical, in analogy with Martin's conjecture. I found no 2025–2026 result that changes the status; the main event is the journal publication of Walsh's survey.

### Cited Findings
**What is asked**
- "It is a well-known empirical phenomenon that natural axiomatic theories are pre-well-ordered by consistency strength. Without a precise mathematical definition of 'natural,' it is unclear how to study this phenomenon mathematically." Walsh's survey covers strategies based on reflection principles and ordinal analysis, parallels with recursion theory, and open problems. Submitted June 2021, v3 March 2025, published Bull. Symb. Logic 32 (2026) 47–81 [opened] — [arXiv:2106.05794](https://arxiv.org/abs/2106.05794)
- In general the consistency-strength order is neither linear nor well-founded: there are incomparable theories and infinite descending chains, built by Gödel/Rosser-style self-reference; the claim is only about theories "that arise in practice" [summary] — [arXiv:2106.05794 (html)](https://arxiv.org/html/2106.05794v3)

**Where it is stuck**
- Martin-conjecture analogy: Montalbán and Walsh study recursive monotone functions on the Lindenbaum algebra of EA and show the consistency operator is, in a precise sense, inevitable among them, mirroring Martin's conjecture on natural Turing degrees [summary] — [arXiv:1708.07615](https://arxiv.org/pdf/1708.07615)
- Limits of that programme: Walsh, "Evitable iterates of the consistency operator", reports that the optimistic conjecture (every such monotone function is equivalent to an iterate of Con) does not hold in the form hoped [summary] — [arXiv:2202.01174](http://arxiv.org/abs/2202.01174v2)
- A theorem without the word "natural": for Π¹₁-reflection strength and inclusion of Π¹₁ theorems, the pre-well-ordering "becomes a genuine well-ordering" for a broad class of theories, with no quantification over natural theories [summary] — [arXiv:2201.05284](https://arxiv.org/abs/2201.05284v2)
- The opposing view: Hamkins presents "natural instances of nonlinearity and illfoundedness in the hierarchy of large cardinal consistency strength, as natural or as nearly natural as I can make them", arguing the linearity may be an artefact of which theories people choose to study [summary] — [arXiv:2208.07445](http://arxiv.org/abs/2208.07445v2)

**2025–2026 developments**
- The only dated item found is the publication of Walsh's survey in the Bulletin of Symbolic Logic (2026 volume; online December 2025) [opened] — [arXiv:2106.05794](https://arxiv.org/abs/2106.05794). An arXiv API query for recent abstracts combining "consistency strength", "natural" and "well-ordered" returned nothing newer than 2022 [summary] — [export.arxiv.org query](https://export.arxiv.org/api/query?search_query=abs:%22consistency+strength%22+AND+abs:natural+AND+abs:%22well-ordered%22&sortBy=submittedDate&sortOrder=descending&max_results=5)

### Inferences
- Bottleneck class: **concept undefined**. The doc's diagnosis ("natural" has no formal definition) matches the literature exactly; Walsh's abstract says the same in nearly the same words.
- The doc's answer criterion ("give a definition and prove linearity, or exhibit a natural counterexample") is correct but has a known weakness on both branches: any definition can be accused of being chosen to make the theorem true, and Hamkins's counterexamples show that "natural counterexample" is disputed for the same reason. A more testable criterion: a structural theorem of Martin-conjecture type, i.e. every theory-to-theory operation satisfying stated invariance conditions is equivalent on a cone to an iterate of a reflection principle. That would explain the phenomenon without defining "natural".
- Promising routes: (1) the Π¹₁-reflection / ordinal-analysis route, which already yields real well-ordering theorems but only reaches theories with an ordinal analysis (well below ZFC); (2) the inevitability-of-Con route, damaged but not dead; (3) inner-model theory for large cardinals, where linearity is explained case by case through canonical models. [Recheck 27 Dec 2026: the abstract of arXiv:2201.05284 claims genuine pre-well-orderings, not well-orderings.]
- Candid assessment: this is a question where the explanandum is sociological as much as mathematical, and progress consists in replacing it with nearby precise questions. It has seen little movement since 2022, and it is not obviously accelerated by cheap machine proof, because the difficulty is in choosing the statement.

### Gaps
- I did not find any 2026 preprint proposing a formal definition of naturalness; absence in one arXiv query and one web search is weak evidence of absence.
- Status of Martin's conjecture itself (partial results by Lutz, Siskind and others) was not checked in this session.

---

## 3. Set theory: how large is the continuum, and is the question determinate?

### Takeaway
Until this month the field had two rival candidate axioms pointing in opposite directions (forcing axioms / (*) giving continuum = ℵ₂; V = Ultimate-L giving CH) plus a pluralist camp denying determinacy. On 21 December 2026 a preprint by Alejandro Poveda claimed that Woodin's Ultimate-L conjecture fails; if it survives scrutiny, the CH-affirming programme loses its central conjecture. It is five days old and unverified.

### Cited Findings
**What is asked**
- CH is independent of ZFC (Gödel's consistency result, Cohen's forcing); Gödel's programme asks whether natural new axioms decide such statements [summary] — [Müller–Sargsyan, "Gödel's Program in Set Theory", arXiv:2412.07325](http://arxiv.org/abs/2412.07325v2)
- Woodin conjectured that a theory compatible with large cardinals and invariant under forcing for sets of hereditary size at most ℵ₁ would refute CH; his results come close but the conjecture remains open (Dehornoy survey) [summary] — [Dehornoy survey](https://dehornoy.lmno.cnrs.fr/Surveys/DgtUS.pdf). Woodin later shifted towards an alternative to V = L that keeps CH [summary] — [arXiv:2503.04192](https://arxiv.org/pdf/2503.04192)

**Where it is stuck**
- Forcing-axiom side: Asperó and Schindler proved that Martin's Maximum⁺⁺ implies Woodin's axiom (*), unifying the two main routes to "continuum = ℵ₂"; a 2023 exposition follows their proof [summary] — [arXiv:2305.07784](https://arxiv.org/pdf/2305.07784)
- Ultimate-L side: the Ultimate-L conjecture asserts, roughly, that a canonical L-like inner model can accommodate all large cardinals; V = Ultimate-L implies CH. Goldberg's work on the Ultrapower Axiom was offered as "some evidence for the Ultimate L Conjecture" [summary] — [arXiv:2007.04812](http://arxiv.org/abs/2007.04812v1)
- Pluralist side: Hamkins's multiverse view holds that CH is already settled by our knowledge of how it behaves across models, and has no further determinate truth value [memory] — [arXiv:1108.4223](https://arxiv.org/abs/1108.4223)
- New large cardinals already strained the HOD/Ultimate-L picture: Aguilera, Bagaria and Lücke introduced exacting and ultraexacting cardinals, which "challenge commonly held intuition on strong axioms of infinity" and bear on the HOD conjecture [summary] — [arXiv:2411.11568](http://arxiv.org/abs/2411.11568v4)

**2025–2026 developments**
- 21 December 2026: Alejandro Poveda, "The failure of the Ultimate-L conjecture". Abstract: "We prove Tower Sealing from a supercompact cardinal and a proper class of Woodin cardinals. This implies that under Woodin's V = Ultimate-L there are no supercompact cardinals. In particular, Woodin's Ultimate-L conjecture fails. This constitutes a major shift in paradigm in the foundations of mathematics." Single author, v1, math.LO, no comments field, no mention of AI assistance or formalisation [opened] — [arXiv:2612.36019](https://arxiv.org/abs/2612.36019)
- Context for that claim: December 2025, Sargsyan and Trang showed a weak form ("Partial Tower Sealing") holds in generic extensions of hod mice with a strong cardinal and a proper class of Woodin cardinals, that full Tower Sealing fails in such extensions in general, and that the weak form has consistency strength below a Woodin limit of Woodin cardinals [summary] — [arXiv:2512.06323](http://arxiv.org/abs/2512.06323v1)
- May 2025 (v3 later): Goldberg and Hathaway, (Σ²₁)^uB absoluteness between V and HOD from a proper class of Woodin cardinals [summary] — [arXiv:2505.01393](http://arxiv.org/abs/2505.01393v3)
- Unreliable item, recorded so the writer does not pick it up: a Preprints.org manuscript (August 2025) claims to prove the Ω-conjecture and resolve CH with a physics link; no corroboration found [summary] — [preprints.org 202508.1304](https://www.preprints.org/manuscript/202508.1304)
- A December 2026 Erdős-problem result was reported as proved assuming GCH; that is a conditional use of CH-type hypotheses, not progress on CH [summary, weak aggregator source] — [fourweekmba.com](https://fourweekmba.com/ai-what-is-the-continuum-hypothesis-the-erdos-proofs-catch/)

### Inferences
- Bottleneck class: **concept undefined** (no agreed criterion for accepting a new axiom), not "methods blocked". The doc's stuck cell ("existing axioms cannot decide") states the independence fact but that is the starting point, not the bottleneck; the real blockage is the absence of an adjudication procedure for axioms. The doc's classification should be read that way.
- The doc's answer criterion ("a new axiom that is generally accepted") is sociological and has no failure condition. A sharper version: a mathematical theorem that eliminates one of the live candidates (as Poveda's claim would), or a convergence theorem showing the candidates agree. An answer by elimination is more realistic than an answer by consensus.
- If Poveda's result holds, the inference is: V = Ultimate-L becomes incompatible with supercompact cardinals, so it can no longer serve as the "final" axiom compatible with all large cardinals; the forcing-axiom answer (continuum = ℵ₂) and the pluralist position both gain relative standing, but neither is thereby established. This is my inference, not a claim in the abstract.
- Promising routes: (1) verification of the Tower Sealing proof (formalisation is now plausible given 2026 proof tooling, but large-cardinal forcing arguments are not yet routine in Lean); (2) the Asperó–Schindler line, extending MM⁺⁺/(*) towards a canonical theory of H(ω₂) and beyond; (3) HOD-conjecture and inner-model work for supercompacts, which decides whether any L-like model at that level can exist.
- Candid assessment: this is the row most affected by a result the doc does not mention, but the result is days old, single-author and unrefereed, with unusually strong wording in the abstract. Even on the best case the continuum question is not answered; one of three contenders is removed.

### Gaps
- No expert reaction to arXiv:2612.36019 was found; none could reasonably exist yet. Whether Woodin or others accept the argument is unknown.
- I did not open the Asperó–Schindler paper or Woodin's formulation of the Ultimate-L conjecture; statements of them are from memory and secondary abstracts.

---

## 4. Cryptography: do one-way functions exist; can average-case hardness be derived from worst-case hardness?

### Takeaway
Existence of one-way functions remains unproved (it would imply P ≠ NP). The meta-complexity programme now gives worst-case characterisations of one-way functions, but only for bespoke Kolmogorov-complexity problems and mostly under derandomisation assumptions, not from NP-hardness. In the second half of 2026 AI-driven cryptanalysis produced published attacks on structured-lattice assumptions; the "labs hold cryptography-relevant discoveries" report is partly sourced: Anthropic itself states that it is withholding some results, while the "RSA-2048 broken" rumour has no primary source.

### Cited Findings
**What is asked / where it is stuck**
- Liu and Pass (2020): one-way functions exist if and only if time-bounded Kolmogorov complexity is mildly hard on average, the first characterisation of OWFs by a natural problem [memory] — [arXiv:2009.11514](https://arxiv.org/abs/2009.11514)
- Lattice problems (Ajtai, Regev's LWE) have worst-case to average-case reductions, but for approximation factors where the worst-case problem is not known to be NP-hard [memory] — [Wikipedia: Learning with errors](https://en.wikipedia.org/wiki/Learning_with_errors)
- Hirahara, Lu and Oliveira (TCC 2024): using pKt complexity, closing the gap between two-sided and one-sided error average-case algorithms for approximating pKt is necessary and sufficient for unconditionally establishing one-way functions [summary] — [ePrint 2024/1388](https://eprint.iacr.org/2024/1388)

**2025–2026 developments: theory**
- "Hardness Along the Boundary" (ePrint 2025/1497): worst-case hardness of a boundary version of the time-bounded Kolmogorov problem characterises one-way functions under a strengthened derandomisation assumption; with the pKt variant the characterisation is unconditional [summary] — [ePrint 2025/1497](https://eprint.iacr.org/2025/1497)
- Liu and Pass, ITCS 2026 (27–30 January 2026): asks whether worst-case hardness of MINK^poly suffices for one-way functions, and shows it does under a derandomisation assumption [summary] — [ePrint 2025/2184](https://eprint.iacr.org/2025/2184); [LIPIcs.ITCS.2026.97](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ITCS.2026.97)
- ECCC TR25-202: described as the first worst-case to average-case reduction for an exact version of the problem, via Goldberg–Sipser language compression [summary] — [ECCC 2025/202](https://eccc.weizmann.ac.il/report/2025/202/download)
- September 2026: extension of the Liu–Pass programme to quantum cryptography, characterising one-way puzzles (a primitive that may exist without one-way functions) via time-bounded Kolmogorov complexity [summary] — [arXiv:2609.02687](http://arxiv.org/abs/2609.02687v1)

**2025–2026 developments: post-quantum standards**
- NIST selected HQC on 11 March 2025 as a code-based backup to ML-KEM; draft planned about a year later, final standard expected 2027. I found no confirmation that the HQC draft has been released [summary] — [SecurityWeek](https://www.securityweek.com/nist-announces-hqc-as-fifth-standardized-post-quantum-algorithm/); [NIST PQC project page](https://csrc.nist.gov/projects/post-quantum-cryptography/post-quantum-cryptography-standardization)
- FIPS 206 (FN-DSA / Falcon): secondary sources say the draft was submitted for approval on 28 August 2025 and that the final standard was expected late 2026 or early 2027; status as of December 2026 not confirmed [summary] — [DigiCert blog](https://www.digicert.com/blog/quantum-ready-fndsa-nears-draft-approval-from-nist); [pqc-forum "FIPS 206 Status Update"](https://groups.google.com/a/list.nist.gov/g/pqc-forum/c/1HXzjlMUU6Y/m/HUXz-ml0AQAJ)
- FIPS 203/204/205 (ML-KEM, ML-DSA, SLH-DSA) were finalised in August 2024 [memory] — [Wikipedia: NIST PQC Standardization](https://en.wikipedia.org/wiki/NIST_Post-Quantum_Cryptography_Standardization)

**2026 developments: AI cryptanalysis and the "labs hold discoveries" report**
- 28 July 2026, Anthropic Frontier Red Team post (primary source): a model ("Mythos") found (a) a classical key-recovery attack on HAWK, a lattice signature candidate in NIST's additional-signatures process, exploiting an unused lattice automorphism and roughly halving effective key size (HAWK-256 from an estimated 2^64 to a demonstrated 2^38; still exponential, "specific to HAWK"); (b) a meet-in-the-middle attack on 7-round AES-128, 200–800× faster than the previous best, still needing about 2^105 chosen plaintexts and not affecting full AES. Each result cost roughly $100,000 in API usage; no production software needs to change [opened] — [anthropic.com/research/discovering-cryptographic-weaknesses](https://www.anthropic.com/research/discovering-cryptographic-weaknesses)
- The same page confirms withholding: the HAWK attack was shared with its authors in June and advance copies went to US government and industry partners before release; an attack on the LEA cipher is to be published "after more investigation"; improvements on Serpent, Salsa20, Poseidon and SHA-1 are described only as limited and not detailed [opened] — [same page](https://www.anthropic.com/research/discovering-cryptographic-weaknesses)
- 30 November 2026 (not opened at a primary source): Anthropic reportedly published four lattice papers; the headline, per Cloud Security Alliance notes, is "Galactic quasi-polynomial quantum algorithms for integral and module lattices", a quantum algorithm solving certain Module-LWE instances over power-of-two cyclotomic rings in quasi-polynomial time for fixed module rank. A "Cryptography Incident Review Group" reviewed before release and reportedly concluded ML-KEM and ML-DSA remain safe to deploy, that there is no classical improvement and no quantum improvement against unstructured lattices, and that the attack cost is far above the best known attacks [summary] — [CSA research note, 2 Dec 2026](https://labs.cloudsecurityalliance.org/research/csa-research-note-lattice-confidence-crypto-agility-20261202/); [postquantum.com](https://postquantum.com/post-quantum/anthropic-lattice-attack-ml-kem/); [The Record (host blocked, title only)](https://therecord.media/anthropic-quantum-cryptographic-attack-not-a-threat)
- Scott Aaronson is reported as saying the result "will not lead to imminent danger for any currently deployed cryptosystems" [summary] — [xenospectrum.com](https://xenospectrum.com/en/ai-math-proofs-cryptography-aaronson/)
- Google researchers reportedly posted six AI-generated papers on 25 November 2026 claiming bounds on integer factoring, with no claim about numbers of practical size and no code released [summary] — [postquantum.com](https://postquantum.com/security-pqc/cogentic-factoring-proof/)
- RSA-2048 rumour (late November 2026): a rumour tracker reports no paper, no factors, no code and no lab claim; the largest publicly factored RSA challenge number is still 896 bits [summary, weak source] — [HackerNoon](https://hackernoon.com/did-ai-break-rsa-2048-heres-what-the-evidence-actually-says-muhh8se)
- Earlier independent arXiv series (April–May 2026) titled "Module Lattice Security", Part IV claiming a "probabilistic polynomial quantum attack on Module-LWE over 2-power cyclotomics"; provenance and review status unknown, relation to the Anthropic papers unknown [summary] — [arXiv:2605.17412](https://arxiv.org/pdf/2605.17412)
- No NIST statement responding to the November 2026 lattice result was found [summary] — [search result set; NIST FIPS 203 page only](https://www.nist.gov/node/1877716)

### Inferences
- Bottleneck class: **methods blocked**. The doc's stuck cell ("a yes answer implies P ≠ NP") is correct and puts this row behind the same barriers as P vs NP. The doc's answer cell ("derive average-case hardness from worst-case hardness") is a necessary step but not sufficient as stated: worst-to-average reductions already exist for lattice problems and for Kolmogorov boundary problems; what is missing is such a reduction from an NP-complete problem (or an unconditional lower bound). The criterion should read "base one-way functions on NP ⊄ BPP, or prove them unconditionally".
- A second, practical question hides under this row and belongs to a different class: whether the specific structured assumptions deployed in ML-KEM/ML-DSA are hard. That question is closer to **the object reacts to the theory** than the doc allows: attack discovery is now partly automated, disclosure is coordinated with governments, and published confidence in an assumption changes what gets deployed and what gets attacked.
- On the coordinator's flag: the claim "labs may hold cryptography-relevant discoveries" is **verified in a limited sense** by Anthropic's own July 2026 statement that named results (LEA; limited improvements on Serpent, Salsa20, Poseidon, SHA-1) are held back pending investigation. The stronger aggregator reading, that a lab holds a break of deployed public-key cryptography, is **unverified** and contradicted by the available sources.
- The 2026 structured-lattice results, if they hold, weaken confidence specifically in ring/module structure, which is exactly where the worst-case guarantees are weakest (ideal/module lattices rather than general lattices). That is an argument for the HQC backup and for hybrid deployment; this is my inference.
- Promising routes: (1) remove the derandomisation assumptions in the Liu–Pass / boundary-hardness characterisations; (2) prove NP-hardness of the relevant meta-complexity problems under deterministic reductions, which with (1) would base OWFs on P ≠ NP; (3) independent verification of the quasi-polynomial quantum Module-LWE algorithm and determination of whether it extends to the parameter regimes of ML-KEM.
- Candid assessment: the foundational question has a clear and steadily narrowing research line but no sign of a proof. The practical ground moved more in 2026 than in the previous decade, and the public record of the November events is thin enough (secondary notes, a review group whose composition I could not check) that claims in either direction should be held loosely.

### Gaps
- I could not open any primary document for the 30 November 2026 lattice papers, the review group's statement, or the Google factoring papers; all are search-summary only. The group's membership and mandate are unknown to me.
- Current official status of FIPS 206 and the HQC draft could not be confirmed (csrc.nist.gov not opened).
- Known barrier results for basing OWFs on NP-hardness (Bogdanov–Trevisan; Akavia–Goldreich–Goldwasser–Moshkovitz) are from memory and were not sourced in this session.

---

## 5. Quantum computing: where exactly is the boundary of quantum advantage?

### Takeaway
Unconditional separations exist and widened in 2026, but only against weak classical models (constant-depth circuits, communication, streaming space); for polynomial-time computation every advantage claim remains conditional on unproved classical hardness. The main 2026 experimental event is IBM and the University of Chicago's 30 July claim of verified advantage on a 70-logical-qubit circuit, which its own authors leave open to better classical algorithms.

### Cited Findings
**What is asked / where it is stuck**
- Unconditional separation, shallow circuits: constant-depth quantum circuits solve a relation problem that constant-depth bounded-fan-in classical circuits cannot (Bravyi–Gosset–König) [memory] — [arXiv:1704.00690](https://arxiv.org/abs/1704.00690)
- Dequantisation: Tang's classical algorithm for recommendation systems removed a claimed exponential quantum speedup, the template for later quantum machine-learning dequantisations [memory] — [arXiv:1807.04271](https://arxiv.org/abs/1807.04271)
- "Quantum advantage can be seen as a continued negotiation" between quantum experiments and classical simulation; IBM authors gave a fast classical simulation of the Harvard/QuEra IQP logical-qubit circuits (February 2024) [summary] — [arXiv:2402.03211](http://arxiv.org/abs/2402.03211v1)
- Error correction below threshold: Google's surface-code memory showed logical error suppression with increasing code distance [memory] — [arXiv:2408.13687](https://arxiv.org/abs/2408.13687)

**2025–2026 developments: theory**
- 9 December 2026: Caha and Coiteux-Roy extend the QNC⁰ separation from AC⁰ to AC⁰[p] (adding MOD_p gates), the Razborov–Smolensky frontier; earlier classical lower bounds all relied on random restrictions and switching lemmas [summary] — [arXiv:2612.15452](http://arxiv.org/abs/2612.15452v1)
- 30 September 2026: Caha, König and Paletta show 2D-local quantum circuits under local stochastic noise below a constant threshold are more powerful than noise-free AC⁰ circuits [summary] — [arXiv:2609.40050](http://arxiv.org/abs/2609.40050v1)
- October 2026: optimal and efficiently verifiable separations in communication complexity (n qubits one-way versus Ω(2^n) randomised bits) [summary] — [arXiv:2610.05585](http://arxiv.org/abs/2610.05585v1); exponential quantum space advantage for random-order data streams using the Yamakawa–Zhandry problem [summary] — [arXiv:2610.03645](http://arxiv.org/abs/2610.03645v2)

**2025–2026 developments: experiments**
- 30 July 2026: IBM and the University of Chicago announced a computation on 70 logical qubits (97 physical: 70 data, 27 ancillas for error checks) with 2,415 logical two-qubit operations and 468 logical T gates, about 15 minutes of runtime, verification by post-selection on zero syndrome, circuits and data posted to a public "Quantum Advantage Tracker" [summary] — [UChicago News](https://news.uchicago.edu/story/ibm-uchicago-demonstrate-quantum-advantage-outperforming-traditional-computers-quantum); [The Quantum Insider](https://thequantuminsider.com/2026/07/31/ibm-university-of-chicago-verified-logical-quantum-computation/); [IBM newsroom (host blocked)](https://newsroom.ibm.com/2026-07-30-ibm-and-the-university-of-chicago-demonstrate-quantum-advantage,-establishing-trusted-quantum-computation-on-logical-circuits)
- Caveats reported with that claim: the paper leaves open that another classical algorithm could exploit the circuit structure; different classical approximations matched the quantum result in different parts of the parameter range but none across the full range; Robin Blume-Kohout (Sandia) called it a significant milestone while noting 70 logical qubits is small relative to general-purpose needs [summary] — [The New Stack](https://thenewstack.io/ibm-quantum-advantage-verification/); [StorageReview](https://www.storagereview.com/news/ibm-quantum-advantage-70-logical-qubits-74-qubit-floquet-dynamics-and-a-trust-framework)
- 70 logical qubits in 97 physical qubits implies a distance-2-style error-detecting code with post-selection rather than a correcting code (inference from the reported numbers; code not confirmed).
- 25 February 2026: Quantinuum, "Computing with many encoded logical qubits beyond break-even", using high-rate [[k+2, k, 2]] iceberg error-detecting codes on trapped ions, at a scale intended to "frustrate classical computing" while improving on unencoded performance [summary] — [arXiv:2602.22211](http://arxiv.org/abs/2602.22211v1)
- Other 2026 logical-qubit reports: Infleqtion, 30 logical qubits entangled using 80 physical qubits; Quantinuum, 8 logical qubits in 30 physical qubits with GPU decoding [summary, trade press] — [Interesting Engineering](https://interestingengineering.com/innovation/7-quantum-computing-breakthroughs-that-made-headlines-in-2026)
- No arXiv rebuttal or classical spoof of the IBM/UChicago result was found in two searches [summary] — [export.arxiv.org query](https://export.arxiv.org/api/query?search_query=abs:%22logical+qubits%22+AND+abs:%22beyond+classical%22&sortBy=submittedDate&sortOrder=descending&max_results=5)
- Cross-link to row 4: the reported November 2026 quasi-polynomial quantum algorithm for some Module-LWE instances would, if correct, be a new candidate super-polynomial quantum speedup for a natural problem [summary] — [CSA research note](https://labs.cloudsecurityalliance.org/research/csa-research-note-lattice-confidence-crypto-agility-20261202/)

### Inferences
- Bottleneck class: **methods blocked** (classical lower bounds), as the doc says. I would add a second feature the doc misses: for experimental claims the comparison class moves, because each claim provokes better classical algorithms. That is the **object reacts to the theory** pattern applied to benchmarks, and it is why IBM built a public tracker.
- The doc's answer criterion ("an unconditional separation for a natural problem") is, read literally, at least as hard as proving BPP ≠ BQP, which would separate P from PSPACE; it will not be met by anything short of a breakthrough in classical complexity. A graded criterion is more useful: (i) unconditional separations against progressively stronger restricted models (now AC⁰[p]; next TC⁰, then NC¹); (ii) advantage under standard cryptographic assumptions for efficiently verifiable problems; (iii) experimental advantage that survives a stated period of open classical challenge.
- The 2026 trend in experiments is a shift from physical-qubit sampling to encoded circuits with verification, which addresses the older objection that sampling outputs could not be checked. The codes used are error-detecting with post-selection, so this is not yet scalable fault tolerance.
- Promising routes: (1) circuit-class separations climbing past AC⁰[p]; (2) verifiable-advantage constructions that can be run at 50–100 logical qubits; (3) systematic dequantisation attempts as the negative control for every claimed application speedup.
- Candid assessment: the theoretical boundary is being mapped from below by real theorems, but the gap between "beats AC⁰[p]" and "beats polynomial time" is the whole of circuit complexity. Experimental claims are now credible enough to be worth attacking, and the IBM/UChicago result had stood for five months without a published refutation that I could find, which is suggestive and not conclusive.

### Gaps
- The IBM/UChicago paper itself was not opened (newsroom host blocked; arXiv ID not found), so the task definition, the code and the hardness argument are from press summaries. One summary called the task random circuit sampling while another described Floquet dynamics; I could not resolve which applies to the 70-logical-qubit run.
- 2025 items I recall but did not source in this session (Google "Quantum Echoes", Quantinuum Helios, the unconditional information-resource separation experiment, decoded quantum interferometry) are omitted from findings for lack of a checked URL.
- No source found on where the classical simulation frontier stands for surface-code logical circuits at distance ≥ 3.

---

## 6. Statistics and learning theory: why do over-parameterised models generalise?

### Takeaway
There are exact theories for linear and kernel interpolation and usable after-the-fact certificates for deep networks and LLMs, but no theory that predicts a deep network's test error before training from architecture, data and optimiser. 2026 work extends benign-overfitting theory to non-Euclidean optimisers and tightens certificates; it does not close the prediction gap.

### Cited Findings
**What is asked / where it is stuck**
- Deep networks fit random labels yet generalise on real ones, so capacity-based explanations fail (Zhang et al.) [memory] — [arXiv:1611.03530](https://arxiv.org/abs/1611.03530)
- Uniform convergence may be unable to explain generalisation in over-parameterised settings even when restricted to the hypotheses the algorithm actually reaches (Nagarajan–Kolter) [memory] — [arXiv:1902.04742](https://arxiv.org/abs/1902.04742); a 2021 survey likewise says Rademacher averages, uniform convergence or stability alone may be unable to explain neural-network generalisation [summary] — [arXiv:2105.04026](https://arxiv.org/pdf/2105.04026)
- Double descent: test risk falls again past the interpolation threshold (Belkin et al.) [memory] — [arXiv:1812.11118](https://arxiv.org/abs/1812.11118)
- Benign overfitting in linear regression is characterised by the eigenvalue decay (effective ranks) of the data covariance (Bartlett, Long, Lugosi, Tsigler) [memory] — [arXiv:1906.11300](https://arxiv.org/abs/1906.11300); extension towards neural networks [summary] — [arXiv:2106.03212](https://arxiv.org/pdf/2106.03212)
- Neural tangent kernel: infinitely wide networks train as kernel regression (Jacot et al.), which explains the lazy regime but not feature learning [memory] — [arXiv:1806.07572](https://arxiv.org/abs/1806.07572)
- "Characterising more generally (beyond least squares) when overfitting is harmful or benign is a big challenge that is yet to be solved" (2023 lecture notes) [summary] — [arXiv:2311.15404](https://arxiv.org/pdf/2311.15404)
- Large-scale empirical comparison found many proposed complexity measures fail to predict generalisation, some correlating negatively (Jiang et al.) [memory] — [arXiv:1912.02178](https://arxiv.org/abs/1912.02178)

**Non-vacuous bounds**
- First non-vacuous PAC-Bayes bounds for deep stochastic networks (Dziugaite–Roy) [memory] — [arXiv:1703.11008](https://arxiv.org/abs/1703.11008)
- First non-vacuous bounds for pretrained LLMs via compression (SubLoRA), with larger models giving better bounds and being more compressible (Lotfi et al., December 2023) [summary] — [arXiv:2312.17173](https://arxiv.org/abs/2312.17173); extended to LLaMA2-70B by treating tokens as data points (NeurIPS 2024) [summary] — [arXiv:2407.18158](https://arxiv.org/abs/2407.18158)
- Non-vacuous bounds without modifying the trained model, up to ImageNet-scale networks with 600M parameters (2025) [summary] — [arXiv:2503.07325](https://arxiv.org/html/2503.07325)

**2026 developments**
- 16 October 2026: Göring, Zhang, DeMoss and Louis derive a bound from last-hidden-layer representation quality evaluated with a k-NN classifier, avoiding weight norms, KL terms and compression; reported gap of 8.0 percentage points to test error for ResNet-18 on CIFAR-10 trained from scratch [summary] — [arXiv:2610.23729](http://arxiv.org/abs/2610.23729v1)
- 16 November 2026: Lamb, Torr and Rudner give tight PAC-Bayes guarantees for LLM judges used in safety monitoring, refining compression-based methodology [summary] — [arXiv:2611.20818](http://arxiv.org/abs/2611.20818v1)
- 27 September 2026: Barzilai and Shamir, benign overfitting for general norms and distributions, motivated by optimisers such as Adam and Muon whose implicit bias is non-Euclidean [summary] — [arXiv:2609.33675](http://arxiv.org/abs/2609.33675v1); 17 October 2026: high-probability bounds for minimum ℓ_q-norm interpolants, 1 < q < ∞ [summary] — [arXiv:2610.24350](http://arxiv.org/abs/2610.24350v1)
- 17 November 2026: an information-theoretic framework separating what an interpolator stores about labels from what it expresses, proposed for label-free model selection [summary] — [arXiv:2611.23630](http://arxiv.org/abs/2611.23630v1)
- 20 December 2026: looped transformers; short multi-loop training "breaks benign overfitting", a statistical rather than dynamical cause of degradation with extra test-time loops, proved for looped linear in-context regression [summary] — [arXiv:2612.33405](http://arxiv.org/abs/2612.33405v1)
- January 2026: epoch-wise double descent with noisy labels linked to large activations and a benign-overfitting state [summary] — [arXiv:2601.08316](https://arxiv.org/abs/2601.08316v1)
- August 2026: "Benign interpolation and Occam's razor" appeared in results; content not read [summary, title only] — [arXiv:2608.03386](https://arxiv.org/pdf/2608.03386)

### Inferences
- Bottleneck class: mostly **concept undefined**, partly **methods blocked**. The doc's stuck cell ("old capacity theory gives vacuous bounds") describes the 2017 situation. Since then the bounds problem has been substantially repaired; what remains missing is agreement on what an explanation must take as input. All current non-vacuous bounds are computed on the trained model (they are certificates), and all exact theories assume the data covariance or the target function is known.
- The doc's answer criterion ("a theory that predicts generalisation error in advance") is the right one and is checkable, which makes this row better posed than most. It needs one clarification to be falsifiable: "in advance" should mean before training, from architecture, optimiser, sample size and measurable properties of the data, with a pre-registered error tolerance on held-out architectures. No 2026 paper found claims this for deep networks.
- The object also moves: the practically important regime has shifted from interpolating classifiers to LLMs trained for about one pass over the data, where "over-parameterised interpolation" is not the operative condition and the question becomes out-of-distribution and compositional generalisation. The benign-overfitting literature answers a question the field has partly moved past.
- Promising routes: (1) compression/PAC-Bayes certificates, which already scale to LLMs and now reach single-digit gaps on vision benchmarks; (2) feature-learning theory beyond the kernel regime (implicit bias of the actual optimiser, as in the 2026 general-norm results); (3) empirical scaling-law prediction tested prospectively, which is not a theory but is the only approach that currently predicts in advance.
- Candid assessment: this is the least stuck of the six rows in the sense that tools improve every year, and the most likely to be dissolved rather than solved, with certificates and scaling laws doing the practical work while the "why" stays partial. A first-principles advance prediction for a modern network is not in sight in the sources I found.

### Gaps
- No source found for a prospective (pre-registered) test of any generalisation theory on unseen architectures.
- The 2026 papers were read at abstract level only; reported numbers (e.g. the 8.0-point gap) are the authors' claims.
- I did not search the singular-learning-theory or grokking literatures, which bear on this row.
