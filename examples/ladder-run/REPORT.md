# ladder run

Stopped: **target reached** after 79.6 min. Target: 11 candidates awaiting expert review.

**Nothing in this report is a confirmed discovery.** "Awaiting expert review" means: passed L1-L5 and matched nothing in the local catalogue, which is small. Each still needs a literature search and an expert (L6).

**Follow-up pass (after the run above; 18,560 candidates, unchanged).** The run stopped with 11 candidates awaiting review, each tried in Lean and not proved. All 11 have since been proved for every n >= n0 in Lean 4 + Mathlib (standard axioms only: `propext`, `Classical.choice`, `Quot.sound`; no `sorry`, no `native_decide`), so they are now filed as `proved_from_known` and none awaits review. They are theorems derived from elementary facts, not discoveries, and no candidate of this run is confirmed. The counts below are the run's counts with those 11 moved; nothing else was re-run. What changed:

- Six facts were proved by hand and added to the fact library (`ladder/lean/LadderProofs/Facts.lean`): `phi_omega_succ` (n <= (omega + 1) phi), `rad_mul_omega_pow` (2^omega omega <= rad + 2), `tau_rad` (rad tau <= 2^omega n), `sigma_rad` (3 n 4^omega <= 4 rad sigma), `phi_rad_omega` (2 * 2^omega n <= phi rad + 3 omega n, n >= 2) and `rad_phi_omega` (3 rad + 5 <= 3 omega phi + 4 * 2^omega, n >= 2). The last two rest on `prime_set_shape`: a set of 1 to 4 distinct primes is (x+2), (y+3), (z+5), (v+7), and for 5 or more primes prod p <= card * prod (p - 1). Also `squarefree_or_tau` (rad = n, or 3 * 2^omega <= 2 tau).
- With those facts the pipeline's own prover (`nlinarith` over the fact library) proves 8 of the 11. Three of these 8 are equivalent to an added fact (734039769267 to `rad_mul_omega_pow`, dd39c8829591 to `phi_rad_omega`, 16da9dd6b616 to `rad_phi_omega`): for them the proof is the hand-written proof of that fact.
- The other 3 (530dfddc7073, 80cb31ec6956, 502f9c8d3c5b) have hand-written proofs from the facts, in `Facts.lean` as `survivor_<key>` and in their dossiers.
- Each of the 11 was climbed again through L2-L5 with this run's settings; the dossiers linked below are from that pass.

"Proved from known" means Lean 4 with Mathlib proved the statement for every n >= n0 from the fact library in ladder/lean: a theorem, and by construction not a discovery. "Derived from known" means the statement holds at every random point satisfying the catalogued facts but was not proved.

## Outcomes

| status | candidates |
| --- | --- |
| rejected_L2 | 18388 |
| rejected_L3 | 0 |
| rejected_L4 | 3 |
| rejected_L5 | 0 |
| rediscovery | 6 |
| proved_from_known | 141 |
| derived_from_known | 22 |
| awaiting_expert_review | 0 |
| **total** | 18560 |

## Why candidates were rejected

| level: reason | count |
| --- | --- |
| L2: counterexample | 10143 |
| L2: not tight enough: bound attained at fewer than 2 n | 3319 |
| L2: not tight: bound never attained in range | 3315 |
| L2: trivial: holds for arbitrary positive symbol values | 1207 |
| L2: sharp only at small n: bound not attained above n = 500 | 319 |
| L2: duplicate of an earlier candidate in this run | 85 |
| L4: counterexample in range | 3 |

## Awaiting expert review (L6)

None. The 11 that awaited review when the run stopped were proved in the follow-up pass; they are the first 11 rows of the next table.

