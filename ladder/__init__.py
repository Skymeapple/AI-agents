"""ladder: a six-level verification ladder for machine-generated conjectures.

A conjecture climbs one level at a time and stops at the first level it fails::

    L1 propose     generators (enumerative, repair, optional LLM) write candidates
    L2 refute      exact counterexample search over a finite range
    L3 Lean 4      the Lean kernel re-checks the claim, independently of Python
    L4 numerics    large-range test, tightness and equality-set statistics
    L5 replicate   second implementation + comparison with a cited catalogue
    L6 review      a human expert decides; the system never confirms itself

The design follows one rule: a level may only *reject* or *pass on*; nothing
that generated a candidate is allowed to judge it. See README.md, section
"ladder".
"""
