# Condensed matter, many-body physics and chemistry: eight big questions (state as of 26 December 2026)

Evidence tags: [opened] = page fetched in this session; [summary] = search-result summary only, page not opened; [memory] = background knowledge, source not opened in this session (URL given only where I am confident of it). Inferences are labelled.

Check of the doc's dated 2026 claims: the doc's table rows for these eight subfields contain no dated claims, and the "2026 年的观测进展" paragraph of that section covers only neutrino mass, dark matter and cosmology. There was therefore nothing dated to verify for these rows. The only doc content tested below is each row's "stuck" and "answer" cell, plus the general table's listing of turbulence and strongly correlated electrons under "methods blocked".

Network note: only arxiv.org and en.wikipedia.org were opened. Publisher pages (Nature, RSC, ACS, ANS, Helion, ITER, LLNL) were not attempted; items from them are [summary].

## 1. Condensed matter: what is the mechanism of high-temperature superconductivity, and can any theory predict Tc in advance?

### Takeaway
No. Experiment keeps outrunning theory: the 2025-2026 nickelate films reached a ~63 K onset at ambient pressure by empirical strain and oxidation engineering, not by a prior Tc prediction. Predictive power exists only for phonon-mediated hydrides, where it works at megabar pressures and where the room-temperature claims were retracted.

