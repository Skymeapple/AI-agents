# Results: AI-assisted research-direction discovery on real titles

Run 2026-12-06 against `PROTOCOL.md` (sha256 `ce8f8890…`, frozen 2026-10-25) and
`BASELINE_FROZEN.json` (best baseline B2 on both datasets, frozen before any AI
arm ran). Regenerate everything with `harness.py` (all arms) then
`analyze.py report`. Data and model files were re-downloaded and match the
hashes in `FROZEN.txt` byte for byte.

## Verdict

| | BIO (PubMed titles, 20 topics) | MAG (academic titles, 7 fields) |
|---|---|---|
| Best strong baseline (frozen) | B2 TF-IDF → LSA → k-means, **$870** | B2, **$882** |
| Best AI arm | A3 LSA + WordLlama → k-means, **$773** | A2 WordLlama → k-means, **$650** |
| Gain G = cost(B2) / cost(AI), Q90 | **1.13×** [1.09, 1.16] | **1.36×** [1.34, 1.38] |
| AI cheaper on seeds | 5 / 5 | 5 / 5 |
| Real gain (protocol §6) | **yes** | **yes** |
| Q95 gain | 1.11× | 1.30× |
| Distance to 10× | **8.9×** | **7.4×** |
| DEMO regression rule | **fails** (15/16 recovered) | **fails** (15/16 recovered) |

Costs are means over five 6,000-work replicates, to deliver a direction map with
90% of works correctly assigned (Q90). Brackets are 95% bootstrap CIs of the
paired ratio. G hardly moves when any analyst time constant is halved or doubled:
1.11–1.14× on BIO and 1.27–1.44× on MAG.

**The gain is real, small and stable. It is nowhere near 10×.**

## Full tables

### BIO

| Arm | param | NMI | ARI | Hung. ACC | raw acc | coverage | clusters | wall s | peak MB | analyst h | $ Q90 | $ Q95 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| B0 shipped `discover` | 0.16 | 0.449 | 0.019 | 0.060 | 0.482 | 0.80 | 886 | 3.6 | 1540 | 41.34 | 2480.51 | 2580.55 |
| B1 tuned `discover` | 0.04 | 0.360 | 0.127 | 0.200 | 0.482 | 1.00 | 387 | 3.7 | 1498 | 25.21 | 1512.63 | 1600.40 |
| **B2** LSA k-means | 15 | 0.314 | 0.102 | 0.336 | 0.339 | 1.00 | 15 | 4.0 | 629 | 14.50 | **870.16** | 963.98 |
| A1 emb. + agglom. | 0.65 | 0.514 | 0.002 | 0.017 | 0.079 | 0.09 | 134 | 1.3 | 1190 | 23.63 | 1417.97 | 1487.73 |
| A2 emb. k-means | 15 | 0.369 | 0.219 | 0.409 | 0.410 | 1.00 | 15 | 2.3 | 396 | 13.37 | 801.98 | 892.52 |
| **A3** hybrid k-means | 15 | 0.395 | 0.184 | 0.414 | 0.416 | 1.00 | 15 | 4.7 | 830 | 12.88 | **772.60** | 868.30 |
| Human only (12 s/title) | | | | | | | | | | 20.67 | 1240.00 | |

### MAG

| Arm | param | NMI | ARI | Hung. ACC | raw acc | coverage | clusters | wall s | peak MB | analyst h | $ Q90 | $ Q95 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| B0 shipped `discover` | 0.16 | 0.290 | 0.002 | 0.015 | 0.444 | 0.72 | 924 | 3.2 | 1510 | 43.21 | 2592.43 | 2698.13 |
| B1 tuned `discover` | 0.04 | 0.206 | 0.008 | 0.033 | 0.508 | 0.98 | 564 | 3.7 | 1519 | 30.45 | 1826.93 | 1924.08 |
| **B2** LSA k-means | 10 | 0.173 | 0.064 | 0.281 | 0.335 | 1.00 | 10 | 4.2 | 688 | 14.71 | **882.37** | 979.53 |
| A1 emb. + agglom. | 0.65 | 0.365 | 0.000 | 0.004 | 0.011 | 0.01 | 21 | 1.0 | 1181 | 21.46 | 1287.75 | 1357.51 |
| **A2** emb. k-means | 10 | 0.304 | 0.232 | 0.469 | 0.546 | 1.00 | 10 | 2.1 | 386 | 10.83 | **649.55** | 755.87 |
| A3 hybrid k-means | 10 | 0.287 | 0.195 | 0.437 | 0.499 | 1.00 | 10 | 4.8 | 856 | 11.60 | 696.11 | 802.60 |
| Human only (12 s/title) | | | | | | | | | | 20.23 | 1214.00 | |

"raw acc" is the share of works whose cluster's majority label matches their own,
before any analyst correction. Machine cost rounds to $0.00 in every arm.

## What limits the gain (Amdahl)

Cost of the best AI arm, broken down by stage:

