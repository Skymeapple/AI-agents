import Cor312.Multiradial

/-!
# The reconstruction step: what algorithmic reconstruction from coric data implies

1. An algorithm gives equal outputs on the two sides of a Θ-link (`algorithm_link`).
2. Hence no algorithm outputs the concrete pilot degrees of both sides when they
   differ (`concreteDeg_not_reconstructible`). In particular the Θ-side's
   `j²·|log q|` and the `q`-side's `|log q|` cannot both be read off for `j ≥ 2`
   (`thetaDeg_not_reconstructible`). This is the interface form of
   `not_consistent_and_reads`, and of the remark of Scholze–Stix that the
   Θ-link "forgets about the concrete embeddings".
3. If the enlargement `c` and the transport `s` of the container model are produced
   by algorithms, they are the same for all curves with isomorphic coric data
   (`reconstructed_eq`). Containment then yields, for every such curve,
   `3·|log q| ≤ 2·d + c₂ + s₂` with `c₂ + s₂` depending only on the coric
   class (`reconstructed_containment_bound`). With a volume-preserving transport
   it yields the height bound with error `avg c` (`reconstructed_heightBound`).

So an algorithmic reconstruction with the containment property is a
Szpiro-type bound whose constant depends only on the coric data: this is
the shape of the claimed result, neither a proof nor a refutation of it. What
would have to be proved is that the algorithms exist with the containment
property; in this model that is equivalent to the bound itself
(`exists_transport_iff`).
-/

namespace Cor312

variable {K α : Type*} {iso : Setoid K}

theorem algorithm_link {R : K → α} (hR : IsAlgorithm iso R) {h₁ h₂ : Side K}
    (hL : ThetaLink iso h₁ h₂) : R h₁.coric = R h₂.coric :=
  hR _ _ hL

/-- No algorithm reads off the concrete degrees of two Θ-linked sides that differ. -/
theorem concreteDeg_not_reconstructible {h₁ h₂ : Side K} (hL : ThetaLink iso h₁ h₂)
    (hne : h₁.concreteDeg ≠ h₂.concreteDeg) :
    ¬ ∃ R : K → ℝ, IsAlgorithm iso R ∧ R h₁.coric = h₁.concreteDeg ∧ R h₂.coric = h₂.concreteDeg := by
  rintro ⟨R, hR, h1, h2⟩
  exact hne (h1.symm.trans ((algorithm_link hR hL).trans h2))

/-- The Θ-side pilot `q^(j²)` and the `q`-side pilot `q` have concrete degrees
`j²·|log q|` and `|log q|`; for `j ≥ 2` and `|log q| ≠ 0` no algorithm reads off both. -/
theorem thetaDeg_not_reconstructible {h₁ h₂ : Side K} (hL : ThetaLink iso h₁ h₂) {j : ℕ}
    (hj : 2 ≤ j) {δ : ℝ} (hδ : δ ≠ 0) (h₁deg : h₁.concreteDeg = (j : ℝ) ^ 2 * δ)
    (h₂deg : h₂.concreteDeg = δ) :
    ¬ ∃ R : K → ℝ, IsAlgorithm iso R ∧ R h₁.coric = h₁.concreteDeg ∧ R h₂.coric = h₂.concreteDeg := by
  refine concreteDeg_not_reconstructible hL ?_
  rw [h₁deg, h₂deg]
  intro h
  have hj' : (4 : ℝ) ≤ (j : ℝ) ^ 2 := by
    have : (2 : ℝ) ≤ j := by exact_mod_cast hj
    nlinarith
  have : ((j : ℝ) ^ 2 - 1) * δ = 0 := by linarith
  rcases mul_eq_zero.mp this with h0 | h0
  · linarith
  · exact hδ h0

/-- Reconstructed enlargement and transport agree on curves with isomorphic coric data. -/
theorem reconstructed_eq {Rc Rs : K → ℕ → ℝ} (hc : IsAlgorithm iso Rc) (hs : IsAlgorithm iso Rs)
    {k k' : K} (hk : iso.r k k') : Rc k = Rc k' ∧ Rs k = Rs k' :=
  ⟨hc _ _ hk, hs _ _ hk⟩

/-- Containment at label 2 is the explicit bound `3·|log q| ≤ 2d + c₂ + s₂`. -/
theorem qPilotInHull_label_two {ls : ℕ} (hls : 2 ≤ ls) {c s : ℕ → ℝ} {d D : ℝ}
    (h : QPilotInHull ls c s d D) : 3 * qDeg ls D ≤ 2 * d + c 2 + s 2 := by
  have h2 := (qPilotInHull_iff ls c s d D).mp h 2 (Finset.mem_Icc.mpr ⟨by norm_num, hls⟩)
  simp only [rhoTheta] at h2
  push_cast at h2
  linarith

/-- **Containment via reconstruction is a bound with a coric constant.** If `c` and
`s` are produced by algorithms from coric data `k`, then every curve whose coric
data are isomorphic to `k` and whose `q`-pilot lies in the hull satisfies
`3·|log q| ≤ 2·d + B` with `B = (Rc k) 2 + (Rs k) 2` depending only on `k`. -/
theorem reconstructed_containment_bound {ls : ℕ} (hls : 2 ≤ ls) {Rc Rs : K → ℕ → ℝ}
    (hc : IsAlgorithm iso Rc) (hs : IsAlgorithm iso Rs) {k k' : K} (hk : iso.r k k') {d D : ℝ}
    (h : QPilotInHull ls (Rc k') (Rs k') d D) :
    3 * qDeg ls D ≤ 2 * d + (Rc k 2 + Rs k 2) := by
  obtain ⟨h1, h2⟩ := reconstructed_eq hc hs hk
  have := qPilotInHull_label_two hls h
  rw [← h1, ← h2] at this
  linarith

/-- With a volume-preserving reconstructed transport, containment gives the height
bound with error `avg (Rc k)`, the same for the whole coric class of `k`. -/
theorem reconstructed_heightBound {ls : ℕ} (hls : 1 ≤ ls) {Rc Rs : K → ℕ → ℝ}
    (hc : IsAlgorithm iso Rc) (hs : IsAlgorithm iso Rs) {k k' : K} (hk : iso.r k k')
    (hvol : VolPreserving ls (Rs k)) {d D : ℝ} (h : QPilotInHull ls (Rc k') (Rs k') d D) :
    HeightBound ls (logVol ls (Rc k)) d D := by
  obtain ⟨h1, h2⟩ := reconstructed_eq hc hs hk
  rw [← h1, ← h2] at h
  exact heightBound_of_hull hls hvol h

end Cor312
