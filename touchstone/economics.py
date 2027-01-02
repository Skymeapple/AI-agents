"""When is a verifier worth paying for? A two-line model, kept explicit.

Accepting a right item earns 1, accepting a wrong one costs ``loss``, drawing
another item costs nothing (the premise under test: generation is free). Items
are right with probability ``p``; the verifier accepts every right item and a
wrong one with probability ``false_pass``. All inputs are supplied by the
caller and none is an estimate of a real market.
"""

from __future__ import annotations


def precision(p: float, false_pass: float) -> float:
    """Share of accepted items that are right. Does not depend on volume."""
    return p / (p + (1 - p) * false_pass)


def value(p: float, false_pass: float, loss: float) -> float:
    """Best achievable value per accepted item; 0 means decline to ship."""
    right = precision(p, false_pass)
    return max(0.0, right - (1 - right) * loss)


def verifier_value(p: float, false_pass: float, loss: float) -> float:
    """Most a buyer would pay per shipped item, over shipping unchecked."""
    return value(p, false_pass, loss) - value(p, 1.0, loss)


def table(false_pass: float, ps=(0.1, 0.5, 0.9, 0.99, 0.999), losses=(0, 1, 10, 100, 1000)) -> dict:
    return {str(loss): {str(p): verifier_value(p, false_pass, loss) for p in ps} for loss in losses}
