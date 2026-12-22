"""Translate propositions stated in words into Lean 4 propositions.

>>> from formalize import formalize
>>> result = formalize("Every even number greater than 2 is a sum of two primes.")
>>> if result.ok:
...     print(result.lean)

See :mod:`formalize.translate` for how a translation is checked, and for what
the checks can and cannot establish.
"""

from .lean import LeanProject, LeanReport
from .translate import Formalization, FormalizeError, Term, formalize

__all__ = ["Formalization", "FormalizeError", "LeanProject", "LeanReport", "Term", "formalize"]
