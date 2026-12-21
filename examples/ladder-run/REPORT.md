# ladder run

Stopped: **target reached** after 11.4 min. Target: 11 candidates awaiting expert review.

**Nothing in this report is a confirmed discovery.** "Awaiting expert review" means: passed L1-L5 and matched nothing in the local catalogue, which is small. Each still needs a literature search and an expert (L6).

"Proved from known" means Lean 4 with Mathlib proved the statement for every n >= n0 from the fact library in ladder/lean: a theorem, and by construction not a discovery. "Derived from known" means the statement holds at every random point satisfying the catalogued facts but was not proved.

## Outcomes

| status | candidates |
| --- | --- |
| rejected_L2 | 8145 |
| rejected_L3 | 0 |
| rejected_L4 | 2 |
| rejected_L5 | 0 |
| rediscovery | 4 |
| proved_from_known | 60 |
| derived_from_known | 18 |
| awaiting_expert_review | 11 |
| **total** | 8240 |

## Why candidates were rejected

| level: reason | count |
| --- | --- |
| L2: counterexample | 4471 |
| L2: not tight: bound never attained in range | 1480 |
| L2: not tight enough: bound attained at fewer than 2 n | 1462 |
| L2: trivial: holds for arbitrary positive symbol values | 549 |
| L2: sharp only at small n: bound not attained above n = 500 | 153 |
| L2: duplicate of an earlier candidate in this run | 30 |
| L4: counterexample in range | 2 |

## Awaiting expert review (L6)

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [44389b109ae2](dossiers/44389b109ae2.md) | `for all n >= 1: 2**omega * rad - rad >= 2**omega * 2**omega - 2` | n < 120 | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |
| [503d0441f1af](dossiers/503d0441f1af.md) | `for all n >= 2: 4 * n - 2 <= 2 * 2**omega * 2**omega + rad * sigma - 8` | n < 120 | powers of 2 | repair |
| [0612e3ede179](dossiers/0612e3ede179.md) | `for all n >= 2: 4 * phi * omega + 2 * 2**omega + 1 >= n + n + 5` | n < 120 | powers of 2 | repair |
| [1577a379ef7c](dossiers/1577a379ef7c.md) | `for all n >= 2: rad * n - 2 >= 4 * phi - 2` | n < 120 | powers of 2 | enumerative |
| [530dfddc7073](dossiers/530dfddc7073.md) | `for all n >= 2: 4 * rad >= rad + 2 * 2**omega * omega + 2` | n < 120 | 129 n, e.g. [2, 4, 6, 8, 12] | repair |
| [dd39c8829591](dossiers/dd39c8829591.md) | `for all n >= 3: 2 * n * 2**omega - 3 * omega * n - 1 <= phi * rad - 1` | n < 120 | 128 n, e.g. [4, 6, 8, 12, 16] | enumerative |
| [4ef1cab5006d](dossiers/4ef1cab5006d.md) | `for all n >= 2: 2 * phi * 2**omega <= n * rad` | n < 120 | powers of 2 | repair |
| [c1eee760b386](dossiers/c1eee760b386.md) | `for all n >= 2: rad >= 3 * omega - 1` | n < 120 | powers of 2 | enumerative |
| [07fe5bd9497d](dossiers/07fe5bd9497d.md) | `for all n >= 2: omega * phi + tau * 2**omega > rad + omega + 1` | n < 120 | primes | enumerative |
| [603266ee9771](dossiers/603266ee9771.md) | `for all n >= 2: 2 * 2**omega * sigma > 2 * rad + tau * rad + 3` | n < 120 | primes | repair |
| [a68a233ae431](dossiers/a68a233ae431.md) | `for all n >= 1: n * 2**omega - 2 * omega - 1 >= sigma - 2` | n < 120 | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |

