# ladder run

Stopped: **target reached** after 1.2 min. Target: 11 candidates awaiting expert review.

**Nothing in this report is a confirmed discovery.** "Awaiting expert review" means: passed L1-L5 and matched nothing in the local catalogue, which is small. Each still needs a literature search and an expert (L6).

## Outcomes

| status | candidates |
| --- | --- |
| rejected_L2 | 5427 |
| rejected_L3 | 0 |
| rejected_L4 | 2 |
| rejected_L5 | 0 |
| rediscovery | 0 |
| awaiting_expert_review | 11 |
| **total** | 5440 |

## Why candidates were rejected

| level: reason | count |
| --- | --- |
| L2: counterexample | 3413 |
| L2: follows from catalogued facts: holds at every random point satisfying  | 951 |
| L2: trivial: holds for arbitrary positive symbol values | 418 |
| L2: not tight: bound never attained in range | 289 |
| L2: not tight enough: bound attained at fewer than 2 n | 278 |
| L2: sharp only at small n: bound not attained above n = 500 | 78 |
| L4: counterexample in range | 2 |

## Awaiting expert review (L6)

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [8a65ceb2201c](dossiers/8a65ceb2201c.md) | `for all n >= 1: 2 * 2**omega * sigma - 3 * 2**omega + 2 >= 4 * omega * rad` | certified_bounded (n < 120) | primes | repair |
| [44389b109ae2](dossiers/44389b109ae2.md) | `for all n >= 1: 2**omega * rad - rad >= 2**omega * 2**omega - 2` | certified_bounded (n < 120) | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |
| [503d0441f1af](dossiers/503d0441f1af.md) | `for all n >= 2: 4 * n - 2 <= 2 * 2**omega * 2**omega + rad * sigma - 8` | certified_bounded (n < 120) | powers of 2 | repair |
| [0612e3ede179](dossiers/0612e3ede179.md) | `for all n >= 2: 4 * phi * omega + 2 * 2**omega + 1 >= n + n + 5` | certified_bounded (n < 120) | powers of 2 | repair |
| [3171ab63c44e](dossiers/3171ab63c44e.md) | `for all n >= 2: sigma * sigma - n * omega >= rad * sigma + 1` | certified_bounded (n < 120) | primes | repair |
| [9bb42a798048](dossiers/9bb42a798048.md) | `for all n >= 2: 2**omega * omega + 2 * sigma > tau + 2 * phi + 3` | certified_bounded (n < 120) | primes | repair |
| [1577a379ef7c](dossiers/1577a379ef7c.md) | `for all n >= 2: rad * n - 2 >= 4 * phi - 2` | certified_bounded (n < 120) | powers of 2 | enumerative |
| [224ae8fe2b98](dossiers/224ae8fe2b98.md) | `for all n >= 2: 2**omega + phi - 2 <= omega + n - 2` | certified_bounded (n < 120) | primes | repair |
| [530dfddc7073](dossiers/530dfddc7073.md) | `for all n >= 2: 4 * rad >= rad + 2 * 2**omega * omega + 2` | certified_bounded (n < 120) | 129 n, e.g. [2, 4, 6, 8, 12] | repair |
| [dd39c8829591](dossiers/dd39c8829591.md) | `for all n >= 3: 2 * n * 2**omega - 3 * omega * n - 1 <= phi * rad - 1` | certified_bounded (n < 120) | 128 n, e.g. [4, 6, 8, 12, 16] | enumerative |
| [4ec59c15bd1c](dossiers/4ec59c15bd1c.md) | `for all n >= 2: 2 * omega * sigma + 1 > tau + 2 * n` | certified_bounded (n < 120) | primes | enumerative |

## Rediscoveries of catalogued results

None.

## Settings

```json
{
  "n_refute": 5000,
  "min_boundary": 2,
  "lean_bound": 120,
  "lean_timeout": 120.0,
  "n_numeric": 1000000,
  "replicate_full": 2000,
  "replicate_samples": 300,
  "batch": 40,
  "repair_share": 0.3,
  "target": 11,
  "max_rounds": 100000,
  "max_minutes": 120.0,
  "seed": 0
}
```