## Proved for every n in Lean 4 + Mathlib, from the fact library

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [0612e3ede179](dossiers/0612e3ede179.md) | `for all n >= 2: 4 * phi * omega + 2 * 2**omega + 1 >= n + n + 5` | proved for all n (follow-up) | powers of 2 | repair |
| [530dfddc7073](dossiers/530dfddc7073.md) | `for all n >= 2: 4 * rad >= rad + 2 * 2**omega * omega + 2` | proved for all n (follow-up, hand-written proof) | 129 n, e.g. [2, 4, 6, 8, 12] | repair |
| [dd39c8829591](dossiers/dd39c8829591.md) | `for all n >= 3: 2 * n * 2**omega - 3 * omega * n - 1 <= phi * rad - 1` | proved for all n (follow-up) | 128 n, e.g. [4, 6, 8, 12, 16] | enumerative |
| [07fe5bd9497d](dossiers/07fe5bd9497d.md) | `for all n >= 2: omega * phi + tau * 2**omega > rad + omega + 1` | proved for all n (follow-up) | primes | enumerative |
| [603266ee9771](dossiers/603266ee9771.md) | `for all n >= 2: 2 * 2**omega * sigma > 2 * rad + tau * rad + 3` | proved for all n (follow-up) | primes | repair |
| [311319b2d382](dossiers/311319b2d382.md) | `for all n >= 2: 2 * rad * tau <= 2 * sigma * 2**omega - 4` | proved for all n (follow-up) | primes | repair |
| [65e5c7e7bdad](dossiers/65e5c7e7bdad.md) | `for all n >= 2: phi * omega + 2 >= rad - 2 * tau + 5` | proved for all n (follow-up) | primes | repair |
| [80cb31ec6956](dossiers/80cb31ec6956.md) | `for all n >= 2: 3 * n * tau + 2**omega * rad + 1 >= 4 * phi * 2**omega + 9` | proved for all n (follow-up, hand-written proof) | primes | repair |
| [502f9c8d3c5b](dossiers/502f9c8d3c5b.md) | `for all n >= 2: rad * sigma + rad >= phi * 2**omega + 3 * n * omega` | proved for all n (follow-up, hand-written proof) | powers of 2 | repair |
| [734039769267](dossiers/734039769267.md) | `for all n >= 3: 2**omega * omega - 2 <= rad` | proved for all n (follow-up) | 110 n, e.g. [6, 12, 18, 24, 36] | repair |
| [16da9dd6b616](dossiers/16da9dd6b616.md) | `for all n >= 3: 3 * rad - 3 * phi * omega < 4 * 2**omega - 4` | proved for all n (follow-up) | primes | repair |
| [43b0d578d3c3](dossiers/43b0d578d3c3.md) | `for all n >= 2: omega * sigma - 1 > rad - 1` | proved for all n | primes | repair |
| [8a65ceb2201c](dossiers/8a65ceb2201c.md) | `for all n >= 1: 2 * 2**omega * sigma - 3 * 2**omega + 2 >= 4 * omega * rad` | proved for all n | primes | repair |
| [59dd6f2ebd3c](dossiers/59dd6f2ebd3c.md) | `for all n >= 1: 3 * n * 2**omega - 3 * phi * omega > 3 * omega * rad + 2` | proved for all n | primes and 1 | repair |
| [e0b0f96375c4](dossiers/e0b0f96375c4.md) | `for all n >= 1: phi * 2**omega - 1 <= phi * tau - 1` | proved for all n | squarefree numbers | repair |
| [b780583d6815](dossiers/b780583d6815.md) | `for all n >= 1: 2 * rad * omega + omega + 1 <= sigma * tau` | proved for all n | primes and 1 | enumerative |
| [d3717e2fcebc](dossiers/d3717e2fcebc.md) | `for all n >= 2: rad * n > 2 * n - 1` | proved for all n | powers of 2 | repair |
| [2af5080ccfe7](dossiers/2af5080ccfe7.md) | `for all n >= 2: 2 * phi + 1 < 2 * sigma - 2` | proved for all n | primes | repair |
| [043e2e0902df](dossiers/043e2e0902df.md) | `for all n >= 3: omega - tau * 2**omega < 3 * 2**omega - 4 * 2**omega` | proved for all n | primes | enumerative |
| [5f536a8797f6](dossiers/5f536a8797f6.md) | `for all n >= 2: 2**omega - 1 <= 3 * tau - 5` | proved for all n | primes | repair |
| [44389b109ae2](dossiers/44389b109ae2.md) | `for all n >= 1: 2**omega * rad - rad >= 2**omega * 2**omega - 2` | proved for all n | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |
| [edb9b681fa26](dossiers/edb9b681fa26.md) | `for all n >= 2: tau * phi <= sigma * tau - 4` | proved for all n | primes | repair |
| [65de007a8b46](dossiers/65de007a8b46.md) | `for all n >= 2: 2**omega + 2 <= 3 * omega * rad - 2` | proved for all n | powers of 2 | repair |
| [f6d548b3036b](dossiers/f6d548b3036b.md) | `for all n >= 2: 3 * tau + tau >= 4 * omega + 4` | proved for all n | primes | repair |
| [69f96e3d37bd](dossiers/69f96e3d37bd.md) | `for all n >= 2: 4 * n + 1 <= 4 * sigma * omega + 2**omega * tau - 7` | proved for all n | primes | repair |
| [21e87845aebc](dossiers/21e87845aebc.md) | `for all n >= 2: phi * sigma + tau * omega + 1 > phi * sigma + 2` | proved for all n | primes | repair |
| [cff1dc0b405e](dossiers/cff1dc0b405e.md) | `for all n >= 3: 4 * tau > 2**omega + 5` | proved for all n | primes | repair |
| [503d0441f1af](dossiers/503d0441f1af.md) | `for all n >= 2: 4 * n - 2 <= 2 * 2**omega * 2**omega + rad * sigma - 8` | proved for all n | powers of 2 | repair |
| [818aa9d62aa6](dossiers/818aa9d62aa6.md) | `for all n >= 1: 2 * tau * n + 2 >= 2 * rad * tau + 2` | proved for all n | squarefree numbers | repair |
| [a60e75ca5c2b](dossiers/a60e75ca5c2b.md) | `for all n >= 2: phi * 2**omega + 2 * phi <= 2 * tau * sigma - 8` | proved for all n | primes | repair |
| [610d6633552e](dossiers/610d6633552e.md) | `for all n >= 2: omega <= tau * tau - 3` | proved for all n | primes | repair |
| [3ec9b520e4e4](dossiers/3ec9b520e4e4.md) | `for all n >= 2: n * 2**omega + 2 >= rad + n + 2` | proved for all n | primes | repair |
| [e2094a2d1811](dossiers/e2094a2d1811.md) | `for all n >= 2: omega <= 4 * rad - 7` | proved for all n | powers of 2 | repair |
| [611fffafb8b4](dossiers/611fffafb8b4.md) | `for all n >= 1: 3 * omega <= 2 * tau - 1` | proved for all n | primes | repair |
| [4fc4ef7be464](dossiers/4fc4ef7be464.md) | `for all n >= 2: sigma * 2**omega >= 2 * n + 2**omega` | proved for all n | primes | repair |
| [3a634753e544](dossiers/3a634753e544.md) | `for all n >= 1: 3 * omega * omega <= 2**omega * tau - 1` | proved for all n | primes and 1 | repair |
| [3171ab63c44e](dossiers/3171ab63c44e.md) | `for all n >= 2: sigma * sigma - n * omega >= rad * sigma + 1` | proved for all n | primes | repair |
| [3e287f75371c](dossiers/3e287f75371c.md) | `for all n >= 2: rad + 1 <= sigma` | proved for all n | primes | repair |
| [07ec254e6ac4](dossiers/07ec254e6ac4.md) | `for all n >= 3: 2 * omega * n - 1 >= 2 * phi + 1` | proved for all n | primes | repair |
| [5089ee817803](dossiers/5089ee817803.md) | `for all n >= 2: rad * 2**omega >= 4 * omega * omega` | proved for all n | powers of 2 | enumerative |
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
| [1577a379ef7c](dossiers/1577a379ef7c.md) | `for all n >= 2: rad * n - 2 >= 4 * phi - 2` | proved for all n | powers of 2 | enumerative |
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
| [1bcc928becc1](dossiers/1bcc928becc1.md) | `for all n >= 2: tau * sigma - 1 >= 2 * omega * rad + 1` | proved for all n | primes | repair |
| [cef17520a55b](dossiers/cef17520a55b.md) | `for all n >= 2: 2**omega + 1 <= rad + rad * 2**omega - 3` | proved for all n | powers of 2 | repair |
| [a205b1ea0de5](dossiers/a205b1ea0de5.md) | `for all n >= 2: 4 * omega * 2**omega - 2 < 2 * tau * tau - 1` | proved for all n | 288,365 n, e.g. [2, 3, 5, 6, 7] | enumerative |
| [d1342a404068](dossiers/d1342a404068.md) | `for all n >= 2: 2**omega * tau > 2 * omega + 1` | proved for all n | primes | repair |
| [7e4a6fed3849](dossiers/7e4a6fed3849.md) | `for all n >= 3: n * 2**omega <= n * tau` | proved for all n | squarefree numbers | enumerative |
| [4ec59c15bd1c](dossiers/4ec59c15bd1c.md) | `for all n >= 2: 2 * omega * sigma + 1 > tau + 2 * n` | proved for all n | primes | enumerative |
| [c1eee760b386](dossiers/c1eee760b386.md) | `for all n >= 2: rad >= 3 * omega - 1` | proved for all n | powers of 2 | enumerative |
| [ea9988e82139](dossiers/ea9988e82139.md) | `for all n >= 2: 2 * n * 2**omega + omega > 4 * phi - omega * 2**omega + 6` | proved for all n | primes | repair |
| [2dfebdfb0fea](dossiers/2dfebdfb0fea.md) | `for all n >= 3: 2 * tau * 2**omega > 3 * 2**omega + 1` | proved for all n | primes | enumerative |
| [a54b3aeadcac](dossiers/a54b3aeadcac.md) | `for all n >= 2: 2 * n + 1 <= sigma + sigma * omega - 1` | proved for all n | primes | enumerative |
| [31a39188448f](dossiers/31a39188448f.md) | `for all n >= 3: 2 * n * tau + 4 * 2**omega * tau + 1 > 4 * rad + tau * tau + 12` | proved for all n | primes | repair |
| [f18c9dfcbd85](dossiers/f18c9dfcbd85.md) | `for all n >= 3: 2**omega - 2 * rad - 2 <= 4 * rad - 12` | proved for all n | powers of 2 | repair |
| [636850e212ce](dossiers/636850e212ce.md) | `for all n >= 2: rad + rad - 2 < n * 2**omega - 1` | proved for all n | primes | repair |
| [bfcca2a32db5](dossiers/bfcca2a32db5.md) | `for all n >= 2: 3 * 2**omega * rad - 4 * rad - 1 > omega * omega + 1` | proved for all n | powers of 2 | repair |
| [1a1987e906a4](dossiers/1a1987e906a4.md) | `for all n >= 1: 3 * omega - omega <= rad` | proved for all n | 19 n, e.g. [2, 4, 8, 16, 32] | enumerative |
| [6bcffba3a97a](dossiers/6bcffba3a97a.md) | `for all n >= 3: phi + 3 * sigma < 2 * omega * omega + 4 * sigma - 3` | proved for all n | primes | repair |
| [3900e4871270](dossiers/3900e4871270.md) | `for all n >= 2: sigma * omega - 1 >= omega * phi + 1` | proved for all n | primes | repair |
| [2add5c98dd0c](dossiers/2add5c98dd0c.md) | `for all n >= 2: omega * omega <= rad * rad - 3` | proved for all n | powers of 2 | repair |
| [97c741822eae](dossiers/97c741822eae.md) | `for all n >= 1: tau >= 2 * omega` | proved for all n | 288,365 n, e.g. [2, 3, 5, 6, 7] | enumerative |
| [44933e06fae1](dossiers/44933e06fae1.md) | `for all n >= 2: 2**omega < 2 * rad - 1` | proved for all n | powers of 2 | repair |
| [9e73bf9b1f3a](dossiers/9e73bf9b1f3a.md) | `for all n >= 2: 2 * sigma * omega - rad * omega > sigma` | proved for all n | primes | repair |
| [2c7ee1459712](dossiers/2c7ee1459712.md) | `for all n >= 1: tau * omega - 2 >= 2 * omega - 2` | proved for all n | primes and 1 | enumerative |
| [4ab6a7fb6085](dossiers/4ab6a7fb6085.md) | `for all n >= 3: omega + 1 >= 4 * rad - 2 * n * 2**omega + 2` | proved for all n | primes | repair |
| [5f69d62e41fb](dossiers/5f69d62e41fb.md) | `for all n >= 2: tau + 3 * 2**omega * tau - 2 >= 3 * 2**omega + 6` | proved for all n | primes | repair |
| [fc41fae2d117](dossiers/fc41fae2d117.md) | `for all n >= 2: 2 * 2**omega * rad + omega <= 4 * rad * rad - 7` | proved for all n | powers of 2 | repair |
| [751f88190d4a](dossiers/751f88190d4a.md) | `for all n >= 2: 4 * rad * 2**omega <= 4 * sigma * tau - 8` | proved for all n | primes | repair |
| [029688700b8d](dossiers/029688700b8d.md) | `for all n >= 1: tau * 2**omega >= 3 * omega + 1` | proved for all n | primes and 1 | enumerative |
| [1a2ad417042a](dossiers/1a2ad417042a.md) | `for all n >= 3: 2**omega + tau <= 4 * omega * tau - 4` | proved for all n | primes | repair |
| [1143f221622b](dossiers/1143f221622b.md) | `for all n >= 2: 2 * rad * tau + rad * omega - 2 > 4 * tau - 1` | proved for all n | powers of 2 | enumerative |
| [0cceb5900278](dossiers/0cceb5900278.md) | `for all n >= 2: 2 * n <= tau * sigma - 2` | proved for all n | primes | repair |
| [b6a1277f39d0](dossiers/b6a1277f39d0.md) | `for all n >= 3: 3 * 2**omega * phi + 3 * rad + 1 >= 3 * n - 2**omega + 9` | proved for all n | powers of 2 | repair |
| [383466c00519](dossiers/383466c00519.md) | `for all n >= 2: 2**omega * phi - 1 <= 2**omega * n - 3` | proved for all n | primes | repair |
| [33a566f5677b](dossiers/33a566f5677b.md) | `for all n >= 1: 3 * omega - 1 <= 2 * rad - 2` | proved for all n | 19 n, e.g. [2, 4, 8, 16, 32] | repair |
| [21e23079e8a2](dossiers/21e23079e8a2.md) | `for all n >= 2: n <= omega * sigma - 1` | proved for all n | primes | repair |
| [aeae11bb49af](dossiers/aeae11bb49af.md) | `for all n >= 3: rad >= 2 * tau - rad * tau + 2` | proved for all n | powers of 2 | enumerative |
| [8e15a5306c2a](dossiers/8e15a5306c2a.md) | `for all n >= 3: phi * 2**omega < tau * n - 1` | proved for all n | primes | repair |
| [c48d6a96f44a](dossiers/c48d6a96f44a.md) | `for all n >= 2: 4 * tau * 2**omega + 1 >= 2 * 2**omega * 2**omega + 9` | proved for all n | primes | repair |
| [3a301fe39812](dossiers/3a301fe39812.md) | `for all n >= 2: 2 * 2**omega * sigma >= 2 * phi * 2**omega + 8` | proved for all n | primes | repair |
| [ec7014c5a223](dossiers/ec7014c5a223.md) | `for all n >= 2: rad + 2 * 2**omega * 2**omega + 1 <= 4 * rad * rad - 5` | proved for all n | powers of 2 | repair |
| [bd00c80d8aac](dossiers/bd00c80d8aac.md) | `for all n >= 2: 4 * omega * n - 1 > 3 * n + rad - 2` | proved for all n | primes | repair |
| [951bceaf66ff](dossiers/951bceaf66ff.md) | `for all n >= 2: 4 * phi <= 2 * phi * tau` | proved for all n | primes | enumerative |
| [469214d2b5c1](dossiers/469214d2b5c1.md) | `for all n >= 2: 2 * phi - 2 <= 2**omega * sigma - 6` | proved for all n | primes | repair |
| [8cc9dcb122bd](dossiers/8cc9dcb122bd.md) | `for all n >= 2: 4 * omega + sigma * 2**omega >= 2 * rad * omega + 6` | proved for all n | primes | repair |
| [e64dc2187064](dossiers/e64dc2187064.md) | `for all n >= 2: n + omega * n > 2 * phi + 1` | proved for all n | primes | repair |
| [0a4d90107cfc](dossiers/0a4d90107cfc.md) | `for all n >= 2: omega * 2**omega < tau * 2**omega - 1` | proved for all n | primes | repair |
| [ba671e2ee2b7](dossiers/ba671e2ee2b7.md) | `for all n >= 2: 2 * rad - 1 <= sigma * 2**omega + 4 * tau * omega - 11` | proved for all n | primes | repair |
| [8f1127b6d01e](dossiers/8f1127b6d01e.md) | `for all n >= 2: 3 * 2**omega + 2 < 4 * tau + 3 * omega * tau - 5` | proved for all n | primes | repair |
| [1f5f98d94f91](dossiers/1f5f98d94f91.md) | `for all n >= 2: 4 * tau * tau >= 2**omega + 14` | proved for all n | primes | repair |
| [1ef1bf1c5faa](dossiers/1ef1bf1c5faa.md) | `for all n >= 2: 2 * omega * rad + 2 <= 3 * rad * omega` | proved for all n | powers of 2 | enumerative |
| [373af1cc9b8a](dossiers/373af1cc9b8a.md) | `for all n >= 3: phi + 2**omega <= sigma` | proved for all n | primes | repair |
| [426516aa24b9](dossiers/426516aa24b9.md) | `for all n >= 2: n * tau + 1 > 2**omega * rad` | proved for all n | squarefree numbers | enumerative |
| [085dedc3103c](dossiers/085dedc3103c.md) | `for all n >= 3: tau * sigma + sigma * tau - 2 >= 4 * n * omega - 3 * 2**omega + 8` | proved for all n | primes | repair |
| [dfa5a71858d7](dossiers/dfa5a71858d7.md) | `for all n >= 3: 2 * phi - 1 <= tau * n - 3` | proved for all n | primes | repair |
| [335127f03843](dossiers/335127f03843.md) | `for all n >= 2: 3 * 2**omega * rad >= 2**omega + 4 * 2**omega + 2` | proved for all n | powers of 2 | repair |
| [ef222da748a9](dossiers/ef222da748a9.md) | `for all n >= 2: 4 * 2**omega + 3 * omega - 1 <= 4 * 2**omega * rad - 6` | proved for all n | powers of 2 | repair |
| [15c16e6de830](dossiers/15c16e6de830.md) | `for all n >= 2: sigma - omega >= phi + 1` | proved for all n | primes | repair |
| [62a96611fb9a](dossiers/62a96611fb9a.md) | `for all n >= 3: 2 * n * omega + phi * 2**omega - 2 <= 2 * phi + rad * n - 2` | proved for all n | powers of 2 | repair |
| [db6df5bf2c8d](dossiers/db6df5bf2c8d.md) | `for all n >= 2: 2 * sigma + omega * 2**omega + 1 > 2 * phi - 4 * 2**omega + 14` | proved for all n | primes | repair |
| [f1ad7d2593b8](dossiers/f1ad7d2593b8.md) | `for all n >= 2: 2**omega * omega - 3 * tau + 1 < 3 * 2**omega * tau - 14` | proved for all n | primes | repair |
| [40617f8dfb60](dossiers/40617f8dfb60.md) | `for all n >= 2: n * 2**omega < n * rad + 2 * rad - 3` | proved for all n | powers of 2 | repair |
| [af5846d456c0](dossiers/af5846d456c0.md) | `for all n >= 2: 2**omega * tau <= rad * tau + 2**omega - 2` | proved for all n | powers of 2 | repair |
| [0ef2e8f61ce5](dossiers/0ef2e8f61ce5.md) | `for all n >= 2: sigma * 2**omega + tau > 2 * rad + 3` | proved for all n | primes | repair |
| [26716083ab0c](dossiers/26716083ab0c.md) | `for all n >= 2: 2 * omega * omega + rad * omega + 2 > 3 * omega + 2` | proved for all n | powers of 2 | repair |
| [5d3b7d383ac2](dossiers/5d3b7d383ac2.md) | `for all n >= 1: 2**omega * phi - 1 <= rad * phi - 1` | proved for all n | powers of 2 | repair |
| [a1c5a6f38ba2](dossiers/a1c5a6f38ba2.md) | `for all n >= 1: 2 * omega < rad * omega + 1` | proved for all n | powers of 2 | enumerative |
| [06489fe17729](dossiers/06489fe17729.md) | `for all n >= 1: 2 * tau * rad + 4 * omega - 1 >= omega * 2**omega + 4 * omega * tau + 1` | proved for all n | powers of 2 | repair |
| [cd01228acc65](dossiers/cd01228acc65.md) | `for all n >= 3: 3 * tau * n >= 4 * rad + 2 * omega * rad` | proved for all n | primes | repair |
| [830b84652105](dossiers/830b84652105.md) | `for all n >= 2: omega + 1 < 3 * rad - 3` | proved for all n | powers of 2 | repair |
| [90bf73c7317b](dossiers/90bf73c7317b.md) | `for all n >= 3: 3 * 2**omega + sigma >= rad + 7` | proved for all n | primes | repair |
| [13a1bf49627f](dossiers/13a1bf49627f.md) | `for all n >= 2: 3 * sigma + 4 * omega * omega - 1 <= 2**omega * tau + 3 * sigma - 1` | proved for all n | 288,365 n, e.g. [2, 3, 5, 6, 7] | repair |
| [6036fedcad79](dossiers/6036fedcad79.md) | `for all n >= 3: 2 * rad > omega + 2` | proved for all n | powers of 2 | repair |
| [851fb9e0c246](dossiers/851fb9e0c246.md) | `for all n >= 2: 3 * 2**omega + 2 * phi < tau * 2**omega + sigma * tau - 1` | proved for all n | primes | repair |

