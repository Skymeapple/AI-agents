# Research portfolio review

_Generated 2026-09-18 by sciscout._

## Ranking

| # | Direction | Priority | Importance | Urgency | Confidence | TRL | P(market) | E[MOIC] |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Quantum error correction | **0.69** | 0.58 | 0.91 | 88% | 3 | 26% | 1.10x |
| 2 | Protein structure and design models | **0.69** | 0.59 | 0.86 | 88% | 5 | 24% | 5.02x |
| 3 | Machine learning climate emulators | **0.66** | 0.56 | 0.86 | 88% | 5 | 23% | 4.86x |
| 4 | Solid-state sodium batteries | **0.66** | 0.52 | 0.95 | 88% | 6 | 30% | 1.15x |
| 5 | CRISPR base and prime editing | **0.65** | 0.55 | 0.84 | 88% | 6 | 9% | 0.70x |
| 6 | Direct air carbon capture | **0.63** | 0.48 | 0.94 | 88% | 5 | 24% | 0.98x |
| 7 | Perovskite tandem photovoltaics | **0.63** | 0.49 | 0.91 | 88% | 5 | 25% | 1.02x |
| 8 | CAR-T for solid tumours | **0.61** | 0.48 | 0.87 | 88% | 7 | 10% | 0.76x |
| 9 | Neuromorphic photonic computing | **0.61** | 0.52 | 0.79 | 88% | 3 | 22% | 0.99x |
| 10 | Targeted protein degradation | **0.61** | 0.48 | 0.87 | 88% | 5 | 9% | 0.72x |
| 11 | Green hydrogen electrolysis catalysts | **0.61** | 0.47 | 0.88 | 88% | 3 | 22% | 0.94x |
| 12 | Topological qubits | **0.55** | 0.42 | 0.80 | 88% | 2 | 23% | 1.01x |
| 13 | Precision fermentation proteins | **0.54** | 0.42 | 0.78 | 88% | 5 | 29% | 4.60x |
| 14 | Gene-edited climate-resilient crops | **0.52** | 0.39 | 0.80 | 88% | 5 | 26% | 4.25x |
| 15 | Gut microbiome therapeutics | **0.50** | 0.39 | 0.75 | 88% | 5 | 9% | 0.70x |
| 16 | Ambient-pressure high-Tc superconductivity | **0.50** | 0.44 | 0.60 | 88% | 2 | 19% | 0.84x |

Priority combines importance and urgency geometrically, so a direction cannot rank highly on one axis alone. Confidence is the share of scoring inputs that were measured rather than assumed — read it alongside priority, because a confident 0.5 is a better basis for a decision than an unfounded 0.8.

## Quantum error correction

**Priority 0.69** (importance 0.58, urgency 0.91) | evidence confidence 88% | 84 works | 20 groups

Readiness: TRL 3 (Experimental proof of concept); 80% credible range 2-7, mean 4.4

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.48 | _measured_ — 75th-percentile normalised citation impact 2.14x expected across 84 works with citation data, against other tracks' works only; 84 compared within their own discipline and 0 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.48 | _measured_ — publication volume CAGR +22% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: computer science, physics, quantum physics |
| importance | evidence | 0.66 | _measured_ — mean publication-status weight 0.66 across 84 works, from 20 independent groups |
| importance | foundationality | 0.88 | _ASSUMED_ — 49 of 84 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 20 independent groups published in the last 12 months |
| urgency | acceleration | 0.76 | _measured_ — 25 works in the last 12 months vs historical mean 14.0/year (ratio 1.79) |
| urgency | industry_entry | 1.00 | _measured_ — 85% of works have at least one industry-affiliated author |

### Path to market

