# p015 — Long-task difficulty transfers across agents, not across lengths (METR time-horizon run logs)

Code and outputs for `paper.md`.

* Data: METR public Time Horizon 1.1 (and 1.0) run logs, fetched at pinned commit
  `52cb829c7a2efb2d659285c4b1768d191d97f8d2` of github.com/METR/eval-analysis-public by `code/fetch_data.sh`.
  The data are METR's; this repository only re-analyses them.
* Run everything: `bash code/run_all.sh` (Python 3, numpy, scipy, pandas, matplotlib, pyyaml, torch, cvxpy+clarabel;
  about 5 hours on 4 CPU cores).
* Main new outputs (round 4):
  * `cross_agent_draws*.csv`, `cross_agent_summary.txt`, `cross_agent_table.csv`, `cross_agent_per_agent.csv`, `fig_cross_agent.png` — cross-agent vs cross-length forecasts, fold / chronological / release-date designs, 40 paired bootstrap draws (`22`, `28`; Sec. 5.2)
  * `anchor_dose.csv`, `anchor_dose_summary.txt` — how much long-task calibration the cross-agent forecast needs (`26`; Table 2)
  * `agent_length_interaction*.csv/txt`, `interaction_null.csv` — agent-specific elasticity vs release date with a shared non-parametric length map, and its null distribution (`27`, `29`; Sec. 5.3)
  * `power_sim.csv`, `power_sim_summary.txt` — power of the 20-agent shape test (`25`; Table 4); `h1_baseline.txt` (`30`)
  * `design_repl.csv`, `design_repl_summary.txt` — design comparison with tasks drawn with replacement (`23`; Table 5)
  * `bounds_free_location.csv`, `bounds_free_location_summary.txt` — 8/16/40 h success with location free below 4 h (`24`; Table 6)
  * `refit_boot_draws_part61.csv` — bootstrap draws 61–140, pooled by `21` (Table A1)
* Round-3 outputs:
  * `refit_boot_draws.csv`, `refit_boot_summary.txt` — full family bootstrap (60 draws) refitting every model; location/shape decomposition (Sec. 5.3–5.4)
  * `transfer_sim.csv`, `design_compare.csv`, `transfer_design_summary.txt` — decomposition under known truths; single-run vs replicate designs (Sec. 5.4–5.5)
  * `bounds_noswaa.csv` — 40 h bounds without SWAA (Sec. 5.6); `location_error_bands.csv`; `fig_transfer.png`
  * `code/fastnp.py` — fast NPMLE used by the round-3 scripts
* Round-2 outputs:
  * `duality_summary.txt`, `duality_npmle_k.csv`, `duality_moment_k.csv`, `duality_forecast.csv`, `duality_bounds.csv` — NPMLE-frailty elasticity, overidentification, short->long forecasts, LR bounds (Sec. 5.3–5.5)
  * `forecast_bootstrap.txt`, `forecast_task_preds.csv`, `forecast_subsets.txt` — task-level uncertainty and audit sensitivity of the forecast test (Sec. 5.4)
  * `hazard_map_summary.txt`, `hazard_map.csv`, `within_family.csv` — piecewise hazard-length map, within-family elasticity (Sec. 5.3–5.4)
  * `npmle_sim_summary.txt`, `misspec_summary.txt` — simulations (Sec. 5.6)
  * `crossed_summary.txt`, `crossed_agents.csv`, `task_audit.csv` — crossed agent x task model and task audit (Sec. 5.1, 5.3)
  * `passk_baselines_summary.txt`, `passk_H_brackets.csv` — retry baselines and Prop. 3 brackets (Sec. 5.2)
  * `fig_duality.png`
* Round-1 outputs (pooled families, H, Gaussian GLMMs, robustness) are retained and still referenced.
