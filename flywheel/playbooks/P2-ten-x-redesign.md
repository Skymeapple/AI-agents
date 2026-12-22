# P2 Ten-x redesign of a product or system

**Use for:** "redesign X from scratch for 10x growth / performance / cost".
**Past runs:** chip HX-10, EV WREN, rocket Tern, 3D printer HEARTH/FORGE-10, smart speaker
Atrium, home appliances ORRIN, Amazon smart products Volt + Aura, robot arm, RC car.
**Default output:** design page + simulation code + leadership deck; video only if asked.

1. **Name the metric that 10x applies to** (energy per km, $/kg, units sold, latency) and the
   baseline product with its sourced figure. One metric, not five.
2. **Decompose into bottleneck factors** whose product gives the metric. Each factor gets
   a physical or market limit with a source. This shows the honest ceiling up front (K1).
3. **Design** for the factors with headroom: architecture, parts, bill of materials with
   prices sourced or marked assumed.
4. **Simulate** the design (physics model or Monte Carlo over the uncertain inputs). Tie
   inputs that move together (e.g. ad spend → units). Report a distribution, not a point.
5. **Verdict against 10x** in the first line: reached, or the multiple achieved and the
   binding constraint. Name what an engineering team must confirm.
6. **Write back:** the achieved multiple and binding constraint as a finding tagged
   `product-10x`; this keeps K1 up to date.

**Success criterion template:** simulated metric distribution vs sourced baseline, with the
binding constraint identified.