Sector: **Semiconductor devices and computing hardware**. Nominally **11.8 years** and **$752M** to market if every stage is survived, with cumulative technical success of **9.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Device demonstration | 1-4 | PERT(2, 4, 7) | PERT(2e+06, 1e+07, 4e+07) | Beta~(0.25, 0.40, 0.60) | _ASSUMED_ |
| Process integration and yield | 4-7 | PERT(2, 4, 8) | PERT(3e+07, 1.5e+08, 6e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| Qualification and ramp | 7-9 | PERT(1.5, 3, 6) | PERT(1e+08, 4e+08, 1.5e+09) | Beta~(0.45, 0.65, 0.85) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — Fab access or construction dominates cost and is largely fixed.
- _high_ **ecosystem** — A new device needs design tools, models and a supply chain before anyone can buy it.
- _medium_ **export_control** — Advanced-node and equipment export controls can foreclose entire markets.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$406M | -$117M | -$5M |
| Investor MOIC | 0.00x | 0.00x | 3.56x |
| Years to market _(successes)_ | 2.5 | 5.8 | 11.1 |
| Capital consumed _(successes)_ | $299M | $616M | $1.03B |
| Investor stake at exit _(successes)_ | 1.04% | 1.86% | 3.47% |

- Probability of reaching market: **25.6%**
- Expected investor multiple across all outcomes: **1.10x** (**4.27x** conditional on reaching market). Sampling error at this draw count: 1.08x to 1.12x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **92.8%**
- Starting readiness simulated per draw: TRL 1 11%, TRL 2 13%, TRL 3 15%, TRL 4 15%, TRL 5 13%, TRL 6 15%, TRL 7 11%, TRL 8 8%
- The TRL belief puts 1.5% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Device demonstration: 22.8%
- Process integration and yield: 37.5%
- Qualification and ramp: 14.0%
- reached market: 25.8%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.39 | +0.12 | _measured_ |
| Process integration and yield: cost (USD) | -0.23 | -0.11 | _ASSUMED_ |
| Qualification and ramp: cost (USD) | -0.19 | -0.53 | _ASSUMED_ |
| TAM (USD) | +0.15 | +0.50 | _ASSUMED_ |
| peak market share | +0.13 | +0.42 | _ASSUMED_ |
| exit revenue multiple | +0.07 | +0.19 | _ASSUMED_ |
| Device demonstration: cost (USD) | -0.05 | +0.02 | _ASSUMED_ |
| Device demonstration: P(success) | -0.04 | -0.01 | _ASSUMED_ |

**Where the spread comes from:** 48% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 52% is uncertainty about the inputs: 6.4% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **17.2% from assumptions**, and 28.8% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Protein structure and design models

**Priority 0.69** (importance 0.59, urgency 0.86) | evidence confidence 88% | 109 works | 24 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 1-6, mean 4.5

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.46 | _measured_ — 75th-percentile normalised citation impact 2.04x expected across 109 works with citation data, against other tracks' works only; 93 compared within their own discipline and 16 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.49 | _measured_ — publication volume CAGR +23% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: biochemistry, computer science, structural biology |
| importance | evidence | 0.66 | _measured_ — mean publication-status weight 0.66 across 109 works, from 24 independent groups |
| importance | foundationality | 1.00 | _ASSUMED_ — 88 of 109 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 24 independent groups published in the last 12 months |
| urgency | acceleration | 0.61 | _measured_ — 26 works in the last 12 months vs historical mean 18.2/year (ratio 1.43) |
| urgency | industry_entry | 1.00 | _measured_ — 90% of works have at least one industry-affiliated author |

### Path to market

Sector: **Software, algorithms and applied machine learning**. Nominally **2.8 years** and **$51M** to market if every stage is survived, with cumulative technical success of **27.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Productisation | 5-8 | PERT(0.5, 1.5, 3) | PERT(2e+06, 1e+07, 4e+07) | Beta~(0.35, 0.55, 0.75) | _ASSUMED_ |
| Scale and distribution | 8-9 | PERT(0.5, 1, 2.5) | PERT(5e+06, 2.5e+07, 1.2e+08) | Beta~(0.30, 0.50, 0.70) | _ASSUMED_ |

**Constraints**

- _high_ **competition** — Low technical barriers mean fast replication; advantage comes from data, distribution or switching costs rather than the result itself.
- _medium_ **talent** — Small teams with scarce skills; key-person risk is concentrated.
- _medium_ **compute_cost** — Training and serving costs can dominate unit economics and move with hardware markets.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$41M | -$8M | $306M |
| Investor MOIC | 0.00x | 0.00x | 16.77x |
| Years to market _(successes)_ | 1.2 | 2.9 | 4.7 |
| Capital consumed _(successes)_ | $24M | $48M | $80M |
| Investor stake at exit _(successes)_ | 7.94% | 10.30% | 12.53% |

- Probability of reaching market: **23.7%**
- Expected investor multiple across all outcomes: **5.02x** (**21.13x** conditional on reaching market). Sampling error at this draw count: 4.94x to 5.09x (90% interval); the top 1% of draws contribute 9% of it
- Probability the project destroys value: **77.0%**
- Starting readiness simulated per draw: TRL 1 10%, TRL 2 12%, TRL 3 14%, TRL 4 13%, TRL 5 19%, TRL 6 14%, TRL 7 10%, TRL 8 7%
- The TRL belief puts 2.3% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Research to working system: 20.0%
- Productisation: 33.1%
- Scale and distribution: 23.3%
- reached market: 23.6%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| Productisation: cost (USD) | -0.16 | -0.01 | _ASSUMED_ |
| Scale and distribution: P(success) | +0.08 | +0.03 | _ASSUMED_ |
| Scale and distribution: cost (USD) | -0.08 | -0.06 | _ASSUMED_ |
| Research to working system: cost (USD) | -0.07 | -0.01 | _ASSUMED_ |
| starting TRL | -0.06 | +0.13 | _measured_ |
| TAM (USD) | +0.05 | +0.70 | _ASSUMED_ |
| peak market share | +0.03 | +0.58 | _ASSUMED_ |
| Research to working system: P(success) | -0.02 | -0.02 | _ASSUMED_ |

**Where the spread comes from:** 77% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 23% is uncertainty about the inputs: 2.9% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **11.5% from assumptions**, and 8.2% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Machine learning climate emulators

**Priority 0.66** (importance 0.56, urgency 0.86) | evidence confidence 88% | 85 works | 22 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 1-6, mean 4.3

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.38 | _measured_ — 75th-percentile normalised citation impact 1.47x expected across 85 works with citation data, against other tracks' works only; 69 compared within their own discipline and 16 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.56 | _measured_ — publication volume CAGR +32% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: atmospheric science, computer science, environmental science |
| importance | evidence | 0.69 | _measured_ — mean publication-status weight 0.69 across 85 works, from 22 independent groups |
| importance | foundationality | 0.74 | _ASSUMED_ — 42 of 85 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 22 independent groups published in the last 12 months |
| urgency | acceleration | 0.60 | _measured_ — 20 works in the last 12 months vs historical mean 14.2/year (ratio 1.41) |
| urgency | industry_entry | 1.00 | _measured_ — 75% of works have at least one industry-affiliated author |

### Path to market

Sector: **Software, algorithms and applied machine learning**. Nominally **2.8 years** and **$51M** to market if every stage is survived, with cumulative technical success of **27.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Productisation | 5-8 | PERT(0.5, 1.5, 3) | PERT(2e+06, 1e+07, 4e+07) | Beta~(0.35, 0.55, 0.75) | _ASSUMED_ |
| Scale and distribution | 8-9 | PERT(0.5, 1, 2.5) | PERT(5e+06, 2.5e+07, 1.2e+08) | Beta~(0.30, 0.50, 0.70) | _ASSUMED_ |

**Constraints**

- _high_ **competition** — Low technical barriers mean fast replication; advantage comes from data, distribution or switching costs rather than the result itself.
- _medium_ **talent** — Small teams with scarce skills; key-person risk is concentrated.
- _medium_ **compute_cost** — Training and serving costs can dominate unit economics and move with hardware markets.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$40M | -$8M | $291M |
| Investor MOIC | 0.00x | 0.00x | 16.13x |
| Years to market _(successes)_ | 1.3 | 3.1 | 4.8 |
| Capital consumed _(successes)_ | $25M | $49M | $81M |
| Investor stake at exit _(successes)_ | 7.94% | 10.30% | 12.51% |

- Probability of reaching market: **23.0%**
- Expected investor multiple across all outcomes: **4.86x** (**21.12x** conditional on reaching market). Sampling error at this draw count: 4.79x to 4.93x (90% interval); the top 1% of draws contribute 9% of it
- Probability the project destroys value: **77.7%**
- Starting readiness simulated per draw: TRL 1 10%, TRL 2 15%, TRL 3 16%, TRL 4 13%, TRL 5 18%, TRL 6 13%, TRL 7 10%, TRL 8 6%
- The TRL belief puts 2.1% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Research to working system: 21.6%
- Productisation: 32.9%
- Scale and distribution: 22.7%
- reached market: 22.9%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| Productisation: cost (USD) | -0.16 | -0.01 | _ASSUMED_ |
| Scale and distribution: P(success) | +0.08 | +0.03 | _ASSUMED_ |
| Research to working system: cost (USD) | -0.08 | -0.01 | _ASSUMED_ |
| Scale and distribution: cost (USD) | -0.07 | -0.05 | _ASSUMED_ |
| starting TRL | -0.06 | +0.13 | _measured_ |
| TAM (USD) | +0.05 | +0.70 | _ASSUMED_ |
| peak market share | +0.03 | +0.58 | _ASSUMED_ |
| Research to working system: P(success) | -0.02 | -0.02 | _ASSUMED_ |

**Where the spread comes from:** 78% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 22% is uncertainty about the inputs: 2.7% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **11.0% from assumptions**, and 7.8% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Solid-state sodium batteries

**Priority 0.66** (importance 0.52, urgency 0.95) | evidence confidence 88% | 89 works | 22 groups

Readiness: TRL 6 (Demonstrated in relevant environment); 80% credible range 3-7, mean 5.3

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.40 | _measured_ — 75th-percentile normalised citation impact 1.62x expected across 89 works with citation data, against other tracks' works only; 88 compared within their own discipline and 1 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.66 | _measured_ — publication volume CAGR +47% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: chemistry, electrical engineering, materials science |
| importance | evidence | 0.68 | _measured_ — mean publication-status weight 0.68 across 89 works, from 22 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 89 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 22 independent groups published in the last 12 months |
| urgency | acceleration | 0.86 | _measured_ — 31 works in the last 12 months vs historical mean 14.8/year (ratio 2.09) |
| urgency | industry_entry | 1.00 | _measured_ — 85% of works have at least one industry-affiliated author |

### Path to market

Sector: **Energy generation, storage and industrial hardware**. Nominally **9.8 years** and **$790M** to market if every stage is survived, with cumulative technical success of **21.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Pilot and scale-up | 4-7 | PERT(3, 5, 10) | PERT(2e+07, 8e+07, 3e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| First commercial plant | 7-9 | PERT(2, 4, 8) | PERT(1e+08, 5e+08, 2e+09) | Beta~(0.40, 0.60, 0.80) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — First-of-a-kind plants are capital-intensive and rarely financeable on venture terms alone.
- _high_ **supply_chain** — Critical-mineral and specialised-equipment lead times can set the schedule regardless of technical readiness.
- _high_ **permitting** — Siting, grid interconnection and environmental permitting routinely add multi-year delays.
- _high_ **incumbent_cost** — Must beat an incumbent whose costs keep falling; the target moves during development.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$525M | -$91M | -$3M |
| Investor MOIC | 0.00x | 0.00x | 3.66x |
| Years to market _(successes)_ | 3.2 | 5.7 | 11.9 |
| Capital consumed _(successes)_ | $313M | $686M | $1.21B |
| Investor stake at exit _(successes)_ | 0.82% | 1.61% | 3.27% |

- Probability of reaching market: **30.0%**
- Expected investor multiple across all outcomes: **1.15x** (**3.84x** conditional on reaching market). Sampling error at this draw count: 1.13x to 1.17x (90% interval); the top 1% of draws contribute 11% of it
- Probability the project destroys value: **92.8%**
- Starting readiness simulated per draw: TRL 1 5%, TRL 2 5%, TRL 3 10%, TRL 4 9%, TRL 5 15%, TRL 6 28%, TRL 7 21%, TRL 8 7%
- The TRL belief puts 1.0% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Lab validation: 10.9%
- Pilot and scale-up: 39.4%
- First commercial plant: 19.9%
- reached market: 29.8%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.44 | -0.06 | _measured_ |
| First commercial plant: cost (USD) | -0.27 | -0.65 | _ASSUMED_ |
| Pilot and scale-up: cost (USD) | -0.19 | -0.06 | _ASSUMED_ |
| TAM (USD) | +0.17 | +0.49 | _ASSUMED_ |
| peak market share | +0.13 | +0.38 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.17 | _ASSUMED_ |
| Pilot and scale-up: P(success) | -0.04 | -0.02 | _ASSUMED_ |
| First commercial plant: P(success) | +0.04 | +0.01 | _ASSUMED_ |

**Where the spread comes from:** 40% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 60% is uncertainty about the inputs: 11.0% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **21.7% from assumptions**, and 27.2% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## CRISPR base and prime editing

**Priority 0.65** (importance 0.55, urgency 0.84) | evidence confidence 88% | 102 works | 26 groups

Readiness: TRL 6 (Demonstrated in relevant environment); 80% credible range 1-6, mean 4.9

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.71 | _measured_ — 75th-percentile normalised citation impact 4.42x expected across 102 works with citation data, against other tracks' works only; 87 compared within their own discipline and 15 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.42 | _measured_ — publication volume CAGR +15% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: genetics, medicine, molecular biology |
| importance | evidence | 0.71 | _measured_ — mean publication-status weight 0.71 across 102 works, from 26 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 102 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 26 independent groups published in the last 12 months |
| urgency | acceleration | 0.55 | _measured_ — 22 works in the last 12 months vs historical mean 17.0/year (ratio 1.29) |
| urgency | industry_entry | 1.00 | _measured_ — 91% of works have at least one industry-affiliated author |

### Path to market

Sector: **Therapeutics and biologics**. Nominally **8.1 years** and **$446M** to market if every stage is survived, with cumulative technical success of **8.4%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Phase I | 6-7 | PERT(1, 1.7, 3) | PERT(8e+06, 2.5e+07, 6e+07) | Beta~(0.45, 0.52, 0.60) | _sourced_ |
| Phase II | 7-8 | PERT(1.5, 2.5, 4.5) | PERT(2e+07, 6e+07, 1.5e+08) | Beta~(0.24, 0.29, 0.35) | _sourced_ |
| Phase III and filing | 8-9 | PERT(2, 3.5, 6) | PERT(1e+08, 3e+08, 8e+08) | Beta~(0.45, 0.55, 0.65) | _sourced_ |

**Constraints**

- _high_ **regulatory** — Approval is a hard gate with no partial credit; timelines are set by the agency, not by the programme.
- _high_ **capital** — Phase III spend is concentrated and non-recoverable if the readout misses.
- _high_ **reimbursement** — Approval does not imply payment; payer coverage decisions can gate revenue for years.
- _medium_ **ip** — Effective exclusivity is the patent term minus development time, so slow programmes earn less even when they succeed.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$117M | -$25M | -$4M |
| Investor MOIC | 0.00x | 0.00x | 0.00x |
| Years to market _(successes)_ | 3.2 | 6.8 | 10.9 |
| Capital consumed _(successes)_ | $243M | $398M | $603M |
| Investor stake at exit _(successes)_ | 1.86% | 3.40% | 6.63% |

- Probability of reaching market: **8.8%**
- Expected investor multiple across all outcomes: **0.70x** (**7.95x** conditional on reaching market). Sampling error at this draw count: 0.69x to 0.72x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **96.5%**
- Starting readiness simulated per draw: TRL 1 7%, TRL 2 8%, TRL 3 9%, TRL 4 13%, TRL 5 20%, TRL 6 26%, TRL 7 12%, TRL 8 5%
- The TRL belief puts 1.5% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Discovery and target validation: 9.3%
- Preclinical: 25.7%
- Phase I: 23.2%
- Phase II: 25.8%
- Phase III and filing: 7.4%
- reached market: 8.6%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.52 | +0.12 | _measured_ |
| Preclinical: cost (USD) | -0.10 | -0.02 | _ASSUMED_ |
| Phase I: cost (USD) | -0.08 | -0.03 | _sourced_ |
| peak market share | +0.07 | +0.49 | _ASSUMED_ |
| TAM (USD) | +0.06 | +0.64 | _ASSUMED_ |
| Phase II: cost (USD) | -0.06 | -0.03 | _sourced_ |
| Phase III and filing: cost (USD) | -0.05 | -0.40 | _sourced_ |
| Preclinical: P(success) | -0.05 | -0.03 | _ASSUMED_ |

**Where the spread comes from:** 71% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 29% is uncertainty about the inputs: 2.7% from not knowing the starting readiness level, 0.0% from measured inputs, 1.3% from sourced figures, **3.6% from assumptions**, and 20.9% from combinations of inputs that no single one accounts for.

23 of 24 simulation inputs are flagged as placeholders awaiting a real number.

## Direct air carbon capture

**Priority 0.63** (importance 0.48, urgency 0.94) | evidence confidence 88% | 68 works | 18 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 1-6, mean 4.5

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.42 | _measured_ — 75th-percentile normalised citation impact 1.71x expected across 68 works with citation data, against other tracks' works only; 68 compared within their own discipline and 0 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.51 | _measured_ — publication volume CAGR +27% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: chemical engineering, chemistry, environmental science |
| importance | evidence | 0.67 | _measured_ — mean publication-status weight 0.67 across 68 works, from 18 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 68 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 18 independent groups published in the last 12 months |
| urgency | acceleration | 0.84 | _measured_ — 23 works in the last 12 months vs historical mean 11.3/year (ratio 2.03) |
| urgency | industry_entry | 1.00 | _measured_ — 84% of works have at least one industry-affiliated author |

### Path to market

Sector: **Energy generation, storage and industrial hardware**. Nominally **9.8 years** and **$790M** to market if every stage is survived, with cumulative technical success of **21.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Pilot and scale-up | 4-7 | PERT(3, 5, 10) | PERT(2e+07, 8e+07, 3e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| First commercial plant | 7-9 | PERT(2, 4, 8) | PERT(1e+08, 5e+08, 2e+09) | Beta~(0.40, 0.60, 0.80) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — First-of-a-kind plants are capital-intensive and rarely financeable on venture terms alone.
- _high_ **supply_chain** — Critical-mineral and specialised-equipment lead times can set the schedule regardless of technical readiness.
- _high_ **permitting** — Siting, grid interconnection and environmental permitting routinely add multi-year delays.
- _high_ **incumbent_cost** — Must beat an incumbent whose costs keep falling; the target moves during development.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$432M | -$73M | -$3M |
| Investor MOIC | 0.00x | 0.00x | 3.04x |
| Years to market _(successes)_ | 3.4 | 8.1 | 13.1 |
| Capital consumed _(successes)_ | $330M | $703M | $1.22B |
| Investor stake at exit _(successes)_ | 0.87% | 1.70% | 3.47% |

- Probability of reaching market: **24.0%**
- Expected investor multiple across all outcomes: **0.98x** (**4.09x** conditional on reaching market). Sampling error at this draw count: 0.96x to 1.00x (90% interval); the top 1% of draws contribute 11% of it
- Probability the project destroys value: **94.6%**
- Starting readiness simulated per draw: TRL 1 7%, TRL 2 9%, TRL 3 17%, TRL 4 15%, TRL 5 20%, TRL 6 15%, TRL 7 12%, TRL 8 5%
- The TRL belief puts 1.6% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Lab validation: 18.0%
- Pilot and scale-up: 42.4%
- First commercial plant: 15.9%
- reached market: 23.8%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.48 | -0.10 | _measured_ |
| Pilot and scale-up: cost (USD) | -0.22 | -0.08 | _ASSUMED_ |
| First commercial plant: cost (USD) | -0.20 | -0.64 | _ASSUMED_ |
| TAM (USD) | +0.14 | +0.48 | _ASSUMED_ |
| peak market share | +0.11 | +0.37 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.19 | _ASSUMED_ |
| Pilot and scale-up: P(success) | -0.04 | -0.02 | _ASSUMED_ |
| Pilot and scale-up: duration (y) | +0.03 | +0.05 | _ASSUMED_ |

**Where the spread comes from:** 44% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 56% is uncertainty about the inputs: 13.5% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **16.3% from assumptions**, and 26.5% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Perovskite tandem photovoltaics

**Priority 0.63** (importance 0.49, urgency 0.91) | evidence confidence 88% | 88 works | 24 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 2-7, mean 4.7

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.48 | _measured_ — 75th-percentile normalised citation impact 2.15x expected across 88 works with citation data, against other tracks' works only; 88 compared within their own discipline and 0 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.51 | _measured_ — publication volume CAGR +27% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: chemistry, materials science, physics |
| importance | evidence | 0.64 | _measured_ — mean publication-status weight 0.64 across 88 works, from 24 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 88 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 24 independent groups published in the last 12 months |
| urgency | acceleration | 0.73 | _measured_ — 25 works in the last 12 months vs historical mean 14.7/year (ratio 1.70) |
| urgency | industry_entry | 1.00 | _measured_ — 80% of works have at least one industry-affiliated author |

### Path to market

Sector: **Energy generation, storage and industrial hardware**. Nominally **9.8 years** and **$790M** to market if every stage is survived, with cumulative technical success of **21.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Pilot and scale-up | 4-7 | PERT(3, 5, 10) | PERT(2e+07, 8e+07, 3e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| First commercial plant | 7-9 | PERT(2, 4, 8) | PERT(1e+08, 5e+08, 2e+09) | Beta~(0.40, 0.60, 0.80) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — First-of-a-kind plants are capital-intensive and rarely financeable on venture terms alone.
- _high_ **supply_chain** — Critical-mineral and specialised-equipment lead times can set the schedule regardless of technical readiness.
- _high_ **permitting** — Siting, grid interconnection and environmental permitting routinely add multi-year delays.
- _high_ **incumbent_cost** — Must beat an incumbent whose costs keep falling; the target moves during development.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$452M | -$77M | -$3M |
| Investor MOIC | 0.00x | 0.00x | 3.14x |
| Years to market _(successes)_ | 3.4 | 7.6 | 12.7 |
| Capital consumed _(successes)_ | $328M | $700M | $1.22B |
| Investor stake at exit _(successes)_ | 0.86% | 1.68% | 3.40% |

- Probability of reaching market: **25.3%**
- Expected investor multiple across all outcomes: **1.02x** (**4.01x** conditional on reaching market). Sampling error at this draw count: 1.00x to 1.03x (90% interval); the top 1% of draws contribute 11% of it
- Probability the project destroys value: **94.3%**
- Starting readiness simulated per draw: TRL 1 8%, TRL 2 10%, TRL 3 11%, TRL 4 11%, TRL 5 24%, TRL 6 18%, TRL 7 13%, TRL 8 5%
- The TRL belief puts 1.8% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Lab validation: 16.0%
- Pilot and scale-up: 42.3%
- First commercial plant: 16.8%
- reached market: 25.0%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.47 | -0.09 | _measured_ |
| Pilot and scale-up: cost (USD) | -0.22 | -0.07 | _ASSUMED_ |
| First commercial plant: cost (USD) | -0.21 | -0.64 | _ASSUMED_ |
| TAM (USD) | +0.15 | +0.48 | _ASSUMED_ |
| peak market share | +0.12 | +0.38 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.19 | _ASSUMED_ |
| Pilot and scale-up: P(success) | -0.04 | -0.02 | _ASSUMED_ |
| Pilot and scale-up: duration (y) | +0.04 | +0.05 | _ASSUMED_ |

**Where the spread comes from:** 43% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 57% is uncertainty about the inputs: 13.1% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **17.3% from assumptions**, and 26.5% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## CAR-T for solid tumours

**Priority 0.61** (importance 0.48, urgency 0.87) | evidence confidence 88% | 81 works | 24 groups

Readiness: TRL 7 (Prototype demonstrated in operational environment); 80% credible range 2-7, mean 4.9

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.53 | _measured_ — 75th-percentile normalised citation impact 2.60x expected across 81 works with citation data, against other tracks' works only; 72 compared within their own discipline and 9 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.35 | _measured_ — publication volume CAGR +5% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: immunology, medicine, oncology |
| importance | evidence | 0.70 | _measured_ — mean publication-status weight 0.70 across 81 works, from 24 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 81 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 24 independent groups published in the last 12 months |
| urgency | acceleration | 0.64 | _measured_ — 20 works in the last 12 months vs historical mean 13.5/year (ratio 1.48) |
| urgency | industry_entry | 1.00 | _measured_ — 89% of works have at least one industry-affiliated author |

### Path to market

Sector: **Therapeutics and biologics**. Nominally **6.3 years** and **$418M** to market if every stage is survived, with cumulative technical success of **16.0%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Phase II | 7-8 | PERT(1.5, 2.5, 4.5) | PERT(2e+07, 6e+07, 1.5e+08) | Beta~(0.24, 0.29, 0.35) | _sourced_ |
| Phase III and filing | 8-9 | PERT(2, 3.5, 6) | PERT(1e+08, 3e+08, 8e+08) | Beta~(0.45, 0.55, 0.65) | _sourced_ |

**Constraints**

- _high_ **regulatory** — Approval is a hard gate with no partial credit; timelines are set by the agency, not by the programme.
- _high_ **capital** — Phase III spend is concentrated and non-recoverable if the readout misses.
- _high_ **reimbursement** — Approval does not imply payment; payer coverage decisions can gate revenue for years.
- _medium_ **ip** — Effective exclusivity is the patent term minus development time, so slow programmes earn less even when they succeed.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$147M | -$27M | -$4M |
| Investor MOIC | 0.00x | 0.00x | 0.33x |
| Years to market _(successes)_ | 3.2 | 6.0 | 10.6 |
| Capital consumed _(successes)_ | $235M | $390M | $598M |
| Investor stake at exit _(successes)_ | 1.80% | 3.14% | 6.22% |

- Probability of reaching market: **10.3%**
- Expected investor multiple across all outcomes: **0.76x** (**7.42x** conditional on reaching market). Sampling error at this draw count: 0.75x to 0.78x (90% interval); the top 1% of draws contribute 13% of it
- Probability the project destroys value: **95.7%**
- Starting readiness simulated per draw: TRL 1 7%, TRL 2 9%, TRL 3 10%, TRL 4 12%, TRL 5 18%, TRL 6 18%, TRL 7 18%, TRL 8 7%
- The TRL belief puts 1.6% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Discovery and target validation: 10.5%
- Preclinical: 24.7%
- Phase I: 18.8%
- Phase II: 27.4%
- Phase III and filing: 8.6%
- reached market: 10.1%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.53 | +0.13 | _measured_ |
| Preclinical: cost (USD) | -0.09 | -0.02 | _ASSUMED_ |
| TAM (USD) | +0.08 | +0.65 | _ASSUMED_ |
| Phase II: cost (USD) | -0.08 | -0.04 | _sourced_ |
| peak market share | +0.07 | +0.49 | _ASSUMED_ |
| Phase III and filing: cost (USD) | -0.06 | -0.39 | _sourced_ |
| Phase I: cost (USD) | -0.06 | -0.03 | _sourced_ |
| Preclinical: P(success) | -0.05 | -0.03 | _ASSUMED_ |

**Where the spread comes from:** 69% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 31% is uncertainty about the inputs: 2.4% from not knowing the starting readiness level, 0.0% from measured inputs, 1.4% from sourced figures, **4.4% from assumptions**, and 22.4% from combinations of inputs that no single one accounts for.

23 of 24 simulation inputs are flagged as placeholders awaiting a real number.

## Neuromorphic photonic computing

**Priority 0.61** (importance 0.52, urgency 0.79) | evidence confidence 88% | 39 works | 16 groups

Readiness: TRL 3 (Experimental proof of concept); 80% credible range 1-6, mean 4.0

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.28 | _measured_ — 75th-percentile normalised citation impact 0.94x expected across 39 works with citation data, against other tracks' works only; 39 compared within their own discipline and 0 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.39 | _measured_ — publication volume CAGR +10% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: computer science, electrical engineering, physics |
| importance | evidence | 0.71 | _measured_ — mean publication-status weight 0.71 across 39 works, from 16 independent groups |
| importance | foundationality | 1.00 | _ASSUMED_ — 39 of 39 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.96 | _measured_ — 13 independent groups published in the last 12 months |
| urgency | acceleration | 0.44 | _measured_ — 7 works in the last 12 months vs historical mean 6.5/year (ratio 1.08) |
| urgency | industry_entry | 1.00 | _measured_ — 59% of works have at least one industry-affiliated author |

### Path to market

Sector: **Semiconductor devices and computing hardware**. Nominally **11.8 years** and **$752M** to market if every stage is survived, with cumulative technical success of **9.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Device demonstration | 1-4 | PERT(2, 4, 7) | PERT(2e+06, 1e+07, 4e+07) | Beta~(0.25, 0.40, 0.60) | _ASSUMED_ |
| Process integration and yield | 4-7 | PERT(2, 4, 8) | PERT(3e+07, 1.5e+08, 6e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| Qualification and ramp | 7-9 | PERT(1.5, 3, 6) | PERT(1e+08, 4e+08, 1.5e+09) | Beta~(0.45, 0.65, 0.85) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — Fab access or construction dominates cost and is largely fixed.
- _high_ **ecosystem** — A new device needs design tools, models and a supply chain before anyone can buy it.
- _medium_ **export_control** — Advanced-node and equipment export controls can foreclose entire markets.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$370M | -$100M | -$5M |
| Investor MOIC | 0.00x | 0.00x | 3.21x |
| Years to market _(successes)_ | 2.6 | 6.7 | 11.9 |
| Capital consumed _(successes)_ | $310M | $634M | $1.04B |
| Investor stake at exit _(successes)_ | 1.06% | 1.91% | 3.67% |

- Probability of reaching market: **22.3%**
- Expected investor multiple across all outcomes: **0.99x** (**4.42x** conditional on reaching market). Sampling error at this draw count: 0.97x to 1.00x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **94.0%**
- Starting readiness simulated per draw: TRL 1 11%, TRL 2 16%, TRL 3 21%, TRL 4 16%, TRL 5 11%, TRL 6 10%, TRL 7 8%, TRL 8 6%
- The TRL belief puts 1.7% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Device demonstration: 28.5%
- Process integration and yield: 36.9%
- Qualification and ramp: 12.1%
- reached market: 22.4%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.42 | +0.09 | _measured_ |
| Process integration and yield: cost (USD) | -0.22 | -0.14 | _ASSUMED_ |
| Qualification and ramp: cost (USD) | -0.15 | -0.51 | _ASSUMED_ |
| TAM (USD) | +0.14 | +0.50 | _ASSUMED_ |
| peak market share | +0.11 | +0.42 | _ASSUMED_ |
| Device demonstration: cost (USD) | -0.08 | +0.01 | _ASSUMED_ |
| Device demonstration: P(success) | -0.06 | -0.02 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.18 | _ASSUMED_ |

**Where the spread comes from:** 49% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 51% is uncertainty about the inputs: 8.0% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **14.7% from assumptions**, and 27.8% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Targeted protein degradation

**Priority 0.61** (importance 0.48, urgency 0.87) | evidence confidence 88% | 99 works | 28 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 3-7, mean 5.0

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.45 | _measured_ — 75th-percentile normalised citation impact 1.94x expected across 99 works with citation data, against other tracks' works only; 83 compared within their own discipline and 16 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.45 | _measured_ — publication volume CAGR +19% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: biochemistry, medicine, pharmacology |
| importance | evidence | 0.69 | _measured_ — mean publication-status weight 0.69 across 99 works, from 28 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 99 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 1.00 | _measured_ — 27 independent groups published in the last 12 months |
| urgency | acceleration | 0.62 | _measured_ — 24 works in the last 12 months vs historical mean 16.5/year (ratio 1.45) |
| urgency | industry_entry | 1.00 | _measured_ — 95% of works have at least one industry-affiliated author |

### Path to market

Sector: **Therapeutics and biologics**. Nominally **10.8 years** and **$458M** to market if every stage is survived, with cumulative technical success of **3.8%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Preclinical | 3-6 | PERT(1, 2.5, 5) | PERT(3e+06, 1e+07, 3e+07) | Beta~(0.30, 0.45, 0.65) | _ASSUMED_ |
| Phase I | 6-7 | PERT(1, 1.7, 3) | PERT(8e+06, 2.5e+07, 6e+07) | Beta~(0.45, 0.52, 0.60) | _sourced_ |
| Phase II | 7-8 | PERT(1.5, 2.5, 4.5) | PERT(2e+07, 6e+07, 1.5e+08) | Beta~(0.24, 0.29, 0.35) | _sourced_ |
| Phase III and filing | 8-9 | PERT(2, 3.5, 6) | PERT(1e+08, 3e+08, 8e+08) | Beta~(0.45, 0.55, 0.65) | _sourced_ |

**Constraints**

- _high_ **regulatory** — Approval is a hard gate with no partial credit; timelines are set by the agency, not by the programme.
- _high_ **capital** — Phase III spend is concentrated and non-recoverable if the readout misses.
- _high_ **reimbursement** — Approval does not imply payment; payer coverage decisions can gate revenue for years.
- _medium_ **ip** — Effective exclusivity is the patent term minus development time, so slow programmes earn less even when they succeed.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$126M | -$28M | -$5M |
| Investor MOIC | 0.00x | 0.00x | 0.00x |
| Years to market _(successes)_ | 3.4 | 6.6 | 10.8 |
| Capital consumed _(successes)_ | $249M | $400M | $609M |
| Investor stake at exit _(successes)_ | 1.87% | 3.35% | 6.50% |

- Probability of reaching market: **9.2%**
- Expected investor multiple across all outcomes: **0.72x** (**7.83x** conditional on reaching market). Sampling error at this draw count: 0.70x to 0.73x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **96.4%**
- Starting readiness simulated per draw: TRL 1 6%, TRL 2 6%, TRL 3 8%, TRL 4 14%, TRL 5 22%, TRL 6 21%, TRL 7 19%, TRL 8 5%
- The TRL belief puts 1.2% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Discovery and target validation: 7.6%
- Preclinical: 26.1%
- Phase I: 20.5%
- Phase II: 29.1%
- Phase III and filing: 7.7%
- reached market: 9.0%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.52 | +0.10 | _measured_ |
| Preclinical: cost (USD) | -0.10 | -0.02 | _ASSUMED_ |
| Phase II: cost (USD) | -0.08 | -0.04 | _sourced_ |
| Phase I: cost (USD) | -0.07 | -0.03 | _sourced_ |
| TAM (USD) | +0.07 | +0.65 | _ASSUMED_ |
| peak market share | +0.07 | +0.49 | _ASSUMED_ |
| Phase III and filing: cost (USD) | -0.06 | -0.39 | _sourced_ |
| Preclinical: P(success) | -0.05 | -0.03 | _ASSUMED_ |

**Where the spread comes from:** 73% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 27% is uncertainty about the inputs: 2.9% from not knowing the starting readiness level, 0.0% from measured inputs, 1.5% from sourced figures, **3.9% from assumptions**, and 18.9% from combinations of inputs that no single one accounts for.

23 of 24 simulation inputs are flagged as placeholders awaiting a real number.

## Green hydrogen electrolysis catalysts

**Priority 0.61** (importance 0.47, urgency 0.88) | evidence confidence 88% | 80 works | 20 groups

Readiness: TRL 3 (Experimental proof of concept); 80% credible range 1-6, mean 4.2

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.43 | _measured_ — 75th-percentile normalised citation impact 1.83x expected across 80 works with citation data, against other tracks' works only; 80 compared within their own discipline and 0 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.46 | _measured_ — publication volume CAGR +20% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: chemical engineering, chemistry, materials science |
| importance | evidence | 0.66 | _measured_ — mean publication-status weight 0.66 across 80 works, from 20 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 80 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 19 independent groups published in the last 12 months |
| urgency | acceleration | 0.68 | _measured_ — 21 works in the last 12 months vs historical mean 13.3/year (ratio 1.57) |
| urgency | industry_entry | 1.00 | _measured_ — 68% of works have at least one industry-affiliated author |

### Path to market

Sector: **Energy generation, storage and industrial hardware**. Nominally **14.2 years** and **$797M** to market if every stage is survived, with cumulative technical success of **9.7%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Lab validation | 1-4 | PERT(2, 4, 8) | PERT(1e+06, 5e+06, 2e+07) | Beta~(0.25, 0.45, 0.65) | _ASSUMED_ |
| Pilot and scale-up | 4-7 | PERT(3, 5, 10) | PERT(2e+07, 8e+07, 3e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| First commercial plant | 7-9 | PERT(2, 4, 8) | PERT(1e+08, 5e+08, 2e+09) | Beta~(0.40, 0.60, 0.80) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — First-of-a-kind plants are capital-intensive and rarely financeable on venture terms alone.
- _high_ **supply_chain** — Critical-mineral and specialised-equipment lead times can set the schedule regardless of technical readiness.
- _high_ **permitting** — Siting, grid interconnection and environmental permitting routinely add multi-year delays.
- _high_ **incumbent_cost** — Must beat an incumbent whose costs keep falling; the target moves during development.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$401M | -$64M | -$3M |
| Investor MOIC | 0.00x | 0.00x | 2.84x |
| Years to market _(successes)_ | 3.5 | 8.4 | 13.6 |
| Capital consumed _(successes)_ | $331M | $702M | $1.22B |
| Investor stake at exit _(successes)_ | 0.88% | 1.74% | 3.58% |

- Probability of reaching market: **22.3%**
- Expected investor multiple across all outcomes: **0.94x** (**4.20x** conditional on reaching market). Sampling error at this draw count: 0.92x to 0.96x (90% interval); the top 1% of draws contribute 11% of it
- Probability the project destroys value: **95.0%**
- Starting readiness simulated per draw: TRL 1 10%, TRL 2 11%, TRL 3 20%, TRL 4 19%, TRL 5 15%, TRL 6 11%, TRL 7 9%, TRL 8 6%
- The TRL belief puts 2.1% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Lab validation: 22.3%
- Pilot and scale-up: 40.9%
- First commercial plant: 14.8%
- reached market: 22.0%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.50 | -0.11 | _measured_ |
| Pilot and scale-up: cost (USD) | -0.20 | -0.08 | _ASSUMED_ |
| First commercial plant: cost (USD) | -0.17 | -0.63 | _ASSUMED_ |
| TAM (USD) | +0.13 | +0.48 | _ASSUMED_ |
| peak market share | +0.10 | +0.37 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.19 | _ASSUMED_ |
| Lab validation: cost (USD) | -0.05 | +0.01 | _ASSUMED_ |
| Pilot and scale-up: P(success) | -0.03 | -0.02 | _ASSUMED_ |

**Where the spread comes from:** 44% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 56% is uncertainty about the inputs: 14.3% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **14.6% from assumptions**, and 26.9% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Topological qubits

**Priority 0.55** (importance 0.42, urgency 0.80) | evidence confidence 88% | 36 works | 14 groups

Readiness: TRL 2 (Technology concept formulated); 80% credible range 1-6, mean 3.9

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.39 | _measured_ — 75th-percentile normalised citation impact 1.58x expected across 36 works with citation data, against other tracks' works only; 34 compared within their own discipline and 2 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.30 | _measured_ — publication volume CAGR -3% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: condensed matter physics, physics, quantum physics |
| importance | evidence | 0.68 | _measured_ — mean publication-status weight 0.68 across 36 works, from 14 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 36 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.96 | _measured_ — 13 independent groups published in the last 12 months |
| urgency | acceleration | 0.48 | _measured_ — 7 works in the last 12 months vs historical mean 6.0/year (ratio 1.17) |
| urgency | industry_entry | 1.00 | _measured_ — 83% of works have at least one industry-affiliated author |

### Path to market

Sector: **Semiconductor devices and computing hardware**. Nominally **11.8 years** and **$752M** to market if every stage is survived, with cumulative technical success of **9.5%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Device demonstration | 1-4 | PERT(2, 4, 7) | PERT(2e+06, 1e+07, 4e+07) | Beta~(0.25, 0.40, 0.60) | _ASSUMED_ |
| Process integration and yield | 4-7 | PERT(2, 4, 8) | PERT(3e+07, 1.5e+08, 6e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| Qualification and ramp | 7-9 | PERT(1.5, 3, 6) | PERT(1e+08, 4e+08, 1.5e+09) | Beta~(0.45, 0.65, 0.85) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — Fab access or construction dominates cost and is largely fixed.
- _high_ **ecosystem** — A new device needs design tools, models and a supply chain before anyone can buy it.
- _medium_ **export_control** — Advanced-node and equipment export controls can foreclose entire markets.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$375M | -$101M | -$5M |
| Investor MOIC | 0.00x | 0.00x | 3.27x |
| Years to market _(successes)_ | 2.6 | 6.5 | 11.8 |
| Capital consumed _(successes)_ | $307M | $629M | $1.04B |
| Investor stake at exit _(successes)_ | 1.06% | 1.90% | 3.64% |

- Probability of reaching market: **22.8%**
- Expected investor multiple across all outcomes: **1.01x** (**4.42x** conditional on reaching market). Sampling error at this draw count: 0.99x to 1.03x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **93.8%**
- Starting readiness simulated per draw: TRL 1 17%, TRL 2 19%, TRL 3 12%, TRL 4 11%, TRL 5 15%, TRL 6 11%, TRL 7 9%, TRL 8 6%
- The TRL belief puts 1.9% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Device demonstration: 28.1%
- Process integration and yield: 36.6%
- Qualification and ramp: 12.4%
- reached market: 22.9%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.41 | +0.10 | _measured_ |
| Process integration and yield: cost (USD) | -0.22 | -0.14 | _ASSUMED_ |
| Qualification and ramp: cost (USD) | -0.16 | -0.52 | _ASSUMED_ |
| TAM (USD) | +0.14 | +0.50 | _ASSUMED_ |
| peak market share | +0.11 | +0.42 | _ASSUMED_ |
| Device demonstration: cost (USD) | -0.08 | +0.01 | _ASSUMED_ |
| exit revenue multiple | +0.06 | +0.18 | _ASSUMED_ |
| Device demonstration: P(success) | -0.06 | -0.01 | _ASSUMED_ |

**Where the spread comes from:** 49% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 51% is uncertainty about the inputs: 7.7% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **15.0% from assumptions**, and 28.4% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Precision fermentation proteins

**Priority 0.54** (importance 0.42, urgency 0.78) | evidence confidence 88% | 61 works | 18 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 2-7, mean 5.0

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.28 | _measured_ — 75th-percentile normalised citation impact 0.94x expected across 61 works with citation data, against other tracks' works only; 43 compared within their own discipline and 18 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.41 | _measured_ — publication volume CAGR +14% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: biotechnology, chemical engineering, food science |
| importance | evidence | 0.68 | _measured_ — mean publication-status weight 0.68 across 61 works, from 18 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 61 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 17 independent groups published in the last 12 months |
| urgency | acceleration | 0.39 | _measured_ — 10 works in the last 12 months vs historical mean 10.2/year (ratio 0.98) |
| urgency | industry_entry | 1.00 | _measured_ — 90% of works have at least one industry-affiliated author |

### Path to market

Sector: **Agriculture, food and bio-production**. Nominally **8.1 years** and **$102M** to market if every stage is survived, with cumulative technical success of **24.8%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Field trials or pilot production | 4-7 | PERT(2, 4, 7) | PERT(5e+06, 2e+07, 7e+07) | Beta~(0.25, 0.45, 0.65) | _ASSUMED_ |
| Regulatory approval and market entry | 7-9 | PERT(1.5, 3.5, 8) | PERT(1e+07, 5e+07, 2.5e+08) | Beta~(0.35, 0.55, 0.75) | _ASSUMED_ |

**Constraints**

- _high_ **regulatory** — Novel food and gene-edited crop rules differ sharply by jurisdiction; approval in one market implies little about another.
- _high_ **seasonality** — Field validation is paced by growing seasons and cannot be accelerated with capital.
- _high_ **margin** — Competing against commodity agricultural inputs leaves little pricing headroom.
- _medium_ **consumer_acceptance** — Public acceptance of edited or fermented products can gate adoption independently of approval.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$59M | -$15M | $227M |
| Investor MOIC | 0.00x | 0.00x | 15.47x |
| Years to market _(successes)_ | 2.9 | 6.6 | 10.5 |
| Capital consumed _(successes)_ | $39M | $86M | $154M |
| Investor stake at exit _(successes)_ | 5.17% | 7.68% | 10.68% |

- Probability of reaching market: **28.7%**
- Expected investor multiple across all outcomes: **4.60x** (**16.04x** conditional on reaching market). Sampling error at this draw count: 4.53x to 4.67x (90% interval); the top 1% of draws contribute 10% of it
- Probability the project destroys value: **74.7%**
- Starting readiness simulated per draw: TRL 1 7%, TRL 2 7%, TRL 3 9%, TRL 4 8%, TRL 5 24%, TRL 6 22%, TRL 7 17%, TRL 8 6%
- The TRL belief puts 1.4% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Strain or trait development: 11.5%
- Field trials or pilot production: 36.2%
- Regulatory approval and market entry: 23.5%
- reached market: 28.7%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| Field trials or pilot production: cost (USD) | -0.19 | -0.05 | _ASSUMED_ |
| Regulatory approval and market entry: cost (USD) | -0.12 | -0.16 | _ASSUMED_ |
| TAM (USD) | +0.10 | +0.66 | _ASSUMED_ |
| Regulatory approval and market entry: P(success) | +0.10 | +0.01 | _ASSUMED_ |
| peak market share | +0.08 | +0.54 | _ASSUMED_ |
| starting TRL | -0.05 | +0.25 | _measured_ |
| exit revenue multiple | +0.05 | +0.22 | _ASSUMED_ |
| Strain or trait development: cost (USD) | -0.02 | +0.02 | _ASSUMED_ |

**Where the spread comes from:** 63% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 37% is uncertainty about the inputs: 6.7% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **13.4% from assumptions**, and 17.2% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Gene-edited climate-resilient crops

**Priority 0.52** (importance 0.39, urgency 0.80) | evidence confidence 88% | 59 works | 20 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 1-6, mean 4.6

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.21 | _measured_ — 75th-percentile normalised citation impact 0.64x expected across 59 works with citation data, against other tracks' works only; 40 compared within their own discipline and 19 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.39 | _measured_ — publication volume CAGR +10% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: agronomy, genetics, plant science |
| importance | evidence | 0.70 | _measured_ — mean publication-status weight 0.70 across 59 works, from 20 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 59 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 17 independent groups published in the last 12 months |
| urgency | acceleration | 0.46 | _measured_ — 11 works in the last 12 months vs historical mean 9.8/year (ratio 1.12) |
| urgency | industry_entry | 1.00 | _measured_ — 83% of works have at least one industry-affiliated author |

### Path to market

Sector: **Agriculture, food and bio-production**. Nominally **8.1 years** and **$102M** to market if every stage is survived, with cumulative technical success of **24.8%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Field trials or pilot production | 4-7 | PERT(2, 4, 7) | PERT(5e+06, 2e+07, 7e+07) | Beta~(0.25, 0.45, 0.65) | _ASSUMED_ |
| Regulatory approval and market entry | 7-9 | PERT(1.5, 3.5, 8) | PERT(1e+07, 5e+07, 2.5e+08) | Beta~(0.35, 0.55, 0.75) | _ASSUMED_ |

**Constraints**

- _high_ **regulatory** — Novel food and gene-edited crop rules differ sharply by jurisdiction; approval in one market implies little about another.
- _high_ **seasonality** — Field validation is paced by growing seasons and cannot be accelerated with capital.
- _high_ **margin** — Competing against commodity agricultural inputs leaves little pricing headroom.
- _medium_ **consumer_acceptance** — Public acceptance of edited or fermented products can gate adoption independently of approval.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$56M | -$14M | $195M |
| Investor MOIC | 0.00x | 0.00x | 14.45x |
| Years to market _(successes)_ | 3.0 | 7.0 | 11.1 |
| Capital consumed _(successes)_ | $41M | $88M | $156M |
| Investor stake at exit _(successes)_ | 5.20% | 7.71% | 10.73% |

- Probability of reaching market: **26.4%**
- Expected investor multiple across all outcomes: **4.25x** (**16.10x** conditional on reaching market). Sampling error at this draw count: 4.18x to 4.32x (90% interval); the top 1% of draws contribute 10% of it
- Probability the project destroys value: **76.8%**
- Starting readiness simulated per draw: TRL 1 7%, TRL 2 8%, TRL 3 17%, TRL 4 15%, TRL 5 18%, TRL 6 17%, TRL 7 13%, TRL 8 6%
- The TRL belief puts 1.5% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Strain or trait development: 15.9%
- Field trials or pilot production: 36.0%
- Regulatory approval and market entry: 21.6%
- reached market: 26.5%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| Field trials or pilot production: cost (USD) | -0.18 | -0.05 | _ASSUMED_ |
| Regulatory approval and market entry: cost (USD) | -0.11 | -0.16 | _ASSUMED_ |
| starting TRL | -0.09 | +0.25 | _measured_ |
| TAM (USD) | +0.09 | +0.66 | _ASSUMED_ |
| Regulatory approval and market entry: P(success) | +0.09 | +0.01 | _ASSUMED_ |
| peak market share | +0.07 | +0.54 | _ASSUMED_ |
| exit revenue multiple | +0.05 | +0.22 | _ASSUMED_ |
| Strain or trait development: cost (USD) | -0.03 | +0.02 | _ASSUMED_ |

**Where the spread comes from:** 63% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 37% is uncertainty about the inputs: 6.8% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **12.2% from assumptions**, and 17.5% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.

## Gut microbiome therapeutics

**Priority 0.50** (importance 0.39, urgency 0.75) | evidence confidence 88% | 62 works | 22 groups

Readiness: TRL 5 (Validated in relevant environment); 80% credible range 2-7, mean 4.7

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.28 | _measured_ — 75th-percentile normalised citation impact 0.96x expected across 62 works with citation data, against other tracks' works only; 57 compared within their own discipline and 5 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.27 | _measured_ — publication volume CAGR -9% fitted over 6 years |
| importance | breadth | 0.63 | _measured_ — 3 distinct disciplines represented: immunology, medicine, microbiology |
| importance | evidence | 0.70 | _measured_ — mean publication-status weight 0.70 across 62 works, from 22 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 62 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.99 | _measured_ — 17 independent groups published in the last 12 months |
| urgency | acceleration | 0.30 | _measured_ — 8 works in the last 12 months vs historical mean 10.3/year (ratio 0.77) |
| urgency | industry_entry | 1.00 | _measured_ — 84% of works have at least one industry-affiliated author |

### Path to market

Sector: **Therapeutics and biologics**. Nominally **10.8 years** and **$458M** to market if every stage is survived, with cumulative technical success of **3.8%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Preclinical | 3-6 | PERT(1, 2.5, 5) | PERT(3e+06, 1e+07, 3e+07) | Beta~(0.30, 0.45, 0.65) | _ASSUMED_ |
| Phase I | 6-7 | PERT(1, 1.7, 3) | PERT(8e+06, 2.5e+07, 6e+07) | Beta~(0.45, 0.52, 0.60) | _sourced_ |
| Phase II | 7-8 | PERT(1.5, 2.5, 4.5) | PERT(2e+07, 6e+07, 1.5e+08) | Beta~(0.24, 0.29, 0.35) | _sourced_ |
| Phase III and filing | 8-9 | PERT(2, 3.5, 6) | PERT(1e+08, 3e+08, 8e+08) | Beta~(0.45, 0.55, 0.65) | _sourced_ |

**Constraints**

- _high_ **regulatory** — Approval is a hard gate with no partial credit; timelines are set by the agency, not by the programme.
- _high_ **capital** — Phase III spend is concentrated and non-recoverable if the readout misses.
- _high_ **reimbursement** — Approval does not imply payment; payer coverage decisions can gate revenue for years.
- _medium_ **ip** — Effective exclusivity is the patent term minus development time, so slow programmes earn less even when they succeed.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$121M | -$23M | -$4M |
| Investor MOIC | 0.00x | 0.00x | 0.00x |
| Years to market _(successes)_ | 3.2 | 6.3 | 11.0 |
| Capital consumed _(successes)_ | $238M | $394M | $600M |
| Investor stake at exit _(successes)_ | 1.82% | 3.22% | 6.62% |

- Probability of reaching market: **9.1%**
- Expected investor multiple across all outcomes: **0.70x** (**7.69x** conditional on reaching market). Sampling error at this draw count: 0.68x to 0.71x (90% interval); the top 1% of draws contribute 13% of it
- Probability the project destroys value: **96.3%**
- Starting readiness simulated per draw: TRL 1 8%, TRL 2 10%, TRL 3 11%, TRL 4 14%, TRL 5 20%, TRL 6 16%, TRL 7 15%, TRL 8 6%
- The TRL belief puts 1.8% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Discovery and target validation: 11.8%
- Preclinical: 27.8%
- Phase I: 18.7%
- Phase II: 25.1%
- Phase III and filing: 7.6%
- reached market: 9.0%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.53 | +0.13 | _measured_ |
| Preclinical: cost (USD) | -0.12 | -0.02 | _ASSUMED_ |
| TAM (USD) | +0.07 | +0.65 | _ASSUMED_ |
| peak market share | +0.06 | +0.49 | _ASSUMED_ |
| Phase II: cost (USD) | -0.06 | -0.04 | _sourced_ |
| Phase III and filing: cost (USD) | -0.06 | -0.40 | _sourced_ |
| Phase I: cost (USD) | -0.05 | -0.03 | _sourced_ |
| Preclinical: P(success) | -0.05 | -0.02 | _ASSUMED_ |

**Where the spread comes from:** 70% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 30% is uncertainty about the inputs: 2.8% from not knowing the starting readiness level, 0.0% from measured inputs, 1.3% from sourced figures, **3.8% from assumptions**, and 22.2% from combinations of inputs that no single one accounts for.

23 of 24 simulation inputs are flagged as placeholders awaiting a real number.

## Ambient-pressure high-Tc superconductivity

**Priority 0.50** (importance 0.44, urgency 0.60) | evidence confidence 88% | 32 works | 12 groups

Readiness: TRL 2 (Technology concept formulated); 80% credible range 1-6, mean 3.5

### Why it scores this way

| Axis | Sub-score | Value | Basis |
| --- | --- | --- | --- |
| importance | impact | 0.52 | _measured_ — 75th-percentile normalised citation impact 2.47x expected across 32 works with citation data, against other tracks' works only; 31 compared within their own discipline and 1 against the whole corpus at that age, which does not correct for field |
| importance | momentum | 0.35 | _measured_ — publication volume CAGR +4% fitted over 6 years |
| importance | breadth | 0.49 | _measured_ — 2 distinct disciplines represented: condensed matter physics, materials science |
| importance | evidence | 0.63 | _measured_ — mean publication-status weight 0.63 across 32 works, from 12 independent groups |
| importance | foundationality | 0.00 | _ASSUMED_ — 0 of 32 works use platform/method/enabling language. This is a lexical proxy: properly, foundationality is how much downstream work builds on a result, which needs citation-graph data this corpus does not carry |
| urgency | competition | 0.92 | _measured_ — 10 independent groups published in the last 12 months |
| urgency | acceleration | 0.29 | _measured_ — 4 works in the last 12 months vs historical mean 5.3/year (ratio 0.75) |
| urgency | industry_entry | 0.44 | _measured_ — 22% of works have at least one industry-affiliated author |

### Path to market

Sector: **Energy generation, storage and industrial hardware**. Nominally **14.2 years** and **$797M** to market if every stage is survived, with cumulative technical success of **9.7%**.

| Stage | TRL | Duration (y) | Cost | P(success) | Basis |
| --- | --- | --- | --- | --- | --- |
| Lab validation | 1-4 | PERT(2, 4, 8) | PERT(1e+06, 5e+06, 2e+07) | Beta~(0.25, 0.45, 0.65) | _ASSUMED_ |
| Pilot and scale-up | 4-7 | PERT(3, 5, 10) | PERT(2e+07, 8e+07, 3e+08) | Beta~(0.20, 0.35, 0.55) | _ASSUMED_ |
| First commercial plant | 7-9 | PERT(2, 4, 8) | PERT(1e+08, 5e+08, 2e+09) | Beta~(0.40, 0.60, 0.80) | _ASSUMED_ |

**Constraints**

- _high_ **capital** — First-of-a-kind plants are capital-intensive and rarely financeable on venture terms alone.
- _high_ **supply_chain** — Critical-mineral and specialised-equipment lead times can set the schedule regardless of technical readiness.
- _high_ **permitting** — Siting, grid interconnection and environmental permitting routinely add multi-year delays.
- _high_ **incumbent_cost** — Must beat an incumbent whose costs keep falling; the target moves during development.

### Investment case

_20,000 Monte Carlo draws, seed 20260918._

| Measure | P10 | P50 | P90 |
| --- | --- | --- | --- |
| Project NPV | -$333M | -$48M | -$3M |
| Investor MOIC | 0.00x | 0.00x | 2.38x |
| Years to market _(successes)_ | 3.6 | 9.3 | 15.0 |
| Capital consumed _(successes)_ | $340M | $712M | $1.22B |
| Investor stake at exit _(successes)_ | 0.90% | 1.83% | 3.82% |

- Probability of reaching market: **19.0%**
- Expected investor multiple across all outcomes: **0.84x** (**4.44x** conditional on reaching market). Sampling error at this draw count: 0.83x to 0.86x (90% interval); the top 1% of draws contribute 12% of it
- Probability the project destroys value: **95.9%**
- Starting readiness simulated per draw: TRL 1 20%, TRL 2 24%, TRL 3 13%, TRL 4 12%, TRL 5 11%, TRL 6 8%, TRL 7 7%, TRL 8 4%
- The TRL belief puts 2.2% on levels with no development stage left. Those are left out and the rest renormalised: entry terms are an early-stage price, and a finished technology bought at that price is not the investment modelled here

**Where the programme dies**

- Lab validation: 31.4%
- Pilot and scale-up: 37.3%
- First commercial plant: 12.7%
- reached market: 18.6%

**What drives the outcome** (rank correlation with project NPV)

| Input | All draws | Conditional on success | Provenance |
| --- | --- | --- | --- |
| starting TRL | -0.48 | -0.15 | _measured_ |
| Pilot and scale-up: cost (USD) | -0.16 | -0.09 | _ASSUMED_ |
| First commercial plant: cost (USD) | -0.14 | -0.62 | _ASSUMED_ |
| TAM (USD) | +0.12 | +0.48 | _ASSUMED_ |
| Lab validation: cost (USD) | -0.10 | +0.01 | _ASSUMED_ |
| peak market share | +0.08 | +0.36 | _ASSUMED_ |
| exit revenue multiple | +0.05 | +0.20 | _ASSUMED_ |
| Lab validation: P(success) | -0.05 | +0.02 | _ASSUMED_ |

**Where the spread comes from:** 44% of the variance in project NPV is gate luck — which side of each gate the programme lands on — and would remain if every input were known exactly. The other 56% is uncertainty about the inputs: 16.9% from not knowing the starting readiness level, 0.0% from measured inputs, 0.0% from sourced figures, **11.9% from assumptions**, and 26.9% from combinations of inputs that no single one accounts for.

17 of 18 simulation inputs are flagged as placeholders awaiting a real number.
