# Fundamental physics and astronomy: nine big questions (state as of 26 December 2026)

Notes on method and limits (apply to every section):
- Evidence tags: **[opened]** = I fetched the page; **[summary]** = search-result summary only, page not opened; **[memory]** = background knowledge (training cutoff mid-2026), source not opened. Inferences are labelled as such.
- Network: `cerncourier.com` did not resolve in this session, so the doc's CERN Courier claims could only be checked through search summaries and through primary sources (arXiv). Only arxiv.org pages were opened. Most findings below are therefore [summary].
- Quantum gravity is not redone; see `/home/user/AI-agents/research_notes/Seven big questions deep study/quantum_gravity.md`. The black-hole section below only adds what is specific to the information problem.
- The doc's five bottleneck classes: (1) adjudication too expensive, (2) concept undefined, (3) only one sample, (4) methods blocked, (5) object reacts to the theory.

### Verification of the doc's dated 2026 claims (summary table)

| Doc claim | Verdict | Basis |
|---|---|---|
| KATRIN lab upper limit 0.45 eV (90% CL), via CERN Courier | **Verified as a number; it is a 2025 result, not 2026.** | Published in Science in 2025 from 259 days of data [summary]; a CERN Courier item quoting 0.45 eV at 90% CL appears in search summaries [summary]. |
| T2K excludes CP conservation at 95% CL, via CERN Courier | **Partly verified.** A CERN Courier year-end overview saying this appears in a search summary, but I could not open it, and other 2026 T2K sources quote different levels (90% CL; ~99% frequentist / ~2σ Bayesian; 1.9σ for T2K+SK). | See neutrino section. |
| LZ saw coherent solar-neutrino scattering at 4.5σ, via the same report | **Verified against the primary paper; announced 8 Dec 2025, published in PRL in 2026.** | arXiv:2512.08065 [opened]. |
| Cosmologist Dodelson's year-end review: little progress on dynamical dark energy in 2026, DESI results possibly in 2027 | **Not verified.** Three differently worded searches found no such Dodelson piece. The substance is consistent with what I did find (no new DESI BAO release in 2026; one paper expects the next public DESI BAO release in 2027). | See cosmology section. |

---

## 1. Quantum foundations: what happens in a measurement?

### Takeaway
The only interpretations that make different predictions (objective-collapse models) keep losing parameter space: a January 2026 Nature paper set a new matter-wave record (sodium clusters of >7,000 atoms, >170 kDa, macroscopicity 15.5), and underground X-ray searches have excluded the originally proposed CSL parameters. Nothing has been confirmed, and the Everett/Bohm/Copenhagen-type options remain empirically indistinguishable.