### Cited Findings
- [opened] Zhou et al. (Xue/Chen group) report ambient-pressure superconductivity in strained (La,Pr)3Ni2O7 films on SrLaAlO4 with onset ~63 K, zero resistance ~37 K, and a diamagnetic transition in mutual inductance starting only at ~23 K; higher-Tc samples show strange-metal-like (linear) normal-state resistivity. arXiv v1 4 Dec 2025, v2 11 Mar 2026, published in National Science Review (nwag151, 2026) — [arXiv:2512.04708](https://arxiv.org/abs/2512.04708)
- [summary] Earlier ambient-pressure bilayer-nickelate film results (Ko et al.; Zhou et al.) had Tc above 40 K; a 2026 preprint notes thin-film Meissner diamagnetism indicating global phase coherence had been limited to below 10 K — [arXiv:2603.11235](https://arxiv.org/abs/2603.11235)
- [opened] Accepted hydride records: H3S 203 K at 150 GPa (2015), LaH10 ~250 K at ~150 GPa (2019); ambient-pressure record still Hg-1223 at 151 K. Dias's carbonaceous sulfur hydride paper (Nature, Oct 2020, 288 K at 267 GPa) was retracted 26 Sep 2022; the N-doped lutetium hydride paper (Nature, 9 Mar 2023, 294 K at 1 GPa) was later retracted and replications failed; LK-99 (July 2023) was attributed to impurities and ferromagnetism by mid-August 2023 — [Wikipedia: Room-temperature superconductor](https://en.wikipedia.org/wiki/Room-temperature_superconductor)
- [opened] The same page records a 9 Mar 2026 PNAS paper proposing a programmatic approach to the search for room-temperature superconductors (content not read) — [Wikipedia](https://en.wikipedia.org/wiki/Room-temperature_superconductor)
- [summary] Hubbard-model numerics: Wang and Lin (Apr 2026) report sign-problem-free evidence for a d-wave superfluid-stiffness dome at t'/t = -0.30, U/t = 4, with vertex corrections not yet quantified; it cites DMRG on width-8 cylinders finding d-wave pairing for t' > 0 but stripes for t' < 0 — [arXiv:2604.01737](https://arxiv.org/abs/2604.01737)
- [summary] Gong et al. (Jul 2026) propose a non-perturbative spin-fluctuation approach to cuprate d-wave pairing; results not read — [arXiv:2607.04168](https://arxiv.org/abs/2607.04168)
- [memory] Xu, Chung, Qin, Schollwöck, White, Zhang (Science 2024) found d-wave superconductivity coexisting with partially filled stripes in the t-t' Hubbard model on both electron- and hole-doped sides, after the pure (t'=0) model had been found non-superconducting in its ground state — arXiv ID believed to be 2303.08376, not re-checked.

### Inferences
- What is asked: which interaction pairs electrons in cuprates/nickelates and why Tc is what it is. An answer would turn materials search from trial-and-error into design and would validate (or kill) the Hubbard-model programme as the minimal theory of correlated electrons.
- Doc diagnosis ("no controlled approximation for strongly correlated electrons", class: methods blocked) is right but incomplete. Two further obstacles are visible: (a) model sensitivity — the numerical answer flips with t' and band details, so "solving the Hubbard model" does not fix which model a material realises; (b) materials control — nickelate Tc depends on strain, oxygen stoichiometry and growth method. Classification "methods blocked" stands.
- Doc criterion ("predict a new material's Tc beforehand") is the right kind of test, and is stricter than it looks: BCS-Eliashberg theory already did this for hydrides (H3S, LaH10 were predicted before synthesis [memory]), so the criterion must be restricted to unconventional superconductors. A sharper version: a pre-registered Tc (within, say, a factor of 1.5) for an unsynthesised strained nickelate or cuprate heterostructure.
- Routes: (1) nickelates as a second tunable family (strain, layer number, rare earth) giving trends to fit theories against; (2) controlled numerics (DMRG/AFQMC/tensor networks, neural quantum states) on multi-orbital models with ab initio downfolding; (3) cold-atom Hubbard simulators below the pairing temperature.
- Assessment: the field now has reproducible numerics for model Hamiltonians and a second materials family, which is real progress. But the 63 K film was found by growers, not predicted, and zero-resistance and bulk diamagnetism lag the onset by tens of kelvin. A mechanism consensus within a decade looks unlikely; quantitative trend prediction inside one family is the realistic near-term target.

### Gaps
- Could not open the bilayer-nickelate bulk high-pressure literature (~80 K at >14 GPa, 2023) or check for late-2026 results above 63 K.
- No source found for a successful advance Tc prediction of an unconventional superconductor; absence in my search is not proof of absence.
- Status of 2025-2026 cold-atom Fermi-Hubbard pairing experiments was not searched.

## 2. Statistical physics: do far-from-equilibrium systems obey universal laws?

### Takeaway
Partly yes, but not in the form the doc asks for. There are exact relations (fluctuation theorems), general inequalities (thermodynamic uncertainty relations, speed limits) and genuine nonequilibrium universality classes (KPZ, active-matter classes), yet no single free-energy-like variational principle, and the known results constrain rather than determine the steady state.

### Cited Findings
- [opened] Seifert's Dec 2025 review: entropy production is "arguably the most universally applicable measure of non-equilibrium behavior"; stochastic thermodynamics yields model-free lower bounds on it from coarse-grained data (coarse-grained states, fluctuating currents/ticks, correlation functions, waiting-time distributions), assuming only Markovian dynamics on a possibly hidden network or Langevin equation — [arXiv:2512.07772](https://arxiv.org/abs/2512.07772)
- [opened] Jentsch and Lee (Jul 2026) review: equilibrium critical phenomena are classified by hydrodynamics plus RG, nonequilibrium universality is "far less developed"; work driven by active and living matter since 2015 has revealed "genuinely nonequilibrium universality classes with no equilibrium counterparts"; hydrodynamic theories can be built from symmetries and conservation laws alone; open theoretical and experimental challenges remain — [arXiv:2607.02318](https://arxiv.org/abs/2607.02318)
- [summary] A Sept 2026 perspective "Quo vadis, stochastic thermodynamics?" says many universal bounds such as the TUR have been tested on a range of experimental platforms and flags difficulty in applying them to macroscopic systems — [KCL research portal](https://kclpure.kcl.ac.uk/portal/en/publications/eeb43e2e-05ba-4b17-9bf8-df8248c3aa1b)
- [summary] TUR extended to the KPZ field theory only perturbatively in a small coupling (Niggemann and Seifert), with two scaling regimes — [arXiv:2106.11843](https://arxiv.org/abs/2106.11843)
- [summary] TUR applicability to active noise "remains largely unexplored"; active noise adds energetic costs beyond conventional entropy production (Han, Lee, Jeon) — [arXiv:2410.22126](https://arxiv.org/abs/2410.22126)
- [summary] 1D KPZ fluctuations are independent of microscopic details and of physical setting, but "the full dynamics of KPZ fluctuations in finite volume with arbitrary coupling is however still open" — [arXiv:2401.15016](https://arxiv.org/abs/2401.15016)
- [memory] Jarzynski (1997) and Crooks (1999) relations hold arbitrarily far from equilibrium; the Barato-Seifert TUR dates from 2015; minimum/maximum entropy production "principles" hold only near equilibrium or in special cases. No URL opened.

### Inferences
- What is asked: whether there is an organising quantity for driven systems comparable to free energy. An answer would let one predict steady states and phase behaviour of living and driven matter without solving the dynamics.
- Doc diagnosis ("no unified quantity like free energy") is accurate. I would classify the bottleneck as mainly "concept undefined" (what counts as a universal law: an equality, a bound, a universality class, or a variational principle?) with a "methods blocked" component (RG beyond perturbation theory; KPZ exactly solved only in 1+1 dimensions). The doc's general table does not assign this row; either label is defensible, but the first is the more fundamental.
- Doc criterion ("a variational principle applicable to many classes of systems") is probably too narrow and may be unattainable: large-deviation theory already supplies a formal variational structure (the rate function) but it is not computable in general [memory]. A more testable criterion: a principle that predicts, in advance, a measurable steady-state property across at least two unrelated system classes (e.g. an active gel and a driven chemical network).
- Routes: (1) inference bounds tightened into equalities with experimental platforms (colloids, molecular motors, active gels); (2) classification of nonequilibrium universality classes by symmetry, with experimental exponent tests; (3) macroscopic fluctuation theory / large deviations made computable.
- Assessment: this is the row where "yes, but" is the honest answer. The equalities and bounds are true universal laws; what is missing is predictive, not descriptive, power. I see no 2025-2026 result that changes this.

### Gaps
- No 2025-2026 experimental test of a nonequilibrium universality class in active matter was opened; the reviews assert open experimental challenges without my checking specifics.
- Did not verify the status of KPZ scaling in quantum magnets (2022-2024 experiments) [memory only].

## 3. Fluids: can the statistics of turbulence (intermittency exponents) be derived from the equations?

### Takeaway
Not for Navier-Stokes. The rigorous programme (Onsager conjecture, convex integration) has established that rough Euler solutions can dissipate energy, and 2026 brought a first-principles perturbative calculation of anomalous exponents, but only in a shell model; the solutions the mathematicians build are not known to be the ones nature selects.

### Cited Findings
- [opened] Cheskidov and Peng (31 Dec 2025) construct 3D Euler solutions with "anomalous dissipation in finite time through a vanishing viscosity limit", extending 2.5-dimensional constructions, with an energy criterion sharp at Onsager-critical regularity, and a fully 3D example driven by a slightly rough external force — [arXiv:2512.24568](https://arxiv.org/abs/2512.24568)
- [summary] The same paper notes that Euler solutions obtained via convex integration are still not known to arise as vanishing-viscosity limits of physical Navier-Stokes solutions — [arXiv:2512.24568](https://arxiv.org/abs/2512.24568)
- [opened] Mailybaev and Thalabard, "Perturbative anomalous exponents from Kolmogorov multipliers", Phys. Rev. Lett. 137, 094002 (2026): a perturbative framework based on multiplier statistics rather than zero modes, giving explicit anomalous exponents for structure functions of arbitrary (odd, even, non-integer) order, demonstrated only on a shell model mixing deterministic dynamics with Kraichnan-like stochastic terms — [arXiv:2605.26359](https://arxiv.org/abs/2605.26359)
- [summary] Buaria (Jan 2026): a DNS-supported multifractal framework relating inertial-range exponents to dissipation-range gradient moments, covering longitudinal and transverse intermittency; data-driven, not a derivation — [arXiv:2601.12528](https://arxiv.org/abs/2601.12528)
- [summary] De Rosa, Drivas, Inversi, Isett (Feb 2025): a geometric-analytic framework for energy dissipation in intermittent flows that recovers known Onsager-singularity results — [arXiv:2502.10032](https://arxiv.org/abs/2502.10032)
- [summary] Convex integration can build Navier-Stokes weak solutions testing sharpness of uniqueness results, "but without Kolmogorov's dissipation range" — [arXiv:2311.04182](https://arxiv.org/abs/2311.04182)
- [summary, unverified] A reference list cites Giri, Kwon, Novack, "L^3-based strong Onsager theorem", as appearing in Annals of Mathematics in 2026; publication status not confirmed — [arXiv:2608.30582](https://arxiv.org/abs/2608.30582)
- [memory] Isett proved the flexible side of Onsager's conjecture (Annals 2018); the rigid side is Constantin-E-Titi (1994). The only exactly derived anomalous exponents are for the Kraichnan passive-scalar model (zero modes, mid-1990s). No URL opened.

### Inferences
- What is asked: derive the anomalous scaling exponents of velocity structure functions (deviation from Kolmogorov's p/3) from Navier-Stokes. An answer would give a theory of closure, hence principled subgrid models for climate, engineering and astrophysics.
- Doc diagnosis ("all scales are coupled") is correct at the physics level: there is no small parameter. Classification "methods blocked" (as in the doc's general table) is right. An additional, sharper obstacle: non-uniqueness. Convex integration yields infinitely many weak solutions, so a selection principle (vanishing viscosity, or statistical/spontaneously stochastic selection) is needed before "the" statistics are defined.
- Doc criterion ("derive intermittency exponents from the equations") is the right one. Intermediate yardsticks: a rigorous proof of anomalous dissipation for vanishing-viscosity Navier-Stokes limits without forcing roughness; a controlled expansion whose leading exponents match DNS.
- Routes: (1) multiplier/perturbative approaches moved from shell models to Navier-Stokes; (2) the rigorous Onsager/vanishing-viscosity line with intermittent (L^3-based) function spaces; (3) data-driven multifractal constraints from high-Reynolds DNS as targets. ML closures improve prediction but do not derive exponents (inference; no 2026 source opened on ML closures).
- Assessment: 2026 is the first time a perturbative, zero-mode-free calculation of anomalous exponents exists in a model with deterministic nonlinear dynamics, which is conceptually significant. The gap from shell model to 3D Navier-Stokes is the same gap the field has faced since the 1990s Kraichnan-model success. I would not expect closure this decade.

### Gaps
- ML turbulence closures in 2025-2026 were not searched specifically.
- The Giri-Kwon-Novack publication status is unverified.
- A June 2026 Preprints.org claim of a "parameter-free" derivation (Pu) is non-peer-reviewed and was not assessed; treat as unverified — [preprints.org](https://www.preprints.org/manuscript/202606.0653) [summary].

## 4. Plasma: can a fusion reactor sustain net electricity?

### Takeaway
Not yet demonstrated by anyone. As of December 2026 the record is scientific (target) gain at NIF, with wall-plug gain still far below one; no magnetic device has reached Q>1; SPARC's first plasma has slipped to 2027 and ITER's D-T operation to 2039. No fusion device has delivered net electricity.

### Cited Findings
- [opened] NIF: 5 Dec 2022, 2.05 MJ laser in, 3.15 MJ out; 30 Jul 2023, 3.88 MJ; Feb 2024, 5.2 MJ from 2.2 MJ; 2025 record 8.6 MJ. The 2.05 MJ pulse "took about 300 MJ to produce"; the capacitor bank stores ~400 MJ — [Wikipedia: National Ignition Facility](https://en.wikipedia.org/wiki/National_Ignition_Facility) (only the first half of the page was read)
- [summary] The 8.6 MJ shot (April 2025) used 2.08 MJ of laser energy (target gain ~4.1); a 2026 paper says NIF has achieved ignition ten times since Dec 2022; no newer record found — [search results incl. arXiv:2505.03834](https://arxiv.org/abs/2505.03834)
- [opened] SPARC: first of 18 toroidal-field magnets completed and placed in Jan 2026 (CFS announcement dated 6 Jan 2026); first plasma projected for 2027 with Q>1 "shortly after"; design Q ≈ 11; originally scheduled to operate in 2025. Page last edited 17 Dec 2026 — [Wikipedia: SPARC](https://en.wikipedia.org/wiki/SPARC_(tokamak))
- [summary] One source describes SPARC as almost 80% complete as of August 2026 (secondary source, unverified) — [pdpspectra blog](https://pdpspectra.com/blog/fusion-energy-2026-commonwealth-helion)
- [opened] ITER (July 2024 baseline): start of research operation 2034, D-D 2035, D-T 2039; magnet energisation no earlier than 2036; repairs estimated at €5 billion; official cost ~€18-22 billion; central solenoid stack completion listed for June 2026 and final vacuum-vessel sector for Sept 2026 (page does not say whether achieved) — [Wikipedia: ITER](https://en.wikipedia.org/wiki/ITER)
- [opened] Wendelstein 7-X, campaign OP2.3 (Feb-May 2025): "world record triple product for long duration discharge" sustained 43 s with 90 pellets; 1.8 GJ energy turnover in a six-minute run (vs 1.3 GJ in Feb 2023). Maintenance June 2025-Aug 2026; OP2.4 Aug-Dec 2026; goal 30-minute discharges with up to 18 GJ — [Wikipedia: Wendelstein 7-X](https://en.wikipedia.org/wiki/Wendelstein_7-X)
- [summary] Helion said in Feb 2026 that Polaris reached 150 million °C and was the first privately developed machine to show measurable D-T fusion; Orion plant (Malaga, Washington; construction from July 2025) is contracted to supply Microsoft by 2028; "no published results have confirmed net power generation from Polaris" — [ANS, 18 Feb 2026](https://www.ans.org/news/2026-02-18/article-7765/fusion-roundup-helion-sets-temperature-record-inertia-raises-450m/); [Helion newsroom](https://helionenergy.com/newsroom/helion-achieves-new-fusion-energy-milestones)
- [summary] Private fusion firms raised a record $4.48 billion in the year to July 2026; EAST reportedly exceeded a long-standing density limit in early 2026 (both from a secondary explainer, unverified) — [pdpspectra blog](https://pdpspectra.com/blog/fusion-energy-2026-commonwealth-helion)
- [summary] US DOE announced a 10-year agreement with IPP on W7-X research (reported May 2026) — [ANS fusion news](https://www.ans.org/news/topic-fusion/step-1777905245/)

### Inferences
- What is asked: sustained net electricity, i.e. engineering gain >1 with tritium self-sufficiency and components that survive. An answer converts fusion from a physics question into an economics question.
- Doc diagnosis ("confinement, materials and tritium self-sufficiency must hold simultaneously") is correct and well put: each has partial demonstrations, none together. The five-class scheme fits poorly; the closest is "adjudication too expensive" (each test is a multi-billion, multi-year machine), not "methods blocked". The physics of confinement is no longer the main unknown; integration is.
- Doc criterion ("engineering net gain, with acceptable component lifetime") is right. From the NIF figures above, 8.6 MJ out against ~300-400 MJ drawn implies wall-plug gain of roughly 0.02-0.03 (my arithmetic, inference), so target gain ~4 is two orders of magnitude from engineering breakeven for that driver.
- Routes: (1) high-field HTS tokamak (SPARC Q>1, then ARC); (2) stellarator steady state (W7-X to pilot-plant designs); (3) pulsed/alternative concepts with direct energy recovery (Helion). Tritium breeding has no integrated demonstration: ITER's test blanket modules come only with its D-T phase [memory].
- Assessment: 2027-2028 is a real decision point, because SPARC and Helion each have dated, falsifiable milestones. Even if both succeed, tritium breeding ratio above one and neutron-damaged material lifetimes will remain untested at scale, so "sustained net electricity" is unlikely to be settled before the mid-2030s.

### Gaps
- No source found on tritium-breeding blanket tests in 2026, or on 14 MeV neutron materials facilities (IFMIF-DONES) status.
- Did not confirm whether ITER's June/Sept 2026 milestones were met, or whether W7-X OP2.4 produced new records.
- Could not verify any Polaris electricity-recovery result; the claim of net electricity remains unpublished as far as found.
- SPARC completion percentage and Chinese programme (BEST, EAST) items are secondary-source only.

## 5. Quantum chemistry: can strongly correlated molecules be computed accurately?

### Takeaway
The flagship benchmark moved in 2026: the Chan group reports a classical solution of the standard FeMo-cofactor active-space model to roughly chemical accuracy, removing that model as a quantum-advantage target. But accuracy on a fixed active-space model is not the same as reliable prediction for a real transition-metal catalyst, which is the doc's criterion.

### Cited Findings
- [opened] Zhai, Li, Zhang, Li, Lee, Chan, "Classical computational simulation of the FeMo-cofactor model to chemical accuracy and its implications" (v1 8 Jan 2026, v2 22 Jun 2026; 93 pages; no journal reference listed): the ground-state problem is framed as ranking many competing, largely simple states; high-order coupled cluster and DMRG are combined with an extrapolation protocol; several spin-isomer candidates are degenerate to chemical accuracy within the model; many features persist in more detailed representations of nitrogenase; this complexity complicates spectroscopic interpretation — [arXiv:2601.04621](https://arxiv.org/abs/2601.04621)
- [summary] The model treated is the 76-orbital/152-qubit resting-state model used in most quantum resource estimates; energies are rigorous or empirical upper bounds extrapolated to an estimated uncertainty of order chemical accuracy — [arXiv:2601.04621](https://arxiv.org/abs/2601.04621)
- [summary] A March 2026 Quantum Frontiers post notes the earlier 54-orbital (Reiher et al.) model had no unpaired electrons and was unrepresentatively easy classically — [Quantum Frontiers](https://quantumfrontiers.com/2026/03/12/the-femo-cofactor-and-classical-and-quantum-computing/); consistent with [arXiv:1809.10307](https://arxiv.org/abs/1809.10307) [summary]
- [opened] Kroell et al. (27 Oct 2026, v2 18 Nov 2026): resource estimate for sum-of-squares block encoding (Low et al.) on superconducting cat qubits; FeMoco-54 needs "fewer than 7,000 cat qubits" with under one day per phase-estimation run on an LDPC-cat architecture (title: 6,808 qubits, 23.6 hours), rising to ~12,100 if bit-flip assumptions are relaxed; assumes 1 µs cycle time, p_Z = 5e-4 and negligible bit-flip error, 1 mHa precision; FeMoco-76 also benchmarked — [arXiv:2610.37840](https://arxiv.org/abs/2610.37840)
- [memory] Earlier estimates for FeMoco were of order millions of physical surface-code qubits and days of runtime (Lee et al., PRX Quantum 2021). Not re-checked.

### Inferences
- What is asked: reliable energies (about 1 kcal/mol) for molecules with many near-degenerate open-shell metal centres. An answer makes computational catalyst and enzyme design trustworthy.
- Doc diagnosis ("cost of exact calculation grows exponentially") is the textbook statement but the 2026 FeMoco result qualifies it: for this system the hardness was a classical ranking problem among many simple states, not exponential entanglement. Classification "methods blocked" (doc's general table, under strongly correlated electrons) is partly weakened; a second bottleneck is model definition (active space, geometry, protonation, environment), which is closer to "concept undefined / adjudication": there is no experimental energy to check a model-Hamiltonian answer against.
- Doc criterion ("reliable prediction for transition-metal catalysts") is the right one and is not met: the Zhai et al. abstract itself stresses that geometry and extra excitations reshape the low-lying landscape. A testable version: blind prediction of spin-state ordering or reaction barriers later confirmed by spectroscopy/kinetics.
- Routes: (1) systematic classical hierarchies (DMRG plus high-order CC, with extrapolation and error bars); (2) neural-network wavefunctions and ML-accelerated embedding for dynamics; (3) fault-tolerant quantum phase estimation, whose resource estimates keep falling but whose target of advantage keeps moving.
- Assessment: the quantum-advantage case for chemistry was built on FeMoco; with the standard model classically solved, the argument now needs harder, better-defined targets. Classical methods look stronger than the doc's "exponential cost" framing suggests, while the real limit has shifted to whether the model represents the molecule.

### Gaps
- Could not confirm peer-review status of the Zhai et al. paper or independent reproduction.
- Did not search 2026 neural-wavefunction results on transition-metal clusters, or experimental quantum-hardware chemistry demonstrations.
- The specific title figures of the cat-qubit paper (6,808 qubits, 23.6 h) appear in the title only; the abstract gives bounds.

## 6. Synthetic chemistry: can routes be designed automatically for arbitrary molecules?

### Takeaway
For drug-like molecules within known reaction space, largely yes at the planning level; for arbitrary molecules, no. 2026 benchmarks built on novel targets show that headline scores on standard sets were inflated by leakage, and that specialised planners still beat LLMs on cost-effective, chemically plausible routes. Failed-reaction data remain scarce.

### Cited Findings
- [opened] URSA benchmark (Zagribelnyy et al., Insilico Medicine; v1 6 Jul 2026, v2 13 Nov 2026; NeurIPS 2026 poster per search listing): evaluates routes formally (convergence to purchasable starting materials) and by chemical plausibility mimicking expert judgement, on novel, diverse targets with undisclosed routes. LLMs "can support high-level strategic planning" and "even achieve SOTA performance in the OOD set", but the Pareto frontier of run cost versus plausible-route solvability "consists entirely of specialized retrosynthesis planners" — [arXiv:2607.04688](https://arxiv.org/abs/2607.04688)
- [summary] ChemCensor/C3LM (same group, ICML 2026): exact-match metrics are too strict; many LLMs do well on USPTO-50K because of data leakage, and performance drops markedly on the URSA-expert-2026 set of 100 novel expert-annotated targets — [arXiv:2602.03554](https://arxiv.org/abs/2602.03554); [PMLR v306](https://proceedings.mlr.press/v306/zagribelnyy26a.html)
- [summary] Solid-state "Precursor Genome" dataset paper (2026): the published synthesis literature "overwhelmingly reports only successful routes, omits negative trials"; self-driving labs are proposed as the remedy — [arXiv:2607.09903](https://arxiv.org/abs/2607.09903)
- [summary] RoboChem-Flex (Noël group), a low-cost open platform for automated reaction optimisation, published in Nature Synthesis in 2026; whether failed-run data are released is not shown — [TNO repository copy](https://publications.tno.nl/publication/34646052/2c2gI3E8/Pilon-2026-Flexible.pdf)
- [summary] Voinarovska et al. (Digital Discovery, 2026) compare LLM and expert judgements of AiZynthFinder routes; findings not read — [Chalmers repository](https://research.chalmers.se/publication/553670/file/553670_Fulltext.pdf)
- [memory] Precedents: Segler, Preuss, Waller (Nature 2018) double-blind chemist preference test; Chematica/Synthia routes to natural products executed in the lab (Mikulak-Klucznik et al., Nature 2020); Coley et al. (Science 2019) robotic execution of AI-planned routes; the Open Reaction Database accepts negative outcomes. No URLs opened.

### Inferences
- What is asked: given any target, output a route that works at the bench. An answer would remove synthesis as the rate-limiting step in drug and materials discovery and make "make-on-demand" chemical space real.
- Doc diagnosis ("failed reactions are rarely published") is supported by 2026 sources, but it is one of at least three bottlenecks: (a) evaluation — in-silico "solved" does not mean executable, and benchmark leakage was only exposed in 2026; (b) conditions, selectivity and stereochemistry prediction; (c) multi-step compounding of per-step error. Classification: mainly "adjudication too expensive" (each route check is weeks of lab work), with a data-availability problem the five classes do not name. Not "methods blocked".
- Doc criterion ("blind-test success rate on new molecules") is right, with one amendment: success must be experimental execution (yield obtained), not expert plausibility ratings. URSA is a blind planning test, not a blind execution test.
- Routes: (1) prospective, wet-lab-validated blind challenges (a CASP-style exercise for synthesis); (2) self-driving labs generating balanced success/failure data in open formats; (3) hybrid systems with LLMs for strategy and specialised planners for step validity.
- Assessment: planning for ordinary medicinal-chemistry targets is already a commodity tool. The claim "arbitrary molecules" fails on complex natural products and novel reaction classes, and nobody has published a large prospective execution success rate. Until that number exists, the question cannot be scored.

### Gaps
- No 2025-2026 prospective, lab-executed blind test with a reported success rate was found.
- No dedicated open dataset of failed organic reactions from autonomous labs was found; the search did not prove none exists.
- URSA's number of targets and numerical solvability rates were not in the abstract.
- Both main 2026 benchmark papers come from one company (Insilico Medicine); independent replication not checked.

## 7. Catalysis: can nitrogen be fixed efficiently at ambient conditions?

### Takeaway
Only the lithium-mediated route is rigorously verified for electrochemical ammonia from N2, and its record combinations (near-unity Faradaic efficiency at pressure; 300 h continuous flow at 1 bar) have not been united in one device. Energy efficiency is poor because lithium plating costs several volts, so "efficient" in the Haber-Bosch sense is not in sight.

### Cited Findings
- [summary] Chain-ether electrolyte (Nature 2024): 300 h continuous operation in a flow electrolyser with a 25 cm2 electrode at 1 bar and room temperature, current-to-ammonia efficiency 64 ± 1% — [Nature s41586-024-07276-5](https://www.nature.com/articles/s41586-024-07276-5)
- [summary] Phenol proton shuttle in continuous-flow reactor: Faradaic efficiency 72 ± 3% (Nat. Commun. 2024) — [Nature Communications](https://www.nature.com/articles/s41467-024-46803-w)
- [summary] NH3-promoted lithium-mediated system (ACS Energy Letters, Feb 2026; Monash): FE 93 ± 6% under 15 bar N2 in 6 h runs; two-day runs shown; not a flow cell — [Monash research portal](https://research.monash.edu/en/publications/ammonia-promoted-lithium-redox-mediated-nitrogen-reduction/)
- [summary] Pd-membrane flow cell using water as proton source (ACS Energy Letters, Jan 2026): FE 36 ± 4% in continuous flow — [PMC12910716](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12910716/)
- [summary] Faraday Discussions 2026 flow-cell study: higher electrolyte flow rate improves FE, productivity and gas-phase ammonia recovery together — [RSC d6fd00090h](https://pubs.rsc.org/en/content/articlelanding/2026/fd/d6fd00090h)
- [summary] Energy & Environmental Science 2026 operando study: FE up to 36%; interphase species likely govern selectivity and long-term stability — [RSC d5ee06529a](https://pubs.rsc.org/en/content/articlepdf/2026/ee/d5ee06529a)
- [opened] Haber-Bosch requires ~200 atm and at least 400 °C; research on alternatives "has thus far failed to approach the efficiency and ease of the Haber–Bosch process"; some soluble complexes do catalyse nitrogen fixation — [Wikipedia: Nitrogen fixation](https://en.wikipedia.org/wiki/Nitrogen_fixation)
- [memory] Andersen et al. (Nature 2019) set the quantitative 15N2 isotope-labelling protocol after showing many aqueous "ambient NRR" reports could not be distinguished from contamination (NOx, ammonia in gases, membranes, N-containing catalysts); Choi et al. (Nat. Commun. 2020) reached the same conclusion. Molecular Mo catalysts with SmI2/water reach thousands of equivalents of ammonia (Ashida et al., Nature 2019) but consume a stoichiometric reductant. No URLs opened.

### Inferences
- What is asked: N2 to NH3 at ambient temperature and pressure with rate, selectivity, lifetime and energy efficiency competitive with Haber-Bosch plus green hydrogen. An answer would decentralise fertiliser production and decarbonise ~1-2% of global energy use [memory].
- Doc diagnosis ("activity and stability trade off") is true for the lithium system (the solid-electrolyte interphase that gives selectivity also degrades), but it omits two larger problems: (a) measurement reliability — a decade of aqueous results is suspect, so the field's evidence base is thin; (b) thermodynamic overhead of the lithium mediator. Classification: "methods blocked" (no known catalyst breaks the N2-activation versus hydrogen-evolution scaling) plus an adjudication problem that is cheap to fix but was long ignored (isotope controls). The doc gives no class; "methods blocked" is my reading.
- Doc criterion ("catalyst with both high yield and long lifetime") is incomplete: it should add energy efficiency and isotope-verified quantification. On the cited numbers, the best lifetime (300 h, 64%) and best selectivity (93%, 15 bar, hours-days) are separate experiments.
- Routes: (1) lithium- or calcium-mediated flow cells with hydrogen-oxidation anodes and engineered interphases; (2) mediator-free catalysts found under strict isotope protocols; (3) nitrogenase-inspired molecular or bio-hybrid systems, currently far from practical rates.
- Assessment: this is a field that recovered from a false-positive crisis and now has one honest but energy-hungry route. Green-hydrogen Haber-Bosch is the incumbent to beat, and nothing in the 2026 results I saw closes the energy-efficiency gap, so a "yes" answer is not near.

### Gaps
- No 2026 result combining high FE, industrial current density and 1,000 h-class stability was found.
- Did not open any primary paper in this section (publisher hosts not attempted); all 2024-2026 numbers are from search summaries.
- Energy-efficiency figures for 2026 lithium-mediated cells were not found.
- Calcium-mediated and enzyme-mimic progress in 2025-2026 not searched.

## 8. Materials: can one design synthesizable materials from target properties?

### Takeaway
Generation and stability screening scale; verification does not. In 2026 the two flagship demonstrations were both qualified: Nature published an author correction to the A-Lab paper narrowing its novelty claim, and a Materials Horizons paper argued that MatterGen's showcase compound was a known disordered phase present in its training data.

### Cited Findings
- [summary] Author Correction to "An autonomous laboratory for the accelerated synthesis of novel materials" (Nature; online 19 Jan 2026, issue 5 Feb 2026; DOI 10.1038/s41586-025-09992-y): concerns about unambiguous structure identification by diffraction and about novelty; "novel" redefined as new to the prediction platform; platform conclusion correct for 36 of 40 reported successes, 4 inconclusive; Zn2Cr3FeO8 removed because it was mistakenly in the training data. Original paper claimed 41 of 58 targets in 17 days — [UMN experts page for the correction](https://experts.umn.edu/en/publications/author-correction-an-autonomous-laboratory-for-the-accelerated-sy/); original at [PMC10700133](https://pmc.ncbi.nlm.nih.gov/articles/PMC10700133)
- [summary] "Continued challenges in high-throughput materials predictions: MatterGen predicts compounds from the training dataset" (Materials Horizons 2026): the showcased TaCr2O6 appears identical to the disordered Ta1/2Cr1/2O2 reported in the 1970s and present in the training data; calls for rigorous human verification — [RSC d6mh00268d](https://pubs.rsc.org/en/content/articlelanding/2026/mh/d6mh00268d)
- [opened] Veillon et al. (31 Dec 2025): evaluations of generative materials models often neglect chemical validity and stability; "conventional ML metrics can misrepresent chemical feasibility"; proposes combining DFT stability analysis with ML metrics — [arXiv:2601.00886](https://arxiv.org/abs/2601.00886)
- [summary] The Precursor Genome dataset paper (2026) argues literature synthesis data omit negative trials, limiting learned synthesis prediction — [arXiv:2607.09903](https://arxiv.org/abs/2607.09903)
- [summary, unverified] A 2025 news piece says more than 700 GNoME-predicted compounds were independently synthesised; no primary source found — [completeaitraining news item](https://completeaitraining.com/news/ais-materials-boom-hits-a-lab-reality-check.md)
- [memory] GNoME (Nature 2023) reported ~2.2 million predicted crystals, ~381,000 on the convex hull; Cheetham and Seshadri (Chem. Mater. 2024) questioned their novelty and utility; Leeman, Palgrave, Schoop et al. (PRX Energy 2024) argued the A-Lab produced no new materials, citing unmodelled disorder; MatterGen (Nature, Jan 2025) reported one synthesised compound, TaCr2O6, with measured bulk modulus ~169 GPa against a 200 GPa target. No URLs opened.

### Inferences
- What is asked: invert the property-to-structure map and deliver a recipe that actually yields the phase. An answer would make materials discovery a design discipline for batteries, catalysts and magnets.
- Doc diagnosis ("many can be computed, few synthesised") is right but the 2026 record shows a second failure the doc does not name: characterisation and novelty adjudication. Zero-temperature ordered DFT structures ignore disorder, and automated Rietveld refinement can "confirm" a phase that is a known disordered compound. Classification: "adjudication too expensive" (synthesis plus careful structure solution is the costly judge) with a "concept undefined" element ("synthesizable", "novel", "stable" lack agreed operational definitions). Not "methods blocked".
- Doc criterion ("prediction, synthesis and measurement all validated by blind test") is the strongest criterion in my eight rows, and the 2026 corrections vindicate it: both flagship cases failed at the independence of the third step. I would add: novelty checked against disorder-aware databases, and characterisation by a party independent of the predictor.
- Routes: (1) disorder- and finite-temperature-aware generative models with synthesizability learned from negative data; (2) autonomous labs with human-audited or multi-technique characterisation; (3) property-first inverse design in narrow, well-characterised families where measurement is cheap (thin films, MOFs).
- Assessment: the "millions of new materials" framing has not survived contact with crystallographers. The useful, defensible result is that automated synthesis and stability screening work as accelerators; property-targeted design of a truly new, independently verified compound with the target property met is, as far as I could find, still undemonstrated.

### Gaps
- The Nature correction text and the Materials Horizons paper were not opened (publisher hosts); figures come from search summaries and should be re-checked before quoting.
- The MatterGen authors' response, if any, was not found.
- No 2025-2026 independently verified, property-targeted new compound was found; I did not search exhaustively by materials class.
- The "700 GNoME compounds synthesised" claim has no primary source.
