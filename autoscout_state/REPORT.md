# autoscout trajectory

Regenerated every cycle. `tune` is what proposals are selected on, `holdout` gates the one finalist per cycle, `sealed` is never used in any decision. If tune rises and sealed does not, the agent is overfitting its benchmark.

Triage scores are mean per-paper utility (hit +1, wrong-topic hit +0.5, false alarm -0.5); `share` is that as a fraction of the best achievable. `online recall` is measured on the papers the agent actually harvested, and only exists for the synthetic stream, which carries hidden labels.

| cycle | source | new | flagged | mined | evaluated | passed | promoted | triage tune | holdout | sealed | sealed share | reading load | online recall |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | arxiv | 303 | 10 | 2 | 0 | 0 |  | 0.301 | 0.288 | 0.365 | 0.735 | 0.735 | - |

## Current champion

Fingerprint `4e012795d28e`. Scores by benchmark and split:

| benchmark | split | mean | n | details |
| --- | --- | --- | --- | --- |
| triage | tune | 0.3011 | 563 | precision 0.9942, recall 0.6115, topic_accuracy 1.0, reading_load 0.6151, utility_share 0.6097 |
| triage | holdout | 0.2882 | 170 | precision 1.0, recall 0.6203, topic_accuracy 1.0, reading_load 0.6203, utility_share 0.6203 |
| triage | sealed | 0.3653 | 167 | precision 1.0, recall 0.7349, topic_accuracy 1.0, reading_load 0.7349, utility_share 0.7349 |
| discovery | tune | 0.9964 | 278 | clusters 7.0, recovery_rate 1.0, coverage 1.0 |
| discovery | holdout | 0.9873 | 79 | clusters 7.0, recovery_rate 1.0, coverage 1.0 |
| discovery | sealed | 0.9879 | 83 | clusters 7.0, recovery_rate 1.0, coverage 1.0 |

### Changes from the seed agenda

- none yet

## Proposer track record

Acceptance here means passing the tune stage; the bandit allocates evaluation budget on it.

| proposer | tried | passed tune | rate | promoted |
| --- | --- | --- | --- | --- |

## Promotions blocked at holdout

Candidates that won on tune and failed holdout -- the overfitting the two-stage gate exists to catch.

- none