### Cited Findings
- Record superposition: Pedalino et al., Nature 649, 866–870 (21 Jan 2026): interference of sodium nanoparticles with more than 7,000 atoms, mass above 170,000 Da, macroscopicity μ = 15.5, about an order of magnitude beyond previous experiments; superposition spacing about 133 nm per press coverage. [summary] — [Arndt group](https://arndt.univie.ac.at/detailview-news/news/publication-in-nature-1/); [Univ. of Vienna](https://www.univie.ac.at/en/news/detail/metal-clumps-in-quantum-state-vienna-research-team-breaks-records); [Scientific American](https://scientificamerican.com/article/quantum-physicists-just-supersized-schroedingers-cat/)
- XENONnT X-ray search (PRL): world-leading limits on Markovian CSL and Diósi–Penrose (DP) parameters; CSL constraint improved by about two orders of magnitude, DP by about a factor of five; "originally proposed CSL parameter values are excluded for the first time". [summary] — [PRL](https://journals.aps.org/prl/abstract/10.1103/2jm3-4976)
- January 2026 preprint (VIP germanium detector, Gran Sasso): lower bound R_K > 4.64 m (95% CL) on the correlation length of a generalized Károlyházy gravity-decoherence model, which against a theoretical upper bound of about 1.98 m excludes the Gaussian version; authors say the conclusion carries to a non-Markovian CSL formulation. [summary] — [arXiv:2601.00651](https://arxiv.org/html/2601.00651v1) [Recheck 27 Dec 2026: the abstract of arXiv:2601.00651 says the generalized Károlyházy model is excluded; "Gaussian version" is not in it.]
- Levitated-optomechanics bounds exist for dissipative variants (dCSL, dDP). [summary] — [arXiv:2401.04665](https://arxiv.org/pdf/2401.04665)
- An updated DP bound from LISA Pathfinder acceleration noise is quoted as σ_DP > 285.5 fm. [summary] — [arXiv:2411.17588](https://arxiv.org/pdf/2411.17588)
- Non-interferometric tests (cantilevers, X-ray emission) give stronger collapse bounds than interferometry, and interferometric bounds depend only weakly on the collapse mechanism. [summary] — [arXiv:1601.03672](https://arxiv.org/pdf/1601.03672); [arXiv:1510.05791](https://arxiv.org/pdf/1510.05791)
- A December 2025 preprint proposes a levitated-nanosphere "blueprint" to separate environmental decoherence from objective collapse. [summary] — [arXiv:2512.02838](https://arxiv.org/html/2512.02838)
- Proposed next step in interferometry: single-grating Talbot interferometry for particles of about 10^6 amu. [summary] — [arXiv:2010.01964](https://arxiv.org/pdf/2010.01964)

### Inferences
- **What is asked and why it matters (inference):** whether the Schrödinger equation holds without exception (then "collapse" is apparent and the question becomes which ontology one attaches) or is modified at some mass/size scale. A confirmed deviation would be new physics with a new constant; continued null results push the question out of physics and into interpretation.
- **Bottleneck (inference):** the doc's "most interpretations give the same predictions" is correct. In the doc's taxonomy this is a mix: class 2 (concept undefined — no agreed criterion for what an "explanation of measurement" must deliver) for the interpretation question, and class 1 (adjudication expensive) for the collapse-model subquestion. The doc does not assign a class explicitly; if forced to one, class 2 fits better than class 1.
- **Doc's answer criterion (inference):** "collapse models confirmed, or excluded at larger masses" is testable but asymmetric. Confirmation would answer the question; exclusion never closes it, because collapse models have free parameters (rate λ, length r_C, noise spectrum, dissipation) that can retreat, and exclusion leaves Everett, Bohm and neo-Copenhagen views untouched. Exclusion of the *theoretically motivated* region (Adler's values, parameter-free DP) is the realistic milestone, and the X-ray results say part of that has already happened.
- **Routes (inference):** (a) heavier matter-wave interferometry (10^6–10^8 Da) and levitated-nanoparticle superpositions; (b) non-interferometric heating/X-ray bounds, which are cheaper and currently tighter but model-dependent (coloured-noise variants evade them); (c) gravitationally mediated entanglement experiments, which bear on whether gravity must be quantum (see quantum_gravity.md).
- **Candid assessment (inference):** Progress here is real but one-sided: each record shrinks the space for collapse without answering "what happens". The likeliest outcome for the next decade is that the simplest collapse models are excluded and the question remains one of interpretation, which the doc's criterion would then count as "answered" more generously than most of the field would.

### Gaps
- I did not find a single 2026 consolidated CSL exclusion plot from a peer-reviewed source; the only "compilation" surfaced was an unreviewed page I did not rely on.
- The exact CSL (λ, r_C) region excluded by the January 2026 sodium-cluster experiment was not retrieved.
- Whether DP in its parameter-free form is regarded as fully excluded (as claimed after the 2020 Gran Sasso germanium result) versus only bounded was not resolved from the summaries; they describe "bounds", not exclusion.

---

## 2. Particle physics: why do Standard Model parameters take their values?

### Takeaway
The three anomalies that might have opened a path in 2021–2022 have largely closed: the muon g-2 final measurement (127 ppb) now sits against a lattice-based Standard Model prediction with no significant tension, and the W mass world average (80362.5 ± 7.7 MeV, May 2026) agrees with the Standard Model once CDF is set aside. Institutionally, the CERN Council adopted the European Strategy update on 22 May 2026 naming FCC-ee the preferred next collider, with the actual go-ahead decision targeted for about 2028.

### Cited Findings
- Muon g-2 final result (June 2025): precision 127 ppb, better than the 140 ppb design goal, consistent with the 2021 and 2023 results. [summary] — [BNL](https://www.bnl.gov/newsroom/news.php?a=122457); [Physics World](https://physicsworld.com/a/muon-g-2-achieves-record-precision-but-theoretical-tensions-remain/)
- Theory Initiative second White Paper (2025) bases the hadronic vacuum polarization on lattice QCD; inconsistencies among CMD-3, lattice QCD and older e+e- data remain unexplained. [summary] — [Physics World](https://physicsworld.com/a/muon-g-2-achieves-record-precision-but-theoretical-tensions-remain/); review by Hertzog and Hoferichter [arXiv:2512.16980](https://arxiv.org/pdf/2512.16980)
- CMS W mass 80360.2 ± 9.9 MeV (published in Nature; described in May 2026 coverage), in agreement with the SM and against CDF's 80433.5 ± 9.4 MeV (2022). [summary] — [arXiv:2412.13872](https://arxiv.org/abs/2412.13872); [Physics World](https://physicsworld.com/?p=128085)
- PDG 2026 review: the LHC–Tevatron W-mass working group's May 2026 combination gives m_W = 80362.5 ± 7.7 MeV as world average, with 91% compatibility probability when the CDF Run-II measurement is removed. [summary] — [PDG 2026 W-mass review](https://pdgweb.lbl.gov/2026/reviews/rpp2026-rev-w-mass.pdf)
- CERN Council unanimously updated the European Strategy on 22 May 2026 in Budapest: FCC-ee is the preferred next large project; completing HL-LHC is the highest medium-term priority; Council aims to decide on FCC by 2028 after feasibility, financing and public consultations in France and Switzerland; a draft EU Multiannual Financial Framework foresees €3 billion towards FCC and private donors had pledged €860 million in 2025. [summary] — [CERN](https://home.cern/the-cern-council-decided-to-update-the-european-strategy-for-particle-physics/); [FCC site](https://fcc.web.cern.ch/cern-council-sets-course-future-particle-physics); [heise](https://heise.de/-11305189)
- No new particle beyond the Higgs has been found at the LHC through Run 3. [memory] — no source opened; consistent with the doc's "stuck" cell.

### Inferences
- **What is asked (inference):** the roughly 19–26 free parameters (masses, mixings, couplings, θ_QCD, plus neutrino sector) are inputs. An answer would be either new dynamics that relate them (flavour symmetry, compositeness, unification) or an accepted argument that they are environmental. Each changes whether "why this value" is a physics question at all.
- **Bottleneck (inference):** the doc says "colliders have seen no new particles". True, but the classification should be double: class 1 (the energy scale of flavour dynamics could be far above any collider; FCC-ee is about €15 billion-class and decades away) and class 3 if the anthropic/landscape reading is right (one universe, one parameter set). The doc's wording captures only the first.
- **Doc's criterion (inference):** "a new particle, or a principle that computes mass ratios". Sound. The second half is the stricter and more informative test: a principle that *post*dicts known ratios is weak evidence unless it also predicts something unmeasured (e.g. neutrino mass ordering/phases, proton decay rate, a rare flavour-violating decay rate).
- **Routes (inference):** (a) indirect precision — HL-LHC Higgs couplings and self-coupling, rare decays (Belle II, LHCb), electric dipole moments, charged-lepton flavour violation (Mu2e, MEG II), which reach scales well beyond direct production; (b) the neutrino sector, the only place where parameters are still being measured for the first time (section 3); (c) FCC-ee electroweak/Higgs factory if approved around 2028.
- **Candid assessment (inference):** 2025–2026 removed hints rather than adding them, so the field is in the less comfortable position of having a complete theory with unexplained inputs and no experimental pointer. The realistic near-term answer is not "why these values" but a tighter statement of which parameters could still be related by new physics below roughly 10–100 TeV.

### Gaps
- HL-LHC start date after Long Shutdown 3 was not retrieved in this session (searches returned priority statements, not the schedule).
- I did not confirm any 2026 ATLAS or LHCb W-mass update.
- Status of the US and Chinese (CEPC) collider decisions in 2026 was not searched.

---

## 3. Neutrinos: where does the mass come from, and are neutrinos Majorana?

### Takeaway
No 0νββ signal: the best limits are KamLAND-Zen 800's T½ > 3.8×10^26 yr (136Xe, published Dec 2025) and a GERDA+MAJORANA+LEGEND-200 combination of 1.9×10^26 yr (76Ge, Jan 2026). The mass ordering is not yet determined; JUNO's first result (Nature, June 2026) shows the detector at design performance, and outside analyses see only about 2σ for normal ordering. KATRIN's 0.45 eV limit is verified; the T2K "95% CL" figure is only partly verified.

### Cited Findings
- KATRIN: m_ν < 0.45 eV (90% CL) from 259 days of data, published in Science in 2025, roughly half the earlier 0.8 eV bound; full dataset expected to reach below 0.3 eV. [summary] — [MPIK](https://www.mpi-hd.mpg.de/mpi/en/public-relations/news/news-item/katrin-sets-new-limit-for-neutrino-mass); [Physics Today](https://physicstoday.aip.org/news/kinematic-measurements-are-closing-in-on-the-neutrino-mass); [DOE](https://www.energy.gov/science/henp/articles/katrin-narrows-down-range-neutrinos-mass)
- KATRIN sterile-neutrino search (reported by CERN Courier, Jan 2026): the gallium-anomaly best-fit sterile neutrino is excluded at 96.6% confidence. [summary] — [CERN Courier](https://cerncourier.com/two-strikes-for-the-light-sterile-neutrino/)
- T2K and CP: a CERN Courier year-end overview is summarized as saying T2K "reported a 95% confidence-level exclusion of CP conservation" and that most data favour normal ordering. [summary, page not openable] — [CERN Courier Nov/Dec 2026 digital edition](https://cerncourier.com/wp-content/uploads/2026/11/CERNCourier2026NovDecdigitaledition.pdf)
- Other 2026 T2K statements differ: a May 2026 talk says CP conservation is excluded at 90% CL regardless of ordering with best fit near δ_CP = −π/2 [summary] — [NPN2026 slides](https://conference-indico.kek.jp/event/361/contributions/7919/attachments/5269/8535/NPN2026_PiotrPodlaski.pdf); a June 2026 talk says close to 99% CL (frequentist) and about 2σ (Bayesian) [summary] — [PHENIICS Fest slides](https://indico.ijclab.in2p3.fr/event/13802/contributions/42557/attachments/27997/41864/20260609_boistier_pheniicsfest.pdf); the 2025 T2K+SK joint analysis quoted 1.9σ [summary] — [PRL 134, 011801](https://eprints.whiterose.ac.uk/id/eprint/222566/1/PhysRevLett.134.011801.pdf)
- KamLAND-Zen 800 full dataset (PRL, 29 Dec 2025): T½(0νββ, 136Xe) > 3.8×10^26 yr at 90% CL, 1.7× better than before, exposure 2.1 ton·yr of 136Xe (745 kg enriched Xe). [summary] — [arXiv:2406.11438](https://arxiv.org/abs/2406.11438v2); [PRL](https://journals.aps.org/prl/abstract/10.1103/jkf6-48j8)
- LEGEND-200 first results (PRL 136, 022701, 16 Jan 2026): T½(76Ge) > 0.5×10^26 yr alone; combined GERDA + MAJORANA + LEGEND-200 > 1.9×10^26 yr at 90% CL. [summary] — [arXiv:2509.21166](https://arxiv.org/pdf/2509.21166)
- JUNO: first physics result (reactor oscillation parameters) published in Nature on 10 June 2026; detector at design performance; no collaboration mass-ordering determination yet. [summary] — [CAS](https://english.cas.cn/newsroom/headlines/202606/t20260611_1161560.shtml); [IHEP](https://english.ihep.cas.cn/nw/han/y26/202606/t20260610_1161472.html)
- An outside global reanalysis including first JUNO data finds about 2.2–2.3σ preference for normal ordering; a NOvA+JUNO study estimates 3σ within about five years. [summary] — [arXiv:2601.09791](https://www.arxiv.org/pdf/2601.09791); [arXiv:2606.14121](https://arxiv.org/pdf/2606.14121)
- Incidental, not checked further: the CERN Courier Nov/Dec 2026 issue is summarized as saying the 2026 Nobel Prize in Physics went to Francis Halzen for neutrino astronomy. [summary, unverified] — same CERN Courier edition link as above.

### Inferences
- **What is asked (inference):** neutrino mass is the one confirmed fact outside the minimal Standard Model. If neutrinos are Majorana, lepton number is violated and a high-scale seesaw (and leptogenesis) becomes the default; if Dirac, the puzzle becomes a Yukawa coupling of order 10^-12.
- **Bottleneck (inference):** doc says "signal extremely weak" — class 1, correctly classified. One refinement: the cost is partly theoretical. Nuclear matrix elements differ by factors of 2–3 between methods, so a half-life limit maps to a band of m_ββ, and a null result in the inverted-ordering band is only decisive if those are pinned down.
- **Doc's criterion (inference):** "0νββ observed, or mass ordering determined" mixes two things of different weight. Observation of 0νββ answers the Majorana question. Determining the ordering answers neither "where mass comes from" nor Majorana-ness by itself; its value is that normal ordering allows m_ββ to be arbitrarily small, so a normal-ordering result makes a *null* 0νββ search inconclusive, while inverted ordering plus a null tonne-scale search would point to Dirac neutrinos. The criterion should say "0νββ observed, or excluded across the inverted band with ordering known".
- **Tension to note (inference from [memory]):** DESI+CMB cosmological bounds on Σm_ν (below about 0.07 eV in ΛCDM, per the DESI DR2 analyses) sit near or below the minimum allowed by oscillations, which is itself a hint either of normal ordering with minimal masses or of a cosmological-model problem linked to section 5. No source opened here.
- **Routes (inference):** (a) tonne-scale 0νββ (LEGEND-1000, nEXO, CUPID, KamLAND2-Zen) covering the inverted band; (b) JUNO plus NOvA/T2K, then DUNE and Hyper-Kamiokande, for ordering and δ_CP; (c) KATRIN's final 0.3 eV sensitivity and Project 8-type successors, plus cosmology, for the absolute scale.
- **Candid assessment (inference):** This is the row most likely to get a partial answer by the early 2030s: ordering at 3σ is plausibly five years away. But the Majorana question may stay open indefinitely if the ordering is normal and m_ββ is small, and that is the outcome current data mildly favour.

### Gaps
- I could not open the CERN Courier text, so the exact wording, date and dataset behind "T2K 95% CL" are unconfirmed; the conflicting 90%/95%/99%/1.9σ figures may reflect different datasets (T2K-only vs T2K+SK vs T2K+NOvA), statistical frameworks and definitions of CP conservation.
- m_ββ ranges in meV for KamLAND-Zen and LEGEND did not render in summaries; not quoted from memory.
- nEXO funding status, CUORE final results, and any 2026 NOvA/T2K joint update were not retrieved.

---

## 4. Dark matter: particle, field, or modified gravity?

### Takeaway
Xenon detectors have reached the neutrino fog: LZ reports 8B solar-neutrino coherent scattering at 4.5σ (verified), with XENONnT and PandaX-4T seeing earlier hints. No confirmed dark-matter signal exists; a single anomalous LZ event at 2.6σ (September 2026) is unconfirmed and not claimed as detection.

### Cited Findings
- LZ, arXiv:2512.08065 (submitted 8 Dec 2025, v3 July 2026, published in PRL 137, 2026): search for 3–9 GeV/c² dark matter in a 5.7 tonne-year exposure (March 2023–April 2025), 1–6 keV; no dark-matter excess; 8B CEvNS observed at 4.5σ, "the most significant evidence" of 8B CEvNS to date; world-leading spin-independent and spin-dependent-neutron limits down to 5 GeV/c². [opened] — [arXiv:2512.08065](https://arxiv.org/abs/2512.08065)
- 417 live days; PandaX-4T and XENONnT had earlier indications at about 3σ or less; the 8B signal mimics a roughly 5.5 GeV WIMP. [summary] — [Berkeley Lab](https://newscenter.lbl.gov/2025/12/08/lz-sets-a-worlds-best-in-the-hunt-for-galactic-dark-matter/); [Imperial](https://www.imperial.ac.uk/news/articles/natural-sciences/physics/2025/dark-matter-search-sets-new-limits-and-achieves-neutrino-breakthrough/)
- CERN Courier is summarized as reporting "the first evidence, at 4.5σ, of coherent elastic scattering of solar neutrinos in a dark-matter detector, following hints from XENONnT and PandaX-4T". [summary] — [CERN Courier](https://cerncourier.com/p/physics/)
- LZ single anomalous event (presented at TeVPA 2026; announced September 2026): 2.6σ, about 0.5% chance of background; if dark matter, mass at least 200 GeV/c²; collaboration explicitly does not claim detection; paper in PRL. [summary] — [BNL](https://www.bnl.gov/newsroom/news.php?a=123133); [UCL](https://www.ucl.ac.uk/news/2026/sep/possible-hint-dark-matter-recorded); [Oxford](https://www.physics.ox.ac.uk/news/intriguing-result-dark-matter-search)
- XENONnT companion paper "Probing the Solar 8B Neutrino Fog with XENONnT". [summary] — cited in [LZ paper listing](https://arxiv.org/html/2512.08065v2)
- Axion haloscopes (ADMX, CAPP, HAYSTAC and others) have excluded DFSZ-sensitivity axions only in narrow bands around a few μeV; most of the QCD-axion mass range is unexplored. [memory] — no source opened.
- Modified gravity (MOND-type) fits galaxy rotation curves but lacks an accepted relativistic account of the CMB acoustic peaks and cluster lensing comparable to cold dark matter. [memory] — no source opened.

### Inferences
- **What is asked (inference):** all evidence for dark matter is gravitational. Identifying it would fix which extension of the Standard Model (or of gravity) is real, and would tell the other rows (structure formation, early black holes, cosmological tensions) which dark-sector physics they may assume.
- **Bottleneck (inference):** doc says "candidate masses span dozens of orders of magnitude" — class 1, and correctly so. An important addition the doc makes in its analysis paragraph and that the evidence supports: the cost curve has changed shape. Below the fog, exposure gains scale poorly because the 8B (and later atmospheric) neutrino background is irreducible without directionality.
- **Check of the doc's analysis (inference):** "Direct detection has reached a turning point" is supported for the few-GeV region only. At tens of GeV to TeV the fog is still one to two orders of magnitude below current limits, so XLZD/PandaX-xT-scale detectors still buy sensitivity there. The doc's suggestion to ask "which candidates are undetectable in principle" is well aimed: gravitationally-only coupled dark matter and much of the ultralight and ultra-heavy range have no laboratory handle at all.
- **Doc's criterion (inference):** "two independent experiments see the same signal" is the right standard (the DAMA/LIBRA history shows why one is not enough), but should add "in different target materials or channels", plus consistency with astrophysical abundance.
- **Routes (inference):** (a) one more generation of xenon/argon detectors to the fog at high mass; (b) broadband axion searches (dielectric and plasma haloscopes, lumped-element LC detectors, plus astrophysical bounds); (c) astrophysical tests that discriminate particle properties without detection — small-scale structure, dwarf-galaxy cores, strong-lensing substructure, wide-binary and cluster tests of MOND.
- **Candid assessment (inference):** The LZ single event is the kind of thing that normally disappears with more exposure, and should be treated that way until XENONnT or PandaX-4T says otherwise. The field's real risk is that the WIMP window closes at the fog with nothing found and no equally well-funded programme ready for the much larger remaining parameter space.

### Gaps
- No 2026 XENONnT or PandaX-4T WIMP limit was retrieved.
- No 2026 axion-haloscope result was searched; the axion statement is from memory.
- XLZD / DARWIN / PandaX-xT funding status in 2026 not checked.

---

## 5. Cosmology: does dark energy vary with time?

### Takeaway
The DESI DR2 preference for evolving dark energy stands at roughly 3σ (up to about 3.8σ depending on the supernova sample), unchanged in kind through 2026 because no new DESI BAO release appeared; DES final (Year 6) results added mild tensions but no decisive w0–wa result. The doc's Dodelson attribution could not be verified, although its content matches the record. [Recheck 27 Dec 2026: the DESI DR2 abstract gives 3.1σ for BAO plus CMB and 2.8–4.2σ with supernovae, depending on the sample (arXiv:2503.14738).]

### Cited Findings
- DESI DR2 favours dynamical dark energy at about 3σ for most dataset combinations, rising to about 3.8σ in some; one critical review argues the preference is driven by the low-redshift DES-SN5YR supernova sample and that excluding it restores ΛCDM. [summary] — [arXiv:2512.10585](https://arxiv.org/html/2512.10585v2) [Recheck 27 Dec 2026: primary figures are 3.1σ (BAO plus CMB) and 2.8–4.2σ with supernovae (arXiv:2503.14738); the review's attributed conclusion is not in its abstract.]
- A counter-view (Di Valentino and collaborators, Jan 2026): the indication persists when any one of SNIa, CMB or BAO is dropped. [summary] — [arXiv:2601.01525](https://arxiv.org/html/2601.01525v1)
- A 2025 Lemaître-workshop paper states the data including DESI are consistent with w = −1 within ±0.03 to ±0.1. [summary] — [arXiv:2511.01814](https://arxiv.org/html/2511.01814v1)
- DESI full-shape: DR1 FS+BAO with CMB and SNe still prefers evolving dark energy; a February 2026 paper calls itself an interim analysis ahead of the official DR2 full-shape release. [summary] — [arXiv:2512.07104](https://arxiv.org/html/2512.07104v2); [arXiv:2602.18761](https://arxiv.org/pdf/2602.18761)
- Next DESI BAO release "expected in 2027" according to one 2026 reanalysis paper; a forecast expects DR3 to shrink w0, wa errors by about 1.8× relative to DR2. [summary] — [arXiv:2607.28918](https://arxiv.org/pdf/2607.28918); [arXiv:2603.09973](https://arxiv.org/pdf/2603.09973)
- DES Year 6 3×2pt (Jan 2026): in wCDM, S8 ≈ 0.782 (+0.021/−0.020), w ≈ −1.12 (+0.26/−0.20); about 1.8σ from CMB in full parameter space, 2.6σ along S8; about 2.3σ when low-redshift probes are added. [summary] — [arXiv:2601.14559](https://arxiv.org/abs/2601.14559); [arXiv:2602.10065](https://arxiv.org/abs/2602.10065)
- Quanta (16 Nov 2026) reports the final DES results "don't quite fit" the standard model. [summary] — [Quanta](https://quantamagazine.org/what-makes-up-the-cosmos-a-20-year-survey-hints-that-something-is-missing-20261116)
- Hubble tension: SH0ES 73.04 ± 1.04 (2022) and 73.17 ± 0.86 (2025 abstract); JWST Cepheid distances agree with HST to 0.03 mag; CCHP TRGB-based 70.39 from JWST+HST, disputed on sample selection; a January 2026 paper frames the tension as distance ladder versus all other methods. [summary] — [SH0ES AAS abstract](https://ui.adsabs.harvard.edu/abs/2025AAS...24631002B/abstract); [Physics World](https://physicsworld.com/a/cosmic-conflict-continues-new-data-fuel-the-hubble-tension-debate/); [arXiv:2601.00650](https://arxiv.org/html/2601.00650v2)
- CMB-SPA (SPT+Planck+ACT) and DESI DR2 are in about 2.8σ tension within ΛCDM. [summary] — [arXiv:2507.12459](https://arxiv.org/html/2507.12459v1)
- Dodelson: his CMU page lists him as co-chair of the DES Science Committee and active in LSST DESC. [summary] — [CMU](https://www.cmu.edu/physics/people/faculty/dodelson.html). No 2026 year-end review by him was found.

### Inferences
- **What is asked (inference):** if w ≠ −1 at any epoch, dark energy is a dynamical field or a sign that gravity is modified, and the cosmological-constant problem changes character. The DESI best fit also crosses w = −1 ("phantom crossing"), which simple scalar-field models cannot do, so a confirmed signal would be more disruptive than "quintessence".
- **Bottleneck (inference):** the doc's "systematics of different probes are hard to unify" is accurate, and the 2026 literature is exactly a dispute about which supernova sample and which CMB likelihood to trust. Classification: mostly class 1 (it takes Stage-IV surveys), with a class 4 element: the w0–wa parameterization itself may manufacture apparent evolution from mild dataset inconsistencies (inference; the BAO–CMB 2.8σ tension inside ΛCDM is the supporting fact).
- **Doc's criterion (inference):** "several independent surveys agree on departure from a constant" is right. I would sharpen it: independence must be in *systematics*, not just in collaboration — at present every >3σ combination relies on BAO + CMB + one supernova compilation, and the supernova compilations share calibration paths.
- **Doc's Dodelson claim (inference):** unverified as to source; plausible as to content. Nothing I found reports a new DESI BAO cosmology release in 2026, and one paper explicitly expects the next in 2027.
- **Routes (inference):** (a) DESI DR3 BAO and DR2 full-shape; (b) Euclid DR1 and Rubin LSST early data as systematics-independent lensing/clustering checks; (c) supernova recalibration (DES-SN reanalysis, ZTF, Rubin) since the low-z anchor is the pivot of the current signal.
- **Candid assessment (inference):** The signal has survived two years without growing, which is what both a real 3σ effect and a stubborn systematic look like. 2027 (DESI DR3) is the first date at which the statistical error alone could move this past 4–5σ or dissolve it; until then, "hint, not result" is the accurate label.

### Gaps
- The Dodelson year-end review could not be located (searched three ways). It may be a blog, newsletter or interview outside the indexed results; the report writer should present it as "cited by the doc, not independently verified".
- Euclid DR1: I found no confirmation of whether the cosmology data release planned for late 2026 happened; unverified.
- Rubin Observatory survey status in 2026 not retrieved.
- No 2026 SH0ES or CCHP paper was found; the H0 picture above is as of 2025 to early 2026.

---

## 6. Early universe: did inflation happen, and why was the initial entropy so low?

### Takeaway
No primordial B-modes: the official limit is still BICEP/Keck's r < 0.036 (95%), nudged to r < 0.034 in a late-2025 combined analysis. The newest pressure on inflation comes from the scalar tilt instead: ACT DR6-based combinations give n_s ≈ 0.974, about 2σ above Starobinsky-type predictions, though SPT-inclusive combinations pull it back. The low-entropy question has no observational programme at all.

### Cited Findings
- BICEP/Keck 2018-season: r_0.05 < 0.036 at 95% CL (published 2021); profile-likelihood variants exist. [summary] — [arXiv:2205.05617](https://arxiv.org/pdf/2205.05617)
- Combined Planck + SPT + ACT + BICEP/Keck + BAO analysis (preprint, Dec 2025): r < 0.034 at 95%, assuming the single-field consistency relation. [summary] — [arXiv:2512.10613](https://arxiv.org/abs/2512.10613v1)
- Simons Observatory forecast (JCAP, April 2026) for the expanded Small Aperture Telescope array: σ_r = 1.2×10^-3 optimistic; 1.4×10^-3 conservative after 10 years. [summary] — [arXiv:2512.15833](https://arxiv.org/pdf/2512.15833)
- January 2026 analysis constrains a causal, non-inflationary tensor source to r_ect < 0.0077 at 95% CL using BICEP/Keck, SPTpol, SPT-3G, Planck, WMAP. [summary] — [arXiv:2601.20958](https://arxiv.org/abs/2601.20958)
- ACT DR6 + Planck + lensing + DESI: n_s = 0.9743 ± 0.0034, about 2σ above the α-Starobinsky prediction; SPT+Planck+ACT (CMB-SPA): n_s = 0.9684 ± 0.0030; canonical Starobinsky predicts 0.958–0.963 for reheating temperatures 100–10^10 GeV. [summary] — [arXiv:2510.18656](https://arxiv.org/html/2510.18656v1); [arXiv:2511.06640](https://arxiv.org/pdf/2511.06640) [Recheck 27 Dec 2026: 0.9684 ± 0.0030 was not found in any abstract read; arXiv:2512.10613 gives 0.9682 ± 0.0032 for Planck, SPT, ACT and BICEP/Keck, and 0.9728 ± 0.0029 with DESI.]
- The n_s shift depends on combining CMB with DESI BAO, and those datasets are in about 2.8σ tension in ΛCDM, which undercuts firm model exclusions. [summary] — [arXiv:2507.12459](https://arxiv.org/html/2507.12459v1)
- CMB-S4 lost DOE/NSF support in 2025; LiteBIRD (JAXA) is planned for the 2030s with σ_r of order 10^-3. [memory] — no source opened; treat as unverified.

### Inferences
- **What is asked (inference):** two separable questions the doc joins. (i) Was there a period of accelerated expansion that generated the perturbations? (ii) Why did the universe start in a state of very low gravitational entropy (Penrose's Weyl-curvature problem)? Inflation does not answer (ii): it needs a special, low-entropy patch to begin. So even a B-mode detection would leave the second half open.
- **Bottleneck (inference):** doc says "only one universe" — class 3, correct for (ii). For (i) the binding constraint is partly class 1 (sensitivity, foregrounds, delensing) and partly a falsifiability problem: inflation as a paradigm accommodates any r from 10^-1 to 10^-30, so non-detection does not refute it. That is closer to class 2 (what counts as a test is not agreed) than the doc acknowledges.
- **Doc's criterion (inference):** "primordial gravitational waves, or a distinctive signal of an alternative" is asymmetric in the same way as section 1. A detection at r ≳ 10^-3 would be strong positive evidence (and rule out ekpyrotic/bouncing models that predict negligible tensors); a null at 10^-3 excludes large-field models including Starobinsky/Higgs inflation (r ≈ 0.003–0.004) but not inflation. Other discriminating signals: primordial non-Gaussianity f_NL of order 1 (SPHEREx, launched 2025 [memory]), isocurvature modes, features, or a blue tensor tilt.
- **Routes (inference):** (a) Simons Observatory and BICEP Array to σ_r ≈ 10^-3 by the early 2030s, LiteBIRD after; (b) f_NL from SPHEREx and galaxy surveys, which separates single-field from multi-field; (c) resolving the n_s discrepancy between ACT-based and SPT-based combinations, which currently decides whether the best-motivated plateau models are in mild trouble.
- **Candid assessment (inference):** The decisive decade for large-field inflation is the coming one: σ_r ≈ 10^-3 either detects r ≈ 0.003 or removes the most popular models. The entropy half of the question has no such path and is properly a class-3 problem where progress would have to come from theory (quantum cosmology, Past Hypothesis arguments) being tied to some other observable.

### Gaps
- No new official BICEP/Keck or SPT primordial r limit dated 2026 was found.
- CMB-S4 and LiteBIRD programme status in 2026 was not verified (memory only).
- No SPHEREx f_NL result was searched.
- Nothing citable was retrieved on the low-initial-entropy question itself; the treatment above is inference.

---

## 7. Black holes: how does information get out?

### Takeaway
The island/replica-wormhole derivation of the Page curve (2019–2020) remains the main result, but 2026 saw an explicit, senior-authored challenge to what it means: Geng, Karch, Perez-Pardavila, Raju, Randall and Riojas argue that in ordinary (massless-graviton) gravity information is always available at infinity, and that Page curves and islands appear only when the observer is artificially restricted. There is still no microscopic derivation for an evaporating astrophysical black hole in four-dimensional flat space, and no observational handle.

### Cited Findings
- arXiv:2602.06543 (6 Feb 2026), "Seeing Page Curves and Islands with Blinders On": the algebra of observables at infinity is complete in quantum gravity in both AdS and asymptotically flat space; the bulk Hilbert space does not factorize radially, undermining a key assumption of Hawking's argument; information is already encoded in asymptotic observables instead of "emerging" as the Page curve suggests; Page curves and islands arise when the Hamiltonian is removed from the exterior algebra (e.g. access restricted to part of the asymptotic region) and then describe redistribution between measured and unmeasured degrees of freedom; results extend to a black hole coupled to a non-gravitational bath. It is a response to arXiv:2506.04311. [opened] — [arXiv:2602.06543](https://arxiv.org/abs/2602.06543)
- Earlier work from the same group argued islands are inconsistent in standard gravity because the Hamiltonian is a boundary term; the known island computations with a bath have massive gravitons. [summary] — [arXiv:2107.05218](https://arxiv.org/pdf/2107.05218.pdf)
- Counter-examples within the island programme exist too: no reasonable island was found for a two-dimensional Liouville black hole. [summary] — [arXiv:2105.03271](https://arxiv.org/pdf/2105.03271)
- nLab's reference page records that sceptics accept the calculations but dispute that they resolve the paradox, and that the dispute had not been settled in print. [summary] — [nLab](https://ncatlab.org/nlab/show/black+hole+information+paradox)
- The Page-curve results were obtained from the gravitational path integral (quantum extremal surfaces, replica wormholes) mostly in low-dimensional or AdS-plus-bath settings; they give the entropy curve but not the state of the radiation or the decoding map. [memory] — no source opened; consistent with quantum_gravity.md.

### Inferences
- **What is asked (inference):** whether black-hole evaporation is unitary, and if so by what mechanism semiclassical locality fails. The answer constrains what quantum gravity must be (holographic, non-local) — which is why this row is a sharper, more tractable proxy for the quantum-gravity row.
- **Bottleneck (inference):** doc says "the semiclassical calculation and the microscopic description have not been joined". Accurate. Class: the doc implies class 4 (methods blocked), and that fits — the tool that works (Euclidean path integral with replica wormholes) gives an answer without a Hilbert-space interpretation (the factorization/ensemble puzzle). It is also class 1 in the extreme: Hawking radiation from a solar-mass black hole is unobservable, so there is no experiment even in principle on realistic timescales.
- **Doc's criterion (inference):** "a microscopic derivation usable for real black holes" is the right criterion and a demanding one: it asks for four-dimensional, asymptotically flat (or de Sitter), non-supersymmetric, massless-graviton results. The 2026 Geng et al. critique is precisely that the celebrated results do not meet the "massless graviton, no external bath" part. A weaker but still valuable criterion would be an explicit decoding map or a computation of the radiation state (not only its entropy) in any controlled model.
- **Routes (inference):** (a) settle the massive-graviton/bath objection within holography (does a Page curve exist for an evaporating black hole in a closed gravitating system, and for which observer?); (b) explicit microstate counting and dynamics beyond BPS black holes (non-isometric codes, "closed universe" and observer-dependence work); (c) analogue systems and quantum simulators test only kinematics of Hawking radiation, not unitarity — worth stating so they are not over-read.
- **Candid assessment (inference):** The field has a compelling consistency argument that information comes out and a live disagreement over whether the Page-curve calculations show *how*. Because no data can adjudicate, the criterion for an answer is internal coherence, which makes this the row where sociological convergence is most easily mistaken for resolution.

### Gaps
- I did not open arXiv:2506.04311 (the paper Geng et al. respond to) and cannot state its claim.
- No 2026 review specifically on islands for realistic (four-dimensional, flat, Kerr) black holes was found.
- No observational route was found; the gravitational-wave "echo" searches were not reviewed here.

---

## 8. Galaxies and stars: how did the first stars and supermassive black holes form?

### Takeaway
JWST has turned this from a no-data to a contested-data problem. 2026 brought the strongest Population III candidate so far (LAP1-B at z ≈ 6.6, Nature, May 2026) and a run of papers reading "little red dots" as heavy-seed (direct-collapse) black holes, but neither metal-free stars nor a seed in the act of forming has been seen directly.

### Cited Findings
- LAP1-B: Nakajima et al., "An Ultra-Faint, Chemically Primitive Galaxy Forming in the Reionization Era", Nature (online 13 May 2026); deep NIRSpec spectroscopy at z ≈ 6.6 with weak [O III] and C IV and elevated C/O for its metallicity. [summary] — [arXiv:2506.11846](https://arxiv.org/html/2506.11846v2)
- Visbal, Hazlett and Bryan: LAP1-B is "the first observed system consistent with theoretical predictions for Population III stars", a cluster of ≲2,700 M⊙ in a roughly 5×10^7 M⊙ halo; about one such observable object expected at z = 6–7. Press coverage gives ≤3,300 M⊙ (figures differ). The stars themselves are undetected; pristine gas near a non-Pop-III source is an alternative. [summary] — [arXiv:2508.03842](https://arxiv.org/html/2508.03842v2); [Scientific American](https://www.scientificamerican.com/article/the-james-webb-telescope-may-have-seen-the-first-stars-in-the-universe/)
- Pacucci, Ferrara and Kocevski (Jan 2026): little-red-dot spectra are reproduced by an accreting direct-collapse black hole. [summary] — [arXiv:2601.14368](https://arxiv.org/abs/2601.14368)
- A February 2026 ApJ paper is summarized as finding that stellar-remnant seeds cannot reproduce extreme LRD spectra even with enforced super-Eddington accretion. [summary; author attribution in the search summary not confirmed] — [arXiv:2508.14155](https://arxiv.org/html/2508.14155v2)
- UV-bright companions: about 43% of 83 LRDs have them, implying Lyman–Werner fluxes comparable to those needed for direct collapse ("synchronized pair" scenario). [summary] — [arXiv:2602.02702](https://arxiv.org/html/2602.02702v2)
- Simulations linking newly formed direct-collapse black holes to LRD abundance; authors say confirmation needs higher resolution and fuller spectral coverage. [summary] — [arXiv:2508.14897](https://arxiv.org/pdf/2508.14897)
- A February 2026 mini-review covers competing LRD explanations including primordial black holes and super-Eddington accretion. [summary] — [Frontiers](https://www.frontiersin.org/journals/astronomy-and-space-sciences/articles/10.3389/fspas.2026.1779045/full)
- Background: LRDs are compact red sources common at z ≈ 4–8 with broad Balmer lines, weak X-rays and little variability; "black hole star" / dense-gas-envelope models were proposed in 2025; several z > 6 black holes appear overmassive relative to host stellar mass (e.g. UHZ1, GN-z11, Abell 2744-QSO1). [memory] — no source opened.

### Inferences
- **What is asked (inference):** two linked origin problems — the first metal-free stars (their mass function sets early enrichment and the remnant seeds) and the seeds of billion-solar-mass black holes seen within a gigayear. Light seeds (∼10–100 M⊙ Pop III remnants) need sustained super-Eddington growth; heavy seeds (10^4–10^6 M⊙) need special formation conditions.
- **Bottleneck (inference):** doc says "few high-redshift samples". That was right before 2023 and is now out of date. JWST has found hundreds of LRDs; the bottleneck has moved to *interpretation*: black-hole masses come from broad-line virial estimators calibrated locally and possibly invalid for dense, super-Eddington envelopes, so "overmassive" may be partly an artefact. Classification: class 1 still applies to Pop III (individual sources are below JWST's reach except with lensing), but for seeds it is now nearer class 4 (the standard mass-measurement method is in doubt) than a sample-size problem. The doc's classification looks dated on this row.
- **Doc's criterion (inference):** "direct observation of metal-free stars or of a black-hole seed" is right in spirit but hard to satisfy literally: seeds form at z ≳ 15–20 and are too faint; "metal-free" can only be shown as an upper limit on metallicity. A workable version: (i) a Pop III system confirmed by strong He II 1640 with metal lines absent to a stated limit, and (ii) the black-hole mass function at z > 10 or a dynamical mass in an LRD — plus, from the 2030s, the merger-rate and mass distribution from LISA, which discriminates seed channels statistically.
- **Routes (inference):** (a) deep lensed JWST spectroscopy of LAP1-like objects; (b) independent LRD mass estimates (dynamical, variability, X-ray/radio) to test the virial masses; (c) gravitational waves (LISA, later Einstein Telescope/Cosmic Explorer) for the seed mass function.
- **Candid assessment (inference):** This row has the fastest-moving evidence of the nine, and the heavy-seed reading of LRDs gained ground in 2026, but mostly through models that fit spectra, not through measurements that exclude the alternative. Press phrases such as "finally explained" overstate it; whether LRDs are mainly black holes at all was still argued within the last two years.

### Gaps
- No 2026 follow-up confirming or refuting LAP1-B was found.
- The current state of LRD black-hole mass calibration (how far masses are revised down) was not retrieved.
- A University of Portsmouth press release (Nov 2026) claiming LRDs are "finally explained" was seen only as a title in search results; not used as evidence.

---

## 9. Planetary science: how common are habitable planets?

### Takeaway
There is still no agreed value of η⊕ — a 46-author review (Nov 2025) is devoted to why — and no rocky planet in a habitable zone has a confirmed atmosphere. JWST's TRAPPIST-1 e spectra are inconclusive because stellar contamination exceeds the planetary signal; the Rocky Worlds programme finished its first target (GJ 3929 b) in 2026 without a published atmosphere result that I could find.

### Cited Findings
- Fernandes et al., "Are We There Yet? Challenges in Quantifying the Frequency of Earth Analogs in the Habitable Zone" (arXiv 7 Nov 2025; 46 authors; PASP 2025): reviews η⊕, motivated by the lack of consensus on its value and by its role in sizing HWO and LIFE; the abstract gives no number. [opened, abstract only] — [arXiv:2511.05660](https://arxiv.org/abs/2511.05660)
- Published values span more than an order of magnitude; examples surfaced: about 1.1–2.8% depending on habitable-zone boundaries in early Kepler work, 0.16–0.24, 36 ± 14%, and an RV upper limit < 0.23; mission studies have assumed 0.05–0.2. [summary] — [arXiv:1103.1443](https://arxiv.org/pdf/1103.1443); [arXiv:2511.05660](https://arxiv.org/html/2511.05660v1)
- Estimates extrapolate from shorter-period and larger planets because no true Earth analog has been detected. [summary] — [arXiv:2511.05660](https://arxiv.org/html/2511.05660v1)
- TRAPPIST-1 e, four NIRSpec PRISM transits: stellar contamination comparable to that seen for other TRAPPIST-1 planets and not modellable with current stellar models; Gaussian processes used instead. [summary] — [arXiv:2509.05414](https://arxiv.org/html/2509.05414v1)
- Companion paper: no strong evidence for or against an atmosphere; CO2-rich Venus/Mars-like atmospheres weakly disfavoured at 2σ; a primordial H2 atmosphere is unlikely. [summary] — [arXiv:2509.05407](https://arxiv.org/abs/2509.05407); [NASA](https://science.nasa.gov/missions/webb/nasa-webb-looks-at-earth-sized-habitable-zone-exoplanet-trappist-1-e)
- Contamination signals for TRAPPIST-1 b, c, d are much larger than any predicted atmospheric signal; a multi-cycle programme uses 15 close-in-time transits of airless planet b to correct planet e's spectrum empirically, forecasting detection of an atmosphere at Δ ln Z ≥ 5 if the correction works; flares can spoil it. Published in AJ, Feb 2026. [summary] — [arXiv:2512.07695](https://arxiv.org/html/2512.07695v1)
- Rocky Worlds DDT (JWST + HST, nine targets): first target GJ 3929 b completed, announced July 2026; four JWST eclipses released Oct 2025–April 2026 and a joint fit in June 2026; LTT 1445 A data released Sept–Oct 2026. These are data releases, not atmosphere results. [summary] — [STScI news release](https://www.stsci.edu/contents/news-releases/2026/news-2026-406); [MAST HLSP](https://archive.stsci.edu/hlsp/rocky-worlds)
- Habitable Worlds Observatory: in pre-formulation, launch target roughly the 2040s; Congress rejected most proposed FY2026 NASA science cuts (NASA Science at $7.25 billion, about 1% below prior). [summary] — [Planetary Society](https://www.planetary.org/articles/advocacy-success-fy2026-budget)
- Prior JWST thermal-emission results for TRAPPIST-1 b and c and several other M-dwarf rocky planets favour little or no thick atmosphere. [memory] — no source opened.

### Inferences
- **What is asked (inference):** "habitable" is being used for three different quantities — η⊕ (Earth-size planets in the habitable zone, a geometric/occurrence number), the fraction of those that retain an atmosphere and surface liquid water, and the fraction that are inhabited. Only the first is close to measurable now, and it is the least informative. The answer sets the prior for life elsewhere and the design of HWO.
- **Bottleneck (inference):** the doc says "atmospheric signals are disturbed by stellar activity". That is the correct bottleneck for M-dwarf transit spectroscopy and is confirmed strongly by the TRAPPIST-1 papers. But it is not the bottleneck for η⊕ around Sun-like stars, which is Kepler's incompleteness at one-year periods (extrapolation, class 1: needs PLATO/HWO-class missions). There is also a class 2 component: "habitable" has no agreed operational definition. So the row carries three bottleneck types, and the doc names one.
- **Doc's criterion (inference):** "statistics on the atmospheres of a few dozen rocky planets" is a good and realistic criterion, and Rocky Worlds (nine targets, eclipse photometry to test the "cosmic shoreline") is the first step toward it. Caveats: those statistics will be for hot M-dwarf planets, mostly outside the habitable zone, and will measure atmosphere *retention*, not habitability; transfer to Sun-like systems needs HWO.
- **Routes (inference):** (a) Rocky Worlds plus the TRAPPIST-1 e/b contamination-correction programme (results expected 2026–2028); (b) PLATO (launch planned around the end of 2026/2027 [memory]) for η⊕ around Sun-like stars without extrapolation; (c) HWO/LIFE in the 2040s for direct spectra of about 25 habitable-zone planets, plus ELT high-resolution spectroscopy of Proxima b-like targets in the 2030s.
- **Candid assessment (inference):** The honest state is that η⊕ is known to within a factor of ten and the number of habitable-zone rocky planets with a detected atmosphere is zero. The next two years should tell whether M-dwarf rocky planets generally keep atmospheres; if they do not, the accessible sample for the doc's "few dozen" shrinks sharply and the answer waits for the 2040s.

### Gaps
- No published atmospheric constraint from the completed GJ 3929 b Rocky Worlds observations was found.
- No 2026 TRAPPIST-1 e result beyond the September 2025 papers and the programme description was found.
- HWO's FY2026/FY2027 funding line was ambiguous in the search summary ($3.3M versus $150M with unclear column labels) and is not reported as fact.
- PLATO launch status in 2026 not checked.
- Specific η⊕ values from the Fernandes et al. review body were not extracted (abstract only opened).
