import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.Complex.Schwarz
import Mathlib.Topology.UniformSpace.Ascoli
import Mathlib.Topology.UniformSpace.CompactConvergence
import Mathlib.Topology.MetricSpace.Equicontinuity
import Mathlib.Topology.ContinuousMap.SecondCountableSpace
import Mathlib.Topology.Sequences
import Mathlib.Tactic

/-!
# Montel's theorem
-/

open Set Filter Topology Metric

namespace Thousand.Montel

/-- The family `𝓕` is locally (uniformly) bounded on `U`: on each compact subset of `U` there is a common
bound for all functions of the family. -/
def IsLocallyBounded (𝓕 : Set (ℂ → ℂ)) (U : Set ℂ) : Prop :=
  ∀ K ⊆ U, IsCompact K → ∃ M : ℝ, ∀ f ∈ 𝓕, ∀ z ∈ K, ‖f z‖ ≤ M

/-- The family `𝓕` is normal on `U`: every sequence in `𝓕` has a subsequence which converges locally
uniformly on `U` (equivalently, uniformly on compact subsets of `U`) to a holomorphic function. -/
def IsNormal (𝓕 : Set (ℂ → ℂ)) (U : Set ℂ) : Prop :=
  ∀ f : ℕ → ℂ → ℂ, (∀ n, f n ∈ 𝓕) → ∃ (g : ℂ → ℂ) (φ : ℕ → ℕ), StrictMono φ ∧
    DifferentiableOn ℂ g U ∧ TendstoLocallyUniformlyOn (fun n => f (φ n)) g atTop U

variable {U : Set ℂ}

theorem exists_subseq (hU : IsOpen U) {f : ℕ → ℂ → ℂ} (hf : ∀ n, DifferentiableOn ℂ (f n) U)
    (hb : ∀ K ⊆ U, IsCompact K → ∃ M : ℝ, ∀ n, ∀ z ∈ K, ‖f n z‖ ≤ M) :
    ∃ (g : ℂ → ℂ) (φ : ℕ → ℕ), StrictMono φ ∧
      TendstoLocallyUniformlyOn (fun n => f (φ n)) g atTop U := by
  have : LocallyCompactSpace U := hU.locallyCompactSpace
  let F : ℕ → C(U, ℂ) := fun n => ⟨U.domRestrict (f n), (hf n).continuousOn.domRestrict⟩
  have : T2Space (UniformOnFun U ℂ {K | IsCompact K}) :=
    UniformOnFun.t2Space_of_covering (sUnion_eq_univ_iff.2 fun x => ⟨{x}, isCompact_singleton, rfl⟩)
  have hcl : IsCompact (closure (range F)) := by
    refine ArzelaAscoli.isCompact_closure_of_isClosedEmbedding (𝔖 := {K : Set U | IsCompact K})
      (F := fun g : C(U, ℂ) => (g : U → ℂ)) (fun K hK => hK)
      (ContinuousMap.isUniformEmbedding_toUniformOnFunIsCompact.isClosedEmbedding) ?_ ?_
    · intro K _
      refine Equicontinuous.equicontinuousOn (fun x => ?_) K
      obtain ⟨r, hr, hrU⟩ := Metric.nhds_basis_closedBall.mem_iff.1 (hU.mem_nhds x.2)
      obtain ⟨M, hM⟩ := hb _ hrU (isCompact_closedBall _ _)
      refine Metric.equicontinuousAt_of_continuity_modulus (fun y : U => 2 * M / r * dist y x) ?_ _ ?_
      · have : Continuous fun y : U => 2 * M / r * dist y x := by fun_prop
        simpa using this.tendsto x
      · filter_upwards [Metric.ball_mem_nhds x hr] with y hy
        rintro ⟨_, n, rfl⟩
        have h1 : DifferentiableOn ℂ (f n) (ball x r) := (hf n).mono (ball_subset_closedBall.trans hrU)
        have h2 := Complex.dist_le_div_mul_dist_of_mapsTo_ball (R₂ := 2 * M) h1 (fun z hz => by
          rw [mem_closedBall, dist_eq_norm]
          have a := hM n z (ball_subset_closedBall hz)
          have b := hM n x (mem_closedBall_self hr.le)
          exact (norm_sub_le _ _).trans (by linarith)) (show (y : ℂ) ∈ ball (x : ℂ) r from hy)
        rw [dist_comm]; exact h2
    · intro K _ x _
      obtain ⟨M, hM⟩ := hb {(x : ℂ)} (by simp) isCompact_singleton
      refine ⟨closedBall 0 M, isCompact_closedBall _ _, ?_⟩
      rintro _ ⟨n, rfl⟩
      exact mem_closedBall_zero_iff.2 (hM n x rfl)
  obtain ⟨g, -, φ, hφ, hlim⟩ := hcl.isSeqCompact (x := F) fun n => subset_closure (mem_range_self n)
  rw [ContinuousMap.tendsto_iff_tendstoLocallyUniformly] at hlim
  classical
  refine ⟨fun z => if h : z ∈ U then g ⟨z, h⟩ else 0, φ, hφ, ?_⟩
  rw [tendstoLocallyUniformlyOn_iff_tendstoLocallyUniformly_comp_coe]
  have e : (fun z => if h : z ∈ U then g ⟨z, h⟩ else 0) ∘ ((↑) : U → ℂ) = g := by
    ext x; simp
  rw [e]; exact hlim

/-- Q535366, **Montel's theorem**: a family of holomorphic functions on an open set `U` of the complex
plane is normal if (and only if) it is locally bounded. -/
theorem montel (hU : IsOpen U) {𝓕 : Set (ℂ → ℂ)} (h𝓕 : ∀ f ∈ 𝓕, DifferentiableOn ℂ f U) :
    IsNormal 𝓕 U ↔ IsLocallyBounded 𝓕 U := by
  constructor
  · intro h K hKU hK
    by_contra! hcon
    choose f hf z hz hfz using fun n : ℕ => hcon n
    obtain ⟨g, φ, hφ, hg, hlim⟩ := h f hf
    have h1 := (tendstoLocallyUniformlyOn_iff_forall_isCompact hU).1 hlim K hKU hK
    obtain ⟨M, hM⟩ := hK.exists_bound_of_continuousOn (hg.continuousOn.mono hKU)
    obtain ⟨n, hn, hn'⟩ := ((Metric.tendstoUniformlyOn_iff.1 h1 1 one_pos).and
      (eventually_ge_atTop ⌈M + 1⌉₊)).exists
    have h2 := hn _ (hz (φ n))
    have h3 := hM _ (hz (φ n))
    have h4 := hfz (φ n)
    have h5 : M + 1 ≤ φ n := (Nat.le_ceil _).trans (by exact_mod_cast hn'.trans (hφ.id_le n))
    rw [dist_comm, dist_eq_norm] at h2
    have h6 := norm_le_norm_add_norm_sub' (f (φ n) (z (φ n))) (g (z (φ n)))
    linarith
  · intro h f hf
    obtain ⟨g, φ, hφ, hlim⟩ := exists_subseq hU (fun n => h𝓕 _ (hf n)) fun K hKU hK => by
      obtain ⟨M, hM⟩ := h K hKU hK
      exact ⟨M, fun n => hM _ (hf n)⟩
    exact ⟨g, φ, hφ, hlim.differentiableOn (Eventually.of_forall fun n => h𝓕 _ (hf _)) hU, hlim⟩

end Thousand.Montel
