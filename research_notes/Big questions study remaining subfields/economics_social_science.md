# Eight open big questions in economics and the social sciences (state as of 26 December 2026)

Scope: the macroeconomics, labour-and-technology, finance, development, political science, international relations, sociology and demography rows of the social-science table in "人类知识的大问题图谱". The economic-growth row was studied earlier (`research_notes/Seven big questions deep study/economic_growth.md`) and is reused, not redone.

Evidence tags: `[opened]` = page fetched in this session; `[summary]` = search-result summary only, page not opened; `[memory]` = background knowledge, source not opened (the DOI/URL is given from recall and was not checked). Statements under "Inferences" are my own.

Network note: `www.gu.se` (V-Dem press release) failed to resolve; I did not retry it or sibling hosts. Opened pages are from en.wikipedia.org and arxiv.org; everything else is search-summary level. Wikipedia pages were sometimes internally inconsistent; those cases are flagged.

Doc claims checked for these rows: the only dated 2026 claims attached to this table are (a) the ILO review's "task-level gains typically 10–70%, no clear aggregate growth in official statistics" and (b) "OECD in December also judged macro evidence limited and inconclusive". Both were confirmed at search-summary level in the earlier economic-growth notes (section 4), with the correction that the ILO source is the brief "The Aggregation Paradox of AI" and the OECD source is *Economic Outlook 2026/2*. I did not re-verify them and found nothing contradicting them.

---

## 1. Macroeconomics — what causes recessions, and can they be identified in advance?

### Takeaway
The 2022–2026 period was a near-clean test of the standard early-warning toolkit and it failed in the false-positive direction: the longest yield-curve inversion on record, a Sahm-rule trigger in 2024 and a consensus recession forecast for 2023 were followed by no US recession through at least November 2026. The doc's diagnosis (the object reacts to the forecast) is partly right but understates a plain small-sample problem.

### Cited Findings

**What is asked.** Whether recessions have a common, identifiable cause (demand shocks, financial fragility, policy error, supply shocks) and whether any signal predicts them out of sample. An answer would decide whether stabilisation policy can be pre-emptive or only reactive.