## Proved for every n in Lean 4 + Mathlib, from the fact library

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [43b0d578d3c3](dossiers/43b0d578d3c3.md) | `for all n >= 2: omega * sigma - 1 > rad - 1` | proved for all n | primes | repair |
| [e0b0f96375c4](dossiers/e0b0f96375c4.md) | `for all n >= 1: phi * 2**omega - 1 <= phi * tau - 1` | proved for all n | squarefree numbers | repair |
| [d3717e2fcebc](dossiers/d3717e2fcebc.md) | `for all n >= 2: rad * n > 2 * n - 1` | proved for all n | powers of 2 | repair |
| [2af5080ccfe7](dossiers/2af5080ccfe7.md) | `for all n >= 2: 2 * phi + 1 < 2 * sigma - 2` | proved for all n | primes | repair |
| [043e2e0902df](dossiers/043e2e0902df.md) | `for all n >= 3: omega - tau * 2**omega < 3 * 2**omega - 4 * 2**omega` | proved for all n | primes | enumerative |
| [5f536a8797f6](dossiers/5f536a8797f6.md) | `for all n >= 2: 2**omega - 1 <= 3 * tau - 5` | proved for all n | primes | repair |
| [edb9b681fa26](dossiers/edb9b681fa26.md) | `for all n >= 2: tau * phi <= sigma * tau - 4` | proved for all n | primes | repair |
| [65de007a8b46](dossiers/65de007a8b46.md) | `for all n >= 2: 2**omega + 2 <= 3 * omega * rad - 2` | proved for all n | powers of 2 | repair |
| [f6d548b3036b](dossiers/f6d548b3036b.md) | `for all n >= 2: 3 * tau + tau >= 4 * omega + 4` | proved for all n | primes | repair |
| [69f96e3d37bd](dossiers/69f96e3d37bd.md) | `for all n >= 2: 4 * n + 1 <= 4 * sigma * omega + 2**omega * tau - 7` | proved for all n | primes | repair |
| [21e87845aebc](dossiers/21e87845aebc.md) | `for all n >= 2: phi * sigma + tau * omega + 1 > phi * sigma + 2` | proved for all n | primes | repair |
| [cff1dc0b405e](dossiers/cff1dc0b405e.md) | `for all n >= 3: 4 * tau > 2**omega + 5` | proved for all n | primes | repair |
| [818aa9d62aa6](dossiers/818aa9d62aa6.md) | `for all n >= 1: 2 * tau * n + 2 >= 2 * rad * tau + 2` | proved for all n | squarefree numbers | repair |
| [a60e75ca5c2b](dossiers/a60e75ca5c2b.md) | `for all n >= 2: phi * 2**omega + 2 * phi <= 2 * tau * sigma - 8` | proved for all n | primes | repair |
| [610d6633552e](dossiers/610d6633552e.md) | `for all n >= 2: omega <= tau * tau - 3` | proved for all n | primes | repair |
| [3ec9b520e4e4](dossiers/3ec9b520e4e4.md) | `for all n >= 2: n * 2**omega + 2 >= rad + n + 2` | proved for all n | primes | repair |
| [e2094a2d1811](dossiers/e2094a2d1811.md) | `for all n >= 2: omega <= 4 * rad - 7` | proved for all n | powers of 2 | repair |
| [4fc4ef7be464](dossiers/4fc4ef7be464.md) | `for all n >= 2: sigma * 2**omega >= 2 * n + 2**omega` | proved for all n | primes | repair |
| [3171ab63c44e](dossiers/3171ab63c44e.md) | `for all n >= 2: sigma * sigma - n * omega >= rad * sigma + 1` | proved for all n | primes | repair |
| [3e287f75371c](dossiers/3e287f75371c.md) | `for all n >= 2: rad + 1 <= sigma` | proved for all n | primes | repair |
| [07ec254e6ac4](dossiers/07ec254e6ac4.md) | `for all n >= 3: 2 * omega * n - 1 >= 2 * phi + 1` | proved for all n | primes | repair |
| [b1d087b7268d](dossiers/b1d087b7268d.md) | `for all n >= 2: 2**omega - 1 <= 2 * omega * tau - 3` | proved for all n | primes | repair |
| [f2337df9a637](dossiers/f2337df9a637.md) | `for all n >= 2: 2**omega - 1 >= 2**omega * omega - 3 * rad * rad + 11` | proved for all n | powers of 2 | repair |
| [9bb42a798048](dossiers/9bb42a798048.md) | `for all n >= 2: 2**omega * omega + 2 * sigma > tau + 2 * phi + 3` | proved for all n | primes | repair |
| [a783be5e03ba](dossiers/a783be5e03ba.md) | `for all n >= 3: phi <= omega + sigma - 3` | proved for all n | primes | repair |
| [bb8e10e8ffc3](dossiers/bb8e10e8ffc3.md) | `for all n >= 3: 2**omega <= omega * tau` | proved for all n | primes | enumerative |
| [c41c15a21c5b](dossiers/c41c15a21c5b.md) | `for all n >= 3: 2 * rad * rad - 1 > omega + 5` | proved for all n | powers of 2 | repair |
| [ac822d500bed](dossiers/ac822d500bed.md) | `for all n >= 3: omega - 2 <= rad - 3` | proved for all n | powers of 2 | repair |
| [3f901e5e1318](dossiers/3f901e5e1318.md) | `for all n >= 2: sigma * omega - 2 >= omega * n - 1` | proved for all n | primes | enumerative |
| [7aa70eac123e](dossiers/7aa70eac123e.md) | `for all n >= 2: 4 * rad * 2**omega > 3 * 2**omega * 2**omega + 3` | proved for all n | powers of 2 | repair |
| [1209975fcb05](dossiers/1209975fcb05.md) | `for all n >= 3: phi - 2 <= sigma * tau - phi - 6` | proved for all n | primes | repair |
| [9a20302ad7ff](dossiers/9a20302ad7ff.md) | `for all n >= 2: tau * n <= sigma * tau - 2` | proved for all n | primes | repair |
| [c0bcf550fc25](dossiers/c0bcf550fc25.md) | `for all n >= 2: 2 * tau * tau + 2 >= 4 * 2**omega + 2` | proved for all n | primes | repair |
| [999aa2276326](dossiers/999aa2276326.md) | `for all n >= 2: 3 * rad - 1 >= 2**omega + 3` | proved for all n | powers of 2 | repair |
| [4092f5a19eb7](dossiers/4092f5a19eb7.md) | `for all n >= 2: 2**omega * sigma + 2**omega + 2 >= 2 * rad + 6` | proved for all n | primes | repair |
| [ea61999fd0cd](dossiers/ea61999fd0cd.md) | `for all n >= 2: 2**omega + 1 <= 2 * tau - 1` | proved for all n | primes | repair |
| [822f1c88d68a](dossiers/822f1c88d68a.md) | `for all n >= 2: rad + omega * n > n + 1` | proved for all n | powers of 2 | repair |
| [b0fba8db40e4](dossiers/b0fba8db40e4.md) | `for all n >= 2: 2 * 2**omega * rad - 1 > omega + 2**omega * omega + 3` | proved for all n | powers of 2 | repair |
| [1375c5a244d9](dossiers/1375c5a244d9.md) | `for all n >= 2: 3 * omega - 1 >= 2**omega - 2 * tau + 4` | proved for all n | primes | repair |
| [59a3ae7ee3d1](dossiers/59a3ae7ee3d1.md) | `for all n >= 2: 2 * rad + 2**omega + 1 <= sigma * tau + 1` | proved for all n | primes | repair |
| [d637bb623abf](dossiers/d637bb623abf.md) | `for all n >= 2: tau * n + 2 > 2 * n + 1` | proved for all n | primes | repair |
| [c0199e7983b2](dossiers/c0199e7983b2.md) | `for all n >= 2: omega * sigma > phi + 1` | proved for all n | primes | repair |
| [bb2b256572d0](dossiers/bb2b256572d0.md) | `for all n >= 2: tau + 4 * tau * omega - 1 >= 3 * 2**omega + 3` | proved for all n | primes | repair |
| [26df7c8b806b](dossiers/26df7c8b806b.md) | `for all n >= 2: 4 * rad * rad - 2 >= 4 * 2**omega + 6` | proved for all n | powers of 2 | repair |
| [f8d25e849051](dossiers/f8d25e849051.md) | `for all n >= 2: rad * omega <= sigma * omega - 1` | proved for all n | primes | repair |
| [fbc4fc5c02bb](dossiers/fbc4fc5c02bb.md) | `for all n >= 3: omega * omega - 1 <= 3 * omega * rad - 6` | proved for all n | powers of 2 | repair |
| [ebba1cc2ed11](dossiers/ebba1cc2ed11.md) | `for all n >= 2: tau * omega + 2**omega * tau >= 2 * tau + 2` | proved for all n | primes | repair |
| [832ec45f96e9](dossiers/832ec45f96e9.md) | `for all n >= 1: 3 * omega <= omega * rad + 1` | proved for all n | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |
| [8836152f4d75](dossiers/8836152f4d75.md) | `for all n >= 2: omega + 2 < rad * rad` | proved for all n | powers of 2 | repair |
| [cef17520a55b](dossiers/cef17520a55b.md) | `for all n >= 2: 2**omega + 1 <= rad + rad * 2**omega - 3` | proved for all n | powers of 2 | repair |
| [d1342a404068](dossiers/d1342a404068.md) | `for all n >= 2: 2**omega * tau > 2 * omega + 1` | proved for all n | primes | repair |
| [7e4a6fed3849](dossiers/7e4a6fed3849.md) | `for all n >= 3: n * 2**omega <= n * tau` | proved for all n | squarefree numbers | enumerative |
| [4ec59c15bd1c](dossiers/4ec59c15bd1c.md) | `for all n >= 2: 2 * omega * sigma + 1 > tau + 2 * n` | proved for all n | primes | enumerative |
| [ea9988e82139](dossiers/ea9988e82139.md) | `for all n >= 2: 2 * n * 2**omega + omega > 4 * phi - omega * 2**omega + 6` | proved for all n | primes | repair |
| [2dfebdfb0fea](dossiers/2dfebdfb0fea.md) | `for all n >= 3: 2 * tau * 2**omega > 3 * 2**omega + 1` | proved for all n | primes | enumerative |
| [a54b3aeadcac](dossiers/a54b3aeadcac.md) | `for all n >= 2: 2 * n + 1 <= sigma + sigma * omega - 1` | proved for all n | primes | enumerative |
| [31a39188448f](dossiers/31a39188448f.md) | `for all n >= 3: 2 * n * tau + 4 * 2**omega * tau + 1 > 4 * rad + tau * tau + 12` | proved for all n | primes | repair |
| [f18c9dfcbd85](dossiers/f18c9dfcbd85.md) | `for all n >= 3: 2**omega - 2 * rad - 2 <= 4 * rad - 12` | proved for all n | powers of 2 | repair |
| [636850e212ce](dossiers/636850e212ce.md) | `for all n >= 2: rad + rad - 2 < n * 2**omega - 1` | proved for all n | primes | repair |
| [bfcca2a32db5](dossiers/bfcca2a32db5.md) | `for all n >= 2: 3 * 2**omega * rad - 4 * rad - 1 > omega * omega + 1` | proved for all n | powers of 2 | repair |

## Rediscoveries of catalogued results

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [7a25f590f351](dossiers/7a25f590f351.md) = `rad_upper` | `for all n >= 1: 3 * rad <= 3 * n` | proved for all n | squarefree numbers | enumerative |
| [5b6af913faaf](dossiers/5b6af913faaf.md) = `phi_upper` | `for all n >= 2: n + 2 >= phi + 3` | proved for all n | primes | repair |
| [e2859ea9d8c1](dossiers/e2859ea9d8c1.md) = `rad_omega` | `for all n >= 2: rad + 1 >= 2**omega + 1` | proved for all n | powers of 2 | repair |
| [10768340303d](dossiers/10768340303d.md) = `sigma_lower` | `for all n >= 2: sigma >= n + 1` | proved for all n | primes | repair |

## Settings

```json
{
  "n_refute": 5000,
  "min_boundary": 2,
  "lean_bound": 120,
  "lean_timeout": 120.0,
  "mathlib_timeout": 1800.0,
  "n_numeric": 1000000,
  "replicate_full": 2000,
  "replicate_samples": 300,
  "batch": 40,
  "repair_share": 0.3,
  "target": 11,
  "max_rounds": 100000,
  "max_minutes": 110,
  "seed": 0
}
```
