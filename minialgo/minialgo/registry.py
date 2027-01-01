"""全部场景的登记表。``run.py`` 与测试都从这里取。"""

from __future__ import annotations

from .harness import Scenario
from .scenarios.bio_motif import MotifDetection
from .scenarios.chem_arrhenius import ArrheniusRate
from .scenarios.climate_ebm import EnergyBalance
from .scenarios.ctrl_cartpole import CartPole
from .scenarios.epi_sir_peak import SIRPeak
from .scenarios.fin_option import OptionPricing
from .scenarios.opt_binpacking import OnlineBinPacking
from .scenarios.physics_pendulum import PendulumPeriod
from .scenarios.sched_tardiness import WeightedTardiness
from .scenarios.signal_frequency import FrequencyEstimation

SCENARIOS: tuple[type[Scenario], ...] = (
    PendulumPeriod,
    ArrheniusRate,
    MotifDetection,
    SIRPeak,
    EnergyBalance,
    FrequencyEstimation,
    WeightedTardiness,
    OnlineBinPacking,
    CartPole,
    OptionPricing,
)


def by_key(key: str) -> Scenario:
    """按 ``key`` 取一个场景实例。"""
    for cls in SCENARIOS:
        if cls.key == key:
            return cls()
    raise KeyError(f"未知场景：{key}；可选：{', '.join(c.key for c in SCENARIOS)}")