**Why prediction is structurally hard**
- Lucas (1976): reduced-form relationships estimated under one policy regime shift when policy changes, so a statistical regularity used for policy can destroy itself. `[memory]` — [Lucas 1976, Carnegie-Rochester](https://doi.org/10.1016/S0167-2231(76)80003-6)
- Forecasters' record: An, Jalles and Loungani (IMF WP, 2018) find forecasters revise slowly and, in recession years, not fast enough to avoid large errors. `[summary]` — [IMF WP 18/39](https://www.imf.org/en/publications/wp/issues/2018/03/05/how-well-do-economists-forecast-recessions-45672). My recollection that the paper counts only a handful of 153 recessions as forecast a year ahead could **not** be confirmed by the search; treat it as unverified.
- The opposite error in 2023: in October 2022 Bloomberg Economics put the probability of a US recession within 12 months at 100%; a December 2022 NABE poll had 58% of economists seeing a better-than-even chance of a 2023 recession; none occurred. `[summary]` — [Fortune, 24 Jul 2023](https://fortune.com/2023/07/24/economists-mostly-wrong-recession-polls-studies-show/); [Axios, 22 Dec 2023](https://www.axios.com/2023/12/22/2023-economy-predictions-wrong-recession)

**Yield curve**
- The Treasury curve inverted in July 2022 and turned positive in early September 2024, described as the longest and deepest inversion in history; no recession materialised. Proponents had claimed inversion leads recessions by 7 to 24 months. `[opened]` — [Wikipedia, Inverted yield curve](https://en.wikipedia.org/wiki/Inverted_yield_curve)
- The same page reports the suspicion (2023) that widespread awareness of the signal may itself have reduced its predictive value, and that a majority of surveyed bond strategists no longer considered inversion reliable. `[opened]` — [same page](https://en.wikipedia.org/wiki/Inverted_yield_curve)

**Sahm rule**
- Definition: signal when the 3-month average unemployment rate is 0.50 points or more above its low of the prior 12 months. It was designed to identify a recession already under way (and to trigger automatic stimulus), not to forecast. `[opened]` — [Wikipedia, Sahm rule](https://en.wikipedia.org/wiki/Sahm_rule)
- It triggered in August 2024 (unemployment 4.3%, Sahm value 0.57 per the page's table) with no recession recorded. Sahm herself: "an empirical regularity… not a law of nature"; she attributed the 2024 reading to labour-supply shifts (immigration, post-pandemic re-entry). `[opened]` for the trigger and quote — [Wikipedia](https://en.wikipedia.org/wiki/Sahm_rule); `[summary]` for the labour-supply explanation — [Fortune, 29 Jul 2024](https://fortune.com/2024/07/29/sahm-rule-recession-unemployment/)
- Refinements: Michaillat and Saez (Oxford Bulletin, 2025) add the vacancy rate and claim detection about 1.4 months after recession start, back to 1930. `[opened]` — [Wikipedia, Sahm rule](https://en.wikipedia.org/wiki/Sahm_rule)
- 2025–2026 path: unemployment rose to 4.6% in November 2025 (from 4.2% a year earlier), prompting warnings the rule was "inching closer" to another trigger. `[summary]` — [Fortune, 19 Dec 2025](https://fortune.com/2025/12/19/sneaking-unemployment-rate-sahm-rule-recession-indicator-trigger/). By November 2026 the real-time Sahm indicator read −0.03 (FRED, updated 4 Dec 2026). `[summary]` — [FRED SAHMREALTIME](https://fred.stlouisfed.org/series/sahmrealtime)
- November 2026 jobs report (released 4 Dec 2026): payrolls −6,000 against expectations of about +82,000 to +90,000; unemployment 4.0% (from 4.1%), the fall partly reflecting 178,000 people leaving the labour force. `[summary]` — [ITV/AP, 3–4 Dec 2026](https://www.itv.com/news/2026-12-03/us-reports-a-surprise-job-loss-for-november-and-weak-wage-growth); [stockanalysis.com](https://stockanalysis.com/news/us-jobs-report-november-2026/)
- No NBER recession call for 2025 or 2026 appeared in any result. `[summary]` — [EconoTimes, gauges as of 9 Nov 2026](https://econotimes.com/Four-US-recession-gauges-stay-below-alarm-levels-as-of-Nov-9-1774098)

**Post-pandemic inflation debate (the "what causes cycles" half)**
- Bernanke and Blanchard (AEJ: Macro, 2025): the 2021–22 surge began mainly with relative-price/supply shocks, with labour-market tightness mattering later. `[summary]` — [AEJ: Macro](https://www.aeaweb.org/doi/10.1257/mac.20230195)
- Fed-staff review (Hajdini, Shapiro, Smith, Villar, 2025): even with nonlinear Phillips curves, labour tightness explains only part of the 2021–22 rise; disinflation credited to anchored long-run expectations plus easing imbalances. `[summary]` — [FEDS 2025-070](https://www.federalreserve.gov/econres/feds/files/2025070pap.pdf)
- Opposing view: Giannone and Primiceri (Brookings/NBER draft, 2026) argue unexpectedly strong demand was the dominant driver in both the US and the euro area. `[summary]` — [Brookings draft](https://www.brookings.edu/wp-content/uploads/2026/09/5_GiannonePrimicer.pdf)
- Benigno and Eggertsson's nonlinear Phillips curve (steep when vacancies exceed unemployed) is the main account of why inflation could fall without a recession. `[memory]` — [NBER w31197](https://www.nber.org/papers/w31197)

### Inferences
- **Bottleneck classification.** The doc says "policy changes the predicted object" (class 5). That fits the yield curve (a signal everyone watches, set partly by the central bank being forecast). But the binding constraint looks like class 3 as well: the US has had about a dozen post-war recessions with heterogeneous triggers (oil, Volcker disinflation, a financial crisis, a pandemic), so every indicator is fitted on roughly ten events. The 2022–24 failures are what overfitting to ten events looks like, independent of reflexivity.
- **The doc's answer criterion** ("out-of-sample forecasts that beat a simple benchmark") is the right kind of test but has a logical hole: a publicly credible warning of an avoidable recession triggers the policy that prevents it, so success is unobservable. A sharper criterion separates (a) nowcasting (is a recession under way? — Sahm-type rules, where the record is decent) from (b) conditional forecasting (what happens to output if policy does X?), which is testable on pre-registered policy counterfactuals.
- **Most promising routes:** (1) pre-registered, real-time probabilistic forecasts scored against naive base rates (the 2023 miss is only informative because forecasts were on record); (2) cross-country pooling to escape n≈12; (3) explaining why the 2021–24 disinflation was nearly costless, since competing answers (supply reversal vs nonlinear Phillips curve vs demand) make different predictions for the next tightening.
- **Candid assessment.** The field is further from a predictive theory of recessions than it appeared in 2019; its best-known indicators have now failed publicly. The inflation episode did produce real learning, but the demand-versus-supply attribution was still contested in 2026 drafts, six years after the shock.

### Gaps
- Whether the Sahm rule formally re-triggered in late 2025 (unemployment peaked near 4.6%) was not established; I have only the November 2025 and November 2026 readings.
- No primary BLS/NBER page was opened; US 2026 figures are from news summaries.
- No systematic 2025–2026 scoring of recession-probability models (NY Fed yield-curve model, ML nowcasts) against outcomes was found.
- The April 2025 tariff shock and the recession probabilities issued around it were not researched.

---

## 2. Labour and technology — when do task-level AI gains become aggregate growth?

### Takeaway
As of late 2026 the aggregate evidence is still inconclusive (see the earlier growth notes), and the sharpest new evidence is distributional rather than aggregate: payroll data show a growing employment shortfall for 22–25-year-olds in AI-exposed occupations, which the authors themselves call descriptive, and which other 2026 studies attribute partly or wholly to remote work, interest rates or education mix.

### Cited Findings

**What is asked.** How long, and through what channel, experimentally measured task speed-ups turn into measured productivity, wages and employment. The answer fixes how seriously to take growth forecasts that span roughly 0.1 to 3.4 points a year.

**Aggregate picture (reused from the earlier notes; not re-verified)**
- ILO: task-level gains "typically 10–70 per cent", no clear AI-driven growth at sector or macro level; OECD *Economic Outlook 2026/2*: little macro evidence so far; US labour productivity 2.3% in 2025 while utilisation-adjusted TFP grew 0.07% over the four quarters to Q1 2026; Humlum and Vestergaard: about 3% time savings, precise zeros on earnings and hours; Brynjolfsson–Rock–Syverson J-curve as the standard account of the lag. `[summary]`/`[memory]` as tagged there — [economic_growth.md, section 4, local file]; original sources e.g. [NBER w33777](https://www.nber.org/papers/w33777), [FRBSF EL 2026-06](https://www.frbsf.org/research-and-insights/publications/economic-letter/2026/02/ai-moment-possibilities-productivity-policy/)

**"Canaries in the Coal Mine" and its critics**
- Brynjolfsson, Chandar and Chen revised the paper on 12 August 2026 using ADP payroll data through June 2026: employment of workers aged 22–25 in highly AI-exposed occupations is 19% below where it would be had it tracked less-exposed peers, up from 15% at the July 2025 data vintage. `[summary]` — [Stanford Digital Economy Lab, 12 Aug 2026](https://digitaleconomy.stanford.edu/news/canariesaug26/); [paper PDF](https://digitaleconomy.stanford.edu/app/uploads/2026/08/Canaries_August2026.pdf). (My memory of the original August 2025 paper is a 13% relative decline; the 15% figure is the revision's restatement — discrepancy not resolved.)
- The authors report no economy-wide displacement; adjustment runs mainly through reduced hiring of the young rather than separations; the pattern survives excluding tech firms and computer occupations and controlling for interest-rate exposure and remote work. They also concede it attenuates when controlling for education, that some divergence predates generative AI, and (February 2026 note) that causality cannot be established from this design. `[summary]` — [Stanford DEL, Feb 2026 note](https://digitaleconomy.stanford.edu/news/canaries-interest-rates-and-timinga-more-on-recent-drivers-of-employment-changes-for-young-workers); [publication page](https://digitaleconomy.stanford.edu/publication/canaries-in-the-coal-mine-six-facts-about-the-recent-employment-effects-of-artificial-intelligence/)
- Counter-evidence listed in Stanford's own research note: the Budget Lab at Yale (2026) finds little relationship between AI exposure and labour-market outcomes; other work says the patterns can be explained by remote-work exposure; Johnston and Makridis (2026) find exposure associated with sector-level employment increases. `[summary]` — [Stanford AI Economic Indicators note, Jun 2026](https://digitaleconomy.stanford.edu/app/uploads/2026/06/AIEI_RN01_Jun26.pdf)
- Fairlie and Wu (NBER w35796, 2026): no statistically significant rise in recent-graduate unemployment in summer 2026 relative to older graduates or non-graduates; some sign that effects line up with remote-workable occupations. `[summary]` — [NBER w35796](https://www.nber.org/papers/w35796)

**2026 labour-market data**
- New York Fed: unemployment of recent graduates (22–27, bachelor's or higher) was 5.7% as of June 2026, above the overall rate; a NY Fed analysis finds employers less likely to hire recent graduates into remote-capable roles. Firms with the largest AI investments reportedly grew entry-level headcount 12% in the two years after adoption. `[summary]` — [NPR, 18 Aug 2026](https://www.npr.org/2026/08/18/nx-s1-5910677/recent-college-graduates-employment-job-artificial-intelligence)
- Overall US unemployment was 4.0% in November 2026 with payrolls −6,000. `[summary]` — [ITV/AP](https://www.itv.com/news/2026-12-03/us-reports-a-surprise-job-loss-for-november-and-weak-wage-growth)

### Inferences
- **Bottleneck classification.** The doc's "diffusion lag, output hard to measure" is accurate; in the five-class scheme it is mostly class 3 (one unrepeatable diffusion episode, no control economy) plus a measurement problem that is closer to class 2 (what counts as output when quality changes and intangibles are unmeasured). It is not class 1: the adjudicating data are cheap, they simply have not accumulated.
- **The doc's answer criterion** ("aggregate productivity change net of other factors") is correct and is exactly where the 2025–26 US data are ambiguous: strong labour productivity with flat TFP is what a data-centre capital-deepening boom produces without any AI efficiency gain.
- **The Canaries result is the first candidate signal, not yet a finding.** A 19% gap that keeps widening is hard to wave away, but exposure indices correlate with remote-workability, rate-sensitivity and the post-2021 tech hiring cycle. A falsifiable version: if AI is the cause, the gap should appear in countries with similar AI adoption but different interest-rate and remote-work histories, and should track firm-level adoption rather than occupation-level exposure.
- **Most promising routes:** (1) firm-level adoption data linked to payroll and output (staggered adoption designs); (2) cross-country replication of the young-worker gap in administrative data; (3) statistical agencies measuring AI-related intangibles so the J-curve can be tested rather than assumed.
- **Candid assessment.** Nobody can yet date the pass-through from tasks to aggregates, and the honest range for "when" still includes "already started" and "not this decade". The young-worker evidence shifted the debate in 2025–26 more than any productivity statistic did, but it is correlational and contested.

### Gaps
- The Yale Budget Lab and LSE (May 2026) studies were seen only as citations in other pages; their numbers were not retrieved.
- No non-US administrative replication of the Canaries pattern was found.
- The Q3 2026 US productivity figure remained unresolved in the earlier notes (possible confusion with Q3 2025).

---

## 3. Finance — why are asset prices more volatile than fundamentals?

### Takeaway
The fact (prices move far more than subsequent dividends justify) has been secure since 1981; the dispute is over the interpretation — time-varying rational risk premia, extrapolative beliefs, or inelastic demand — and the three are hard to separate because required returns are unobserved. Survey expectations and holdings data are the two evidence streams that broke the stalemate somewhat, and both cut against the pure rational-discount-rate story.

### Cited Findings

**What is asked.** Whether price variation reflects changing compensation for risk, mistaken beliefs, or the price impact of flows. The answer determines whether markets allocate capital well, whether bubbles can be identified, and whether central-bank and index-fund flows move prices permanently.

**The core fact and the three accounts**
- Shiller (1981): stock prices are far too volatile to be explained by subsequent changes in dividends under a constant discount rate. `[memory]` — [NBER w0456](https://www.nber.org/papers/w0456)
- Cochrane (2011): essentially all variation in price-dividend ratios corresponds to variation in expected returns (discount rates), not expected dividend growth — which relabels the puzzle as "why do discount rates vary so much?". `[memory]` — [Cochrane, J. Finance 2011](https://doi.org/10.1111/j.1540-6261.2011.01671.x)
- Survey evidence against the rational reading: Greenwood and Shleifer (2014) show investors' surveyed expected returns are high when prices are high and are negatively correlated with model-implied expected returns. `[memory]` — [RFS 2014](https://doi.org/10.1093/rfs/hht082)
- Bordalo, Gennaioli, La Porta and Shleifer (JPE 2024) argue overreaction in long-term earnings-growth expectations accounts for the main stock-market puzzles without time-varying required returns. `[summary]` — [JPE](https://www.journals.uchicago.edu/doi/10.1086/727713)
- Inelastic markets: Gabaix and Koijen estimate that $1 flowing into equities raises aggregate market value by about $5 (multiplier M≈5; a 2026 summary gives a 3–8 range across specifications), versus roughly zero in standard models; they stress it "remains a hypothesis" resting on a new method (granular instrumental variables). `[summary]` — [NBER w28967](https://www.nber.org/system/files/working_papers/w28967/w28967.pdf)
- Bouchaud (2021/22) derives a multiplier of order one from order-book "latent liquidity" theory, argues it is compatible with Gabaix–Koijen, that most volatility comes from trading itself, and that the result should hold in all asset classes. `[opened]` — [arXiv:2108.00242](https://arxiv.org/abs/2108.00242)

**2025–2026 developments**
- A Becker Friedman Institute working paper (Feb 2026) on subjective capital-gains expectations reports a model that reproduces both stock-price volatility and the positive correlation between the price-dividend ratio and surveyed expected returns. `[summary]` — [BFI, "Stock price booms and expected capital gains"](https://bfi.uchicago.edu/working-paper/stock-price-booms-and-expected-capital-gains/)
- A BFI handbook-style chapter concludes that variation in subjective expectations of cash flows and price levels appears to account for much of aggregate stock-market volatility. `[summary]` — [BFI, "Expectations data in asset pricing"](https://bfi.uchicago.edu/working-paper/expectations-data-in-asset-pricing/)
- Bastianello (NBER conference paper, July 2026): learning from prices makes submitted demand curves more inelastic — a belief-based micro-foundation for inelastic markets, i.e. the second and third accounts may be one mechanism. `[summary]` — [NBER conference paper](https://conference.nber.org/conf_papers/f246503.pdf)
- NBER w35708 compares surveyed crash beliefs with option-implied crash probabilities and finds surveys overweight pessimists relative to the market. `[summary]` — [NBER w35708](https://www.nber.org/system/files/working_papers/w35708/w35708.pdf)

**Factor zoo (the cross-sectional cousin)**
- Hou, Xue and Zhang (2020) report a 35% replication rate for published anomalies; Jensen, Kelly and Pedersen (J. Finance 2023), using 153 factors in 93 countries and a Bayesian multiple-testing model, put it at 82.4%, with above-75% rates in 10 of 13 themes; the gap is mostly methodological (value-weight capping, treatment of multiple testing). `[summary]` — [Jensen, Kelly, Pedersen](https://research-api.cbs.dk/ws/portalfiles/portal/95651880/theis_ingerslev_jensen_et_al_is_there_a_replication_crisis_in_finance_publishersversion.pdf); [NBER w28432](https://nber.org/system/files/working_papers/w28432/w28432.pdf)
- McLean and Pontiff (2016): anomaly returns fall substantially after publication, consistent with both data-mining and arbitrage. `[memory]` — [J. Finance 2016](https://doi.org/10.1111/jofi.12365)

### Inferences
- **Bottleneck classification.** The doc says "risk appetite cannot be observed directly". That is the joint-hypothesis problem: any test of efficiency is also a test of a model of required returns. In the five classes it is nearest class 4 (the standard tool — return predictability regressions — provably cannot discriminate) with a class 5 element (published anomalies decay once traded on). The doc's wording is fine; I would not call it class 2.
- **The doc's answer criterion** ("a model that explains volatility and returns together") is too weak. Habit, long-run-risk and rare-disaster models already do that in sample with a free preference parameter. The discriminating criterion is a model that jointly matches prices, surveyed expectations, and quantities (who traded what with whom) — data the rational models were not built to fit.
- **Most promising routes:** (1) demand-system asset pricing on holdings data with cleaner instruments than GIV (index reconstitutions, mandated flows, central-bank purchases); (2) experimental manipulation of beliefs (information RCTs with investors) to test whether beliefs move portfolios enough; (3) pre-registered out-of-sample factor tests.
- **Candid assessment.** This is the most data-rich of the eight questions, and the centre of gravity has moved from "discount rates" toward "beliefs plus inelastic demand" over fifteen years. But the headline multiplier of 5 rests on one identification strategy that I could not find independently re-estimated in 2025–26, so the shift is not yet a settlement.

### Gaps
- No 2025–2026 empirical critique or re-estimation of the Gabaix–Koijen multiplier was found; I cannot say whether one exists.
- Publication status of the 2026 BFI and NBER-conference papers was not checked.
- Chen and Zimmermann's replication rate was not retrieved.

---

## 4. Development economics — which anti-poverty programmes still work at scale?

### Takeaway
The general-equilibrium worry has been tested directly at least once at regional scale and came out favourable to cash (a local multiplier around 2.5, little inflation, and in 2025 a roughly halved infant mortality rate that then reverted once transfers stopped). The harder failure mode is implementation: programmes that work under NGO delivery often lose effect under government delivery, and 2025's aid cuts removed much of the financing that scale-up assumed.

### Cited Findings

**What is asked.** Whether effects measured in village-scale RCTs survive when prices, wages, politics and state capacity respond. The answer decides how much of two decades of RCT evidence is policy-relevant.

**General-equilibrium evidence on cash**
- Egger, Haushofer, Miguel, Niehaus and Walker randomised about US$1,000 one-time transfers to over 10,500 households across 653 Kenyan villages (design figures `[summary]` from [NBER w34152](https://www.nber.org/papers/w34152); the shock was roughly 15% of local GDP, `[memory]`); the 2019 working-paper figure is US$2.60 of local economic activity per dollar transferred. `[opened]` for the 2.60 figure — [Wikipedia, GiveDirectly](https://en.wikipedia.org/wiki/GiveDirectly); the published Econometrica (2022) multiplier is 2.5 with minimal price inflation and gains for non-recipients `[memory]` — [Egger et al. 2022](https://doi.org/10.3982/ECTA17945)
- Walker, Shankar, Miguel, Egger and Killeen (NBER w34152, Aug 2025, revised Jan 2026), using a census of over 100,000 births in the same experiment: 48% fewer infant deaths before age one and 45% fewer deaths before age five (accounting for spillovers; p<0.01 after multiple-testing adjustment); hospital deliveries up 45%; effects concentrate when cash arrives within about three months of birth; mortality "largely revert[s] to pre-program levels after cash transfers end". Not peer-reviewed. `[summary]` — [NBER w34152](https://www.nber.org/papers/w34152)
- GiveDirectly's research page (June 2026): early results show recipient household spending about 12% above comparable non-recipients up to seven years later; a 10-year Kenya follow-up is forthcoming. `[summary]` — [GiveDirectly long-term cash research](https://www.givedirectly.org/long-term-cash-research)
- Kenya UBI experiment (launched Nov 2017, planned 12 years; 40 long-term villages, 80 two-year, 80 lump-sum, 100 control): the 2023 interim paper found lump sums had similar or larger economic impacts than monthly flows. `[opened]` for design — [Wikipedia, GiveDirectly](https://en.wikipedia.org/wiki/GiveDirectly); `[summary]` for result — [NPR, 7 Dec 2023](https://www.npr.org/sections/goatsandsoda/2023/12/07/1217478771/its-one-of-the-biggest-experiments-in-fighting-global-poverty-now-the-results-ar)

**Graduation programmes**
- Banerjee et al. (Science 2015): a multifaceted "graduation" package raised consumption and assets in six countries. `[memory]` — [Science 2015](https://doi.org/10.1126/science.1260799)
- J-PAL: in India the programme generated economic gains nearly four times its cost a decade later; long-term benefits exceed up-front costs "nearly everywhere" evaluated; BRAC has reached over 2.3 million households in Bangladesh and over one million in 14 other countries. `[summary]` — [J-PAL, graduation approach](https://www.povertyactionlab.org/evidence-effect/graduation-approach)
- Government adoption: Bihar's Satat Jeevikoparjan Yojana is described as the first large-scale government adaptation; Rwanda, Nigeria and the Philippines are integrating graduation into social protection. Over 41 impact evaluations exist. `[summary]` — [IPA, Ultra-Poor Graduation](https://poverty-action.org/graduation-approach)

**Education and scale-up failures**
- GEEAP "Smart Buys" (2023) ranks structured pedagogy and teaching at the right level among three "Great Buys"; Kenya's PRIMR pilot (reading gains of over a year of learning) was scaled nationally as Tusome. `[summary]` — [World Bank, 9 May 2023](https://www.worldbank.org/en/news/press-release/2023/05/09/education-smart-buys-cost-effectively-supporting-teachers-and-parents-can-lead-to-significant-learning-improvements)
- A critical paper titled "The Limits of a 'Great Buy': What Rigorous Evidence Reveals about Teaching at the Right Level" exists; its findings were not retrieved. `[summary]` — [World Bank document](https://documents1.worldbank.org/curated/en/099008110232520373/pdf/IDU-9401bfdd-f4ff-486b-84b4-570be4f65543.pdf)
- Canonical scale-up failure: Bold et al. (2018) — a contract-teacher programme that raised test scores when run by an NGO in Kenya had no effect when the government ran it. `[memory]` — [J. Public Economics 2018](https://doi.org/10.1016/j.jpubeco.2018.08.007)
- Existence proof of a randomised at-scale rollout: Muralidharan, Niehaus and Sukhtankar randomised biometric "Smartcard" payments across about 19 million people in Andhra Pradesh. `[memory]` — [AER 2016](https://doi.org/10.1257/aer.20141346)

**Aid cuts, 2025**
- A Lancet study (30 June 2025) projects about 14 million additional deaths by 2030 if USAID cuts persist, including about 4.5 million children under five, and estimates USAID programmes prevented more than 91 million deaths over two decades. A separate Lancet Global Health analysis of broader aid cuts projects 9.4 million deaths by 2030. The Center for Global Development's estimate for 2025 alone is 500,000 to 1,000,000 lives. These are model projections, not counts. `[summary]` — [UCLA release](https://ph.ucla.edu/news-events/news/research-finds-more-14-million-preventable-deaths-2030-if-usaid-defunding); [NPR, 1 Jul 2025](https://www.npr.org/sections/goats-and-soda/2025/07/01/nx-s1-5452513/trump-usaid-foreign-aid-deaths); [CIDRAP](https://www.cidrap.umn.edu/public-health/global-aid-cuts-could-lead-23-million-deaths-2030-study-estimates)

### Inferences
- **Bottleneck classification.** The doc's "small trials do not reflect general equilibrium" is class 1 (the discriminating experiment — a randomised regional or national rollout — is expensive), and that is right as far as it goes. But the Kenya and Andhra Pradesh studies show the expensive experiment can be done, and where it was done GE effects helped rather than hurt. The under-weighted bottleneck is implementation capacity and political economy, which is a class 5 flavour: the delivering organisation changes when the programme scales.
- **The doc's answer criterion** ("nation-scale randomised rollout") is good but incomplete: one country's rollout does not transfer (the site-selection and external-validity problem), and it does not address durability — the infant-mortality result vanished when the cash stopped.
- **Most promising routes:** (1) randomised phase-ins of government programmes with market-level randomisation (the Egger design); (2) government-versus-NGO delivery arms inside the same trial; (3) the forthcoming 10-year GiveDirectly and 12-year UBI follow-ups, which will show whether one-off transfers move households permanently.
- **Candid assessment.** This question is closer to answerable than most on the list: cash, graduation and structured pedagogy each have at-scale evidence, with known weak points. What 2025 changed is not the science but the funding base, and the mortality projections attached to the aid cuts are models whose spread (roughly 0.5–1 million versus 1.8 million deaths for 2025) shows how uncertain they are.

### Gaps
- No observed (as opposed to modelled) mortality data on the 2025 aid cuts were found.
- The 10-year GiveDirectly follow-up and the Kenya GE child-health analysis (pre-analysis plan dated 9 May 2026) had no results available.
- Results of government-run graduation at scale (Bihar) and the "Limits of a Great Buy" paper were not retrieved.

---

## 5. Political science — why do democracies consolidate, and why do they backslide?

### Takeaway
The headline 2026 fact is that the leading expert-coded dataset records more countries autocratising at once than ever before (44) and an unprecedentedly fast decline in the United States. The headline scientific problem is that the field still disputes whether expert-coded indices measure backsliding correctly, and its forecasting models have not published recent out-of-sample scores.

### Cited Findings

**What is asked.** What makes democracy self-enforcing (income, institutions, parties, norms, citizen attitudes) and what causes elected incumbents to dismantle it. A predictive answer would let warnings precede, rather than follow, institutional capture.

**V-Dem 2026 numbers**
- Democracy Report 2026: 44 countries autocratising in 2025 — 24 "stand-alone" and 20 "bell-turn" cases — nearly a quarter of countries; the speed of US decline is "unprecedented in modern history". `[opened]` — [Wikipedia, Democratic backsliding](https://en.wikipedia.org/wiki/Democratic_backsliding)
- Per press coverage: 92 autocracies (57 electoral, 35 closed) against 87 democracies (56 electoral, 31 liberal) among 179 countries at end-2025; democracy for the average citizen back to 1978 levels; the US Liberal Democracy Index fell 24% in one year and its rank from 20th to 51st; six of ten newly autocratising countries are in Europe and North America; 41% of the world's population lives in autocratising countries. `[summary]` — [The Wire](https://m.thewire.in/article/government/democracy-declines-globally-india-among-largest-electoral-autocracies-v-dem-report); [Democracy Without Borders](https://www.democracywithoutborders.org/41651/v-dem-report-finds-global-democracy-is-back-at-1978-levels/); [The Nation, 27 Mar 2026](https://www.thenation.com/article/politics/united-states-v-dem-trump-autocracy-democracy/)
- Conflicts: the number of democratising countries is given as 12 in one outlet and 18 in another; the previous edition's autocratising count is given as 42 in one summary whereas I recall 45 from the 2025 report. Neither was resolved because v-dem.net/gu.se could not be opened. `[summary]` — [V-Dem report PDF, not opened](https://www.v-dem.net/documents/75/V-Dem_Institute_Democracy_Report_2026_lowres.pdf)
- More than half of autocratisation episodes from 1900 to 2023 were "U-turns" followed by re-democratisation. `[opened]` — [Wikipedia, Democratic backsliding](https://en.wikipedia.org/wiki/Democratic_backsliding)

**Theories of backsliding**
- Candidates listed in the literature: economic inequality (Acemoglu and Robinson); populism (governments led by populists about four times more likely to damage democratic institutions, per a 2018 Tony Blair Institute study); personalist parties; perceived sociocultural threat; authoritarian versus emancipative values (Welzel: about 70% of cross-national variation in democracy since 1960, and current autocratisation as regression to the mean); polarisation and executive aggrandisement (Haggard and Kaufman; Mettler and Lieberman). `[opened]` — [Wikipedia, Democratic backsliding](https://en.wikipedia.org/wiki/Democratic_backsliding)
- Bermeo (2016): modern backsliding proceeds through executive aggrandisement and strategic electoral manipulation rather than coups. `[memory]` — [J. Democracy 2016](https://doi.org/10.1353/jod.2016.0012)
- Graham and Svolik (2020): in candidate-choice experiments only a small fraction of US voters punish undemocratic behaviour by co-partisans, i.e. polarisation lowers the electoral cost of backsliding. `[memory]` — [APSR 2020](https://doi.org/10.1017/S0003055420000052)

**Is backsliding measured correctly?**
- Little and Meng (PS, 2024): objective indicators (e.g. incumbent electoral performance, turnover) show little evidence of global democratic decline over the past decade, suggesting expert-coder bias may drive part of the measured trend; they caution their index is not itself a democracy score. `[summary]` — [Cambridge Core](https://cambridge.org/core/product/7A620BD91885C932B48E6783BC32CA24)
- Responses: Knutsen et al. (V-Dem WP 140) argue V-Dem's method limits systematic bias and that "objective" indicators embed hidden human judgments; Skaaning argues the objective indicators cannot detect quality decline within democracies, where recent backsliding is concentrated. `[summary]` — [V-Dem WP 140](https://www.v-dem.net/media/publications/wp_140.pdf)
- Little and Meng's reply: none of the responses disputes their empirical facts; the disagreement is conceptual (which cases to sample, what counts). `[summary]` — [Cambridge Core, "What We Do and Do Not Know about Democratic Backsliding"](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/2D1DB64971444E04CE081663DE94472B/S1049096523001038a.pdf/what_we_do_and_do_not_know_about_democratic_backsliding.pdf)

**Forecasting**
- V-Dem's V-Forecast/PART project: a two-year-ahead ensemble of machine-learning models for adverse regime transitions; base rate about 4% per two-year window; backtest trained on 1970–2009 and rolled forward from 2011; claims "good accuracy" without metrics in the material found. The public forecast page still shows the 2022–2023 cycle on V-Dem v12 data. `[summary]` — [V-Forecast project](https://www.gu.se/en/research/the-v-forecast-project); [PART app](https://v-dem.net/shiny/VForecast/)
- In October 2025 the New York Times editorial board began an "Autocracy Index" tracking US erosion. `[opened]` — [Wikipedia, Democratic backsliding](https://en.wikipedia.org/wiki/Democratic_backsliding)

### Inferences
- **Bottleneck classification.** The doc says "few cases, strong path dependence" (class 3). I would add class 2 as co-equal: the Little–Meng exchange shows there is no agreed operational definition of the dependent variable, and a forecast cannot be scored against an outcome coded by experts who may share the forecaster's priors. There is also a class 5 element: indices are now political objects that governments contest.
- **The doc's answer criterion** ("forward-looking warnings that hold across regions") is right, with two conditions it omits: the outcome must be coded by a rule fixed in advance (or by observable events), and the warning must beat the base rate of about 4% per two years, which is a demanding benchmark for rare events.
- **The US case is the strongest out-of-sample test the theories have had.** Income-threshold theories (rich democracies do not die) predicted immunity; polarisation and executive-aggrandisement theories did not. If V-Dem's 2025 coding of the US stands up on observable indicators, the income-threshold account is damaged.
- **Most promising routes:** (1) pre-registered country-year risk forecasts scored on observable events (court-packing laws, election postponements, media closures); (2) hybrid measures mapping observables onto expert scores (Skaaning's proposal); (3) exploiting the U-turn finding — what distinguishes the half of episodes that reverse?
- **Candid assessment.** The descriptive enterprise is impressive and the causal one is not: there are a dozen plausible causes and no design that ranks them. The measurement dispute is not a side issue; until it is settled, "why do democracies backslide" is partly a question about how backsliding is coded.

### Gaps
- The V-Dem 2026 report itself was not opened; all its numbers are second-hand and two of them conflict across outlets.
- No published out-of-sample accuracy for V-Forecast after the 2022–23 cycle was found, and no evidence on whether any model flagged the US in advance.
- No 2025–2026 continuation of the Little–Meng debate (e.g. re-run of objective indicators including 2025) was found.
- Consolidation theory (why democracies endure) was covered only through its backsliding mirror image.

---

## 6. International relations — why has nuclear deterrence held, and will it persist?

### Takeaway
There has been no nuclear use in war since 1945, but that is one run of history with at least a dozen documented near misses, so it cannot distinguish "deterrence works" from "luck so far". In 2025–2026 the institutional scaffolding weakened sharply — the last US–Russia treaty expired on 5 February 2026 with no successor, arsenals are growing, and testing is openly discussed — while two crises (Ukraine, India–Pakistan May 2025) ended without nuclear use.

### Cited Findings

**What is asked.** Whether non-use since 1945 is caused by mutual vulnerability (and so should persist), or is contingent on norms, particular leaders, arms control and chance (and so may not). The answer bears on proliferation policy, arms control and how much risk to accept in crises.

**The theoretical dispute**
- "Nuclear peace" optimists (Waltz) hold that secure second-strike forces make great-power war irrational; pessimists (Sagan) stress organisational failure and accidents. `[memory]` — [Wikipedia, Nuclear peace](https://en.wikipedia.org/wiki/Nuclear_peace)
- Stability–instability paradox: strategic stability may make lower-level conflict safer to start. `[memory]` — [Wikipedia, Stability–instability paradox](https://en.wikipedia.org/wiki/Stability%E2%80%93instability_paradox)
- Near misses (e.g. the 1962 Cuban crisis submarine incident, the 1983 Soviet early-warning false alarm) are documented cases where use was averted by individual judgment rather than by doctrine. `[memory]` — [Wikipedia, List of nuclear close calls](https://en.wikipedia.org/wiki/List_of_nuclear_close_calls)

**Ukraine war signalling**
- 27 Feb 2022: Putin put nuclear forces on "special mode of combat duty"; 21 Sep 2022: "not a bluff"; October 2022: US officials feared a dirty-bomb accusation could be a pretext and "prepared rigorously" for possible use; 25 Mar 2023: plan to station tactical weapons in Belarus (confirmed by Lukashenko Dec 2024); 19 Nov 2024: doctrine revised from "existential threat" to "critical threat to sovereignty or territory"; 21 Nov 2024: first combat use of the Oreshnik intermediate-range missile; 1 Aug 2025: Trump ordered two nuclear submarines repositioned after Medvedev's remarks; 24 Feb 2026: Russia's SVR accused France and the UK of preparing to give Ukraine a nuclear weapon. `[opened]` — [Wikipedia, Nuclear risk during the Russo-Ukrainian war](https://en.wikipedia.org/wiki/Nuclear_risk_during_the_Russo-Ukrainian_war)

**India–Pakistan, May 2025**
- 7 May 2025: India struck nine sites (Operation Sindoor); 10 May: Indian missiles hit Nur Khan air base near Pakistan's Strategic Plans Division headquarters, raising US concern the conflict could "quickly go nuclear"; Pakistani state TV reported a National Command Authority meeting, which the defence minister denied; ceasefire the same day after US (Rubio, Vance) and other mediation, with India describing it as bilateral. Both militaries later said nuclear use was never considered. Described as the first drone war between nuclear-armed neighbours. `[opened]` — [Wikipedia, 2025 India–Pakistan conflict](https://en.wikipedia.org/wiki/2025_India%E2%80%93Pakistan_conflict)

**Arms control and arsenals, 2026**
- New START (limits: 1,550 deployed strategic warheads, 700 deployed launchers, 800 total launchers, 18 inspections a year) was suspended by Russia on 21 Feb 2023 and expired on 5 February 2026. Putin's September 2025 offer to observe the limits for a further year drew no formal US response; on 4 Feb 2026 Russia said it no longer considered itself bound. The US position is that any new treaty must include China; Moscow wants the UK and France included. `[opened]` — [Wikipedia, New START](https://en.wikipedia.org/wiki/New_START)
- First period without treaty caps on US and Russian strategic forces since 1972. `[summary]` — [FAS, "The Aftermath"](https://fas.org/publication/the-expiration-of-new-start/)
- SIPRI Yearbook 2026: about 12,187 warheads worldwide in January 2026, about 9,745 in military stockpiles, about 4,012 deployed; China about 620 (up from about 600), growing faster than any other arsenal; Russia and the US hold about 83% of stockpiled warheads. `[summary]` — [SIPRI press release 2026](https://www.sipri.org/media/press-release/2026/increasing-focus-nuclear-weapons-amid-heightened-escalation-risks-new-sipri-yearbook-out-now); one outlet headlines this as the first rise in the global count in years `[summary]` — [Defence Blog](https://defence-blog.com/?p=100928)
- Testing: Trump called in October 2025 for testing "on an equal basis" but had not followed through; in February 2026 US officials alleged China conducted a concealed low-yield test (reported as June 2020) using decoupling; the CTBTO head warned a US resumption would set off a chain reaction; Russia's Security Council had officials study test preparations. No explosive test by the US, Russia or China was reported in any source found. `[summary]` — [Arms Control Today, March 2026](https://www.armscontrol.org/act/2026-03/news/new-start-expires-us-urges-modernized-treaty); [Fortune, 6 Feb 2026](https://fortune.com/2026/02/06/trump-administration-china-nuclear-test-obama-kremlin-pact-expires/)
- Late 2026: the five NPT nuclear-weapon states held consultations and a China–Russia–US risk-reduction discussion was reported, but there were still no arms-control negotiations in any format. `[summary]` — [Arms Control Today, Nov 2026](https://www.armscontrol.org/act/2026-11/news/nuclear-weapon-states-consult-trump-talks-denuclearization)

### Inferences
- **Bottleneck classification.** The doc's "almost no failures in the sample" is class 3 and is correct; this is the purest one-sample problem of the eight. Zero events in about 80 years is compatible with a wide range of annual risks, so the record cannot by itself support "deterrence works". There is a class 5 layer too: deterrence theory is part of what leaders believe, so the theory changes the behaviour it describes.
- **The doc's answer criterion** ("a testable mechanism for crisis escalation") is the right reframing, because escalation steps — unlike nuclear use — happen often enough to study. Ukraine and May 2025 each add observations: threats were issued, doctrine was loosened, a strike landed near nuclear command infrastructure, and in both cases third-party intervention and conventional restraint, not obviously the balance of terror alone, did the work.
- **Selection caveat.** Both recent crises "confirm" deterrence only in the sense that the outcome variable is unchanged; they equally fit the stability–instability reading (nuclear cover enabled the conventional war and the coercive signalling).
- **Most promising routes:** (1) systematic coding of crisis escalation steps and near misses from declassified archives; (2) wargames and survey experiments with elite samples on the firebreak between conventional and nuclear use; (3) treating the post-New START period as a natural experiment on whether arms control constrained behaviour — arsenal trajectories after February 2026 are observable.
- **Candid assessment.** This cannot be answered from the outcome data and will not be unless deterrence fails. The realistic scientific goal is narrower — a validated model of how crises escalate — and 2022–2026 supplied more relevant observations than the previous three decades, while removing the last verification regime that made arsenals observable.

### Gaps
- The Wikipedia page gave no figure for the reported autumn-2022 US intelligence estimate of the probability of Russian nuclear use; I do not cite one.
- Russia's 2025 Burevestnik/Poseidon tests and the exact text of the October 2025 US testing order were not confirmed in an opened source.
- Arms Control Association page dates looked unreliable in search results; the late-2026 status rests on a single summary.
- Iran-related developments (2025 strikes, programme status) and North Korea were not researched.

---

## 7. Sociology — how is inequality transmitted across generations?

### Takeaway
Three design families now give partly quantified channels: administrative mobility data show place and childhood environment have causal effects; adoption and lottery designs show family environment matters a lot for wealth and less for earnings and education than raw correlations suggest; and family-based genetics shows roughly half of the "genetic" association with education is actually environmental transmission through parents. No single design delivers the full decomposition, and the decomposition may not be well defined when genes and environments interact.

### Cited Findings

**What is asked.** How much of parent–child resemblance in income, education and wealth runs through genes, parental resources and behaviour, neighbourhoods and schools, and institutions. The answer determines which policies (transfers, housing mobility, schooling) can change mobility at all.

**Descriptive mobility**
- The "Great Gatsby curve": across countries, higher inequality (Gini) goes with higher intergenerational income elasticity; the US elasticity is about 0.47 (Corak), Latin American estimates run 0.5–0.6 and above; popularised by Alan Krueger in 2012. Mankiw's criticism: the correlation may be an artefact of comparing countries of different size and diversity. `[opened]` — [Wikipedia, Great Gatsby curve](https://en.wikipedia.org/wiki/Great_Gatsby_curve)
- Chetty, Hendren, Kline and Saez (2014): large variation in upward mobility across US commuting zones, correlated with segregation, inequality, school quality, social capital and family structure. `[memory]` — [QJE 2014](https://doi.org/10.1093/qje/qju022)
- Chetty and Hendren (2018): children who move to a better area earlier do better in proportion to years of exposure — evidence that place effects are causal. `[memory]` — [QJE 2018](https://doi.org/10.1093/qje/qjy007)
- Chetty, Dobbie, Goldman, Porter and Yang, "Changing Opportunity" (released July 2024; QJE, May 2026): for cohorts born 1978–1992, earnings fell for white children from low-income families and rose for those from high-income families, widening the white class gap by 30%, while the white–Black gap among children from low-income families narrowed by 28%; the changes track parental employment rates in children's own race-class-county communities. `[summary]` — [Opportunity Insights](https://opportunityinsights.org/paper/changingopportunity/); [NBER w32697](https://www.nber.org/papers/w32697)

**Adoption and lottery designs**
- Sacerdote (2007), Korean-American adoptees quasi-randomly assigned to families: adoptive family environment has modest effects on education and income relative to the transmission seen for biological children. `[memory]` — [QJE 2007](https://doi.org/10.1162/qjec.122.1.119)
- Korean-born adoptees in Norway (quasi-random placement): family background matters substantially for adult wealth and investing behaviour even without a genetic link. `[summary]` — [BFI, "Why do wealthy parents have wealthy children?"](https://bfi.uchicago.edu/working-paper/why-do-wealthy-parents-have-wealthy-children/)
- Swedish adoptees: a substantial role for environment and a much smaller one for pre-birth factors in wealth transmission, stronger still once bequests are counted. `[summary]` — [CEPR DP13559](https://cepr.org/publications/dp13559)
- Halpern-Manners et al. (2020): adoptees' early educational achievement is related to both adoptive and birth parents' attainment. `[summary]` — [Penn State](https://pure.psu.edu/en/publications/the-intergenerational-transmission-of-early-educational-advantage/)
- Swedish lottery winners: large wealth shocks to parents have small effects on children's outcomes, which cuts against a pure money channel. `[memory]` — [Cesarini et al., QJE 2016](https://doi.org/10.1093/qje/qjw001)

**Genetic nurture**
- Kong et al. (2018): parental alleles not transmitted to the child still predict the child's education — "genetic nurture" operating through the environment parents create. `[memory]` — [Science 2018](https://doi.org/10.1126/science.aan6877)
- Okbay et al. (2022), about 3 million people: the education polygenic index predicts 12–16% of variance, but direct effects (controlling for parental indices) account for roughly half the association; one summary puts direct effects below 5% of variance; height, BMI and cognitive performance shrink far less. `[summary]` — [Okbay et al., Nature Genetics, PMC](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9005349/)
- van Alten, Barcellos, Carvalho, Galama and Aguiar (NBER w34208, Sept 2025), using random genetic transmission in Dutch Lifelines data: about half of next-generation genetic effects are direct inheritance and the rest operate through environmental pathways. Working paper. `[summary]` — [NBER w34208](https://www.nber.org/system/files/working_papers/w34208/w34208.pdf)
- Counter-reading: Clark (2023) argues English lineage data over four centuries fit a simple additive-genetic transmission model with very high underlying persistence. `[memory]` — [PNAS 2023](https://doi.org/10.1073/pnas.2300926120)

### Inferences
- **Bottleneck classification.** The doc's "genes, family and environment are entangled" is a class 4 problem (the classic tools — twin models, raw correlations — rest on assumptions shown to fail) that has been turning into class 1 (the discriminating data — genotyped parent–child trios, adoption registers, mover designs — exist but are expensive and country-specific). The doc's classification is defensible; I would add a class 2 caveat below.
- **The doc's answer criterion** ("natural experiments that separate the channels") is the right programme but presumes an additive decomposition. If genetic effects work through environments (genetic nurture, gene–environment correlation), "the share due to genes" depends on the environment sampled, so the answer is a set of policy-relevant causal effects, not one pie chart.
- **Where the evidence converges:** wealth transmission is mostly environmental (adoptees, bequests); education transmission is a mix with roughly half of the measured genetic signal being environmental; pure parental cash has small effects (lotteries); childhood neighbourhood has causal effects (movers). These are consistent with each other and inconsistent with both the "all genes" and "all money" simplifications.
- **Most promising routes:** (1) larger within-family genetic studies in non-European populations; (2) linking mover and adoption designs to the same administrative populations; (3) policy experiments that change one channel (housing vouchers, school assignment lotteries) with multigenerational follow-up.
- **Candid assessment.** Of the eight questions this has made the most cumulative progress in the last decade, because several independent quasi-experimental designs became feasible at once. The remaining disagreement (Clark-style high persistence versus environment-heavy readings) is real, and most evidence is from a few rich countries with population registers.

### Gaps
- No 2026 Opportunity Insights result on mechanisms beyond the QJE publication was verified (a listing dated November 2026 on a relative-age study could not be checked).
- Multigenerational (grandparent) persistence and the latent-factor literature were not researched.
- Evidence from low- and middle-income countries was not covered.

---

## 8. Demography — why is fertility falling almost everywhere, and can it recover?

### Takeaway
No general explanation has won, and the Nordic declines removed the best candidate (that generous family policy and gender equality sustain fertility). The one apparent recovery, South Korea's, is real in the birth counts — 28 straight months of year-on-year increases through October 2026 and a quarterly fertility rate of 0.9 — but starts from the lowest level ever recorded for a country and cannot yet be separated from marriage timing and cohort-size effects.

### Cited Findings

**What is asked.** Whether below-replacement fertility is a response to removable constraints (housing, childcare, job insecurity) or a durable shift in preferences and partnering, and whether any policy raises completed family size rather than just the timing of births. The answer drives pension, migration and growth projections (cf. the earlier growth notes on shrinking populations and idea production).

**Levels and projections**
- UN WPP 2024: world population peaks at about 10.3 billion in the mid-2080s and falls to about 10.2 billion by 2100 (the 2022 revision had 10.4 billion in 2086); in 63 countries and areas with 28% of world population the peak has already passed; in 48 more it falls between 2025 and 2054. `[summary]` — [UN press release, WPP 2024](https://www.un.org/sustainabledevelopment/blog/2024/07/press-release-wpp2024/); [Key Messages PDF](https://population.un.org/WPP/Publications/Files/WPP2024_Key-Messages.pdf)
- Global TFR was 2.3 in 2023 (Our World in Data), 2.35 for 2020–25 on the page's UN-based table; about two-thirds of the world's population lives in below-replacement countries; the UN projects 1.8 by 2100. The page also gives a UN peak year of 2084. `[opened]` — [Wikipedia, Total fertility rate](https://en.wikipedia.org/wiki/Total_fertility_rate)
- Lowest levels in 2025: Taiwan 0.70 (overtaking South Korea as lowest), South Korea 0.80, Singapore 0.87, Thailand 0.87, China 0.93. `[opened]` — [same page](https://en.wikipedia.org/wiki/Total_fertility_rate)
- The IHME/Lancet projection is more pessimistic than the UN's, with almost all countries below replacement by 2100. `[memory]` — [Lancet 2024](https://doi.org/10.1016/S0140-6736(24)00550-6)

**South Korea 2024–2026**
- TFR 0.72 (2023, record low), 0.75 (2024), 0.80 (2025); births in 2025 were about 254,300–254,500, up 6.7–6.8%, the most since 2021; the increase was driven by first births; the rate for ages 25–29 rose for the first time since 2007. `[summary]` — [Korea Times, 26 Aug 2026](https://koreatimes.co.kr/southkorea/society/20260826/koreas-births-rise-67-to-254300-in-2025); [Bloomberg, 25 Feb 2026](https://www.bloomberg.com/news/articles/2026-02-25/south-korea-s-baby-bump-extends-into-second-year-offering-hope). (Wikipedia's TFR page gives 0.73 for 2024 in one section; news sources give 0.75.)
- October 2026 (released 23 Dec 2026): 24,417 births, up 11.0% year on year, the 28th consecutive monthly increase; January–October births 243,312, up 13.9%, the fastest growth for that period since records began in 1981; third-quarter TFR 0.9; deaths still exceeded births (natural decrease of 7,077 in October). `[summary]` — [Korea Times, 23 Dec 2026](https://koreatimes.co.kr/southkorea/society/20261223/childbirths-rise-for-28th-consecutive-month-in-october); [Asia Economy](https://view.asiae.co.kr/en/article/2026122313470011217)
- Marriages are rebounding alongside births (Bloomberg headline; Seoul marriages up 10.9% in the first half of 2026). `[summary]` — [Korea Times, 27 Aug 2026](https://www.koreatimes.co.kr/southkorea/20260827/seouls-birthrate-rebounds-as-births-and-marriages-surge)

**Pronatal policy evidence**
- Hungary: fertility rose 21% between 2010 and 2020 (second-largest rise among 52 countries compared) and then fell — 1.51 in 2023, 1.38 in 2024 (−9.1%), with a commentary source giving 1.30 afterwards; marriages fell from 64,000 (2022) to 50,000 (2024). `[summary]` — [OSW Commentary, 14 Apr 2025](https://www.osw.waw.pl/en/publikacje/osw-commentary/2025-04-14/hungarys-ongoing-demographic-decline-increase-birth-rates-only); [AEI](https://cosm.aei.org/hungarys-fertility-outcomes-highlight-pro-natal-policy-limitations/) (the 1.30 figure is from an opinion piece, unverified against KSH)
- Nordics: Finland fell from 1.9 (2010) to about 1.4 and 1.35 (2019); Norway, Finland and Iceland have recorded record lows; Max Planck researchers describe the decline as occurring "despite" work-family-friendly policy and report it is "not just later but fewer". `[summary]` — [Nordic Co-operation](https://norden.org/en/news/record-low-birth-rates-three-nordic-countries); [MPIDR, 2 Aug 2021](https://www.demogr.mpg.de/en/news_events_6123/news_press_releases_4630/press/not_just_later_but_fewer_women_in_nordic_countries_now_have_less_children_9012)
- South Korea "tried dozens of programs over a decade" before the uptick. `[opened]` — [Wikipedia, Total fertility rate](https://en.wikipedia.org/wiki/Total_fertility_rate)
- Cash-for-births evidence: Quebec's 1988–97 allowance raised births measurably (Milligan), but such effects are typically read as partly timing. `[memory]` — [Milligan, REStat 2005](https://doi.org/10.1162/0034653054638382)
- Kearney, Levine and Pardue (2022) find the post-2007 US decline is not explained by economic or policy variables and point to shifting priorities across cohorts. `[memory]` — [JEP 2022](https://doi.org/10.1257/jep.36.1.151)

**Tempo versus quantum**
- Period TFR falls mechanically when the mean age at childbearing rises even if completed fertility is unchanged (examples: Czech Republic and Spain in the 1990s). `[opened]` — [Wikipedia, Total fertility rate](https://en.wikipedia.org/wiki/Total_fertility_rate); the standard adjustment is Bongaarts and Feeney (1998). `[memory]` — [PDR 1998](https://doi.org/10.2307/2807974)

### Inferences
- **Bottleneck classification.** The doc's "all countries change at once, no control" is class 3 and is right for the cause question. For the policy question it is closer to class 1: the adjudicating variable is completed cohort fertility, which takes 15–20 years to observe, so every evaluation published within a few years of a policy is reading period rates contaminated by timing.
- **The doc's answer criterion** ("a durable and replicable policy effect") is a good engineering criterion, but it would not explain the decline; a policy could work without telling us why fertility fell. It also needs "durable" defined as cohort completed fertility, not period TFR — Hungary 2010–2020 looked like success on period rates and has since reversed.
- **Reading the Korean uptick.** Three explanations are live: postponed marriages after the pandemic being realised (tempo), the larger early-1990s birth cohorts passing through peak childbearing ages (composition — this lifts birth counts more than rates), and policy/attitude change (quantum). The rise in first births and marriages fits the first two; the rise in the rate itself (0.72 to about 0.9 in the latest quarter) means it is not composition alone. A recovery to 0.9 remains less than half of replacement.
- **Most promising routes:** (1) staggered regional policies with cohort follow-up (Korean regions with different birth grants are a ready-made design — South Jeolla at 1.09 versus Seoul at 0.63 in 2025, `[summary]`, [Korea Times, 26 Aug 2026](https://koreatimes.co.kr/southkorea/society/20260826/koreas-births-rise-67-to-254300-in-2025)); (2) parity-specific and cohort-based measures reported routinely instead of period TFR; (3) testing partnering explanations directly, since marriage and union formation, not births within unions, moved in both Hungary and Korea.
- **Candid assessment.** Demography can describe this decline with precision and cannot explain it; the leading single-cause stories (cost, gender inequality, policy generosity) each fail in at least one prominent country. Korea in 2026 is the first sizeable reversal in an ultra-low-fertility society and is the case to watch, but calling it a recovery before the cohorts involved finish childbearing would repeat the Hungarian mistake.

### Gaps
- The count or share of countries below replacement in WPP 2024 was not found in the summaries (I recall "more than half of countries", unverified).
- No tempo-adjusted or cohort decomposition of the Korean or Hungarian changes was found.
- No meta-analysis of pronatal policy effect sizes on completed fertility was retrieved.
- 2025–2026 figures for Finland, Sweden and the US were not retrieved; Nordic numbers above are from 2019–2024 sources.
- Statistics Korea's primary release was not opened; figures are from news coverage.
