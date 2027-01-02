"""leanpaper: Lean 4 proofs and human-readable papers, linked line by line.

Lean -> paper reads every goal state from Lean itself and writes one sentence
per proof step.  Paper -> Lean reassembles or formalises the proof, and the
result is always sent back through Lean, so a line is only ever marked
``verified`` when Lean accepted the code it is linked to *and* the formulas the
sentence states are the ones Lean reports at that step.
"""

__version__ = "0.1.0"
