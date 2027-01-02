import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Real.Hyperreal

/-! # The increment theorem -/

open Filter Topology Hyperreal

namespace Thousand.Increment

/-- The natural extension of a real function to the hyperreal numbers. -/
noncomputable def ext (f : ℝ → ℝ) : ℝ* → ℝ* := Filter.Germ.map f

lemma ext_ofSeq (f : ℝ → ℝ) (u : ℕ → ℝ) : ext f (ofSeq u) = ofSeq (f ∘ u) := rfl

/-- On real numbers the natural extension is the given function. -/
lemma ext_coe (f : ℝ → ℝ) (x : ℝ) : ext f x = (f x : ℝ*) := rfl

/-- A hyperreal number is infinitesimal if its absolute value is smaller than every positive real number. -/
def IsInfinitesimal (d : ℝ*) : Prop := ∀ r : ℝ, 0 < r → |d| < (r : ℝ*)

lemma isInfinitesimal_ofSeq {u : ℕ → ℝ} : IsInfinitesimal (ofSeq u) ↔ Tendsto u (hyperfilter ℕ) (𝓝 0) := by
  have h1 : ∀ r : ℝ, |ofSeq u| < (r : ℝ*) ↔ ∀ᶠ n in hyperfilter ℕ, |u n| < r := fun r => by
    rw [abs_lt]
    have h2 : (-(r : ℝ*)) = ofSeq fun _ => -r := rfl
    have h3 : (r : ℝ*) = ofSeq fun _ => r := rfl
    rw [h2, h3, ofSeq_lt_ofSeq, ofSeq_lt_ofSeq, ← eventually_and]
    simp only [abs_lt]
  simp only [IsInfinitesimal, h1]
  rw [Metric.tendsto_nhds]
  simp [Real.dist_eq]

/-- Q6015420, **Increment theorem** (nonstandard analysis): let `f` be differentiable at the real number `x` and let `d` be an
infinitesimal hyperreal number. Then `f(x + d) - f(x) = f'(x) d + e d` for some infinitesimal `e`. -/
theorem increment {f : ℝ → ℝ} {x : ℝ} (hf : DifferentiableAt ℝ f x) {d : ℝ*} (hd : IsInfinitesimal d) :
    ∃ e : ℝ*, IsInfinitesimal e ∧ ext f (x + d) - ext f x = ((deriv f x : ℝ) : ℝ*) * d + e * d := by
  obtain ⟨u, rfl⟩ := ofSeq_surjective d
  rw [isInfinitesimal_ofSeq] at hd
  let v : ℕ → ℝ := fun n => if u n = 0 then 0 else (f (x + u n) - f x) / u n - deriv f x
  refine ⟨ofSeq v, isInfinitesimal_ofSeq.2 ?_, ?_⟩
  · have h1 : Tendsto (fun h : ℝ => if h = 0 then 0 else (f (x + h) - f x) / h - deriv f x) (𝓝 0) (𝓝 0) := by
      rw [tendsto_iff_norm_sub_tendsto_zero]
      have h2 := (hasDerivAt_iff_tendsto_slope_zero.1 hf.hasDerivAt).sub_const (deriv f x)
      rw [sub_self, tendsto_iff_norm_sub_tendsto_zero, Metric.tendsto_nhds] at h2
      rw [Metric.tendsto_nhds]
      intro r hr
      have h3 := eventually_nhdsWithin_iff.1 (h2 r hr)
      filter_upwards [h3] with h hh
      by_cases h0 : h = 0
      · simpa [h0] using hr
      · simpa [h0, div_eq_inv_mul] using hh h0
    exact h1.comp hd
  · change ofSeq (fun n => f (x + u n) - f x) = ofSeq fun n => deriv f x * u n + v n * u n
    congr 1
    funext n
    by_cases h0 : u n = 0
    · simp [h0]
    · simp only [v, h0, if_false]; field_simp; ring

/-- The increment theorem in real analysis: `f(x + h) - f(x) = f'(x) h + r(h) h` with `r(h) → 0` for `h → 0`. -/
theorem increment_real {f : ℝ → ℝ} {x : ℝ} (hf : DifferentiableAt ℝ f x) :
    ∃ r : ℝ → ℝ, Tendsto r (𝓝 0) (𝓝 0) ∧ ∀ h, f (x + h) - f x = deriv f x * h + r h * h := by
  refine ⟨fun h => if h = 0 then 0 else (f (x + h) - f x) / h - deriv f x, ?_, fun h => ?_⟩
  · have h2 := (hasDerivAt_iff_tendsto_slope_zero.1 hf.hasDerivAt).sub_const (deriv f x)
    rw [sub_self, Metric.tendsto_nhds] at h2
    rw [Metric.tendsto_nhds]
    intro r hr
    filter_upwards [eventually_nhdsWithin_iff.1 (h2 r hr)] with h hh
    by_cases h0 : h = 0
    · simpa [h0] using hr
    · simpa [h0, div_eq_inv_mul] using hh h0
  · by_cases h0 : h = 0
    · simp [h0]
    · simp only [h0, if_false]; field_simp; ring

end Thousand.Increment