## Rediscoveries of catalogued results

| key | statement | Lean | equality set (n <= 1,000,000) | origin |
| --- | --- | --- | --- | --- |
| [7a25f590f351](dossiers/7a25f590f351.md) = `rad_upper` | `for all n >= 1: 3 * rad <= 3 * n` | proved for all n | squarefree numbers | enumerative |
| [5b6af913faaf](dossiers/5b6af913faaf.md) = `phi_upper` | `for all n >= 2: n + 2 >= phi + 3` | proved for all n | primes | repair |
| [e2859ea9d8c1](dossiers/e2859ea9d8c1.md) = `rad_omega` | `for all n >= 2: rad + 1 >= 2**omega + 1` | proved for all n | powers of 2 | repair |
| [10768340303d](dossiers/10768340303d.md) = `sigma_lower` | `for all n >= 2: sigma >= n + 1` | proved for all n | primes | repair |
| [4699919adec1](dossiers/4699919adec1.md) = `tau_omega` | `for all n >= 2: tau + 1 >= 2**omega + 1` | proved for all n | squarefree numbers | repair |
| [1e9e2fb3fc55](dossiers/1e9e2fb3fc55.md) = `phi_omega` | `for all n >= 2: 2 * n - 2 < 2 * phi * 2**omega - 1` | proved for all n | powers of 2 | enumerative |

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
  "max_minutes": 150.0,
  "seed": 0
}
```