| Stage | BIO baseline → AI | AI share | MAG baseline → AI | AI share |
|---|---|---|---|---|
| machine | $0.00 → $0.00 | 0% | $0.00 → $0.00 | 0% |
| cluster review | $30 → $30 | 4% | $20 → $20 | 3% |
| screening | $279 → $258 | 33% | $298 → $276 | 42% |
| fixing | $561 → $484 | 63% | $565 → $354 | 55% |

1. **Computing is already free.** AI speeds up a stage that costs nothing. All of
   the cost sits in the analyst's checking and correcting, and the AI arms cut
   that only by improving raw accuracy, from 0.34 to 0.42 on BIO and from 0.34 to
   0.55 on MAG.
2. **10× needs raw accuracy of about 0.86.** For G = 10 the AI map must cost
   about $87 on BIO or $88 on MAG. Cluster review alone takes $20–30. Even with
   perfect confidence ranking, each missing point of accuracy costs 14 analyst
   seconds per work (screen plus fix). So raw accuracy has to reach about 0.85 to
   0.86, roughly twice the current 0.42 (BIO) and 0.55 (MAG). A small static
   embedding of titles alone does not get there.
3. **The ceiling is high, and the floor is the analyst.** If screening and fixing
   were free, only cluster review would remain, and G would cap at about 29×
   (BIO) or 44× (MAG). So 10× is not ruled out in principle. What stands in the
   way is how accurate the first-pass assignment is.
4. **Cluster count must be known.** The k-means arms win partly because they are
   told how many directions to expect, through k tuned on a labelled tuning
   sample. The arms that choose their own cluster count (B0, B1, A1) all fragment
   and cost more. Fixing k is also why A2 and A3 fail the DEMO regression rule:
   with k = 15 tuned on BIO, they cannot recover DEMO's 16 directions. With k = 16
   they recover all 16 (NMI 1.00 for A2). Choosing k without labels is unsolved
   in this setup.

## Findings beyond the verdict

- **On real titles, the shipped `discover` costs more than coding by hand.**
  Delivering a Q90 map with B0 costs $2,481 (BIO) and $2,592 (MAG). An analyst
  coding every title manually costs about $1,240 and $1,214. B0 splits 6,000
  titles into about 900 clusters, and an analyst has to review each one. The
  README's "16 of 16 at purity 1.00" on the synthetic corpus does not carry over
  to real data.
- **sciscout's own discovery metrics reward fragmentation.** B0 and B1 score
  `recovery_rate` 1.00 on both datasets while being the most expensive arms.
  NMI misleads too: A1 has the highest NMI of any arm (0.514 / 0.365) because 91%
  (BIO) and 99% (MAG) of works are left unassigned and score as singletons.
  Its ARI is about 0.
- **Most of the improvement over the shipped tool comes from method choice, not
  AI.** Switching from B0 to the classical B2 cuts cost 2.8–2.9×. Adding the AI
  representation on top adds 1.13–1.36×. Against the shipped default, the best
  AI arm is 3.2× (BIO) and 4.0× (MAG) cheaper. Against a strong baseline the
  gain is 1.1–1.4×.

## Deviations from the protocol

1. **Loader fix.** `harness.py` now loads WordLlama from the files bundled in its
   wheel, not from a copied cache directory. This changes the implementation, not
   the method.
2. **Re-run in a new container.** The original baseline outputs were lost with
   the first container, so all baselines were re-run. B0 and B1 reproduce the
   frozen costs to the cent ($2,480.51 / $1,512.63 / $2,592.43 / $1,826.93).
   B2 drifts by +1.5% / −1.0% ($870.16 vs $883.70 frozen on BIO; $882.37 vs
   $873.89 on MAG), with identical k. B2 depends on scikit-learn's randomized
   SVD and k-means, and this run used scikit-learn 1.9.1, numpy 2.5.3 and
   scipy 1.18.1. The comparison uses the re-run B2, so both sides share one
   software stack. Against the frozen B2 figures, G would be 1.14× on BIO and
   1.35× on MAG.
3. **Grid edges.** B1's best threshold (0.04) and A1's (0.65) sit at the edge of
   their frozen grids, so both arms may be under-tuned. The grids were not
   widened after freezing. Both arms are far behind the leaders, so this cannot
   change the verdict.
4. **DEMO regression** is reported as failed under the rule as written (see
   limitation 4 above). It was not re-run with a DEMO-specific k.

## Restrictions on interpretation

- **The analyst time constants are assumed**: 120 s per cluster review, 4 s per
  title screened, 10 s per fix, and 12 s per title for manual coding. They are
  not measured. G is insensitive to them (see the sensitivity range above), but
  the absolute dollar figures are not.
- **Titles only, two corpora.** Abstracts would give every arm more signal.
  MAG's seven broad social-science fields and BIO's twenty MeSH topics are not
  the fine-grained, emerging directions sciscout ultimately targets.
- **One small embedding model.** WordLlama is a 16 MB static token embedding,
  chosen because the network allowed no model downloads. A contextual model
  would probably raise raw accuracy. Whether it would reach the 0.85 that 10×
  needs is the open question this result poses.
- **The labelled tuning sample gives every k-means arm an advantage**
  (see limitation 4). It is the same for all arms, so the comparison is fair, but
  it is optimistic about real use.
