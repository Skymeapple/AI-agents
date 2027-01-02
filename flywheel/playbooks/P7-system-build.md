# P7 Device OS and control algorithms

**Use for:** "build the operating system and control algorithms for <device>".
**Past runs:** washer OS (unit, sim, emulated chip, fuzz, static analysis), AC fleet of 100
homes, robovac mapping, AV L3 1000 scenarios, exoskeleton console, OrbitOS satellite.
**Default output:** repository folder with tests, a verification report, a short demo.

1. Requirements as testable statements (safety first: what must never happen).
2. Layered build: hardware abstraction → control loops → scheduler → app logic.
3. Verification ladder: unit → simulated plant → fleet/scenario campaign (≥100 cases) →
   fuzz. Report pass counts and every failure class.
4. Commit to the repo (W1). The verification report is the deliverable; demo video optional.
