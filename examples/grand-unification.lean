import Mathlib

/-!
# 大统一理论（GUT）中可以严格陈述并证明的部分

“实现宇宙大统一理论”本身不是数学命题，而是未解决的物理问题。本文件把它拆成：

1. `Realized`：“自然界由某个大统一理论描述”。它的真假取决于实验；
   `not_settled_by_logic` 证明仅凭逻辑既不能证明它，也不能否定它。
2. Georgi–Glashow SU(5) 方案的数学核心：规范群的嵌入、一代费米子的超荷、
   反常相消、电荷量子化、统一能标处的 sin²θ_W = 3/8。
3. 单圈耦合常数统一：标准模型不能统一，最小超对称标准模型（MSSM）可以。

4. 质子寿命：由上面的统一能标估计，最小 SU(5) 被 Super-Kamiokande 排除，
   MSSM 的六维算符衰变不被排除。
5. 五维算符衰变 p → K⁺ν̄：超粒子在 TeV 附近时最小超对称 SU(5) 被排除，
   超粒子足够重时不被排除。
6. 双圈重整化群：不引用第 5 节的外部上限，直接由微分方程推出 M_HC 的上限，
   从而在 M_S = 1 TeV 处独立得到排除结论（系数范围较窄）。
7. 胶微子与 W 微子的质量差：M_HC 的上限按 (M_胶 / M_W微)^(-5/3) 收紧；
   假定规范微子质量统一时，排除结论对任意 tan β 与 K ≤ 60 成立。
8. 标量超粒子质量的下限：让 M_S 在 1–100 TeV 内变动，M_HC 的上限随 M_S 升高；
   由此得到 K sin⁴2β (M_S / TeV)^(13/3) > 60，例如 K ≤ 1 时 M_S > 2.5 TeV。
9. 解的存在与唯一：第 6–8 节双圈方程的解确实存在且唯一，并且有与实验相容的模型，
   所以这些定理的前提不会落空。
10. 顶夸克汤川耦合的单圈方程：tan β ≥ 3 时，第 6 节对汤川耦合的假定可以由方程推出；
   初值过大（y_t ≥ 0.115）时，方程在统一能标之前发散，没有解。
11. 底夸克与 τ 的汤川耦合方程：三个汤川耦合都由方程决定，系数由超势算出；
   3 ≤ tan β ≤ 30 时，第 6 节对汤川耦合的假定全部可以推出，不再需要给定 y_b 与 y_τ。

不包括引力，也不证明 SU(5) 就是自然界的理论（最小 SU(5) 与质子衰变实验不符）。
-/

set_option autoImplicit false

namespace GrandUnification

/-! ## 1. 总命题 -/

/-- “存在一个大统一理论，并且它描述自然界。”三个参数都是未定义的物理概念。 -/
def Realized (Theory : Type) (IsGUT DescribesNature : Theory → Prop) : Prop :=
  ∃ T, IsGUT T ∧ DescribesNature T

/-- 总命题既非逻辑真理，也非逻辑矛盾：必须由实验判定。 -/
theorem not_settled_by_logic :
    (¬ ∀ (Theory : Type) (G D : Theory → Prop), Realized Theory G D) ∧
    (¬ ∀ (Theory : Type) (G D : Theory → Prop), ¬ Realized Theory G D) :=
  ⟨fun h => by obtain ⟨_, h, _⟩ := h Unit (fun _ => False) (fun _ => True); exact h,
   fun h => h Unit (fun _ => True) (fun _ => True) ⟨(), trivial, trivial⟩⟩

/-! ## 2. SU(3) × SU(2) × U(1) → SU(5) -/

open Matrix

abbrev SU (n : Type) [Fintype n] [DecidableEq n] := specialUnitaryGroup n ℂ

/-- 标准模型规范群（取覆盖群）。 -/
abbrev SMGroup := SU (Fin 3) × SU (Fin 2) × Circle

/-- 5 = 3 种颜色 + 2 个弱同位旋分量。 -/
abbrev Five := Fin 3 ⊕ Fin 2

/-- 分块对角矩阵 diag(z⁻² A, z³ B)。 -/
noncomputable def blockMatrix (g : SMGroup) : Matrix Five Five ℂ :=
  fromBlocks (((g.2.2 ^ (-2 : ℤ) : Circle) : ℂ) • (g.1 : Matrix _ _ ℂ)) 0 0
    (((g.2.2 ^ 3 : Circle) : ℂ) • (g.2.1 : Matrix _ _ ℂ))

theorem blockMatrix_mem (g : SMGroup) : blockMatrix g ∈ specialUnitaryGroup Five ℂ := by
  obtain ⟨⟨A, hA⟩, ⟨B, hB⟩, z⟩ := g
  rw [mem_specialUnitaryGroup_iff, mem_unitaryGroup_iff] at hA hB
  have unit (w : Circle) : (w : ℂ) * star (w : ℂ) = 1 := by
    have h := Circle.coe_inv_eq_conj w
    rw [Circle.coe_inv] at h
    rw [show star (w : ℂ) = (starRingEnd ℂ) (w : ℂ) from rfl, ← h]
    exact mul_inv_cancel₀ w.coe_ne_zero
  have block {n : Type} [Fintype n] [DecidableEq n] (w : Circle) (M : Matrix n n ℂ)
      (hM : M * star M = 1) : ((w : ℂ) • M) * ((w : ℂ) • M)ᴴ = 1 := by
    rw [conjTranspose_smul, smul_mul_smul_comm, unit, one_smul]
    exact hM
  rw [mem_specialUnitaryGroup_iff, mem_unitaryGroup_iff]
  constructor
  · simp only [blockMatrix, star_eq_conjTranspose, fromBlocks_conjTranspose, fromBlocks_multiply,
      conjTranspose_zero, Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add]
    rw [block _ A hA.1, block _ B hB.1, fromBlocks_one]
  · simp only [blockMatrix, det_fromBlocks_zero₂₁, det_smul, hA.2, hB.2, Fintype.card_fin, mul_one]
    norm_cast
    rw [← Circle.coe_one]
    congr 1
    group
    exact zpow_zero z

/-- 标准模型规范群到 SU(5) 的群同态。 -/
noncomputable def embed : SMGroup →* SU Five where
  toFun g := ⟨blockMatrix g, blockMatrix_mem g⟩
  map_one' := by
    apply Subtype.ext
    simp [blockMatrix, fromBlocks_one]
  map_mul' g h := by
    apply Subtype.ext
    change blockMatrix (g * h) = blockMatrix g * blockMatrix h
    simp only [blockMatrix, fromBlocks_multiply, Matrix.mul_zero, Matrix.zero_mul, add_zero,
      zero_add, smul_mul_smul_comm, Prod.fst_mul, Prod.snd_mul, mul_zpow, mul_pow, Circle.coe_mul]
    rfl

/-- 同态的核恰好是六次单位根：标准模型的规范群以
(SU(3) × SU(2) × U(1)) / ℤ₆ 的形式嵌入 SU(5)。 -/
theorem embed_eq_one_iff (A : SU (Fin 3)) (B : SU (Fin 2)) (z : Circle) :
    embed (A, B, z) = 1 ↔
      z ^ 6 = 1 ∧ (A : Matrix (Fin 3) (Fin 3) ℂ) = ((z : ℂ) ^ 2) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
        (B : Matrix (Fin 2) (Fin 2) ℂ) = ((z : ℂ) ^ 3)⁻¹ • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  have hz : (z : ℂ) ≠ 0 := z.coe_ne_zero
  have key : embed (A, B, z) = 1 ↔
      ((z : ℂ) ^ (-2 : ℤ)) • (A : Matrix (Fin 3) (Fin 3) ℂ) = 1 ∧ ((z : ℂ) ^ 3) • (B : Matrix (Fin 2) (Fin 2) ℂ) = 1 := by
    rw [Subtype.ext_iff]
    change blockMatrix (A, B, z) = 1 ↔ _
    rw [← fromBlocks_one, blockMatrix, fromBlocks_inj]
    simp
  have hA2 : ((z : ℂ) ^ (-2 : ℤ)) • (A : Matrix (Fin 3) (Fin 3) ℂ) = 1 ↔
      (A : Matrix (Fin 3) (Fin 3) ℂ) = ((z : ℂ) ^ 2) • 1 := by
    rw [show ((z : ℂ) ^ (-2 : ℤ)) = ((z : ℂ) ^ 2)⁻¹ by rw [_root_.zpow_neg]; rfl]
    exact inv_smul_eq_iff₀ (pow_ne_zero 2 hz)
  have hB3 : ((z : ℂ) ^ 3) • (B : Matrix (Fin 2) (Fin 2) ℂ) = 1 ↔
      (B : Matrix (Fin 2) (Fin 2) ℂ) = ((z : ℂ) ^ 3)⁻¹ • 1 :=
    (eq_inv_smul_iff₀ (pow_ne_zero 3 hz)).symm
  rw [key, hA2, hB3]
  refine ⟨fun h => ⟨?_, h⟩, fun h => h.2⟩
  have hdet : (A : Matrix (Fin 3) (Fin 3) ℂ).det = 1 := (mem_specialUnitaryGroup_iff.1 A.2).2
  rw [h.1, det_smul, det_one, Fintype.card_fin, mul_one, ← pow_mul] at hdet
  exact Circle.ext (by simpa using hdet)

/-! ### 一代费米子 = 5̄ ⊕ 10

超荷约定为 Q = T₃ + Y，全部写成左手场。 -/

/-- 基础表示 5 上的超荷；同态中 z 的指数就是 6Y。 -/
def Y : Fin 5 → ℚ := ![-1/3, -1/3, -1/3, 1/2, 1/2]

/-- 基础表示 5 上的弱同位旋第三分量。 -/
def T3 : Fin 5 → ℚ := ![0, 0, 0, 1/2, -1/2]

/-- 对角生成元 x 在 5̄ 上的本征值。 -/
def onFiveBar (x : Fin 5 → ℚ) : Multiset ℚ := Finset.univ.val.map fun i => -x i

/-- 对角生成元 x 在 10（反对称二阶张量）上的本征值。 -/
def onTen (x : Fin 5 → ℚ) : Multiset ℚ :=
  (Finset.univ.filter fun p : Fin 5 × Fin 5 => p.1 < p.2).val.map fun p => x p.1 + x p.2

def generation (x : Fin 5 → ℚ) : Multiset ℚ := onFiveBar x + onTen x

/-- 5̄ 给出 dᶜ（三色，Y = 1/3）与轻子二重态 L（Y = -1/2）。 -/
theorem fiveBar_hypercharge :
    onFiveBar Y = Multiset.replicate 3 (1/3) + Multiset.replicate 2 (-1/2) := by decide +kernel

/-- 10 给出 uᶜ（Y = -2/3）、夸克二重态 Q（Y = 1/6）与 eᶜ（Y = 1）。 -/
theorem ten_hypercharge :
    onTen Y = Multiset.replicate 3 (-2/3) + Multiset.replicate 6 (1/6) + {1} := by decide +kernel

/-- 电荷：dᶜ、e、ν；uᶜ、u、d、eᶜ，与观测到的一代费米子一致。 -/
theorem generation_charge :
    generation (T3 + Y) =
      Multiset.replicate 3 (1/3) + {-1, 0} + Multiset.replicate 3 (-2/3) +
      Multiset.replicate 3 (2/3) + Multiset.replicate 3 (-1/3) + {1} := by decide +kernel

/-- 反常相消：对 SU(5) 的任意（无迹）对角生成元，5̄ ⊕ 10 的三次迹为零。 -/
theorem anomaly_free (x : Fin 5 → ℚ) (hx : ∑ i, x i = 0) :
    ((generation x).map (· ^ 3)).sum = 0 := by
  have h10 : (Finset.univ.filter fun p : Fin 5 × Fin 5 => p.1 < p.2) =
      {(0,1),(0,2),(0,3),(0,4),(1,2),(1,3),(1,4),(2,3),(2,4),(3,4)} := by decide
  simp only [Fin.sum_univ_five] at hx
  have h4 : x 4 = -(x 0 + x 1 + x 2 + x 3) := by linarith
  have s5 : ((onFiveBar x).map (· ^ 3)).sum = ∑ i, (-x i) ^ 3 := by
    simp only [onFiveBar, Multiset.map_map]; rfl
  have s10 : ((onTen x).map (· ^ 3)).sum =
      ∑ p ∈ Finset.univ.filter (fun p : Fin 5 × Fin 5 => p.1 < p.2), (x p.1 + x p.2) ^ 3 := by
    simp only [onTen, Multiset.map_map]; rfl
  rw [generation, Multiset.map_add, Multiset.sum_add, s5, s10, h10, Fin.sum_univ_five]
  simp [Finset.sum_insert, h4]
  ring

/-- 电荷量子化：5̄ 含三色 dᶜ、e 与 ν。电荷是无迹生成元且 ν 中性，
于是下夸克的电荷必为电子的三分之一。 -/
theorem charge_quantization (qd qe qν : ℚ) (traceless : 3 * (-qd) + qe + qν = 0)
    (neutral : qν = 0) : qd = qe / 3 := by linarith

/-- 统一能标处 sin²θ_W = Tr T₃² / Tr Q² = 3/8（对一代费米子求迹）。 -/
theorem weinberg_angle :
    ((generation T3).map (· ^ 2)).sum / ((generation (T3 + Y)).map (· ^ 2)).sum = 3 / 8 := by
  decide +kernel

/-! ## 3. 单圈耦合常数统一

αᵢ⁻¹(μ) = αᵢ⁻¹(M_Z) - bᵢ t，其中 t = ln(μ / M_Z) / 2π。
忽略二圈与阈值修正；MSSM 情形假设超对称能标就在 M_Z。 -/

/-- 三代物质对 (U(1), SU(2), SU(3)) 指标之和的贡献；U(1) 取 SU(5) 归一化 3/5。 -/
def matter : Fin 3 → ℚ := ![3/5 * (3 * ((generation Y).map (· ^ 2)).sum), 3 * (4 * (1/2)),
  3 * (4 * (1/2))]

/-- 一个希格斯二重态（Y = 1/2）的贡献。 -/
def higgs : Fin 3 → ℚ := ![3/5 * (2 * (1/2) ^ 2), 1/2, 0]

/-- 伴随表示的二次 Casimir。 -/
def adjoint : Fin 3 → ℚ := ![0, 2, 3]

/-- 标准模型：规范场 -11/3，外尔费米子 2/3，复标量 1/3。 -/
def bSM (i : Fin 3) : ℚ := -11/3 * adjoint i + 2/3 * matter i + 1/3 * higgs i

/-- MSSM：矢量超场 -3，手征超场 1，两个希格斯二重态。 -/
def bMSSM (i : Fin 3) : ℚ := -3 * adjoint i + matter i + 2 * higgs i

theorem bSM_eq : bSM = ![41/10, -19/6, -7] := by decide +kernel
theorem bMSSM_eq : bMSSM = ![33/5, 1, -3] := by decide +kernel

/-- M_Z 处的 αᵢ⁻¹，由 A = α⁻¹、s = sin²θ_W、g = α_s 给出。 -/
noncomputable def inverseCouplings (A s g : ℝ) : Fin 3 → ℝ := ![3/5 * A * (1 - s), A * s, 1 / g]

/-- 在 M_Z 以上某个能标，三个耦合常数相等。 -/
def Unifies (a : Fin 3 → ℝ) (b : Fin 3 → ℚ) : Prop :=
  ∃ t > 0, ∃ u, ∀ i, a i - (b i : ℝ) * t = u

/-- 假定（assumed）的取值范围，有意取得比实验误差宽，包含 M_Z 处的测量值：
α⁻¹ = 127.925 ± 0.016 与 sin²θ_W = 0.23119 ± 0.00014
（PDG，转引自 arXiv:1003.2570 式 (46)），α_s = 0.1179 ± 0.0009（arXiv:2203.08271）。 -/
def InRange (A s g : ℝ) : Prop :=
  A ∈ Set.Icc 127 129 ∧ s ∈ Set.Icc 0.230 0.232 ∧ g ∈ Set.Icc 0.115 0.121

/-- 标准模型单圈不统一，对范围内的所有取值都成立。 -/
theorem standardModel_not_unified (A s g : ℝ) (h : InRange A s g) :
    ¬ Unifies (inverseCouplings A s g) bSM := by
  rintro ⟨t, -, u, hu⟩
  obtain ⟨⟨hA, hA'⟩, ⟨hs, hs'⟩, ⟨hg, hg'⟩⟩ := h
  have h0 := hu 0
  have h1 := hu 1
  have h2 := hu 2
  rw [bSM_eq] at h0 h1 h2
  simp [inverseCouplings] at h0 h1 h2
  have hG : g⁻¹ ≤ 9 := by
    rw [inv_le_comm₀ (by linarith) (by norm_num)]; norm_num at hg ⊢; linarith
  norm_num at hs hs'
  nlinarith [mul_nonneg (sub_nonneg.2 hA) (sub_nonneg.2 hs)]

/-- MSSM 单圈可以统一：范围内存在精确统一的取值，且 t > 0。 -/
theorem mssm_can_unify : ∃ A s g, InRange A s g ∧ Unifies (inverseCouplings A s g) bMSSM := by
  refine ⟨128, 0.231, 175/1488, ?_, 18432/3500, by norm_num, 128 * 0.231 - 18432/3500, ?_⟩
  · norm_num [InRange]
  · rw [bMSSM_eq]
    intro i
    fin_cases i <;> norm_num [inverseCouplings]

/-! ## 4. 质子寿命

SU(5) 的 X、Y 玻色子把夸克变成轻子，于是质子会衰变（p → e⁺π⁰）。量级估计
Γ ≈ α_G² m_p⁵ / M_X⁴ 见 arXiv:hep-ph/0601023 式 (33)。

M_X 取自第 3 节的单圈统一。标准模型的三条线不交于一点，所以这里用传统做法：
输入 α 与 α_s，解出统一能标，把 sin²θ_W 留作预言（`fit_unique`）。
标准模型由此预言的 sin²θ_W 与实验不符，这是最小 SU(5) 的另一个独立困难。

系数 K 收纳强子矩阵元、重整化因子与分支比，是假定（assumed）的不确定度，
下面的结论对一整段 K 成立。作为对照，arXiv:1003.2570 的详细计算
（M = 1.03 × 10¹⁶ GeV，α_G ≈ 0.04，τ ≈ 0.95 × 10³⁵ 年）相当于 K ≈ 0.5。 -/

/-- Z 玻色子质量，GeV（PDG，转引自 arXiv:1003.2570 式 (46)）。 -/
noncomputable def massZ : ℝ := 91.1876
/-- 质子质量，GeV（CODATA，四舍五入）。 -/
noncomputable def massProton : ℝ := 0.938272
/-- 约化普朗克常数，GeV·s（SI 精确值，四舍五入）；把 GeV⁻¹ 换算成秒。 -/
noncomputable def hbar : ℝ := 6.582119569e-25
/-- 一儒略年的秒数（定义值）。 -/
noncomputable def year : ℝ := 31557600

/-- Super-Kamiokande 对 p → e⁺π⁰ 的下限 τ/B > 2.4 × 10³⁴ 年，90% 置信度
（arXiv:2010.16098）。 -/
noncomputable def superKLimit : ℝ := 2.4e34

/-- 以年为单位的寿命估计 K · M⁴ / (α_G² m_p⁵)，其中 aInv = α_G⁻¹。 -/
noncomputable def lifetime (K M aInv : ℝ) : ℝ :=
  K * M ^ 4 * aInv ^ 2 / massProton ^ 5 * hbar / year

/-- 由 α⁻¹ = A 与 α_s = g 解出的统一点 t = ln(M_X / M_Z) / 2π。 -/
noncomputable def fitT (b : Fin 3 → ℚ) (A g : ℝ) : ℝ :=
  (A - 8/3 * (1 / g)) / (5/3 * b 0 + b 1 - 8/3 * b 2)

/-- 统一能标，GeV。 -/
noncomputable def massX (b : Fin 3 → ℚ) (A g : ℝ) : ℝ :=
  massZ * Real.exp (2 * Real.pi * fitT b A g)

/-- 统一点处的 α_G⁻¹。 -/
noncomputable def unifiedInverse (b : Fin 3 → ℚ) (A g : ℝ) : ℝ := 1 / g - b 2 * fitT b A g

/-- `fitT` 就是使三个耦合常数相等的唯一能标（sin²θ_W 自由）。 -/
theorem fit_unique (b : Fin 3 → ℚ) (A g t : ℝ) (hA : A ≠ 0)
    (hb : (5/3 * b 0 + b 1 - 8/3 * b 2 : ℝ) ≠ 0) :
    (∃ s, ∀ i, inverseCouplings A s g i - b i * t = 1 / g - b 2 * t) ↔ t = fitT b A g := by
  rw [fitT, eq_div_iff hb]
  constructor
  · rintro ⟨s, h⟩
    have h0 := h 0
    have h1 := h 1
    simp only [inverseCouplings, Matrix.cons_val_zero, Matrix.cons_val_one] at h0 h1
    linear_combination -5/3 * h0 - h1
  · intro h
    refine ⟨(1 / g + (b 1 - b 2) * t) / A, fun i => ?_⟩
    fin_cases i
    · simp only [inverseCouplings]
      simp
      field_simp
      field_simp at h
      linear_combination -h
    · simp only [inverseCouplings]
      simp
      field_simp
      ring
    · simp [inverseCouplings]

theorem inverse_strong_bounds {g : ℝ} (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) :
    8.26 ≤ 1 / g ∧ 1 / g ≤ 8.7 := by
  obtain ⟨h1, h2⟩ := hg
  have h0 : 0 < g := by norm_num at h1; linarith
  constructor
  · rw [le_div_iff₀ h0]; norm_num at h2 ⊢; linarith
  · rw [div_le_iff₀ h0]; norm_num at h1 ⊢; linarith

theorem fitT_SM (A g : ℝ) : fitT bSM A g = (A - 8/3 * (1 / g)) / (67/3) := by
  rw [fitT, bSM_eq]; congr 1; norm_num

theorem fitT_MSSM (A g : ℝ) : fitT bMSSM A g = (A - 8/3 * (1 / g)) / 20 := by
  rw [fitT, bMSSM_eq]; congr 1; norm_num

theorem exp_upper : Real.exp 30.1 ≤ 1.19e13 := by
  have h1 : Real.exp 30.1 * Real.exp (-0.1) = Real.exp 1 ^ 30 := by
    rw [← Real.exp_add, ← Real.exp_natCast_mul]; norm_num
  have h2 : (0.9 : ℝ) ≤ Real.exp (-0.1) := by
    have := Real.add_one_le_exp (-0.1 : ℝ); norm_num at this ⊢; linarith
  have h3 : Real.exp 1 ^ 30 ≤ 2.7182818286 ^ 30 :=
    pow_le_pow_left₀ (Real.exp_pos 1).le Real.exp_one_lt_d9.le 30
  have h4 : (2.7182818286 : ℝ) ^ 30 ≤ 1.19e13 * 0.9 := by norm_num
  nlinarith [Real.exp_pos 30.1]

theorem exp_lower : 1.26e14 ≤ Real.exp 32.6 := by
  have h1 : Real.exp 32.6 = Real.exp 1 ^ 32 * Real.exp 0.6 := by
    rw [← Real.exp_natCast_mul, ← Real.exp_add]; norm_num
  have h2 : (1.6 : ℝ) ≤ Real.exp 0.6 := by
    have := Real.add_one_le_exp (0.6 : ℝ); norm_num at this ⊢; linarith
  have h3 : (2.7182818283 : ℝ) ^ 32 ≤ Real.exp 1 ^ 32 :=
    pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le 32
  rw [h1]
  calc (1.26e14 : ℝ) ≤ 2.7182818283 ^ 32 * 1.6 := by norm_num
    _ ≤ _ := mul_le_mul h3 h2 (by norm_num) (by positivity)

/-- 寿命随 K、M_X、α_G⁻¹ 单调增加。 -/
theorem lifetime_mono {K K' M M' a a' : ℝ} (hK0 : 0 ≤ K) (hM0 : 0 ≤ M) (ha0 : 0 ≤ a)
    (hK : K ≤ K') (hM : M ≤ M') (ha : a ≤ a') : lifetime K M a ≤ lifetime K' M' a' := by
  have : 0 ≤ K' := hK0.trans hK
  unfold lifetime massProton hbar year
  gcongr

/-- 最小 SU(5) 的统一能标低于 1.09 × 10¹⁵ GeV。 -/
theorem minimalSU5_massX {A g : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) : massX bSM A g ≤ 1.09e15 := by
  obtain ⟨l, -⟩ := inverse_strong_bounds hg
  have ht : fitT bSM A g ≤ 4.79 := by
    rw [fitT_SM, div_le_iff₀ (by norm_num)]; norm_num at l ⊢; linarith [hA.2]
  have hx : 2 * Real.pi * fitT bSM A g ≤ 30.1 := by
    have := mul_le_mul_of_nonneg_left ht (by positivity : 0 ≤ 2 * Real.pi)
    have := Real.pi_lt_d4
    norm_num at *; linarith
  have := (Real.exp_le_exp.2 hx).trans exp_upper
  unfold massX massZ
  norm_num at *; linarith

/-- **最小（非超对称）SU(5) 被排除**：即使 K 大到 100，寿命仍低于实验下限。 -/
theorem minimalSU5_excluded {A g K : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) (hK : K ∈ Set.Icc (0 : ℝ) 100) :
    lifetime K (massX bSM A g) (unifiedInverse bSM A g) < superKLimit := by
  obtain ⟨l, u⟩ := inverse_strong_bounds hg
  have ha : unifiedInverse bSM A g = 1 / g + 7 * fitT bSM A g := by
    rw [unifiedInverse, bSM_eq]; norm_num
  have ht : fitT bSM A g ≤ 4.79 := by
    rw [fitT_SM, div_le_iff₀ (by norm_num)]; norm_num at l ⊢; linarith [hA.2]
  have ht0 : 0 ≤ fitT bSM A g := by
    rw [fitT_SM]; apply div_nonneg _ (by norm_num); norm_num at u ⊢; linarith [hA.1]
  refine (lifetime_mono hK.1 (by unfold massX massZ; positivity) ?_ hK.2
    (minimalSU5_massX hA hg) (a' := 42.3) ?_).trans_lt ?_
  · rw [ha]; linarith
  · rw [ha]; norm_num at u ht ⊢; linarith
  · unfold lifetime superKLimit massProton hbar year; norm_num

/-- **MSSM 的六维算符衰变不被排除**：即使 K 小到 1/10，寿命仍高于实验下限。
这里不包括五维算符，它们对最小超对称 SU(5) 的限制更强，见第 5 节。 -/
theorem mssm_dimensionSix_allowed {A g K : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) (hK : 1/10 ≤ K) :
    superKLimit < lifetime K (massX bMSSM A g) (unifiedInverse bMSSM A g) := by
  obtain ⟨l, u⟩ := inverse_strong_bounds hg
  have ha : unifiedInverse bMSSM A g = 1 / g + 3 * fitT bMSSM A g := by
    rw [unifiedInverse, bMSSM_eq]; norm_num
  have ht : 5.19 ≤ fitT bMSSM A g := by
    rw [fitT_MSSM, le_div_iff₀ (by norm_num)]; norm_num at u ⊢; linarith [hA.1]
  have hx : 32.6 ≤ 2 * Real.pi * fitT bMSSM A g := by
    have := mul_le_mul_of_nonneg_left ht (by positivity : 0 ≤ 2 * Real.pi)
    have := Real.pi_gt_d4
    norm_num at *; linarith
  have hM : 1.14e16 ≤ massX bMSSM A g := by
    have := exp_lower.trans (Real.exp_le_exp.2 hx)
    unfold massX massZ
    norm_num at *; linarith
  refine lt_of_lt_of_le ?_ (lifetime_mono (K := 1/10) (M := 1.14e16) (a := 23.8)
    (by norm_num) (by norm_num) (by norm_num) hK hM ?_)
  · unfold lifetime superKLimit massProton hbar year; norm_num
  · rw [ha]; norm_num at l ht ⊢; linarith

/-- 实验对任何同类理论的要求：若 K ≤ 1、α_G⁻¹ ≤ 42，且寿命不低于实验下限，
则 M_X > 4.6 × 10¹⁵ GeV。 -/
theorem massX_lower_bound {K M a : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (hM : 0 ≤ M)
    (ha : a ∈ Set.Icc (0 : ℝ) 42) (h : superKLimit ≤ lifetime K M a) : 4.6e15 < M := by
  by_contra hlt
  have := h.trans (lifetime_mono hK.1 hM ha.1 hK.2 (not_lt.1 hlt) ha.2)
  unfold lifetime superKLimit massProton hbar year at this
  norm_num at this

/-! ## 5. 五维算符：p → K⁺ν̄

超对称 SU(5) 中，希格斯 5 重态含有带色的三重态 H_C。交换它的费米子伴子产生
五维算符，振幅只被 1/M_HC 压低（规范玻色子交换是 1/M_X²），所以限制更强。

寿命用 arXiv:1304.3651 式 (19)：μ_H = M_S 时由希格斯微子交换主导，
τ ≈ 4 × 10³⁵ 年 · sin⁴2β · (0.1/A_R)² · (M_S / 10² TeV)² · (M_HC / 10¹⁶ GeV)²。
该式为 M_S 远高于电弱能标的情形给出；把它用到 TeV 附近是外推。外推的合理性
有一个对照：M_S = 1 TeV、M_HC = 3.6 × 10¹⁵ GeV、tan β = 1 时它给出
5 × 10³⁰ 年，而 arXiv:hep-ph/0108104 扫描参数得到的上限是 2.9 × 10³⁰ 年。
假定的系数 K 收纳 (0.1/A_R)²、强子矩阵元和这种外推的误差。 -/

/-- Super-Kamiokande 对 p → K⁺ν̄ 的下限 τ/B > 5.9 × 10³³ 年，90% 置信度
（arXiv:1408.1195）。 -/
noncomputable def superKLimitKaon : ℝ := 5.9e33

/-- 最小超对称 SU(5) 与规范耦合统一相容的 M_HC 上限，GeV
（arXiv:hep-ph/0108104 式 (7)，90% 置信度，双圈，超粒子约在 1 TeV）。
这是外部输入，本文件没有推导它：单圈关系 `tripletMass` 在同样条件下给出约
2 × 10¹⁷ GeV，单凭单圈不能得到下面的排除结论。 -/
noncomputable def tripletMassMax : ℝ := 3.6e15

/-- 阈值匹配（arXiv:hep-ph/0108104 式 (2)，单圈，N 代物质）。
L 是匹配能标，V、Σ、H 是规范玻色子、24 重态与 H_C 的质量，S 是超粒子能标。 -/
def Matching (N a5 a1 a2 a3 mZ S L V Sig H : ℝ) : Prop :=
  a3 = a5 + 1 / (2 * Real.pi) * ((-2 - 2/3 * N) * Real.log (S / mZ)
    + (-9 + 2 * N) * Real.log (L / mZ) - 4 * Real.log (L / V) + 3 * Real.log (L / Sig)
    + Real.log (L / H)) ∧
  a2 = a5 + 1 / (2 * Real.pi) * ((-13/6 - 2/3 * N) * Real.log (S / mZ)
    + (-5 + 2 * N) * Real.log (L / mZ) - 6 * Real.log (L / V) + 2 * Real.log (L / Sig)) ∧
  a1 = a5 + 1 / (2 * Real.pi) * ((-2/3 * N - 1/2) * Real.log (S / mZ)
    + (3/5 + 2 * N) * Real.log (L / mZ) - 10 * Real.log (L / V) + 2/5 * Real.log (L / H))

/-- 组合 3α₂⁻¹ - 2α₃⁻¹ - α₁⁻¹ 消去 α₅、L、V、Σ 与代数 N，只剩三重态质量和
超粒子能标。低能耦合常数因此能约束一个 10¹⁶ GeV 附近的粒子。 -/
theorem triplet_relation {N a5 a1 a2 a3 mZ S L V Sig H : ℝ} (hZ : 0 < mZ) (hL : 0 < L)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H) (h : Matching N a5 a1 a2 a3 mZ S L V Sig H) :
    3 * a2 - 2 * a3 - a1 =
      1 / (2 * Real.pi) * (12/5 * Real.log (H / mZ) - 2 * Real.log (S / mZ)) := by
  obtain ⟨h3, h2, h1⟩ := h
  rw [Real.log_div hL.ne' hZ.ne', Real.log_div hL.ne' hV.ne'] at h1 h2 h3
  rw [Real.log_div hL.ne' hSig.ne'] at h2 h3
  rw [Real.log_div hL.ne' hH.ne'] at h1 h3
  rw [Real.log_div hH.ne' hZ.ne']
  linear_combination 3 * h2 - 2 * h3 - h1

/-- 由上式解出的单圈三重态质量，C = 3α₂⁻¹ - 2α₃⁻¹ - α₁⁻¹。 -/
noncomputable def tripletMass (mZ S C : ℝ) : ℝ :=
  mZ * Real.exp (5/6 * (Real.pi * C + Real.log (S / mZ)))

theorem tripletMass_unique {mZ S C H : ℝ} (hZ : 0 < mZ) (hH : 0 < H) :
    C = 1 / (2 * Real.pi) * (12/5 * Real.log (H / mZ) - 2 * Real.log (S / mZ)) ↔
      H = tripletMass mZ S C := by
  have hpi := Real.pi_pos
  rw [tripletMass, mul_comm mZ (Real.exp _), ← div_eq_iff hZ.ne',
    show H / mZ = Real.exp (5/6 * (Real.pi * C + Real.log (S / mZ))) ↔
      Real.log (H / mZ) = 5/6 * (Real.pi * C + Real.log (S / mZ)) from
      ⟨fun h => by rw [h, Real.log_exp], fun h => by rw [← h, Real.exp_log (div_pos hH hZ)]⟩]
  constructor
  · intro h; rw [h]; field_simp; ring
  · intro h; rw [h]; field_simp; ring

/-- sin 2β，用 tan β 表示。 -/
noncomputable def sin2beta (tb : ℝ) : ℝ := 2 * tb / (1 + tb ^ 2)

theorem sin2beta_eq (tb : ℝ) : sin2beta tb = Real.sin (2 * Real.arctan tb) := by
  rw [Real.sin_two_mul, Real.sin_arctan, Real.cos_arctan, sin2beta]
  have h : (0 : ℝ) < 1 + tb ^ 2 := by positivity
  field_simp
  rw [Real.sq_sqrt h.le]

theorem sin2beta_nonneg {tb : ℝ} (h : 0 ≤ tb) : 0 ≤ sin2beta tb := by
  unfold sin2beta; positivity

theorem sin2beta_le_one (tb : ℝ) : sin2beta tb ≤ 1 := by
  rw [sin2beta, div_le_one (by positivity)]; nlinarith [sq_nonneg (tb - 1)]

/-- p → K⁺ν̄ 的寿命，年；质量以 GeV 为单位。 -/
noncomputable def lifetimeKaon (K tb S H : ℝ) : ℝ :=
  K * 4e35 * sin2beta tb ^ 4 * (S / 1e5) ^ 2 * (H / 1e16) ^ 2

/-- 用 sin 2β 的上界 s 得到的寿命上界。 -/
theorem lifetimeKaon_le {K K' tb s S S' H H' : ℝ} (hK0 : 0 ≤ K) (htb : 0 ≤ tb) (hS0 : 0 ≤ S)
    (hH0 : 0 ≤ H) (hK : K ≤ K') (hs : sin2beta tb ≤ s) (hS : S ≤ S') (hH : H ≤ H') :
    lifetimeKaon K tb S H ≤ K' * 4e35 * s ^ 4 * (S' / 1e5) ^ 2 * (H' / 1e16) ^ 2 := by
  have h0 := sin2beta_nonneg htb
  have : 0 ≤ K' := hK0.trans hK
  unfold lifetimeKaon
  gcongr

/-- **低能标最小超对称 SU(5) 被排除**：M_S ≤ 3 TeV 且 M_HC 不超过统一允许的上限时，
对任意 tan β，即使 K 大到 100，寿命仍低于实验下限。
注意：`tripletMassMax` 在文献中是对约 1 TeV 的超粒子得到的，而这个上限随 M_S 升高
（见第 8 节），所以 M_S 明显高于 1 TeV 时，这里对 M_HC 的假定是额外的。 -/
theorem lowScaleSUSY_excluded {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 100) (htb : 0 ≤ tb)
    (hS : S ∈ Set.Icc (0 : ℝ) 3e3) (hH : H ∈ Set.Icc 0 tripletMassMax) :
    lifetimeKaon K tb S H < superKLimitKaon := by
  refine (lifetimeKaon_le hK.1 htb hS.1 hH.1 hK.2 (sin2beta_le_one tb) hS.2 hH.2).trans_lt ?_
  unfold tripletMassMax superKLimitKaon; norm_num

/-- 不依赖双圈输入的要求：M_S ≤ 1 TeV、K ≤ 1 时，实验要求 M_HC > 1.2 × 10¹⁷ GeV。 -/
theorem tripletMass_lower_bound {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (htb : 0 ≤ tb)
    (hS : S ∈ Set.Icc (0 : ℝ) 1e3) (hH : 0 ≤ H)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) : 1.2e17 < H := by
  by_contra hlt
  have := h.trans (lifetimeKaon_le hK.1 htb hS.1 hH hK.2 (sin2beta_le_one tb) hS.2 (not_lt.1 hlt))
  unfold superKLimitKaon at this
  norm_num at this

/-- 反过来约束超粒子：M_HC ≤ 10¹⁶ GeV、tan β ≥ 3、K ≤ 1 时，实验要求 M_S > 33 TeV。 -/
theorem superpartner_lower_bound {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (htb : 3 ≤ tb)
    (hS : 0 ≤ S) (hH : H ∈ Set.Icc (0 : ℝ) 1e16)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) : 3.3e4 < S := by
  have hs : sin2beta tb ≤ 0.6 := by
    rw [sin2beta, div_le_iff₀ (by positivity)]
    nlinarith [mul_nonneg (sub_nonneg.2 htb) (by linarith : 0 ≤ 3 * tb - 1)]
  by_contra hlt
  have := h.trans (lifetimeKaon_le hK.1 (by linarith) hS hH.1 hK.2 hs (not_lt.1 hlt) hH.2)
  unfold superKLimitKaon at this
  norm_num at this

/-- **高能标超对称不被排除**：M_S ≥ 100 TeV、M_HC ≥ 10¹⁶ GeV、1 ≤ tan β ≤ 3 时，
即使 K 小到 1/8，寿命仍高于实验下限。 -/
theorem highScaleSUSY_allowed {K tb S H : ℝ} (hK : 1/8 ≤ K) (htb : tb ∈ Set.Icc (1 : ℝ) 3)
    (hS : 1e5 ≤ S) (hH : 1e16 ≤ H) : superKLimitKaon < lifetimeKaon K tb S H := by
  have hs : 0.6 ≤ sin2beta tb := by
    rw [sin2beta, le_div_iff₀ (by positivity)]
    nlinarith [mul_nonneg (sub_nonneg.2 htb.1) (sub_nonneg.2 htb.2), htb.1]
  calc superKLimitKaon < 1/8 * 4e35 * 0.6 ^ 4 * (1e5 / 1e5) ^ 2 * (1e16 / 1e16) ^ 2 := by
        unfold superKLimitKaon; norm_num
    _ ≤ lifetimeKaon K tb S H := by unfold lifetimeKaon; gcongr

/-! ## 6. 双圈重整化群方程

第 5 节的 M_HC 上限是引用的。这里由双圈方程（arXiv:hep-ph/9311340 式 (4.4)–(4.5)）
推出一个较弱但自足的上限。令 u_i = α_i⁻¹，t = ln(μ / M_S) / 2π，y_f = Tr(Y_f†Y_f) / 4π：

  u_i' = -b_i - (1/4π) (Σ_j B_ij / u_j - Σ_f C_if y_f)。

不做数值积分，而用微分不等式，所以结论对方程的所有解成立。
假定（assumed）：超粒子质量都等于 1 TeV（第 7 节放宽）；1 TeV 以下用标准模型单圈；
统一能标处用单圈阈值匹配；全程 α_i ≤ 1/10，汤川耦合之和 Σ y_f ≤ 1/10。
汤川耦合只要求满足这个界，不要求满足它们自己的方程（方程见第 10、11 节）。 -/

/-- MSSM 的手征多重态：(色维数, 弱同位旋维数, 超荷, 份数)。 -/
def chiral : List (ℚ × ℚ × ℚ × ℚ) :=
  [(3, 2, 1/6, 3), (3, 1, -2/3, 3), (3, 1, 1/3, 3), (1, 2, -1/2, 3), (1, 1, 1, 3),
   (1, 2, 1/2, 1), (1, 2, -1/2, 1)]

/-- 多重态对第 i 个规范群的二次 Casimir；U(1) 取 3/5 Y²。 -/
def casimir (f : ℚ × ℚ × ℚ × ℚ) : Fin 3 → ℚ :=
  ![3/5 * f.2.2.1 ^ 2, if f.2.1 = 2 then 3/4 else 0, if f.1 = 3 then 4/3 else 0]

/-- 规范群维数。 -/
def gaugeDim : Fin 3 → ℚ := ![1, 3, 8]

/-- 指标之和的加权：S_i(R) = C_i(R) dim R / dim G_i。 -/
def index (i : Fin 3) (f : ℚ × ℚ × ℚ × ℚ) : ℚ :=
  casimir f i * (f.1 * f.2.1 * f.2.2.2) / gaugeDim i

/-- 双圈系数，由粒子内容按 N = 1 一般公式算出。 -/
def bTwo (i j : Fin 3) : ℚ :=
  (if i = j then -6 * adjoint i ^ 2 + 2 * adjoint i * (chiral.map (index i)).sum else 0) +
    4 * (chiral.map fun f => index i f * casimir f j).sum

/-- 与文献中的矩阵 B⁽²⁾ 一致。 -/
theorem bTwo_eq : bTwo = ![![199/25, 27/5, 88/5], ![9/5, 25, 24], ![11/5, 9, 14]] := by
  decide +kernel

/-- 同一份粒子内容也给出第 3 节的单圈系数。 -/
theorem bMSSM_from_chiral :
    bMSSM = fun i => -3 * adjoint i + (chiral.map (index i)).sum := by decide +kernel

/-- 汤川耦合 (u, d, e) 的双圈系数（arXiv:hep-ph/9311340 式 (4.5)）。 -/
def cYukawa : Fin 3 → Fin 3 → ℚ := ![![26/5, 14/5, 18/5], ![6, 6, 2], ![4, 4, 0]]

/-- 双圈方程的右端。 -/
noncomputable def betaTwo (u y : Fin 3 → ℝ) (i : Fin 3) : ℝ :=
  -(bMSSM i : ℝ) - 1 / (4 * Real.pi) *
    (∑ j, (bTwo i j : ℝ) * (1 / u j) - ∑ f, (cYukawa i f : ℝ) * y f)

/-- u 在 [0, T] 上满足双圈方程，并满足上面列出的微扰性与汤川耦合假定。 -/
structure TwoLoopRun (T : ℝ) (u y : ℝ → Fin 3 → ℝ) : Prop where
  solves : ∀ t ∈ Set.Icc 0 T, ∀ i,
    HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (y t) i) (Set.Icc 0 T) t
  perturbative : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i
  yukawa_nonneg : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f
  yukawa_le : ∀ t ∈ Set.Icc 0 T, ∑ f, y t f ≤ 1/10

/-- 微分不等式：导数处处不大于 p + 2 q t，则增量不大于 p t + q t²。 -/
theorem growth_le {T p q : ℝ} {f f' : ℝ → ℝ}
    (hf : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt f (f' t) (Set.Icc 0 T) t)
    (hb : ∀ t ∈ Set.Icc 0 T, f' t ≤ p + 2 * q * t) :
    ∀ t ∈ Set.Icc 0 T, f t ≤ f 0 + p * t + q * t ^ 2 := by
  intro t ht
  have hB (x : ℝ) : HasDerivAt (fun x => f 0 + p * x + q * x ^ 2) (p + 2 * q * x) x := by
    have h1 := ((hasDerivAt_id x).const_mul p).const_add (f 0)
    have h2 := ((hasDerivAt_id x).pow 2).const_mul q
    refine (h1.add h2).congr_deriv ?_
    simp; ring
  refine image_le_of_deriv_right_le_deriv_boundary (f' := f')
    (fun x hx => (hf x hx).continuousWithinAt) (fun x hx => ?_) (by simp)
    (fun x _ => (hB x).continuousAt.continuousWithinAt)
    (fun x _ => (hB x).hasDerivWithinAt) (fun x hx => hb x ⟨hx.1, hx.2.le⟩) ht
  exact (hf x ⟨hx.1, hx.2.le⟩).mono_of_mem_nhdsWithin
    (Filter.mem_of_superset (Icc_mem_nhdsGE hx.2) (Set.Icc_subset_Icc_left hx.1))

/-- 对数的有理下界与上界，由 e 的已知小数界给出。 -/
theorem le_log {x : ℝ} (n m : ℕ) (hm : 0 < m) (_hx : 0 < x)
    (h : (2.7182818286 : ℝ) ^ n ≤ x ^ m) : (n : ℝ) / m ≤ Real.log x := by
  have h1 : Real.exp 1 ^ n ≤ x ^ m :=
    (pow_le_pow_left₀ (Real.exp_pos 1).le Real.exp_one_lt_d9.le n).trans h
  have h2 := Real.log_le_log (by positivity) h1
  rw [Real.log_pow, Real.log_pow, Real.log_exp, mul_one] at h2
  rw [div_le_iff₀ (by exact_mod_cast hm)]; linarith

theorem log_le {x : ℝ} (n m : ℕ) (hm : 0 < m) (hx : 0 < x)
    (h : x ^ m ≤ (2.7182818283 : ℝ) ^ n) : Real.log x ≤ (n : ℝ) / m := by
  have h1 : x ^ m ≤ Real.exp 1 ^ n :=
    h.trans (pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le n)
  have h2 := Real.log_le_log (by positivity) h1
  rw [Real.log_pow, Real.log_pow, Real.log_exp, mul_one] at h2
  rw [le_div_iff₀ (by exact_mod_cast hm)]; linarith

/-- 1/4π 的界。 -/
theorem kappa_bounds : 0.0795 ≤ 1 / (4 * Real.pi) ∧ 1 / (4 * Real.pi) ≤ 0.0796 := by
  have h1 := Real.pi_gt_d4
  have h2 := Real.pi_lt_d4
  constructor
  · rw [le_div_iff₀ (by positivity)]; norm_num at *; linarith
  · rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith

/-- 倒数的切线下界（凸性）。 -/
theorem tangent {x X m : ℝ} (hx : 0 < x) (hm : 0 < m) (h : x ≤ X) :
    2 / m - X / m ^ 2 ≤ 1 / x := by
  have h1 : 2 / m - x / m ^ 2 ≤ 1 / x := by
    rw [← sub_nonneg]
    have : 1 / x - (2 / m - x / m ^ 2) = (x - m) ^ 2 / (x * m ^ 2) := by field_simp; ring
    rw [this]; positivity
  have h2 : x / m ^ 2 ≤ X / m ^ 2 := by gcongr
  linarith

/-- 沿双圈解，α₂⁻¹ 与 α₃⁻¹ 的线性上界。 -/
theorem twoLoop_upper {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (h : TwoLoopRun T u y) :
    ∀ t ∈ Set.Icc 0 T, u t 1 ≤ u 0 1 - 0.95 * t ∧ u t 2 ≤ u 0 2 + 3.04 * t := by
  obtain ⟨k1, k2⟩ := kappa_bounds
  set k := 1 / (4 * Real.pi) with hk
  have hk0 : 0 < k := by norm_num at k1; linarith
  -- 右端的展开
  have e2 (t : ℝ) : betaTwo (u t) (y t) 1 = -1 - k * (9/5 * (1 / u t 0)
      + 25 * (1 / u t 1) + 24 * (1 / u t 2) - (6 * y t 0 + 6 * y t 1 + 2 * y t 2)) := by
    simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three, hk]
  have e3 (t : ℝ) : betaTwo (u t) (y t) 2 = 3 - k * (11/5 * (1 / u t 0)
      + 9 * (1 / u t 1) + 14 * (1 / u t 2) - (4 * y t 0 + 4 * y t 1)) := by
    simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three, hk]
  have inv0 (t) (ht : t ∈ Set.Icc 0 T) (i) : 0 ≤ 1 / u t i := by
    have := h.perturbative t ht i
    exact one_div_nonneg.2 (by linarith)
  have inv1 (t) (ht : t ∈ Set.Icc 0 T) (i) : 1 / u t i ≤ 1/10 :=
    one_div_le_one_div_of_le (by norm_num) (h.perturbative t ht i)
  have ysum (t) (ht : t ∈ Set.Icc 0 T) : y t 0 + y t 1 + y t 2 ≤ 1/10 := by
    simpa [Fin.sum_univ_three] using h.yukawa_le t ht
  have b2 (t) (ht : t ∈ Set.Icc 0 T) : u t 1 ≤ u 0 1 - 0.95 * t := by
    have := growth_le (f := fun x => u x 1) (p := -0.95) (q := 0)
      (fun t ht => h.solves t ht 1) (fun t ht => ?_) t ht
    · norm_num at this ⊢; linarith
    · rw [e2]
      have hy := h.yukawa_nonneg t ht
      have : k * (-0.6) ≤ k * (9/5 * (1 / u t 0) + 25 * (1 / u t 1) + 24 * (1 / u t 2)
          - (6 * y t 0 + 6 * y t 1 + 2 * y t 2)) := by
        apply mul_le_mul_of_nonneg_left _ hk0.le
        have := inv0 t ht 0; have := inv0 t ht 1; have := inv0 t ht 2
        have := hy 2; have := ysum t ht
        linarith
      norm_num at *; linarith
  have b3 (t) (ht : t ∈ Set.Icc 0 T) : u t 2 ≤ u 0 2 + 3.04 * t := by
    have := growth_le (f := fun x => u x 2) (p := 3.04) (q := 0)
      (fun t ht => h.solves t ht 2) (fun t ht => ?_) t ht
    · norm_num at this ⊢; linarith
    · rw [e3]
      have hy := h.yukawa_nonneg t ht
      have : k * (-0.4) ≤ k * (11/5 * (1 / u t 0) + 9 * (1 / u t 1) + 14 * (1 / u t 2)
          - (4 * y t 0 + 4 * y t 1)) := by
        apply mul_le_mul_of_nonneg_left _ hk0.le
        have := inv0 t ht 0; have := inv0 t ht 1; have := inv0 t ht 2
        have := hy 2; have := ysum t ht
        linarith
      norm_num at *; linarith
  exact fun t ht => ⟨b2 t ht, b3 t ht⟩

/-- 核心估计：双圈效应使组合 3u₂ - 2u₃ - u₁ 比单圈多下降至少 0.824 - 0.42 σ。
σ = ln(M_S / 1 TeV) / 2π 表示起点高于 1 TeV 多少；σ = 0 时见 `twoLoop_drop`。 -/
theorem twoLoop_drop_scale {T σ : ℝ} {u y : ℝ → Fin 3 → ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75)
    (hT : T ∈ Set.Icc (4.75 - σ) (4.95 - σ)) (h : TwoLoopRun T u y)
    (h1 : 57.2 - 4.1 * σ ≤ u 0 0) (h2 : u 0 1 ≤ 30.8 + 19/6 * σ) (h3 : u 0 2 ≤ 11.57 + 7 * σ) :
    3 * u T 1 - 2 * u T 2 - u T 0 ≤
      3 * u 0 1 - 2 * u 0 2 - u 0 0 - 2.4 * T - (0.824 - 0.42 * σ) := by
  obtain ⟨s0, s1⟩ := hσ
  obtain ⟨k1, k2⟩ := kappa_bounds
  set k := 1 / (4 * Real.pi) with hk
  have hk0 : 0 < k := by norm_num at k1; linarith
  have hT0 : (0 : ℝ) ≤ T := by have := hT.1; norm_num at this s1; linarith
  -- 右端的展开
  have e1 (t : ℝ) : betaTwo (u t) (y t) 0 = -(33/5) - k * (199/25 * (1 / u t 0)
      + 27/5 * (1 / u t 1) + 88/5 * (1 / u t 2) - (26/5 * y t 0 + 14/5 * y t 1 + 18/5 * y t 2)) := by
    simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three, hk]
  have e2 (t : ℝ) : betaTwo (u t) (y t) 1 = -1 - k * (9/5 * (1 / u t 0)
      + 25 * (1 / u t 1) + 24 * (1 / u t 2) - (6 * y t 0 + 6 * y t 1 + 2 * y t 2)) := by
    simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three, hk]
  have e3 (t : ℝ) : betaTwo (u t) (y t) 2 = 3 - k * (11/5 * (1 / u t 0)
      + 9 * (1 / u t 1) + 14 * (1 / u t 2) - (4 * y t 0 + 4 * y t 1)) := by
    simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three, hk]
  have inv0 (t) (ht : t ∈ Set.Icc 0 T) (i) : 0 ≤ 1 / u t i := by
    have := h.perturbative t ht i
    exact one_div_nonneg.2 (by linarith)
  have inv1 (t) (ht : t ∈ Set.Icc 0 T) (i) : 1 / u t i ≤ 1/10 :=
    one_div_le_one_div_of_le (by norm_num) (h.perturbative t ht i)
  have ysum (t) (ht : t ∈ Set.Icc 0 T) : y t 0 + y t 1 + y t 2 ≤ 1/10 := by
    simpa [Fin.sum_univ_three] using h.yukawa_le t ht
  -- 第一步：各耦合的粗界
  have b1 (t) (ht : t ∈ Set.Icc 0 T) : 23 ≤ u t 0 := by
    have := growth_le (f := fun x => -u x 0) (p := 6.85) (q := 0)
      (fun t ht => (h.solves t ht 0).neg) (fun t ht => ?_) t ht
    · have h5 := ht.2.trans hT.2
      norm_num at this h5 h1 ⊢; linarith
    · rw [e1]
      have hy := h.yukawa_nonneg t ht
      have : k * (199/25 * (1 / u t 0) + 27/5 * (1 / u t 1) + 88/5 * (1 / u t 2)
          - (26/5 * y t 0 + 14/5 * y t 1 + 18/5 * y t 2)) ≤ k * 3.1 := by
        apply mul_le_mul_of_nonneg_left _ hk0.le
        have := inv1 t ht 0; have := inv1 t ht 1; have := inv1 t ht 2
        have := hy 0; have := hy 1; have := hy 2
        norm_num at *; linarith
      norm_num at *; linarith
  have b2 (t) (ht : t ∈ Set.Icc 0 T) : u t 1 ≤ 30.8 + 19/6 * σ - 0.95 * t := by
    have := (twoLoop_upper h t ht).1; linarith
  have b3 (t) (ht : t ∈ Set.Icc 0 T) : u t 2 ≤ 11.57 + 7 * σ + 3.04 * t := by
    have := (twoLoop_upper h t ht).2; linarith
  -- 第二步：把粗界代回，估计组合的导数
  have main := growth_le (f := fun x => 3 * u x 1 - 2 * u x 2 - u x 0)
    (p := -2.4 - 0.0795 * (2.6 - 0.742 * σ)) (q := 0.0795 * 0.0875)
    (fun t ht => (((h.solves t ht 1).const_mul 3).sub ((h.solves t ht 2).const_mul 2)).sub
      (h.solves t ht 0)) (fun t ht => ?_) T ⟨hT0, le_rfl⟩
  · have a := hT.1
    have b := hT.2
    have hd : 0 ≤ (T - (4.75 - σ)) * (2.6 - 0.742 * σ - 0.0875 * (T + (4.75 - σ))) :=
      mul_nonneg (by linarith) (by norm_num at b s1 ⊢; linarith)
    have := sq_nonneg σ
    norm_num at main hd s1 ⊢
    nlinarith
  · rw [e1, e2, e3]
    have hy := h.yukawa_nonneg t ht
    have t2 := tangent (m := 28.5) (by have := h.perturbative t ht 1; linarith) (by norm_num)
      (b2 t ht)
    have t3 := tangent (m := 18.5) (by have := h.perturbative t ht 2; linarith) (by norm_num)
      (b3 t ht)
    have t1 : 1 / u t 0 ≤ 1/23 := one_div_le_one_div_of_le (by norm_num) (b1 t ht)
    have hR : 2.6 - 0.742 * σ - 0.175 * t ≤ -174/25 * (1 / u t 0) + 258/5 * (1 / u t 1)
        + 132/5 * (1 / u t 2) - (24/5 * y t 0 + 36/5 * y t 1 + 12/5 * y t 2) := by
      have := hy 0; have := hy 2; have := ysum t ht; have := ht.1
      norm_num at *; linarith
    have h5 := ht.2.trans hT.2
    have hpos : 0 ≤ 2.6 - 0.742 * σ - 0.175 * t := by norm_num at h5 ⊢; linarith
    have := mul_le_mul k1 hR hpos hk0.le
    norm_num at *; linarith

/-- 从 1 TeV 起跑的特例。 -/
theorem twoLoop_drop {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (hT : T ∈ Set.Icc (4.75 : ℝ) 4.95)
    (h : TwoLoopRun T u y) (h1 : 57.2 ≤ u 0 0) (h2 : u 0 1 ≤ 30.8) (h3 : u 0 2 ≤ 11.57) :
    3 * u T 1 - 2 * u T 2 - u T 0 ≤ 3 * u 0 1 - 2 * u 0 2 - u 0 0 - 2.4 * T - 0.82 := by
  have := twoLoop_drop_scale (σ := 0) (by norm_num) (by simpa using hT) h
    (by simpa using h1) (by simpa using h2) (by simpa using h3)
  norm_num at this ⊢; linarith

/-- M_Z 处的输入，各取约两倍实验误差（出处同 `InRange`）。 -/
def MeasuredAtMZ (A s g : ℝ) : Prop :=
  A ∈ Set.Icc 127.893 127.957 ∧ s ∈ Set.Icc 0.23091 0.23147 ∧ g ∈ Set.Icc 0.1161 0.1197

/-- 1 TeV 处的初值：标准模型单圈跑动，再从 MS-bar 换到 DR-bar 方案（-C_A/12π）。 -/
noncomputable def startAtTeV (A s g : ℝ) (i : Fin 3) : ℝ :=
  inverseCouplings A s g i - bSM i * (Real.log (1000 / massZ) / (2 * Real.pi))
    - adjoint i / (12 * Real.pi)

/-- 从 1 TeV 跑到 L 对应的 t。 -/
noncomputable def runLength (L : ℝ) : ℝ := Real.log (L / 1000) / (2 * Real.pi)

/-- 阈值匹配总有解：它不会使下面定理的前提落空。 -/
theorem matching_exists (a1 a2 a3 : ℝ) {L : ℝ} (hL : 0 < L) :
    ∃ a5 V Sig H, 0 < V ∧ 0 < Sig ∧ 0 < H ∧ Matching 3 a5 a1 a2 a3 L L L V Sig H := by
  have hpi := Real.pi_pos
  set h := 5/6 * (2 * Real.pi) * (a3 - a2) - 5/12 * (2 * Real.pi) * (a2 - a1) with hh
  set v := (2 * Real.pi * (a3 - a2) - h) / 2 with hv
  have logdiv (x : ℝ) : Real.log (L / (L * Real.exp (-x))) = x := by
    rw [← div_div, div_self hL.ne', one_div, ← Real.exp_neg, neg_neg, Real.log_exp]
  refine ⟨a2 + 1 / (2 * Real.pi) * (6 * v), L * Real.exp (-v), L, L * Real.exp (-h),
    by positivity, hL, by positivity, ?_, ?_, ?_⟩
  all_goals
    simp only [logdiv, div_self hL.ne', Real.log_one, hv, hh]
    field_simp
    ring

/-- 超粒子阈值对单圈系数的贡献，依次为胶微子、W 微子、希格斯微子、重希格斯二重态。
规范微子为 2/3 C_A，二重态按 `index` 计算（见 `threshold_sum`）。 -/
def threshold : Fin 4 → Fin 3 → ℚ :=
  ![![0, 0, 2], ![0, 4/3, 0], ![2/5, 2/3, 0], ![1/10, 1/6, 0]]

/-- 校验：加上标量夸克与标量轻子（每个手征多重态 1/3 指标），
阈值贡献恰好补足标准模型与 MSSM 的单圈系数之差。 -/
theorem threshold_sum : ∀ i, bSM i + ∑ p, threshold p i +
    1/3 * ((chiral.take 5).map (index i)).sum = bMSSM i := by decide +kernel

/-- 质量谱 m = (胶微子, W 微子, 希格斯微子, 重希格斯) 时，单圈阈值修正后的 1 TeV 初值；
标量夸克与标量轻子仍在 1 TeV。 -/
noncomputable def startWithSpectrum (A s g : ℝ) (m : Fin 4 → ℝ) (i : Fin 3) : ℝ :=
  startAtTeV A s g i - 1 / (2 * Real.pi) * ∑ p, (threshold p i : ℝ) * Real.log (1000 / m p)

/-- 允许的质量范围（GeV，assumed）。 -/
def SpectrumRange (m : Fin 4 → ℝ) : Prop :=
  (0 < m 0 ∧ m 0 ≤ 3000) ∧ (0 < m 1 ∧ m 1 ≤ 1000) ∧ (100 ≤ m 2 ∧ m 2 ≤ 1000) ∧
    (100 ≤ m 3 ∧ m 3 ≤ 1000)

set_option exponentiation.threshold 400 in
/-- ln(7.2 × 10¹³) 的严格下界。 -/
theorem log_7213 : (31.9 : ℝ) < Real.log 7.2e13 := by
  have h := le_log (x := 7.2e13 / 1.0001) 319 10 (by norm_num) (by norm_num) (by norm_num)
  have := Real.log_lt_log (by norm_num) (show (7.2e13 / 1.0001 : ℝ) < 7.2e13 by norm_num)
  norm_num at *; linarith

/-- 输入误差传到 1 TeV 初值后的界；最后一项是决定 M_HC 的组合。 -/
theorem startAtTeV_bounds {A s g : ℝ} (hin : MeasuredAtMZ A s g) :
    57.399 ≤ startAtTeV A s g 0 ∧
    (30.68 ≤ startAtTeV A s g 1 ∧ startAtTeV A s g 1 ≤ 30.78) ∧ startAtTeV A s g 2 ≤ 11.216 ∧
    3 * startAtTeV A s g 1 - 2 * startAtTeV A s g 2 - startAtTeV A s g 0 ≤ 12.992 := by
  obtain ⟨⟨A1, A2⟩, ⟨s1, s2⟩, ⟨g1, g2⟩⟩ := hin
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  set z := Real.log (1000 / massZ) / (2 * Real.pi) with hz
  have z1 : 0.38 ≤ z := by
    have := le_log (x := 1000 / massZ) 239 100 (by norm_num) (by norm_num [massZ])
      (by norm_num [massZ])
    rw [hz, le_div_iff₀ (by positivity)]; norm_num at *; linarith
  have z2 : z ≤ 0.383 := by
    have := log_le (x := 1000 / massZ) 24 10 (by norm_num) (by norm_num [massZ])
      (by norm_num [massZ])
    rw [hz, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have q1 : 0.0265 ≤ 1 / (12 * Real.pi) := by
    rw [le_div_iff₀ (by positivity)]; norm_num at *; linarith
  have q2 : 1 / (12 * Real.pi) ≤ 0.0266 := by
    rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have u0 : startAtTeV A s g 0 = 3/5 * A * (1 - s) - 41/10 * z := by
    simp [startAtTeV, inverseCouplings, bSM_eq, adjoint, hz]
  have u1 : startAtTeV A s g 1 = A * s + 19/6 * z - 2 * (1 / (12 * Real.pi)) := by
    simp [startAtTeV, inverseCouplings, bSM_eq, adjoint, hz]; ring
  have u2 : startAtTeV A s g 2 = 1 / g + 7 * z - 3 * (1 / (12 * Real.pi)) := by
    simp [startAtTeV, inverseCouplings, bSM_eq, adjoint, hz]; ring
  have hg : 0 < g := by norm_num at g1; linarith
  have G1 : 8.354 ≤ 1 / g := by rw [le_div_iff₀ hg]; norm_num at *; linarith
  have G2 : 1 / g ≤ 8.614 := by rw [div_le_iff₀ hg]; norm_num at *; linarith
  have As0 : 29.531 ≤ A * s := by
    have := mul_le_mul A1 s1 (by norm_num) (by norm_num at A1; linarith)
    norm_num at this ⊢; linarith
  have As1 : A * s ≤ 29.6183 := by
    have := mul_le_mul A2 s2 (by norm_num at s1; linarith) (by norm_num)
    norm_num at this ⊢; linarith
  have As2 : 58.97 ≤ 3/5 * A * (1 - s) := by
    norm_num at A1 A2 As1 ⊢; nlinarith
  have As3 : A * (3.6 * s - 0.6) ≤ 29.8514 := by
    have := mul_le_mul A2 (show 3.6 * s - 0.6 ≤ 0.233292 by norm_num at s2 ⊢; linarith)
      (by norm_num at s1 ⊢; linarith) (by norm_num)
    norm_num at this ⊢; linarith
  rw [u0, u1, u2]
  refine ⟨?_, ⟨?_, ?_⟩, ?_, ?_⟩ <;> norm_num at * <;> linarith

/-- 质量谱初值的展开；w = 1/2π。 -/
theorem startWithSpectrum_eq (A s g : ℝ) (m : Fin 4 → ℝ) :
    startWithSpectrum A s g m 0 = startAtTeV A s g 0
      - (2/5 * (1 / (2 * Real.pi) * Real.log (1000 / m 2))
        + 1/10 * (1 / (2 * Real.pi) * Real.log (1000 / m 3))) ∧
    startWithSpectrum A s g m 1 = startAtTeV A s g 1
      - (4/3 * (1 / (2 * Real.pi) * Real.log (1000 / m 1))
        + 2/3 * (1 / (2 * Real.pi) * Real.log (1000 / m 2))
        + 1/6 * (1 / (2 * Real.pi) * Real.log (1000 / m 3))) ∧
    startWithSpectrum A s g m 2 = startAtTeV A s g 2
      - 2 * (1 / (2 * Real.pi) * Real.log (1000 / m 0)) := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [startWithSpectrum, threshold, Fin.sum_univ_four] <;> ring

/-- 阈值对数的界：质量不超过 3 TeV，或在 100 GeV–1 TeV 内。 -/
theorem log_threshold_ge {x : ℝ} (hx : 0 < x) (h : x ≤ 3000) :
    -(1.1 : ℝ) ≤ Real.log (1000 / x) := by
  have := log_le (x := 3) 11 10 (by norm_num) (by norm_num) (by norm_num)
  have := Real.log_le_log (by positivity) (show x / 1000 ≤ 3 by linarith)
  rw [← inv_div, Real.log_inv]; norm_num at *; linarith

theorem log_threshold_le {x : ℝ} (hx : 100 ≤ x) : Real.log (1000 / x) ≤ 2.334 := by
  have := log_le (x := 10) 7 3 (by norm_num) (by norm_num) (by norm_num)
  have := Real.log_le_log (by positivity)
    (show 1000 / x ≤ 10 by rw [div_le_iff₀ (by linarith)]; linarith)
  norm_num at *; linarith

set_option exponentiation.threshold 400 in
/-- 一般质量谱下的核心估计（对数形式）；第 6、7 节的上限都是它的推论。
L 是匹配能标，取在 (1–3) × 10¹⁶ GeV。 -/
theorem tripletMass_log_le {A s g a5 L V Sig H : ℝ} {m : Fin 4 → ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hrun : TwoLoopRun (runLength L) u y) (hstart : ∀ i, u 0 i = startWithSpectrum A s g m i)
    (hm : SpectrumRange m)
    (hmatch : Matching 3 a5 (u (runLength L) 0) (u (runLength L) 1) (u (runLength L) 2)
      L L L V Sig H) :
    Real.log (H / 1000) ≤ 31.9 - 5/3 * Real.log (m 0 / m 1) + 2/3 * Real.log (m 2 / 1000)
      + 1/6 * Real.log (m 3 / 1000) := by
  obtain ⟨B0, ⟨-, B1⟩, B2, BC⟩ := startAtTeV_bounds hin
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hL0 : 0 < L := by have := hL.1; norm_num at this; linarith
  have hTdef : runLength L = Real.log (L / 1000) / (2 * Real.pi) := rfl
  set T := runLength L
  -- 跑动区间的长度
  have l1 : 29.9 ≤ Real.log (L / 1000) := by
    have := le_log (x := 1e13) 299 10 (by norm_num) (by norm_num) (by norm_num)
    have := Real.log_le_log (by norm_num) (show (1e13 : ℝ) ≤ L / 1000 by
      have := hL.1; norm_num at this ⊢; linarith)
    norm_num at *; linarith
  have l2 : Real.log (L / 1000) ≤ 31.1 := by
    have := log_le (x := 3e13) 311 10 (by norm_num) (by norm_num) (by norm_num)
    have := Real.log_le_log (by positivity) (show L / 1000 ≤ (3e13 : ℝ) by
      have := hL.2; norm_num at this ⊢; linarith)
    norm_num at *; linarith
  have hT : T ∈ Set.Icc (4.75 : ℝ) 4.95 := by
    constructor
    · rw [hTdef, le_div_iff₀ (by positivity)]; norm_num at *; linarith
    · rw [hTdef, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  -- 各超粒子的阈值对数
  obtain ⟨⟨c0, d0⟩, ⟨c1, d1⟩, ⟨c2, d2⟩, ⟨c3, d3⟩⟩ := hm
  have logdiv {x : ℝ} (hx : 0 < x) : Real.log (1000 / x) = -Real.log (x / 1000) := by
    rw [← Real.log_inv, inv_div]
  set w := 1 / (2 * Real.pi) with hw
  have w0 : 0 < w := by positivity
  have w2 : w ≤ 0.1592 := by rw [hw, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have hx2 : 0 < m 2 := by linarith
  have hx3 : 0 < m 3 := by linarith
  have g0 := log_threshold_ge c0 d0
  have g1' : 0 ≤ Real.log (1000 / m 1) := Real.log_nonneg (by rw [le_div_iff₀ c1]; linarith)
  have e2 : 0 ≤ Real.log (1000 / m 2) := Real.log_nonneg (by rw [le_div_iff₀ hx2]; linarith)
  have e3 : 0 ≤ Real.log (1000 / m 3) := Real.log_nonneg (by rw [le_div_iff₀ hx3]; linarith)
  have f2 := log_threshold_le c2
  have f3 := log_threshold_le c3
  have wg0 := mul_le_mul_of_nonneg_left g0 w0.le
  have wg1 := mul_nonneg w0.le g1'
  have we2 := mul_nonneg w0.le e2
  have we3 := mul_nonneg w0.le e3
  have wf2 := mul_le_mul_of_nonneg_left f2 w0.le
  have wf3 := mul_le_mul_of_nonneg_left f3 w0.le
  have split : Real.log (m 0 / m 1) = Real.log (1000 / m 1) - Real.log (1000 / m 0) := by
    rw [Real.log_div c0.ne' c1.ne', Real.log_div (by norm_num) c1.ne',
      Real.log_div (by norm_num) c0.ne']; ring
  obtain ⟨E0, E1, E2⟩ := startWithSpectrum_eq A s g m
  have u0 := (hstart 0).trans E0
  have u1 := (hstart 1).trans E1
  have u2 := (hstart 2).trans E2
  rw [← hw] at u0 u1 u2
  have drop := twoLoop_drop hT hrun (by rw [u0]; norm_num at *; linarith)
    (by rw [u1]; norm_num at *; linarith) (by rw [u2]; norm_num at *; linarith)
  have rel := triplet_relation hL0 hL0 hV hSig hH hmatch
  rw [div_self hL0.ne', Real.log_one, mul_zero, sub_zero] at rel
  have hTL : 2.4 * T = 1 / (2 * Real.pi) * (12/5 * Real.log (L / 1000)) := by
    rw [hTdef]; field_simp; norm_num
  have hsum : Real.log (H / L) + Real.log (L / 1000) = Real.log (H / 1000) := by
    rw [← Real.log_mul (by positivity) (by positivity)]; congr 1; field_simp
  -- 合起来
  have key : w * (12/5 * Real.log (H / 1000) + 4 * Real.log (m 0 / m 1)
      + 8/5 * Real.log (1000 / m 2) + 2/5 * Real.log (1000 / m 3)) ≤ 12.18 := by
    have e : w * (12/5 * Real.log (H / 1000)) = w * (12/5 * Real.log (H / L)) + 2.4 * T := by
      rw [← hsum, hTL]; ring
    rw [mul_add, mul_add, mul_add, e, ← rel, split]
    rw [u0, u1, u2] at drop
    norm_num at *; linarith
  rw [hw, one_div, inv_mul_le_iff₀ (by positivity)] at key
  rw [logdiv hx2, logdiv hx3] at key
  norm_num at *; linarith

/-- **双圈三重态质量上限**：M_S = 1 TeV 时，任何满足方程、假定与阈值匹配的解
都给出 M_HC < 7.2 × 10¹⁶ GeV。这是所有超粒子质量相同的特例。 -/
theorem tripletMass_twoLoop {A s g a5 L V Sig H : ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hrun : TwoLoopRun (runLength L) u y) (hstart : ∀ i, u 0 i = startAtTeV A s g i)
    (hmatch : Matching 3 a5 (u (runLength L) 0) (u (runLength L) 1) (u (runLength L) 2)
      L L L V Sig H) : H < 7.2e16 := by
  have key := tripletMass_log_le (m := fun _ => 1000) hin hL hV hSig hH hrun
    (fun i => by rw [hstart]; simp [startWithSpectrum])
    (by norm_num [SpectrumRange]) hmatch
  have h1 : (31.9 : ℝ) < Real.log 7.2e13 := log_7213
  by_contra hcon
  have := Real.log_le_log (by norm_num) (show (7.2e13 : ℝ) ≤ H / 1000 by
    have := not_lt.1 hcon; norm_num at this ⊢; linarith)
  norm_num at *; linarith

/-- **由双圈方程得到的排除**，不使用 `tripletMassMax`：M_S = 1 TeV、tan β ≥ 1.8、
K ≤ 5 时寿命低于实验下限。（tan β < 1.8 时顶夸克汤川耦合在统一能标前失去微扰性，
见 arXiv:hep-ph/0108104。） -/
theorem lowScaleSUSY_excluded_twoLoop {A s g a5 L V Sig H K tb : ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hrun : TwoLoopRun (runLength L) u y) (hstart : ∀ i, u 0 i = startAtTeV A s g i)
    (hmatch : Matching 3 a5 (u (runLength L) 0) (u (runLength L) 1) (u (runLength L) 2)
      L L L V Sig H)
    (hK : K ∈ Set.Icc (0 : ℝ) 5) (htb : 1.8 ≤ tb) :
    lifetimeKaon K tb 1000 H < superKLimitKaon := by
  have hM := tripletMass_twoLoop hin hL hV hSig hH hrun hstart hmatch
  have hs : sin2beta tb ≤ 0.85 := by
    rw [sin2beta, div_le_iff₀ (by positivity)]
    norm_num at htb ⊢; nlinarith
  have htb0 : 0 ≤ tb := by norm_num at htb; linarith
  refine (lifetimeKaon_le hK.1 htb0 (by norm_num) hH.le hK.2 hs le_rfl hM.le).trans_lt ?_
  unfold superKLimitKaon; norm_num

/-! ## 7. 胶微子与 W 微子的质量差

第 6 节假定超粒子质量都相同。这里允许规范微子、希格斯微子与重希格斯各有质量，
阈值用单圈（对数）修正，与 arXiv:hep-ph/9207279 式 (4.8) 一致：

  -2 ln(M_S / M_Z) → 4 ln(M_胶 / M_W微) - (8/5) ln(M_希 / M_Z) - (2/5) ln(m_H / M_Z)。

胶微子越重于 W 微子，M_HC 的上限越低。 -/

/-- **一般质量谱下的上限**：
M_HC < 7.2 × 10¹⁶ GeV × (M_W微 / M_胶)^(5/3) (M_希 / TeV)^(2/3) (m_H / TeV)^(1/6)。 -/
theorem tripletMass_spectrum {A s g a5 L V Sig H : ℝ} {m : Fin 4 → ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hrun : TwoLoopRun (runLength L) u y) (hstart : ∀ i, u 0 i = startWithSpectrum A s g m i)
    (hm : SpectrumRange m)
    (hmatch : Matching 3 a5 (u (runLength L) 0) (u (runLength L) 1) (u (runLength L) 2)
      L L L V Sig H) :
    H < 7.2e16 * (m 1 / m 0) ^ (5/3 : ℝ) * (m 2 / 1000) ^ (2/3 : ℝ) * (m 3 / 1000) ^ (1/6 : ℝ) := by
  have key := tripletMass_log_le hin hL hV hSig hH hrun hstart hm hmatch
  obtain ⟨⟨c0, _⟩, ⟨c1, _⟩, ⟨c2, _⟩, ⟨c3, _⟩⟩ := hm
  have h2 : 0 < m 2 / 1000 := by linarith
  have h3 : 0 < m 3 / 1000 := by linarith
  have h1 : 0 < m 1 / m 0 := by positivity
  have p1 := Real.rpow_pos_of_pos h1 (5/3)
  have p2 := Real.rpow_pos_of_pos h2 (2/3)
  have p3 := Real.rpow_pos_of_pos h3 (1/6)
  have inv : Real.log (m 0 / m 1) = -Real.log (m 1 / m 0) := by rw [← Real.log_inv, inv_div]
  have e : Real.log (7.2e13 * (m 1 / m 0) ^ (5/3 : ℝ) * (m 2 / 1000) ^ (2/3 : ℝ)
      * (m 3 / 1000) ^ (1/6 : ℝ)) = Real.log 7.2e13 + 5/3 * Real.log (m 1 / m 0)
        + 2/3 * Real.log (m 2 / 1000) + 1/6 * Real.log (m 3 / 1000) := by
    rw [Real.log_mul (by positivity) p3.ne', Real.log_mul (by positivity) p2.ne',
      Real.log_mul (by norm_num) p1.ne', Real.log_rpow h1, Real.log_rpow h2, Real.log_rpow h3]
  have hlt : H / 1000 < 7.2e13 * (m 1 / m 0) ^ (5/3 : ℝ) * (m 2 / 1000) ^ (2/3 : ℝ)
      * (m 3 / 1000) ^ (1/6 : ℝ) := by
    refine (Real.log_lt_log_iff (by positivity) (by positivity)).1 ?_
    rw [e]; have := log_7213; rw [inv] at key; linarith
  rw [div_lt_iff₀ (by norm_num)] at hlt
  calc H < _ := hlt
    _ = _ := by ring

/-- 单圈下规范微子质量与耦合成正比：若 u' = -b、M' = b M / u
（arXiv:hep-ph/9311340 式 (4.6) 的单圈部分），则 M u 沿跑动不变。 -/
theorem gaugino_invariant {T b : ℝ} {u M : ℝ → ℝ} (hu0 : ∀ t ∈ Set.Icc 0 T, u t ≠ 0)
    (hu : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt u (-b) (Set.Icc 0 T) t)
    (hM : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt M (b * M t / u t) (Set.Icc 0 T) t) :
    ∀ t ∈ Set.Icc 0 T, M t * u t = M 0 * u 0 := by
  have hd : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt (fun x => M x * u x) 0 (Set.Icc 0 T) t :=
    fun t ht => ((hM t ht).mul (hu t ht)).congr_deriv (by have := hu0 t ht; field_simp; ring)
  intro t ht
  have h1 := growth_le (p := 0) (q := 0) hd (by simp) t ht
  have h2 := growth_le (p := 0) (q := 0) (fun t ht => (hd t ht).neg) (by simp) t ht
  simp at h1 h2
  linarith

/-- 规范微子质量统一：M_i / α_i 在统一能标处相同，于是（单圈，`gaugino_invariant`）
在 1 TeV 处也相同。留出 4% 余量给被忽略的双圈修正（assumed）。 -/
def GauginoUnified (m : Fin 4 → ℝ) (u : ℝ → Fin 3 → ℝ) : Prop :=
  0.96 * (m 1 * u 0 1) ≤ m 0 * u 0 2

/-- 规范微子质量统一迫使胶微子至少是 W 微子的 2.5 倍重。 -/
theorem gluino_wino_ratio {A s g : ℝ} {m : Fin 4 → ℝ} {u : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hstart : ∀ i, u 0 i = startWithSpectrum A s g m i)
    (hm : SpectrumRange m) (hw : 100 ≤ m 1) (h2 : m 2 = 1000) (h3 : m 3 = 1000)
    (hG : GauginoUnified m u) : 2.5 * m 1 ≤ m 0 := by
  obtain ⟨-, ⟨B1, -⟩, B2, -⟩ := startAtTeV_bounds hin
  obtain ⟨⟨c0, d0⟩, ⟨c1, d1⟩, -, -⟩ := hm
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  set w := 1 / (2 * Real.pi) with hw'
  have w0 : 0 < w := by positivity
  have w2 : w ≤ 0.1592 := by rw [hw', div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have g0 := log_threshold_ge c0 d0
  have g1' := log_threshold_le hw
  have wg0 := mul_le_mul_of_nonneg_left g0 w0.le
  have wg1 := mul_le_mul_of_nonneg_left g1' w0.le
  obtain ⟨-, E1, E2⟩ := startWithSpectrum_eq A s g m
  have u1 := (hstart 1).trans E1
  have u2 := (hstart 2).trans E2
  rw [← hw'] at u1 u2
  rw [h2, h3, div_self (by norm_num), Real.log_one] at u1
  have b1 : 30.18 ≤ u 0 1 := by rw [u1]; norm_num at *; linarith
  have b2 : u 0 2 ≤ 11.57 := by rw [u2]; norm_num at *; linarith
  have t1 := mul_le_mul_of_nonneg_left b1 c1.le
  have t2 := mul_le_mul_of_nonneg_left b2 c0.le
  unfold GauginoUnified at hG
  norm_num at *; linarith

/-- **规范微子质量统一时的排除**：标量超粒子、希格斯微子与重希格斯在 1 TeV，
W 微子在 100 GeV–1 TeV、胶微子不超过 3 TeV。对任意 tan β ≥ 0 与 K ≤ 60，
p → K⁺ν̄ 的寿命低于实验下限；不使用 `tripletMassMax`。
（寿命公式要求希格斯微子质量等于 M_S，所以这里固定 m 2 = 1000。） -/
theorem gauginoUnified_excluded {A s g a5 L V Sig H K tb : ℝ} {m : Fin 4 → ℝ}
    {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hrun : TwoLoopRun (runLength L) u y) (hstart : ∀ i, u 0 i = startWithSpectrum A s g m i)
    (hm : SpectrumRange m) (hw : 100 ≤ m 1) (h2 : m 2 = 1000) (h3 : m 3 = 1000)
    (hG : GauginoUnified m u)
    (hmatch : Matching 3 a5 (u (runLength L) 0) (u (runLength L) 1) (u (runLength L) 2)
      L L L V Sig H)
    (hK : K ∈ Set.Icc (0 : ℝ) 60) (htb : 0 ≤ tb) :
    lifetimeKaon K tb 1000 H < superKLimitKaon := by
  have hM := tripletMass_spectrum hin hL hV hSig hH hrun hstart hm hmatch
  have hr := gluino_wino_ratio hin hstart hm hw h2 h3 hG
  have c0 := hm.1.1
  have c1 := hm.2.1.1
  have hx : m 1 / m 0 ≤ 2/5 := by rw [div_le_iff₀ c0]; norm_num at hr; linarith
  have hp : (m 1 / m 0) ^ (5/3 : ℝ) ≤ 0.2173 := by
    refine (Real.rpow_le_rpow (by positivity) hx (by norm_num)).trans ?_
    have h5 : ((2/5 : ℝ) ^ (5/3 : ℝ)) ^ 3 = (2/5) ^ 5 := by
      rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num), ← Real.rpow_natCast]; norm_num
    refine le_of_pow_le_pow_left₀ (n := 3) (by norm_num) (by norm_num) ?_
    rw [h5]; norm_num
  have hH' : H ≤ 1.565e16 := by
    rw [h2, h3] at hM
    norm_num at hM hp ⊢; linarith
  refine (lifetimeKaon_le hK.1 htb (by norm_num) hH.le hK.2 (sin2beta_le_one tb) le_rfl
    hH').trans_lt ?_
  unfold superKLimitKaon; norm_num

/-! ## 8. 标量超粒子质量的下限

第 6、7 节把标量超粒子固定在 1 TeV。这里让 M_S 在 1–100 TeV 内变动：
M_S 以下用标准模型单圈加规范微子阈值，M_S 以上用双圈 MSSM。
希格斯微子与重希格斯取质量 M_S（寿命公式 arXiv:1304.3651 式 (19) 要求 μ_H = M_S）。

M_S 升高时 M_HC 的上限也升高，寿命随之增长，所以“寿命不低于实验下限”
反过来给出 M_S 的下限。 -/

/-- 从 S 跑到 L 对应的 t。 -/
noncomputable def runFrom (S L : ℝ) : ℝ := Real.log (L / S) / (2 * Real.pi)

/-- 能标 S 处的初值：标准模型单圈跑到 S，加上轻于（或重于）S 的粒子的单圈阈值。 -/
noncomputable def startAtScale (A s g S : ℝ) (m : Fin 4 → ℝ) (i : Fin 3) : ℝ :=
  startAtTeV A s g i - bSM i * (Real.log (S / 1000) / (2 * Real.pi))
    - 1 / (2 * Real.pi) * ∑ p, (threshold p i : ℝ) * Real.log (S / m p)

/-- S = 1 TeV 时回到第 7 节。 -/
theorem startAtScale_TeV (A s g : ℝ) (m : Fin 4 → ℝ) :
    startAtScale A s g 1000 m = startWithSpectrum A s g m := by
  funext i; simp [startAtScale, startWithSpectrum]

/-- 质量谱（GeV，assumed）：S 在 1–100 TeV，W 微子在 100 GeV 与 S 之间，
胶微子不超过 3 S，希格斯微子与重希格斯等于 S。 -/
structure HeavyScalars (S : ℝ) (m : Fin 4 → ℝ) : Prop where
  scale : S ∈ Set.Icc (1000 : ℝ) 1e5
  gluino : 0 < m 0 ∧ m 0 ≤ 3 * S
  wino : 100 ≤ m 1 ∧ m 1 ≤ S
  higgsino : m 2 = S
  heavyHiggs : m 3 = S

/-- 初值的展开，σ = ln(S / 1 TeV) / 2π。 -/
theorem startAtScale_eq {A s g S : ℝ} {m : Fin 4 → ℝ} (h : HeavyScalars S m) :
    startAtScale A s g S m 0 = startAtTeV A s g 0
      - 41/10 * (1 / (2 * Real.pi) * Real.log (S / 1000)) ∧
    startAtScale A s g S m 1 = startAtTeV A s g 1
      + 19/6 * (1 / (2 * Real.pi) * Real.log (S / 1000))
      - 4/3 * (1 / (2 * Real.pi) * Real.log (S / m 1)) ∧
    startAtScale A s g S m 2 = startAtTeV A s g 2
      + 7 * (1 / (2 * Real.pi) * Real.log (S / 1000))
      - 2 * (1 / (2 * Real.pi) * Real.log (S / m 0)) := by
  have hS : S ≠ 0 := by have := h.scale.1; linarith
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [startAtScale, threshold, Fin.sum_univ_four, bSM_eq, h.higgsino, h.heavyHiggs, hS] <;>
    ring

/-- σ 与阈值对数的界，后面两个定理共用。 -/
theorem heavyScalars_logs {S : ℝ} {m : Fin 4 → ℝ} (h : HeavyScalars S m) :
    (0 ≤ Real.log (S / 1000) ∧ Real.log (S / 1000) ≤ 14/3) ∧ -(1.1 : ℝ) ≤ Real.log (S / m 0) ∧
      (0 ≤ Real.log (S / m 1) ∧ Real.log (S / m 1) ≤ Real.log (S / 1000) + 2.334) := by
  obtain ⟨⟨S1, S2⟩, ⟨c0, d0⟩, ⟨c1, d1⟩, -, -⟩ := h
  have hS : 0 < S := by linarith
  have h1 : 0 < m 1 := by linarith
  refine ⟨⟨Real.log_nonneg (by linarith), ?_⟩, ?_, Real.log_nonneg ?_, ?_⟩
  · have := log_le (x := 100) 14 3 (by norm_num) (by norm_num) (by norm_num)
    have := Real.log_le_log (by positivity) (show S / 1000 ≤ 100 by norm_num at S2; linarith)
    norm_num at *; linarith
  · have := log_le (x := 3) 11 10 (by norm_num) (by norm_num) (by norm_num)
    have := Real.log_le_log (by positivity) (show m 0 / S ≤ 3 by rwa [div_le_iff₀ hS])
    rw [← inv_div, Real.log_inv]; norm_num at *; linarith
  · rwa [le_div_iff₀ h1, one_mul]
  · have := log_threshold_le c1
    have e : S / m 1 = S / 1000 * (1000 / m 1) := by field_simp
    rw [e, Real.log_mul (by positivity) (by positivity)]; linarith

set_option exponentiation.threshold 400 in
/-- **M_S 处的上限（对数形式）**：
ln(M_HC / TeV) ≤ 31.9 + ln(M_S / TeV) - (5/3) ln(M_胶 / M_W微)。 -/
theorem tripletMass_scale_log_le {A s g S a5 L V Sig H : ℝ} {m : Fin 4 → ℝ}
    {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H) (hm : HeavyScalars S m)
    (hrun : TwoLoopRun (runFrom S L) u y) (hstart : ∀ i, u 0 i = startAtScale A s g S m i)
    (hmatch : Matching 3 a5 (u (runFrom S L) 0) (u (runFrom S L) 1) (u (runFrom S L) 2)
      L L L V Sig H) :
    Real.log (H / 1000) ≤ 31.9 + Real.log (S / 1000) - 5/3 * Real.log (m 0 / m 1) := by
  obtain ⟨B0, ⟨-, B1⟩, B2, BC⟩ := startAtTeV_bounds hin
  obtain ⟨⟨x0, x1⟩, g0, ⟨g1, -⟩⟩ := heavyScalars_logs hm
  obtain ⟨E0, E1, E2⟩ := startAtScale_eq (A := A) (s := s) (g := g) hm
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hL0 : 0 < L := by have := hL.1; norm_num at this; linarith
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hm0 : 0 < m 0 := hm.gluino.1
  have hm1 : 0 < m 1 := by have := hm.wino.1; linarith
  have hTdef : runFrom S L = Real.log (L / S) / (2 * Real.pi) := rfl
  set T := runFrom S L
  set w := 1 / (2 * Real.pi) with hw
  have w0 : 0 < w := by positivity
  have w2 : w ≤ 0.1592 := by rw [hw, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have hLS : Real.log (L / S) = Real.log (L / 1000) - Real.log (S / 1000) := by
    rw [Real.log_div hL0.ne' hS0.ne', Real.log_div hL0.ne' (by norm_num),
      Real.log_div hS0.ne' (by norm_num)]; ring
  have hTw : T = w * Real.log (L / 1000) - w * Real.log (S / 1000) := by
    rw [hTdef, hLS, hw]; ring
  have l1 : 4.75 ≤ w * Real.log (L / 1000) := by
    have h1 := le_log (x := 1e13) 299 10 (by norm_num) (by norm_num) (by norm_num)
    have h2 := Real.log_le_log (by norm_num) (show (1e13 : ℝ) ≤ L / 1000 by
      have := hL.1; norm_num at this ⊢; linarith)
    rw [hw, one_div, le_inv_mul_iff₀ (by positivity)]; norm_num at *; linarith
  have l2 : w * Real.log (L / 1000) ≤ 4.95 := by
    have h1 := log_le (x := 3e13) 311 10 (by norm_num) (by norm_num) (by norm_num)
    have h2 := Real.log_le_log (by positivity) (show L / 1000 ≤ (3e13 : ℝ) by
      have := hL.2; norm_num at this ⊢; linarith)
    rw [hw, one_div, inv_mul_le_iff₀ (by positivity)]; norm_num at *; linarith
  have wx0 := mul_nonneg w0.le x0
  have wx1 := mul_le_mul_of_nonneg_left x1 w0.le
  have wg0 := mul_le_mul_of_nonneg_left g0 w0.le
  have wg1 := mul_nonneg w0.le g1
  have u0 := (hstart 0).trans E0
  have u1 := (hstart 1).trans E1
  have u2 := (hstart 2).trans E2
  have drop := twoLoop_drop_scale (σ := w * Real.log (S / 1000))
    ⟨wx0, by norm_num at *; linarith⟩
    ⟨by rw [hTw]; linarith, by rw [hTw]; linarith⟩ hrun
    (by rw [u0]; norm_num at *; linarith) (by rw [u1]; norm_num at *; linarith)
    (by rw [u2]; norm_num at *; linarith)
  have rel := triplet_relation hL0 hL0 hV hSig hH hmatch
  rw [div_self hL0.ne', Real.log_one, mul_zero, sub_zero] at rel
  have hsum : Real.log (H / 1000) = Real.log (H / L) + Real.log (L / 1000) := by
    rw [← Real.log_mul (by positivity) (by positivity)]; congr 1; field_simp
  have split : Real.log (m 0 / m 1) = Real.log (S / m 1) - Real.log (S / m 0) := by
    rw [Real.log_div hm0.ne' hm1.ne', Real.log_div hS0.ne' hm1.ne',
      Real.log_div hS0.ne' hm0.ne']; ring
  have key : w * (12/5 * (Real.log (H / 1000) - Real.log (S / 1000))
      + 4 * Real.log (m 0 / m 1) - 0.02 * Real.log (S / 1000)) ≤ 12.168 := by
    have e : w * (12/5 * (Real.log (H / 1000) - Real.log (S / 1000))
        + 4 * Real.log (m 0 / m 1) - 0.02 * Real.log (S / 1000)) =
        w * (12/5 * Real.log (H / L)) + 2.4 * T + 4 * (w * Real.log (S / m 1))
          - 4 * (w * Real.log (S / m 0)) - 0.02 * (w * Real.log (S / 1000)) := by
      rw [hTw, hsum, split]; ring
    rw [e, ← rel]
    rw [u0, u1, u2] at drop
    norm_num at *; linarith
  rw [hw, one_div, inv_mul_le_iff₀ (by positivity)] at key
  norm_num at *; linarith

/-- 规范微子质量统一（在 S 处比较，含 4% 余量）时的质量比下限；
S 越高，α₃ 与 α₂ 越接近，比值越小：ln 2.5 ≤ ln(M_胶 / M_W微) + 0.1 ln(S / TeV)。 -/
theorem gluino_wino_ratio_scale {A s g S : ℝ} {m : Fin 4 → ℝ} {u : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hm : HeavyScalars S m)
    (hstart : ∀ i, u 0 i = startAtScale A s g S m i) (hG : GauginoUnified m u) :
    Real.log 2.5 ≤ Real.log (m 0 / m 1) + 0.1 * Real.log (S / 1000) := by
  obtain ⟨-, ⟨B1, -⟩, B2, -⟩ := startAtTeV_bounds hin
  obtain ⟨⟨x0, -⟩, g0, ⟨-, g1⟩⟩ := heavyScalars_logs hm
  obtain ⟨-, E1, E2⟩ := startAtScale_eq (A := A) (s := s) (g := g) hm
  have p1 := Real.pi_gt_d4
  have hpi := Real.pi_pos
  have hm0 : 0 < m 0 := hm.gluino.1
  have hm1 : 0 < m 1 := by have := hm.wino.1; linarith
  set w := 1 / (2 * Real.pi) with hw
  have w0 : 0 < w := by positivity
  have w2 : w ≤ 0.1592 := by rw [hw, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have wx0 := mul_nonneg w0.le x0
  have wx2 := mul_le_mul_of_nonneg_right w2 x0
  have wg0 := mul_le_mul_of_nonneg_left g0 w0.le
  have wg1 := mul_le_mul_of_nonneg_left g1 w0.le
  have u1 := (hstart 1).trans E1
  have u2 := (hstart 2).trans E2
  have b1 : 30.18 ≤ u 0 1 := by rw [u1]; norm_num at *; linarith
  have b2 : u 0 2 ≤ 11.57 * (1 + 0.6051 * (w * Real.log (S / 1000))) := by
    rw [u2]; norm_num at *; linarith
  have b3 : 1 + 0.6051 * (w * Real.log (S / 1000)) ≤ Real.exp (0.1 * Real.log (S / 1000)) := by
    have := Real.add_one_le_exp (0.1 * Real.log (S / 1000))
    norm_num at *; linarith
  have t1 := mul_le_mul_of_nonneg_left b1 hm1.le
  have t2 := mul_le_mul_of_nonneg_left
    (b2.trans (mul_le_mul_of_nonneg_left b3 (by norm_num))) hm0.le
  have hr : 2.5 ≤ m 0 / m 1 * Real.exp (0.1 * Real.log (S / 1000)) := by
    rw [div_mul_eq_mul_div, le_div_iff₀ hm1]
    unfold GauginoUnified at hG
    norm_num at *; linarith
  have := Real.log_le_log (by norm_num) hr
  rwa [Real.log_mul (by positivity) (Real.exp_pos _).ne', Real.log_exp] at this

/-- **M_HC 上限随 M_S 的变化**：M_HC ≤ 1.565 × 10¹⁶ GeV × (M_S / TeV)^(7/6)。 -/
theorem tripletMass_scale {A s g S a5 L V Sig H : ℝ} {m : Fin 4 → ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H) (hm : HeavyScalars S m)
    (hrun : TwoLoopRun (runFrom S L) u y) (hstart : ∀ i, u 0 i = startAtScale A s g S m i)
    (hG : GauginoUnified m u)
    (hmatch : Matching 3 a5 (u (runFrom S L) 0) (u (runFrom S L) 1) (u (runFrom S L) 2)
      L L L V Sig H) : H ≤ 1.565e16 * (S / 1000) ^ (7/6 : ℝ) := by
  have key := tripletMass_scale_log_le hin hL hV hSig hH hm hrun hstart hmatch
  have hr := gluino_wino_ratio_scale hin hm hstart hG
  have hX : 0 < S / 1000 := by have := hm.scale.1; linarith
  have hP := Real.rpow_pos_of_pos hX (7/6)
  -- 7.2 × (2/5)^(5/3) ≤ 1.565
  have c : 3 * (Real.log 7.2e13 - Real.log 1.565e13) ≤ 5 * Real.log 2.5 := by
    rw [← Real.log_div (by norm_num) (by norm_num)]
    have := Real.log_le_log (by norm_num)
      (show ((7.2e13 / 1.565e13 : ℝ)) ^ 3 ≤ (2.5 : ℝ) ^ 5 by norm_num)
    rw [Real.log_pow, Real.log_pow] at this
    exact_mod_cast this
  have h1 := log_7213
  have : H / 1000 ≤ 1.565e13 * (S / 1000) ^ (7/6 : ℝ) := by
    refine (Real.log_le_log_iff (by positivity) (by positivity)).1 ?_
    rw [Real.log_mul (by norm_num) hP.ne', Real.log_rpow hX]
    linarith
  rw [div_le_iff₀ (by norm_num)] at this
  calc H ≤ _ := this
    _ = _ := by ring

/-- 本节各定理共同的前提：一个质量谱、一个双圈解和一组阈值匹配的重粒子质量。 -/
structure UnifiedModel (S H : ℝ) : Prop where
  exists_run : ∃ (A s g a5 L V Sig : ℝ) (m : Fin 4 → ℝ) (u y : ℝ → Fin 3 → ℝ),
    MeasuredAtMZ A s g ∧ L ∈ Set.Icc (1e16 : ℝ) 3e16 ∧ 0 < V ∧ 0 < Sig ∧ 0 < H ∧
    HeavyScalars S m ∧ TwoLoopRun (runFrom S L) u y ∧
    (∀ i, u 0 i = startAtScale A s g S m i) ∧ GauginoUnified m u ∧
    Matching 3 a5 (u (runFrom S L) 0) (u (runFrom S L) 1) (u (runFrom S L) 2) L L L V Sig H

/-- **实验对 M_S 的要求**：若 p → K⁺ν̄ 的寿命不低于实验下限，则
K sin⁴2β (M_S / TeV)^(13/3) > 60。不使用 `tripletMassMax`。 -/
theorem scalar_mass_criterion {S H K tb : ℝ} (hM : UnifiedModel S H) (hK : 0 ≤ K)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) :
    60 < K * sin2beta tb ^ 4 * (S / 1000) ^ (13/3 : ℝ) := by
  obtain ⟨A, s, g, a5, L, V, Sig, m, u, y, hin, hL, hV, hSig, hH, hm, hrun, hstart, hG, hmatch⟩ :=
    hM.exists_run
  have hb := tripletMass_scale hin hL hV hSig hH hm hrun hstart hG hmatch
  have hX : 0 < S / 1000 := by have := hm.scale.1; linarith
  have e : (S / 1000) ^ (13/3 : ℝ) = (S / 1000) ^ 2 * ((S / 1000) ^ (7/6 : ℝ)) ^ 2 := by
    rw [← Real.rpow_natCast, ← Real.rpow_natCast, ← Real.rpow_mul hX.le, ← Real.rpow_add hX]
    norm_num
  have h1 : lifetimeKaon K tb S H ≤
      9.8e31 * (K * sin2beta tb ^ 4 * (S / 1000) ^ (13/3 : ℝ)) := by
    have hsq : H ^ 2 ≤ (1.565e16 * (S / 1000) ^ (7/6 : ℝ)) ^ 2 := by gcongr
    have hc : 0 ≤ K * sin2beta tb ^ 4 * (S / 1000) ^ 2 := by positivity
    have := mul_le_mul_of_nonneg_left hsq hc
    have h0 : 0 ≤ K * sin2beta tb ^ 4 * (S / 1000) ^ 2 * ((S / 1000) ^ (7/6 : ℝ)) ^ 2 := by
      positivity
    rw [e]
    unfold lifetimeKaon
    ring_nf at this h0 ⊢
    linarith
  unfold superKLimitKaon at h
  norm_num at h h1 ⊢
  linarith

/-- 由判据读出 M_S 的下限：若 K sin⁴2β ≤ c 且 c³ a¹³ ≤ 60³，则 M_S > a TeV。 -/
theorem scalar_mass_gt {S H K tb a c : ℝ} (hM : UnifiedModel S H) (hK : 0 ≤ K)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) (ha : 0 ≤ a) (hc0 : 0 ≤ c)
    (hc : K * sin2beta tb ^ 4 ≤ c) (hac : c ^ 3 * a ^ 13 ≤ 60 ^ 3) : 1000 * a < S := by
  have h1 := scalar_mass_criterion hM hK h
  by_contra hlt
  have hS : 0 ≤ S / 1000 := by
    obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, hm, _⟩ := hM.exists_run
    have := hm.scale.1; linarith
  have hx : S / 1000 ≤ a := by have := not_lt.1 hlt; linarith
  have h2 : K * sin2beta tb ^ 4 * (S / 1000) ^ (13/3 : ℝ) ≤ c * a ^ (13/3 : ℝ) := by gcongr
  have e : (a ^ (13/3 : ℝ)) ^ 3 = a ^ 13 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ha, ← Real.rpow_natCast]; norm_num
  have h3 : c * a ^ (13/3 : ℝ) ≤ 60 := by
    refine le_of_pow_le_pow_left₀ (n := 3) (by norm_num) (by norm_num) ?_
    rw [mul_pow, e]; exact hac
  linarith

/-- **标量超粒子质量的下限**（K ≤ 1，M_S ∈ 1–100 TeV）：实验要求
任意 tan β 时 M_S > 2.5 TeV；tan β ≥ 5 时 M_S > 6 TeV；tan β ≥ 10 时 M_S > 11 TeV。 -/
theorem scalar_mass_lower_bound {S H K tb : ℝ} (hM : UnifiedModel S H)
    (hK : K ∈ Set.Icc (0 : ℝ) 1) (htb : 0 ≤ tb)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) :
    2500 < S ∧ (5 ≤ tb → 6000 < S) ∧ (10 ≤ tb → 11000 < S) := by
  have h0 := sin2beta_nonneg htb
  have aux {q : ℝ} (hq : sin2beta tb ≤ q) : K * sin2beta tb ^ 4 ≤ q ^ 4 := by
    calc K * sin2beta tb ^ 4 ≤ 1 * q ^ 4 := by gcongr; exact hK.2
      _ = _ := one_mul _
  refine ⟨?_, fun h5 => ?_, fun h10 => ?_⟩
  · have := scalar_mass_gt (a := 2.5) hM hK.1 h (by norm_num) (by norm_num)
      (aux (sin2beta_le_one tb)) (by norm_num)
    norm_num at this ⊢; linarith
  · have hq : sin2beta tb ≤ 5/13 := by
      rw [sin2beta, div_le_iff₀ (by positivity)]; nlinarith
    have := scalar_mass_gt (a := 6) hM hK.1 h (by norm_num) (by norm_num) (aux hq) (by norm_num)
    linarith
  · have hq : sin2beta tb ≤ 20/101 := by
      rw [sin2beta, div_le_iff₀ (by positivity)]; nlinarith
    have := scalar_mass_gt (a := 11) hM hK.1 h (by norm_num) (by norm_num) (aux hq) (by norm_num)
    linarith

/-! ## 9. 双圈方程解的存在与唯一

第 6–8 节的定理都是“凡满足前提的解都如此”。这里证明这些前提确实可以同时满足。

方程右端含 1/u，在 u = 0 处奇异，不能直接用 Picard–Lindelöf 定理。
先把 1/u 换成 1/max(u, 10)，得到有界且全局 Lipschitz 的方程；
再证明它的解始终满足 u ≥ 10，因此就是原方程的解。 -/

/-- 截断：把每个分量限制在微扰区 u ≥ 10。 -/
noncomputable def cut (u : Fin 3 → ℝ) : Fin 3 → ℝ := fun i => max (u i) 10

theorem cut_eq {u : Fin 3 → ℝ} (h : ∀ i, 10 ≤ u i) : cut u = u := funext fun i => max_eq_left (h i)

theorem cut_inv_nonneg (u : Fin 3 → ℝ) (i : Fin 3) : 0 ≤ 1 / cut u i :=
  one_div_nonneg.2 (le_trans (by norm_num) (le_max_right _ _))

theorem cut_inv_le (u : Fin 3 → ℝ) (i : Fin 3) : 1 / cut u i ≤ 1/10 :=
  one_div_le_one_div_of_le (by norm_num) (le_max_right _ _)

/-- 截断后的 1/u 是 Lipschitz 的。 -/
theorem cut_inv_lipschitz (v w : Fin 3 → ℝ) (i : Fin 3) :
    |1 / cut v i - 1 / cut w i| ≤ ‖v - w‖ := by
  have hv : 10 ≤ cut v i := le_max_right _ _
  have hw : 10 ≤ cut w i := le_max_right _ _
  have h1 : |cut v i - cut w i| ≤ ‖v - w‖ :=
    (abs_max_sub_max_le_abs _ _ _).trans (norm_le_pi_norm (v - w) i)
  have hp : 1 ≤ cut v i * cut w i := by nlinarith
  rw [div_sub_div _ _ (by linarith) (by linarith), one_mul, mul_one, abs_div, abs_sub_comm,
    abs_of_pos (show 0 < cut v i * cut w i by linarith)]
  exact (div_le_self (abs_nonneg _) hp).trans h1

/-- 右端按分量展开。 -/
theorem betaTwo_eq (u y : Fin 3 → ℝ) :
    betaTwo u y 0 = -(33/5) - 1 / (4 * Real.pi) * (199/25 * (1 / u 0) + 27/5 * (1 / u 1)
      + 88/5 * (1 / u 2) - (26/5 * y 0 + 14/5 * y 1 + 18/5 * y 2)) ∧
    betaTwo u y 1 = -1 - 1 / (4 * Real.pi) * (9/5 * (1 / u 0) + 25 * (1 / u 1)
      + 24 * (1 / u 2) - (6 * y 0 + 6 * y 1 + 2 * y 2)) ∧
    betaTwo u y 2 = 3 - 1 / (4 * Real.pi) * (11/5 * (1 / u 0) + 9 * (1 / u 1)
      + 14 * (1 / u 2) - (4 * y 0 + 4 * y 1)) := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [betaTwo, bMSSM_eq, bTwo_eq, cYukawa, Fin.sum_univ_three]

/-- 允许的汤川耦合：连续、非负、总和不超过 1/10；除此之外任意。 -/
structure YukawaProfile (T : ℝ) (y : ℝ → Fin 3 → ℝ) : Prop where
  continuous : ContinuousOn y (Set.Icc 0 T)
  nonneg : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f
  sum_le : ∀ t ∈ Set.Icc 0 T, ∑ f, y t f ≤ 1/10

/-- 截断方程右端的界。 -/
theorem betaTwo_cut_bounds (v : Fin 3 → ℝ) {y : Fin 3 → ℝ} (h0 : ∀ f, 0 ≤ y f)
    (h1 : ∑ f, y f ≤ 1/10) :
    (-6.85 ≤ betaTwo (cut v) y 0 ∧ betaTwo (cut v) y 0 ≤ 8) ∧
    (-1.41 ≤ betaTwo (cut v) y 1 ∧ betaTwo (cut v) y 1 ≤ 8) ∧
    (0 ≤ betaTwo (cut v) y 2 ∧ betaTwo (cut v) y 2 ≤ 8) := by
  obtain ⟨E0, E1, E2⟩ := betaTwo_eq (cut v) y
  obtain ⟨k1, k2⟩ := kappa_bounds
  set k := 1 / (4 * Real.pi)
  have hk0 : 0 ≤ k := by norm_num at k1; linarith
  rw [Fin.sum_univ_three] at h1
  have a0 := cut_inv_nonneg v 0
  have a1 := cut_inv_nonneg v 1
  have a2 := cut_inv_nonneg v 2
  have b0 := cut_inv_le v 0
  have b1 := cut_inv_le v 1
  have b2 := cut_inv_le v 2
  have c0 := h0 0
  have c1 := h0 1
  have c2 := h0 2
  have bd {x : ℝ} (l : -1 ≤ x) (r : x ≤ 5.08) : -0.08 ≤ k * x ∧ k * x ≤ 0.405 := by
    have := mul_le_mul_of_nonneg_left l hk0
    have := mul_le_mul_of_nonneg_left r hk0
    norm_num at *; constructor <;> linarith
  rw [E0, E1, E2]
  generalize 1 / cut v 0 = p at *
  generalize 1 / cut v 1 = q at *
  generalize 1 / cut v 2 = r at *
  refine ⟨?_, ?_, ?_⟩
  · have h3 : k * (199/25 * p + 27/5 * q + 88/5 * r - (26/5 * y 0 + 14/5 * y 1 + 18/5 * y 2))
        ≤ k * 3.1 := by
      apply mul_le_mul_of_nonneg_left _ hk0; norm_num; linarith
    have := bd (x := 199/25 * p + 27/5 * q + 88/5 * r - (26/5 * y 0 + 14/5 * y 1 + 18/5 * y 2))
      (by linarith) (by norm_num; linarith)
    norm_num at *; constructor <;> linarith
  · have := bd (x := 9/5 * p + 25 * q + 24 * r - (6 * y 0 + 6 * y 1 + 2 * y 2))
      (by linarith) (by norm_num; linarith)
    norm_num at *; constructor <;> linarith
  · have := bd (x := 11/5 * p + 9 * q + 14 * r - (4 * y 0 + 4 * y 1))
      (by linarith) (by norm_num; linarith)
    norm_num at *; constructor <;> linarith

/-- 截断方程的右端对 u 全局 Lipschitz，常数取 5。 -/
theorem betaTwo_cut_lipschitz (y : Fin 3 → ℝ) (s : Set (Fin 3 → ℝ)) :
    LipschitzOnWith 5 (fun v => betaTwo (cut v) y) s := by
  refine LipschitzOnWith.of_dist_le_mul fun v _ w _ => ?_
  obtain ⟨E0, E1, E2⟩ := betaTwo_eq (cut v) y
  obtain ⟨F0, F1, F2⟩ := betaTwo_eq (cut w) y
  obtain ⟨k1, k2⟩ := kappa_bounds
  set k := 1 / (4 * Real.pi)
  have hk0 : 0 ≤ k := by norm_num at k1; linarith
  have d0 := abs_le.1 (cut_inv_lipschitz v w 0)
  have d1 := abs_le.1 (cut_inv_lipschitz v w 1)
  have d2 := abs_le.1 (cut_inv_lipschitz v w 2)
  rw [dist_eq_norm, dist_eq_norm, show ((5 : NNReal) : ℝ) = 5 from rfl]
  have hN := norm_nonneg (v - w)
  generalize ‖v - w‖ = N at *
  have hkN := mul_le_mul_of_nonneg_right k2 hN
  have bd {x : ℝ} (l : -(60 * N) ≤ x) (r : x ≤ 60 * N) : |k * x| ≤ 5 * N := by
    have := mul_le_mul_of_nonneg_left l hk0
    have := mul_le_mul_of_nonneg_left r hk0
    rw [abs_le]; norm_num at *; constructor <;> linarith
  refine (pi_norm_le_iff_of_nonneg (by positivity)).2 fun i => ?_
  rw [Real.norm_eq_abs, Pi.sub_apply]
  fin_cases i
  · have := bd (x := 199/25 * (1 / cut w 0 - 1 / cut v 0) + 27/5 * (1 / cut w 1 - 1 / cut v 1)
      + 88/5 * (1 / cut w 2 - 1 / cut v 2)) (by linarith) (by linarith)
    show |betaTwo (cut v) y 0 - betaTwo (cut w) y 0| ≤ _
    rw [E0, F0]; convert this using 2; ring
  · have := bd (x := 9/5 * (1 / cut w 0 - 1 / cut v 0) + 25 * (1 / cut w 1 - 1 / cut v 1)
      + 24 * (1 / cut w 2 - 1 / cut v 2)) (by linarith) (by linarith)
    show |betaTwo (cut v) y 1 - betaTwo (cut w) y 1| ≤ _
    rw [E1, F1]; convert this using 2; ring
  · have := bd (x := 11/5 * (1 / cut w 0 - 1 / cut v 0) + 9 * (1 / cut w 1 - 1 / cut v 1)
      + 14 * (1 / cut w 2 - 1 / cut v 2)) (by linarith) (by linarith)
    show |betaTwo (cut v) y 2 - betaTwo (cut w) y 2| ≤ _
    rw [E2, F2]; convert this using 2; ring

/-- 截断方程的解始终满足 u ≥ 10，只要初值留有余量。 -/
theorem cut_solution_perturbative {T : ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hd : ∀ t ∈ Set.Icc 0 T, ∀ i,
      HasDerivWithinAt (fun x => u x i) (betaTwo (cut (u t)) (y t) i) (Set.Icc 0 T) t)
    (hy0 : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f) (hy1 : ∀ t ∈ Set.Icc 0 T, ∑ f, y t f ≤ 1/10)
    (h0 : 10 + 6.85 * T ≤ u 0 0) (h1 : 10 + 1.41 * T ≤ u 0 1) (h2 : 10 ≤ u 0 2) :
    ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i := by
  have hb (t) (ht : t ∈ Set.Icc 0 T) :=
    betaTwo_cut_bounds (u t) (hy0 t ht) (hy1 t ht)
  have low {i : Fin 3} {q : ℝ} (hq : ∀ t ∈ Set.Icc 0 T, -q ≤ betaTwo (cut (u t)) (y t) i)
      (t) (ht : t ∈ Set.Icc 0 T) : u 0 i - q * t ≤ u t i := by
    have := growth_le (f := fun x => -u x i) (p := q) (q := 0) (fun t ht => (hd t ht i).neg)
      (fun t ht => by have := hq t ht; linarith) t ht
    linarith
  intro t ht i
  have l0 := low (i := 0) (q := 6.85) (fun t ht => (hb t ht).1.1) t ht
  have l1 := low (i := 1) (q := 1.41) (fun t ht => (hb t ht).2.1.1) t ht
  have l2 := low (i := 2) (q := 0) (fun t ht => by simpa using (hb t ht).2.2.1) t ht
  have := ht.2
  fin_cases i <;> norm_num at * <;> linarith

/-- **存在性**：初值留有足够余量时，对任意允许的汤川耦合，双圈方程在整个区间 [0, T]
上有解，并且全程处于微扰区。 -/
theorem twoLoop_exists {T : ℝ} (hT : 0 ≤ T) {y : ℝ → Fin 3 → ℝ} (hy : YukawaProfile T y)
    {c : Fin 3 → ℝ} (h0 : 10 + 6.85 * T ≤ c 0) (h1 : 10 + 1.41 * T ≤ c 1) (h2 : 10 ≤ c 2) :
    ∃ u, TwoLoopRun T u y ∧ u 0 = c := by
  have hpl : IsPicardLindelof (fun t v => betaTwo (cut v) (y t))
      (⟨0, le_rfl, hT⟩ : Set.Icc (0 : ℝ) T) c (8 * T.toNNReal) 0 8 5 := by
    refine ⟨fun t _ => betaTwo_cut_lipschitz _ _, fun v _ => ?_, fun t ht v _ => ?_, ?_⟩
    · refine continuousOn_pi.2 fun i => ?_
      have hc (f : Fin 3) : ContinuousOn (fun t => y t f) (Set.Icc 0 T) :=
        (continuous_apply f).comp_continuousOn hy.continuous
      have h0 := hc 0
      have h1 := hc 1
      have h2 := hc 2
      simp only [betaTwo, Fin.sum_univ_three]
      fun_prop
    · obtain ⟨⟨a, a'⟩, ⟨b, b'⟩, ⟨d, d'⟩⟩ :=
        betaTwo_cut_bounds v (hy.nonneg t ht) (hy.sum_le t ht)
      refine (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun i => ?_
      rw [Real.norm_eq_abs, abs_le]
      fin_cases i <;> constructor <;> norm_num at * <;> linarith
    · simp [hT]
  obtain ⟨u, hu0, hu⟩ := hpl.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  have hu0' : u 0 = c := hu0
  have hd (t) (ht : t ∈ Set.Icc 0 T) (i) := (hasDerivWithinAt_pi.1 (hu t ht)) i
  have pert := cut_solution_perturbative hd hy.nonneg hy.sum_le (by rwa [hu0']) (by rwa [hu0'])
    (by rwa [hu0'])
  refine ⟨u, ⟨fun t ht i => ?_, pert, hy.nonneg, hy.sum_le⟩, hu0'⟩
  have := hd t ht i
  rwa [cut_eq (pert t ht)] at this

/-- **唯一性**：同一汤川耦合、同一初值的两个微扰解在 [0, T] 上相同。 -/
theorem twoLoop_unique {T : ℝ} {u v y : ℝ → Fin 3 → ℝ} (hu : TwoLoopRun T u y)
    (hv : TwoLoopRun T v y) (h0 : u 0 = v 0) : Set.EqOn u v (Set.Icc 0 T) := by
  have cont {w : ℝ → Fin 3 → ℝ} (h : TwoLoopRun T w y) : ContinuousOn w (Set.Icc 0 T) :=
    continuousOn_pi.2 fun i t ht => (h.solves t ht i).continuousWithinAt
  have der {w : ℝ → Fin 3 → ℝ} (h : TwoLoopRun T w y) (t) (ht : t ∈ Set.Ico 0 T) :
      HasDerivWithinAt w (betaTwo (cut (w t)) (y t)) (Set.Ici t) t := by
    have ht' : t ∈ Set.Icc 0 T := ⟨ht.1, ht.2.le⟩
    rw [cut_eq (h.perturbative t ht')]
    exact hasDerivWithinAt_pi.2 fun i => (h.solves t ht' i).mono_of_mem_nhdsWithin
      (Filter.mem_of_superset (Icc_mem_nhdsGE ht.2) (Set.Icc_subset_Icc_left ht.1))
  exact ODE_solution_unique_of_mem_Icc_right (v := fun t w => betaTwo (cut w) (y t))
    (s := fun _ => Set.univ) (fun t _ => betaTwo_cut_lipschitz _ _) (cont hu) (der hu)
    (fun _ _ => trivial) (cont hv) (der hv) (fun _ _ => trivial) h0

/-- α₃ 初值的下界。 -/
theorem startAtTeV_strong_ge {A s g : ℝ} (hin : MeasuredAtMZ A s g) :
    10.9 ≤ startAtTeV A s g 2 := by
  obtain ⟨-, -, ⟨g1, g2⟩⟩ := hin
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hg : 0 < g := by norm_num at g1; linarith
  have G1 : 8.354 ≤ 1 / g := by rw [le_div_iff₀ hg]; norm_num at *; linarith
  have z1 : 0.38 ≤ Real.log (1000 / massZ) / (2 * Real.pi) := by
    have := le_log (x := 1000 / massZ) 239 100 (by norm_num) (by norm_num [massZ])
      (by norm_num [massZ])
    rw [le_div_iff₀ (by positivity)]; norm_num at *; linarith
  have q2 : 1 / (12 * Real.pi) ≤ 0.0266 := by
    rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have u2 : startAtTeV A s g 2 = 1 / g + 7 * (Real.log (1000 / massZ) / (2 * Real.pi))
      - 3 * (1 / (12 * Real.pi)) := by
    simp [startAtTeV, inverseCouplings, bSM_eq, adjoint]; ring
  rw [u2]; norm_num at *; linarith

set_option exponentiation.threshold 400 in
/-- 跑动长度的界：T = ln(L/S)/2π，介于 4.75 - σ 与 4.95 - σ 之间。 -/
theorem runFrom_bounds {S L : ℝ} (hS : 0 < S) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) :
    4.75 - 1 / (2 * Real.pi) * Real.log (S / 1000) ≤ runFrom S L ∧
      runFrom S L ≤ 4.95 - 1 / (2 * Real.pi) * Real.log (S / 1000) := by
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hL0 : 0 < L := by have := hL.1; norm_num at this; linarith
  have e : runFrom S L = 1 / (2 * Real.pi) * Real.log (L / 1000)
      - 1 / (2 * Real.pi) * Real.log (S / 1000) := by
    rw [runFrom, Real.log_div hL0.ne' hS.ne', Real.log_div hL0.ne' (by norm_num),
      Real.log_div hS.ne' (by norm_num)]; ring
  have l1 : 4.75 ≤ 1 / (2 * Real.pi) * Real.log (L / 1000) := by
    have h1 := le_log (x := 1e13) 299 10 (by norm_num) (by norm_num) (by norm_num)
    have h2 := Real.log_le_log (by norm_num) (show (1e13 : ℝ) ≤ L / 1000 by
      have := hL.1; norm_num at this ⊢; linarith)
    rw [one_div, le_inv_mul_iff₀ (by positivity)]; norm_num at *; linarith
  have l2 : 1 / (2 * Real.pi) * Real.log (L / 1000) ≤ 4.95 := by
    have h1 := log_le (x := 3e13) 311 10 (by norm_num) (by norm_num) (by norm_num)
    have h2 := Real.log_le_log (by positivity) (show L / 1000 ≤ (3e13 : ℝ) by
      have := hL.2; norm_num at this ⊢; linarith)
    rw [one_div, inv_mul_le_iff₀ (by positivity)]; norm_num at *; linarith
  rw [e]; constructor <;> linarith

/-- 第 8 节的物理初值的上下界；σ = ln(S / 1 TeV) / 2π。 -/
theorem startAtScale_bounds {A s g S : ℝ} {m : Fin 4 → ℝ} (hin : MeasuredAtMZ A s g)
    (hm : HeavyScalars S m) (hG : GauginoUnified m fun _ => startAtScale A s g S m) :
    (0 ≤ 1 / (2 * Real.pi) * Real.log (S / 1000) ∧
      1 / (2 * Real.pi) * Real.log (S / 1000) ≤ 0.75) ∧
    57.2 - 4.1 * (1 / (2 * Real.pi) * Real.log (S / 1000)) ≤ startAtScale A s g S m 0 ∧
    (30 ≤ startAtScale A s g S m 1 ∧ startAtScale A s g S m 1 ≤
      30.8 + 19/6 * (1 / (2 * Real.pi) * Real.log (S / 1000))) ∧
    (10 ≤ startAtScale A s g S m 2 ∧ startAtScale A s g S m 2 ≤
      11.57 + 7 * (1 / (2 * Real.pi) * Real.log (S / 1000))) := by
  obtain ⟨B0, ⟨B1, B1'⟩, B2', -⟩ := startAtTeV_bounds hin
  have B2 := startAtTeV_strong_ge hin
  obtain ⟨⟨x0, x1⟩, g0, ⟨g1', g1⟩⟩ := heavyScalars_logs hm
  obtain ⟨E0, E1, E2⟩ := startAtScale_eq (A := A) (s := s) (g := g) hm
  have hr := gluino_wino_ratio_scale (u := fun _ => startAtScale A s g S m) hin hm
    (fun _ => rfl) hG
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hm0 : 0 < m 0 := hm.gluino.1
  have hm1 : 0 < m 1 := by have := hm.wino.1; linarith
  have p1 := Real.pi_gt_d4
  have hpi := Real.pi_pos
  set w := 1 / (2 * Real.pi) with hw
  have w0 : 0 < w := by positivity
  have w2 : w ≤ 0.1592 := by rw [hw, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have split : Real.log (m 0 / m 1) = Real.log (S / m 1) - Real.log (S / m 0) := by
    rw [Real.log_div hm0.ne' hm1.ne', Real.log_div hS0.ne' hm1.ne',
      Real.log_div hS0.ne' hm0.ne']; ring
  have l25 : 0.9 ≤ Real.log 2.5 := by
    have := le_log (x := 2.5) 9 10 (by norm_num) (by norm_num) (by norm_num)
    norm_num at *; linarith
  have wx0 := mul_nonneg w0.le x0
  have wx1 := mul_le_mul_of_nonneg_left x1 w0.le
  have wg1 := mul_le_mul_of_nonneg_left g1 w0.le
  have wg0 : w * Real.log (S / m 0) ≤ w * (1.1 * Real.log (S / 1000) + 1.434) :=
    mul_le_mul_of_nonneg_left (by norm_num at *; linarith) w0.le
  have wg0' := mul_le_mul_of_nonneg_left g0 w0.le
  have wg1' := mul_nonneg w0.le g1'
  rw [E0, E1, E2]
  refine ⟨⟨wx0, ?_⟩, ?_, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> norm_num at * <;> linarith

/-- **物理初值下解总存在**：对第 8 节允许的每组输入、每个满足规范微子质量统一的质量谱、
每个允许的汤川耦合，从 M_S 到 L 的双圈方程都有解。 -/
theorem twoLoop_exists_physical {A s g S L : ℝ} {m : Fin 4 → ℝ} {y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (hm : HeavyScalars S m)
    (hG : GauginoUnified m fun _ => startAtScale A s g S m)
    (hy : YukawaProfile (runFrom S L) y) :
    ∃ u, TwoLoopRun (runFrom S L) u y ∧ u 0 = startAtScale A s g S m := by
  obtain ⟨⟨x0, x1⟩, B0, ⟨B1, -⟩, ⟨B2, -⟩⟩ := startAtScale_bounds hin hm hG
  obtain ⟨T1, T2⟩ := runFrom_bounds (by have := hm.scale.1; linarith) hL
  refine twoLoop_exists ?_ hy ?_ ?_ B2 <;> norm_num at * <;> linarith

/-- 第 6 节的情形（所有超粒子质量同为 1 TeV）：解同样总存在。 -/
theorem twoLoop_exists_TeV {A s g L : ℝ} {y : ℝ → Fin 3 → ℝ} (hin : MeasuredAtMZ A s g)
    (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (hy : YukawaProfile (runLength L) y) :
    ∃ u, TwoLoopRun (runLength L) u y ∧ u 0 = startAtTeV A s g := by
  obtain ⟨B0, ⟨B1, -⟩, -, -⟩ := startAtTeV_bounds hin
  have B2 := startAtTeV_strong_ge hin
  obtain ⟨T1, T2⟩ := runFrom_bounds (S := 1000) (by norm_num) hL
  rw [div_self (by norm_num), Real.log_one, mul_zero, sub_zero, show runFrom 1000 L = runLength L
    from rfl] at T1 T2
  refine twoLoop_exists ?_ hy ?_ ?_ ?_ <;> norm_num at * <;> linarith

/-- 汤川耦合恒为零是最简单的允许情形。 -/
theorem yukawa_zero (T : ℝ) : YukawaProfile T fun _ _ => 0 :=
  ⟨continuousOn_const, by simp, by norm_num⟩

/-- 示例质量谱：胶微子、希格斯微子、重希格斯与标量超粒子同为 S，W 微子为 S/3。 -/
noncomputable def sampleSpectrum (S : ℝ) : Fin 4 → ℝ := ![S, S / 3, S, S]

theorem sampleSpectrum_ok {A s g S : ℝ} (hin : MeasuredAtMZ A s g)
    (hS : S ∈ Set.Icc (1000 : ℝ) 1e5) : HeavyScalars S (sampleSpectrum S) ∧
      GauginoUnified (sampleSpectrum S) fun _ => startAtScale A s g S (sampleSpectrum S) := by
  have h1 := hS.1
  have hS0 : 0 < S := by linarith
  have hm : HeavyScalars S (sampleSpectrum S) := by
    refine ⟨hS, ?_, ?_, rfl, rfl⟩ <;> simp [sampleSpectrum] <;> constructor <;> linarith
  refine ⟨hm, ?_⟩
  obtain ⟨-, ⟨-, B1⟩, -, -⟩ := startAtTeV_bounds hin
  have B2 := startAtTeV_strong_ge hin
  obtain ⟨⟨x0, -⟩, -, ⟨g1, -⟩⟩ := heavyScalars_logs hm
  obtain ⟨-, E1, E2⟩ := startAtScale_eq (A := A) (s := s) (g := g) hm
  have e0 : sampleSpectrum S 0 = S := rfl
  have e1 : sampleSpectrum S 1 = S / 3 := rfl
  have w0 : 0 < 1 / (2 * Real.pi) := by positivity
  have wx0 := mul_nonneg w0.le x0
  have wg1 := mul_nonneg w0.le g1
  rw [e0, div_self hS0.ne', Real.log_one] at E2
  have key : 0.32 * startAtScale A s g S (sampleSpectrum S) 1 ≤
      startAtScale A s g S (sampleSpectrum S) 2 := by
    rw [E1, E2]; norm_num at *; linarith
  have := mul_le_mul_of_nonneg_left key hS0.le
  unfold GauginoUnified
  rw [e0, e1]
  norm_num at *; linarith

/-- **第 8 节的模型在每个能标都存在**：对 1–100 TeV 内的每个 M_S，前提可以同时满足。
因此第 8 节的上限与下限都不是空话。 -/
theorem unifiedModel_exists {S : ℝ} (hS : S ∈ Set.Icc (1000 : ℝ) 1e5) :
    ∃ H, UnifiedModel S H := by
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨u, hu, h0⟩ := twoLoop_exists_physical hin hL hm hG (yukawa_zero _)
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom S 2e16) 0)
    (u (runFrom S 2e16) 1) (u (runFrom S 2e16) 2) (L := 2e16) (by norm_num)
  exact ⟨H, ⟨_, _, _, a5, _, V, Sig, _, u, _, hin, hL, hV, hSig, hH, hm, hu,
    fun i => by rw [h0], by simpa [GauginoUnified, h0] using hG, hmatch⟩⟩

/-- 双圈效应的反向估计：组合 3u₂ - 2u₃ - u₁ 至多比单圈多下降 1.3（起点较高时）。 -/
theorem twoLoop_drop_le {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (hT0 : 0 ≤ T) (hT : T ≤ 4.3)
    (h : TwoLoopRun T u y) (h1 : 32 ≤ u 0 1) (h2 : 15.5 ≤ u 0 2) :
    3 * u 0 1 - 2 * u 0 2 - u 0 0 - 2.4 * T - 1.3 ≤ 3 * u T 1 - 2 * u T 2 - u T 0 := by
  obtain ⟨k1, k2⟩ := kappa_bounds
  have hb (t) (ht : t ∈ Set.Icc 0 T) :
      -1.41 ≤ betaTwo (u t) (y t) 1 ∧ 0 ≤ betaTwo (u t) (y t) 2 := by
    have := betaTwo_cut_bounds (u t) (h.yukawa_nonneg t ht) (h.yukawa_le t ht)
    rw [cut_eq (h.perturbative t ht)] at this
    exact ⟨this.2.1.1, this.2.2.1⟩
  have l1 (t) (ht : t ∈ Set.Icc 0 T) : 25.9 ≤ u t 1 := by
    have := growth_le (f := fun x => -u x 1) (p := 1.41) (q := 0)
      (fun t ht => (h.solves t ht 1).neg) (fun t ht => by have := (hb t ht).1; linarith) t ht
    have := ht.2
    norm_num at *; linarith
  have l2 (t) (ht : t ∈ Set.Icc 0 T) : 15.5 ≤ u t 2 := by
    have := growth_le (f := fun x => -u x 2) (p := 0) (q := 0)
      (fun t ht => (h.solves t ht 2).neg) (fun t ht => by have := (hb t ht).2; linarith) t ht
    norm_num at *; linarith
  have main := growth_le (f := fun x => -(3 * u x 1 - 2 * u x 2 - u x 0))
    (p := 2.4 + 0.0796 * 3.7) (q := 0)
    (fun t ht => ((((h.solves t ht 1).const_mul 3).sub ((h.solves t ht 2).const_mul 2)).sub
      (h.solves t ht 0)).neg) (fun t ht => ?_) T ⟨hT0, le_rfl⟩
  · norm_num at *; linarith
  · obtain ⟨e1, e2, e3⟩ := betaTwo_eq (u t) (y t)
    rw [e1, e2, e3]
    set k := 1 / (4 * Real.pi)
    have hk0 : 0 ≤ k := by norm_num at k1; linarith
    have hy := h.yukawa_nonneg t ht
    have i0 : 0 ≤ 1 / u t 0 := by
      have := h.perturbative t ht 0; exact one_div_nonneg.2 (by linarith)
    have i1 : 1 / u t 1 ≤ 1 / 25.9 := one_div_le_one_div_of_le (by norm_num) (l1 t ht)
    have i2 : 1 / u t 2 ≤ 1 / 15.5 := one_div_le_one_div_of_le (by norm_num) (l2 t ht)
    have hR : -174/25 * (1 / u t 0) + 258/5 * (1 / u t 1) + 132/5 * (1 / u t 2)
        - (24/5 * y t 0 + 36/5 * y t 1 + 12/5 * y t 2) ≤ 3.7 := by
      have := hy 0; have := hy 1; have := hy 2
      norm_num only at i1 i2 ⊢; linarith
    have := (mul_le_mul_of_nonneg_left hR hk0).trans
      (mul_le_mul_of_nonneg_right k2 (by norm_num))
    norm_num at *; linarith

/-- 示例质量谱在 100 TeV、输入取中心值时，M_HC 不小于 2 × 10¹⁶ GeV；汤川耦合任意。 -/
theorem sample_triplet_ge {a5 V Sig H : ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ 127.925 0.23119 0.1179) (hm : HeavyScalars 1e5 (sampleSpectrum 1e5))
    (hu : TwoLoopRun (runFrom 1e5 2e16) u y)
    (h0 : u 0 = startAtScale 127.925 0.23119 0.1179 1e5 (sampleSpectrum 1e5))
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H)
    (hmatch : Matching 3 a5 (u (runFrom 1e5 2e16) 0) (u (runFrom 1e5 2e16) 1)
      (u (runFrom 1e5 2e16) 2) 2e16 2e16 2e16 V Sig H) : 2e16 ≤ H := by
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨-, ⟨B1, -⟩, -, -⟩ := startAtTeV_bounds hin
  have B2 := startAtTeV_strong_ge hin
  obtain ⟨T1, T2⟩ := runFrom_bounds (S := 1e5) (by norm_num) hL
  obtain ⟨E0, E1, E2⟩ := startAtScale_eq (A := 127.925) (s := 0.23119) (g := 0.1179) hm
  have e0 : sampleSpectrum 1e5 0 = 1e5 := rfl
  have e1 : (1e5 : ℝ) / sampleSpectrum 1e5 1 = 3 := by
    show (1e5 : ℝ) / (1e5 / 3) = 3
    norm_num
  rw [e0, div_self (by norm_num), Real.log_one] at E2
  rw [e1] at E1
  have rel := triplet_relation (by norm_num) (by norm_num) hV hSig hH hmatch
  rw [div_self (by norm_num), Real.log_one, mul_zero, sub_zero] at rel
  set T := runFrom 1e5 2e16
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hx : Real.log ((1e5 : ℝ) / 1000) = Real.log 100 := by norm_num
  rw [hx] at T1 T2 E0 E1 E2
  -- 中心值处的组合
  have C0 : 12.5 ≤ 3 * startAtTeV 127.925 0.23119 0.1179 1 - 2 * startAtTeV 127.925 0.23119 0.1179 2
      - startAtTeV 127.925 0.23119 0.1179 0 := by
    have z2 : Real.log (1000 / massZ) / (2 * Real.pi) ≤ 0.383 := by
      have := log_le (x := 1000 / massZ) 24 10 (by norm_num) (by norm_num [massZ])
        (by norm_num [massZ])
      rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith
    have e : 3 * startAtTeV 127.925 0.23119 0.1179 1 - 2 * startAtTeV 127.925 0.23119 0.1179 2
        - startAtTeV 127.925 0.23119 0.1179 0 = 127.925 * (3.6 * 0.23119 - 0.6) - 2 / 0.1179
          - 0.4 * (Real.log (1000 / massZ) / (2 * Real.pi)) := by
      simp [startAtTeV, inverseCouplings, bSM_eq, adjoint]; ring
    rw [e]
    have : (12.66 : ℝ) ≤ 127.925 * (3.6 * 0.23119 - 0.6) - 2 / 0.1179 := by norm_num
    norm_num at *; linarith
  set w := 1 / (2 * Real.pi) with hw
  have w0 : 0 < w := by positivity
  have s1 : 0.73 ≤ w * Real.log 100 := by
    have := le_log (x := 100) 46 10 (by norm_num) (by norm_num) (by norm_num)
    rw [hw, one_div, le_inv_mul_iff₀ (by positivity)]; norm_num at *; linarith
  have s2 : w * Real.log 100 ≤ 0.75 := by
    have := log_le (x := 100) 14 3 (by norm_num) (by norm_num) (by norm_num)
    rw [hw, one_div, inv_mul_le_iff₀ (by positivity)]; norm_num at *; linarith
  have s3 : w * Real.log 3 ≤ 0.18 := by
    have := log_le (x := 3) 11 10 (by norm_num) (by norm_num) (by norm_num)
    rw [hw, one_div, inv_mul_le_iff₀ (by positivity)]; norm_num at *; linarith
  have drop := twoLoop_drop_le (by norm_num at *; linarith) (by norm_num at *; linarith) hu
    (by rw [h0, E1]; norm_num at *; linarith) (by rw [h0, E2]; norm_num at *; linarith)
  rw [h0, E0, E1, E2] at drop
  have hpos : 0 ≤ w * (12/5 * Real.log (H / 2e16)) := by
    rw [← rel]; norm_num at *; linarith
  have hlog : 0 ≤ Real.log (H / 2e16) := by
    have := nonneg_of_mul_nonneg_right hpos w0; linarith
  have hH2 : 2e16 ≤ H := by
    by_contra hlt
    have := Real.log_neg (by positivity) (show H / 2e16 < 1 by
      rw [div_lt_one (by norm_num)]; exact not_le.1 hlt)
    linarith
  exact hH2

/-- **与实验相容的模型存在**：下限定理 `scalar_mass_lower_bound` 的全部前提
（包括寿命不低于实验下限）可以同时满足，例如 M_S = 100 TeV、tan β = 1、K = 1。 -/
theorem surviving_model_exists :
    ∃ H, UnifiedModel 1e5 H ∧ superKLimitKaon ≤ lifetimeKaon 1 1 1e5 H := by
  have hS : (1e5 : ℝ) ∈ Set.Icc (1000 : ℝ) 1e5 := by norm_num
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨u, hu, h0⟩ := twoLoop_exists_physical hin hL hm hG (yukawa_zero _)
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom 1e5 2e16) 0)
    (u (runFrom 1e5 2e16) 1) (u (runFrom 1e5 2e16) 2) (L := 2e16) (by norm_num)
  refine ⟨H, ⟨_, _, _, a5, _, V, Sig, _, u, _, hin, hL, hV, hSig, hH, hm, hu,
    fun i => by rw [h0], by simpa [GauginoUnified, h0] using hG, hmatch⟩, ?_⟩
  have hH2 := sample_triplet_ge hin hm hu h0 hV hSig hH hmatch
  calc superKLimitKaon ≤ 1 * 4e35 * 1 ^ 4 * (1e5 / 1e5) ^ 2 * (2e16 / 1e16) ^ 2 := by
        unfold superKLimitKaon; norm_num
    _ ≤ lifetimeKaon 1 1 1e5 H := by
        have : sin2beta 1 = 1 := by norm_num [sin2beta]
        unfold lifetimeKaon; rw [this]; gcongr

/-! ## 10. 顶夸克汤川耦合的重整化群方程

第 6–9 节假定汤川耦合之和不超过 1/10。这里让顶夸克的 y_t = Y_t² / 4π 满足自己的单圈方程
（arXiv:hep-ph/9311340 式 (4.11)，只保留第三代）：

  y_t' = y_t (6 y_t + y_b - (16/3) α₃ - 3 α₂ - (13/15) α₁)，

从而由初值推出这个界。底夸克与 τ 在本节只作为给定的小量（方程见第 11 节）：y_b + y_τ ≤ 1/250（assumed；
按树图关系大致对应 tan β ≲ 13）。初值由标准模型单圈方程
（arXiv:1307.3536 式 (76)）从 M_t 跑到 M_S，再用树图匹配 Y_t = Y_t^SM / sin β。 -/

/-- 规范耦合对 y_t 的压低项。 -/
noncomputable def topDrag (u : Fin 3 → ℝ) : ℝ := 16/3 * (1 / u 2) + 3 * (1 / u 1) + 13/15 * (1 / u 0)

/-- 规范耦合（双圈）与顶夸克汤川耦合（单圈）的联立方程。 -/
structure TopRun (T : ℝ) (u y : ℝ → Fin 3 → ℝ) : Prop where
  gauge : ∀ t ∈ Set.Icc 0 T, ∀ i,
    HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (y t) i) (Set.Icc 0 T) t
  top : ∀ t ∈ Set.Icc 0 T,
    HasDerivWithinAt (fun x => y x 0) (y t 0 * (6 * y t 0 + y t 1 - topDrag (u t))) (Set.Icc 0 T) t
  perturbative : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i
  yukawa_nonneg : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f
  others_small : ∀ t ∈ Set.Icc 0 T, y t 1 + y t 2 ≤ 1/250

/-- 1/y_t 的下界函数（屏障），由数值搜索得到，正确性由 `top_fence` 证明。 -/
noncomputable def topBarrier (σ t : ℝ) : ℝ :=
  14 + 3.6 * σ + 1.5 * t - 0.44 * t ^ 2 - 1.46 * σ * t

theorem topBarrier_ge {σ t : ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (ht : 0 ≤ t)
    (hT : t ≤ 4.95 - σ) : 10.45 ≤ topBarrier σ t := by
  obtain ⟨s0, s1⟩ := hσ
  have hr : 0 ≤ 4.95 - σ - t := by linarith
  have := mul_nonneg ht hr
  have := mul_nonneg hr s0
  have := sq_nonneg (σ - 0.378)
  unfold topBarrier
  norm_num at *; nlinarith

theorem topBarrier_deriv (σ t : ℝ) :
    HasDerivAt (topBarrier σ) (1.5 - 0.88 * t - 1.46 * σ) t := by
  have h1 := (hasDerivAt_id t).const_mul (1.5 - 1.46 * σ)
  have h2 := ((hasDerivAt_id t).pow 2).const_mul (-0.44 : ℝ)
  have h := (h1.add h2).const_add (14 + 3.6 * σ)
  refine (h.congr_deriv ?_).congr_of_eventuallyEq (Filter.Eventually.of_forall fun x => ?_)
  · simp; ring
  · simp [topBarrier]; ring

/-- 屏障不等式：在屏障上 1/y_t 的增长快于屏障本身。 -/
theorem topBarrier_ineq {σ t : ℝ} {u : Fin 3 → ℝ} {b : ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75)
    (ht : 0 ≤ t) (hT : t ≤ 4.95 - σ) (hu : ∀ i, 10 ≤ u i) (h1 : u 1 ≤ 30.8 + 19/6 * σ - 0.95 * t)
    (h2 : u 2 ≤ 11.57 + 7 * σ + 3.04 * t) (hb : b ≤ 1/250) :
    6 + (b - topDrag u) * topBarrier σ t + (1.5 - 0.88 * t - 1.46 * σ) < 0 := by
  have hz := topBarrier_ge hσ ht hT
  obtain ⟨s0, s1⟩ := hσ
  have hr : 0 ≤ 4.95 - σ - t := by linarith
  have hk : 0 ≤ 0.75 - σ := by linarith
  have a0 : 0 ≤ 1 / u 0 := one_div_nonneg.2 (by linarith [hu 0])
  have a1 := tangent (m := 30) (by linarith [hu 1]) (by norm_num) h1
  have hU : 0 < 11.57 + 7 * σ + 3.04 * t := by positivity
  have a2 : 1 / (11.57 + 7 * σ + 3.04 * t) ≤ 1 / u 2 :=
    one_div_le_one_div_of_le (by linarith [hu 2]) h2
  -- 压低项的下界
  have hc : 16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
      (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 1/200) ≤ topDrag u - b := by
    unfold topDrag; linarith
  have key : (6 + (1.5 - 0.88 * t - 1.46 * σ)) * (11.57 + 7 * σ + 3.04 * t) <
      (16/3 + (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 1/200)
        * (11.57 + 7 * σ + 3.04 * t)) * topBarrier σ t := by
    have p1 := mul_nonneg ht ht
    have p2 := mul_nonneg ht hr
    have p3 := mul_nonneg ht s0
    have p4 := mul_nonneg s0 s0
    have p5 := mul_nonneg p1 hr
    have p6 := mul_nonneg p2 s0
    have p7 := mul_nonneg ht p4
    have p8 := mul_nonneg p1 p2
    have p9 := mul_nonneg p5 s0
    have p10 := mul_nonneg p1 (mul_nonneg hk hk)
    have p11 := mul_nonneg p3 (mul_nonneg hk hk)
    have p12 := mul_nonneg (mul_nonneg hr s0) p4
    have p13 := mul_nonneg (mul_nonneg p4 s0) hk
    have p14 := mul_nonneg (mul_nonneg hk hk) (mul_nonneg hk hk)
    unfold topBarrier
    linarith
  have h3 : 6 + (1.5 - 0.88 * t - 1.46 * σ) < (16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
      (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 1/200)) * topBarrier σ t := by
    have e : (16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
        (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 1/200)) * topBarrier σ t =
        (16/3 + (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 1/200)
          * (11.57 + 7 * σ + 3.04 * t)) * topBarrier σ t / (11.57 + 7 * σ + 3.04 * t) := by
      field_simp
    rw [e, lt_div_iff₀ hU]; exact key
  have h4 := mul_le_mul_of_nonneg_right hc (show 0 ≤ topBarrier σ t by norm_num at hz; linarith)
  linarith

/-- 围栏引理：y · B 从不大于 1 出发，若在 y B = 1 处导数为负，则始终不大于 1。 -/
theorem fence_mul {T : ℝ} {y y' B B' : ℝ → ℝ}
    (hy : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt y (y' t) (Set.Icc 0 T) t)
    (hB : ∀ t, HasDerivAt B (B' t) t) (h0 : y 0 * B 0 ≤ 1)
    (hc : ∀ t ∈ Set.Icc 0 T, y t * B t = 1 → y' t * B t + y t * B' t < 0) :
    ∀ t ∈ Set.Icc 0 T, y t * B t ≤ 1 := by
  have hd (t) (ht : t ∈ Set.Icc 0 T) := (hy t ht).mul (hB t).hasDerivWithinAt
  intro t ht
  exact image_le_of_deriv_right_lt_deriv_boundary' (B := fun _ => 1) (B' := fun _ => 0)
    (fun x hx => (hd x hx).continuousWithinAt)
    (fun x hx => (hd x ⟨hx.1, hx.2.le⟩).mono_of_mem_nhdsWithin
      (Filter.mem_of_superset (Icc_mem_nhdsGE hx.2) (Set.Icc_subset_Icc_left hx.1)))
    h0 continuousOn_const (fun x _ => hasDerivWithinAt_const _ _ _)
    (fun x hx he => hc x ⟨hx.1, hx.2.le⟩ he) ht

/-- 顶夸克汤川耦合始终低于屏障。y' 只需在接触屏障时等于方程右端。 -/
theorem top_fence {T σ : ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (hT : T ≤ 4.95 - σ)
    {u : ℝ → Fin 3 → ℝ} {y y' b : ℝ → ℝ}
    (hy : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt y (y' t) (Set.Icc 0 T) t)
    (hy' : ∀ t ∈ Set.Icc 0 T, y t < 0.096 → y' t = y t * (6 * y t + b t - topDrag (u t)))
    (hu : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i)
    (h1 : ∀ t ∈ Set.Icc 0 T, u t 1 ≤ 30.8 + 19/6 * σ - 0.95 * t)
    (h2 : ∀ t ∈ Set.Icc 0 T, u t 2 ≤ 11.57 + 7 * σ + 3.04 * t)
    (hb : ∀ t ∈ Set.Icc 0 T, b t ≤ 1/250) (h0 : y 0 * (14 + 3.6 * σ) ≤ 1) :
    ∀ t ∈ Set.Icc 0 T, y t < 0.096 := by
  have small {t} (ht : t ∈ Set.Icc 0 T) (h : y t * topBarrier σ t ≤ 1) : y t < 0.096 := by
    have hz := topBarrier_ge hσ ht.1 (ht.2.trans hT)
    by_contra hn
    have := mul_le_mul (not_lt.1 hn) hz (by norm_num) (le_trans (by norm_num) (not_lt.1 hn))
    norm_num at this h; linarith
  intro t ht
  refine small ht (fence_mul hy (topBarrier_deriv σ) (by simpa [topBarrier] using h0)
    (fun t ht he => ?_) t ht)
  have hz := topBarrier_ge hσ ht.1 (ht.2.trans hT)
  have hz0 : 0 < topBarrier σ t := by norm_num at hz; linarith
  have hy0 : 0 < y t := (pos_iff_pos_of_mul_pos (by rw [he]; norm_num)).2 hz0
  have hi := topBarrier_ineq hσ ht.1 (ht.2.trans hT) (hu t ht) (h1 t ht) (h2 t ht) (hb t ht)
  rw [hy' t ht (small ht he.le)]
  have e : y t * (6 * y t + b t - topDrag (u t)) * topBarrier σ t
      + y t * (1.5 - 0.88 * t - 1.46 * σ) = y t * (6 * (y t * topBarrier σ t)
        + (b t - topDrag (u t)) * topBarrier σ t + (1.5 - 0.88 * t - 1.46 * σ)) := by ring
  rw [e, he, mul_one]
  exact mul_neg_of_pos_of_neg hy0 hi

/-- 首次到达引理：若“此前都不超过 c”总能推出“此刻小于 c”，则始终小于 c。 -/
theorem lt_of_first_hit {T c : ℝ} {f : ℝ → ℝ} (hf : ContinuousOn f (Set.Icc 0 T)) (h0 : f 0 ≤ c)
    (h : ∀ s ∈ Set.Icc 0 T, (∀ t ∈ Set.Icc 0 s, f t ≤ c) → f s < c) :
    ∀ t ∈ Set.Icc 0 T, f t < c := by
  by_contra hcon
  push Not at hcon
  obtain ⟨t0, ht0, hc0⟩ := hcon
  have hK : IsCompact (Set.Icc 0 T ∩ f ⁻¹' Set.Ici c) :=
    isCompact_Icc.of_isClosed_subset (hf.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Ici)
      Set.inter_subset_left
  obtain ⟨s, ⟨hs, hsc⟩, hmin⟩ := hK.exists_isLeast ⟨t0, ht0, hc0⟩
  have below : ∀ t ∈ Set.Icc 0 s, t ≠ s → f t < c := by
    intro t ht hne
    by_contra hn
    exact hne (le_antisymm ht.2 (hmin ⟨⟨ht.1, ht.2.trans hs.2⟩, not_lt.1 hn⟩))
  have hsle : f s ≤ c := by
    by_contra hn
    obtain ⟨t, ht, he⟩ := intermediate_value_Icc hs.1 (hf.mono (Set.Icc_subset_Icc_right hs.2))
      ⟨h0, (not_le.1 hn).le⟩
    have hne : t ≠ s := by rintro rfl; exact hn he.le
    exact (below t ht hne).ne he
  have := h s hs fun t ht => by
    by_cases hne : t = s
    · rw [hne]; exact hsle
    · exact (below t ht hne).le
  exact absurd hsc (not_le.2 this)

/-- **由方程推出汤川耦合的界**：初值满足 y_t(0) (14 + 3.6 σ) ≤ 1 时，联立方程的每个解都有
y_t < 0.096，因此满足 `TwoLoopRun` 的全部假定。 -/
theorem TopRun.toTwoLoopRun {T σ : ℝ} {u y : ℝ → Fin 3 → ℝ} (h : TopRun T u y)
    (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (hT : T ≤ 4.95 - σ) (h1 : u 0 1 ≤ 30.8 + 19/6 * σ)
    (h2 : u 0 2 ≤ 11.57 + 7 * σ) (h0 : y 0 0 * (14 + 3.6 * σ) ≤ 1) : TwoLoopRun T u y := by
  have run {s : ℝ} (hs : s ≤ T) (hy : ∀ t ∈ Set.Icc 0 s, y t 0 ≤ 0.096) : TwoLoopRun s u y := by
    have sub : Set.Icc 0 s ⊆ Set.Icc 0 T := Set.Icc_subset_Icc_right hs
    refine ⟨fun t ht i => (h.gauge t (sub ht) i).mono sub, fun t ht => h.perturbative t (sub ht),
      fun t ht => h.yukawa_nonneg t (sub ht), fun t ht => ?_⟩
    have := hy t ht
    have := h.others_small t (sub ht)
    rw [Fin.sum_univ_three]; norm_num at *; linarith
  have hs0 := hσ.1
  have hlt : ∀ t ∈ Set.Icc 0 T, y t 0 < 0.096 := by
    refine lt_of_first_hit (fun t ht => (h.top t ht).continuousWithinAt) ?_ fun s hs hy => ?_
    · by_contra hn
      have := mul_le_mul (not_le.1 hn).le (show (14 : ℝ) ≤ 14 + 3.6 * σ by linarith) (by norm_num)
        (le_trans (by norm_num) (not_le.1 hn).le)
      norm_num at this h0; linarith
    · have sub : Set.Icc 0 s ⊆ Set.Icc 0 T := Set.Icc_subset_Icc_right hs.2
      have up := twoLoop_upper (run hs.2 hy)
      exact top_fence (y := fun x => y x 0) (b := fun x => y x 1) hσ (hs.2.trans hT)
        (fun t ht => (h.top t (sub ht)).mono sub) (fun _ _ _ => rfl)
        (fun t ht => h.perturbative t (sub ht)) (fun t ht => by linarith [(up t ht).1])
        (fun t ht => by linarith [(up t ht).2])
        (fun t ht => by linarith [h.others_small t (sub ht), h.yukawa_nonneg t (sub ht) 2])
        h0 s ⟨hs.1, le_rfl⟩
  exact run le_rfl fun t ht => (hlt t ht).le

/-- **朗道极点**：y_t(0) ≥ 0.115 时，联立方程在长度 T ≥ 4 的区间上没有解——
y_t 在到达统一能标之前就发散。 -/
theorem landau_core {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (hT : 4 ≤ T)
    (hg : ∀ t ∈ Set.Icc 0 T, ∀ i,
      HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (y t) i) (Set.Icc 0 T) t)
    (htop : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt (fun x => y x 0)
      (y t 0 * (6 * y t 0 + y t 1 - topDrag (u t))) (Set.Icc 0 T) t)
    (hp : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i) (hn : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f)
    (h0 : 54.1 ≤ u 0 0) (h1 : 30 ≤ u 0 1) (h2 : 10 ≤ u 0 2) (hy : 0.115 ≤ y 0 0) : False := by
  have sub : Set.Icc (0 : ℝ) 4 ⊆ Set.Icc 0 T := Set.Icc_subset_Icc_right hT
  obtain ⟨k1, k2⟩ := kappa_bounds
  have inv (t) (ht : t ∈ Set.Icc (0 : ℝ) 4) (i) : 0 ≤ 1 / u t i ∧ 1 / u t i ≤ 1/10 := by
    have := hp t (sub ht) i
    exact ⟨one_div_nonneg.2 (by linarith), one_div_le_one_div_of_le (by norm_num) this⟩
  -- 规范耦合的下界
  have low {i : Fin 3} {q : ℝ} (hq : ∀ t ∈ Set.Icc (0 : ℝ) 4, q ≤ betaTwo (u t) (y t) i)
      (t) (ht : t ∈ Set.Icc (0 : ℝ) 4) : u 0 i + q * t ≤ u t i := by
    have := growth_le (f := fun x => -u x i) (p := -q) (q := 0)
      (fun t ht => ((hg t (sub ht) i).mono sub).neg)
      (fun t ht => by have := hq t ht; linarith) t ht
    linarith
  have rate (t) (ht : t ∈ Set.Icc (0 : ℝ) 4) : -6.85 ≤ betaTwo (u t) (y t) 0 ∧
      -1.41 ≤ betaTwo (u t) (y t) 1 ∧ 2.79 ≤ betaTwo (u t) (y t) 2 := by
    obtain ⟨E0, E1, E2⟩ := betaTwo_eq (u t) (y t)
    obtain ⟨-, a0⟩ := inv t ht 0
    obtain ⟨-, a1⟩ := inv t ht 1
    obtain ⟨-, a2⟩ := inv t ht 2
    have c0 := hn t (sub ht) 0
    have c1 := hn t (sub ht) 1
    have c2 := hn t (sub ht) 2
    set k := 1 / (4 * Real.pi)
    have hk0 : 0 ≤ k := by norm_num at k1; linarith
    have bd {x r : ℝ} (hr : 0 ≤ r) (hx : x ≤ r) : k * x ≤ 0.0796 * r :=
      (mul_le_mul_of_nonneg_left hx hk0).trans (mul_le_mul_of_nonneg_right k2 hr)
    rw [E0, E1, E2]
    refine ⟨?_, ?_, ?_⟩
    · have := bd (r := 3.1) (by norm_num) (show 199/25 * (1 / u t 0) + 27/5 * (1 / u t 1)
        + 88/5 * (1 / u t 2) - (26/5 * y t 0 + 14/5 * y t 1 + 18/5 * y t 2) ≤ 3.1 by
          norm_num only at a0 a1 a2 ⊢; linarith)
      linarith
    · have := bd (r := 5.08) (by norm_num) (show 9/5 * (1 / u t 0) + 25 * (1 / u t 1)
        + 24 * (1 / u t 2) - (6 * y t 0 + 6 * y t 1 + 2 * y t 2) ≤ 5.08 by
          norm_num only at a0 a1 a2 ⊢; linarith)
      linarith
    · have := bd (r := 2.52) (by norm_num) (show 11/5 * (1 / u t 0) + 9 * (1 / u t 1)
        + 14 * (1 / u t 2) - (4 * y t 0 + 4 * y t 1) ≤ 2.52 by
          norm_num only at a0 a1 a2 ⊢; linarith)
      linarith
  have hB (t : ℝ) : HasDerivAt (fun t : ℝ => 8.7 + 0.5 * t + (-0.66875) * t ^ 2)
      (0.5 - 1.3375 * t) t := by
    have h := (((hasDerivAt_id t).const_mul (0.5 : ℝ)).const_add 8.7).add
      (((hasDerivAt_id t).pow 2).const_mul (-0.66875 : ℝ))
    exact h.congr_deriv (by simp; ring)
  -- 反向围栏：y η ≥ 1
  have hd (t) (ht : t ∈ Set.Icc (0 : ℝ) 4) :=
    (((htop t (sub ht)).mono sub).mul (hB t).hasDerivWithinAt).neg
  have hge := image_le_of_deriv_right_lt_deriv_boundary' (B := fun _ => -1) (B' := fun _ => 0)
    (a := 0) (b := 4) (fun x hx => (hd x hx).continuousWithinAt)
    (fun x hx => (hd x ⟨hx.1, hx.2.le⟩).mono_of_mem_nhdsWithin
      (Filter.mem_of_superset (Icc_mem_nhdsGE hx.2) (Set.Icc_subset_Icc_left hx.1)))
    (by simp; norm_num at hy ⊢; linarith) continuousOn_const
    (fun x _ => hasDerivWithinAt_const _ _ _)
    (fun t ht he => ?_) (Set.right_mem_Icc.2 (by norm_num : (0 : ℝ) ≤ 4))
  · simp at hge; norm_num at hge
  · have ht' : t ∈ Set.Icc (0 : ℝ) 4 := ⟨ht.1, ht.2.le⟩
    have he' : y t 0 * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) = 1 := by
      have := he; simp only [Pi.neg_apply, Pi.mul_apply, neg_inj] at this; exact this
    have hy0 := hn t (sub ht') 0
    have hy1 := hn t (sub ht') 1
    have hyp : 0 < y t 0 := lt_of_le_of_ne hy0 fun e => by rw [← e] at he'; norm_num at he'
    have hη : 0 < 8.7 + 0.5 * t + (-0.66875) * t ^ 2 :=
      (pos_iff_pos_of_mul_pos (by rw [he']; norm_num)).1 hyp
    have l0 := low (fun t ht => (rate t ht).1) t ht'
    have l1 := low (fun t ht => (rate t ht).2.1) t ht'
    have l2 := low (fun t ht => (rate t ht).2.2) t ht'
    obtain ⟨t0, t4⟩ := ht'
    have hr : 0 ≤ 4 - t := by linarith
    have hU : 0 < 10 + 2.79 * t := by positivity
    have i0 : 1 / u t 0 ≤ 1 / 26.7 :=
      one_div_le_one_div_of_le (by norm_num) (by norm_num at *; linarith)
    have i1 : 1 / u t 1 ≤ 1 / 24.36 :=
      one_div_le_one_div_of_le (by norm_num) (by norm_num at *; linarith)
    have i2 : 1 / u t 2 ≤ 1 / (10 + 2.79 * t) := one_div_le_one_div_of_le hU (by linarith)
    have hc : topDrag (u t) ≤ 16/3 * (1 / (10 + 2.79 * t)) + 0.156 := by
      unfold topDrag; norm_num at *; linarith
    have hpol : (16/3 + 0.156 * (10 + 2.79 * t)) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) <
        (6 + (0.5 - 1.3375 * t)) * (10 + 2.79 * t) := by
      have p1 := mul_nonneg t0 t0
      have p2 := mul_nonneg p1 t0
      have p3 := mul_nonneg (mul_nonneg hr hr) hr
      linarith
    have hq : topDrag (u t) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) < 6 + (0.5 - 1.3375 * t) := by
      refine (mul_le_mul_of_nonneg_right hc hη.le).trans_lt ?_
      have e : (16/3 * (1 / (10 + 2.79 * t)) + 0.156) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) =
          (16/3 + 0.156 * (10 + 2.79 * t)) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2)
            / (10 + 2.79 * t) := by field_simp
      rw [e, div_lt_iff₀ hU]; exact hpol
    have hb := mul_nonneg hy1 hη.le
    have e : y t 0 * (6 * y t 0 + y t 1 - topDrag (u t)) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2)
        + y t 0 * (0.5 - 1.3375 * t) = y t 0 * (6 * (y t 0 * (8.7 + 0.5 * t + (-0.66875) * t ^ 2))
          + y t 1 * (8.7 + 0.5 * t + (-0.66875) * t ^ 2)
          - topDrag (u t) * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) + (0.5 - 1.3375 * t)) := by ring
    have hpos : 0 < y t 0 * (6 * y t 0 + y t 1 - topDrag (u t))
        * (8.7 + 0.5 * t + (-0.66875) * t ^ 2) + y t 0 * (0.5 - 1.3375 * t) := by
      rw [e, he']; exact mul_pos hyp (by linarith)
    linarith

/-- `landau_core` 用于第 10 节的方程。 -/
theorem top_landau_pole {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (hT : 4 ≤ T) (h : TopRun T u y)
    (h0 : 54.1 ≤ u 0 0) (h1 : 30 ≤ u 0 1) (h2 : 10 ≤ u 0 2) (hy : 0.115 ≤ y 0 0) : False :=
  landau_core hT h.gauge h.top h.perturbative h.yukawa_nonneg h0 h1 h2 hy

/-! ### 顶夸克汤川耦合的初值 -/

/-- 顶夸克极点质量，GeV（arXiv:1307.3536 采用的中心值）。 -/
noncomputable def massTop : ℝ := 173.34

/-- 标准模型单圈规范耦合 α_i⁻¹，t = ln(μ / M_t) / 2π。 -/
noncomputable def smInverse (A s g t : ℝ) (i : Fin 3) : ℝ :=
  inverseCouplings A s g i - bSM i * (Real.log (massTop / massZ) / (2 * Real.pi) + t)

/-- 标准模型中规范耦合对 y_t 的压低项（arXiv:1307.3536 式 (76)）。 -/
noncomputable def smDrag (A s g t : ℝ) : ℝ :=
  8 * (1 / smInverse A s g t 2) + 9/4 * (1 / smInverse A s g t 1) + 17/20 * (1 / smInverse A s g t 0)

/-- 标准模型单圈顶夸克汤川耦合，从 M_t 跑动长度 τ。初值上限 Y_t(M_t) ≤ 0.941 由
arXiv:1307.3536 式 (57) 的 0.93690 加上 M_t 与 α_s 的误差余量得到（余量为 assumed）。 -/
structure TopSM (A s g τ : ℝ) (Y : ℝ → ℝ) : Prop where
  pos : ∀ t ∈ Set.Icc 0 τ, 0 < Y t
  init_le : Y 0 ≤ 0.941 ^ 2 / (4 * Real.pi)
  solves : ∀ t ∈ Set.Icc 0 τ,
    HasDerivWithinAt Y (Y t * (9/2 * Y t - smDrag A s g t)) (Set.Icc 0 τ) t

/-- 从 M_t 到 S 的跑动长度。 -/
noncomputable def topLength (S : ℝ) : ℝ := Real.log (S / massTop) / (2 * Real.pi)

/-- 跑动长度的界，σ = ln(S / 1 TeV) / 2π。 -/
theorem topLength_bounds {S : ℝ} (hS : 0 < S) :
    0.2785 + 1 / (2 * Real.pi) * Real.log (S / 1000) ≤ topLength S ∧
      topLength S ≤ 0.2802 + 1 / (2 * Real.pi) * Real.log (S / 1000) := by
  have p1 := Real.pi_gt_d4
  have p2 := Real.pi_lt_d4
  have hpi := Real.pi_pos
  have hM : 0 < massTop := by norm_num [massTop]
  have e : topLength S = 1 / (2 * Real.pi) * Real.log (1000 / massTop)
      + 1 / (2 * Real.pi) * Real.log (S / 1000) := by
    rw [topLength, Real.log_div hS.ne' hM.ne', Real.log_div hS.ne' (by norm_num),
      Real.log_div (by norm_num) hM.ne']; ring
  have h1 := le_log (x := 1000 / massTop) 7 4 (by norm_num) (by norm_num [massTop])
    (by norm_num [massTop])
  have h2 := log_le (x := 1000 / massTop) 44 25 (by norm_num) (by norm_num [massTop])
    (by norm_num [massTop])
  have l1 : 0.2785 ≤ 1 / (2 * Real.pi) * Real.log (1000 / massTop) := by
    rw [one_div, le_inv_mul_iff₀ (by positivity)]; norm_num at *; linarith
  have l2 : 1 / (2 * Real.pi) * Real.log (1000 / massTop) ≤ 0.2802 := by
    rw [one_div, inv_mul_le_iff₀ (by positivity)]; norm_num at *; linarith
  rw [e]; constructor <;> linarith

/-- 标准模型规范耦合的界。 -/
theorem smInverse_bounds {A s g t : ℝ} (hin : MeasuredAtMZ A s g) (ht : 0 ≤ t) (hT : t ≤ 1.0302) :
    50 ≤ smInverse A s g t 0 ∧ (25 ≤ smInverse A s g t 1 ∧ smInverse A s g t 1 ≤ 33.3) ∧
      (8 ≤ smInverse A s g t 2 ∧ smInverse A s g t 2 ≤ 9.34 + 7 * t) := by
  obtain ⟨⟨A1, A2⟩, ⟨s1, s2⟩, ⟨g1, g2⟩⟩ := hin
  have p1 := Real.pi_gt_d4
  have hpi := Real.pi_pos
  set z := Real.log (massTop / massZ) / (2 * Real.pi) with hz
  have z0 : 0 ≤ z := div_nonneg (Real.log_nonneg (by norm_num [massTop, massZ])) (by positivity)
  have z1 : z ≤ 0.1035 := by
    have := log_le (x := massTop / massZ) 13 20 (by norm_num) (by norm_num [massTop, massZ])
      (by norm_num [massTop, massZ])
    rw [hz, div_le_iff₀ (by positivity)]; norm_num at *; linarith
  have u0 : smInverse A s g t 0 = 3/5 * A * (1 - s) - 41/10 * (z + t) := by
    simp [smInverse, inverseCouplings, bSM_eq, hz]
  have u1 : smInverse A s g t 1 = A * s + 19/6 * (z + t) := by
    simp [smInverse, inverseCouplings, bSM_eq, hz]; ring
  have u2 : smInverse A s g t 2 = 1 / g + 7 * (z + t) := by
    simp [smInverse, inverseCouplings, bSM_eq, hz]
  have hg : 0 < g := by norm_num at g1; linarith
  have G1 : 8.354 ≤ 1 / g := by rw [le_div_iff₀ hg]; norm_num at *; linarith
  have G2 : 1 / g ≤ 8.614 := by rw [div_le_iff₀ hg]; norm_num at *; linarith
  have As0 : 29.531 ≤ A * s := by
    have := mul_le_mul A1 s1 (by norm_num) (by norm_num at A1; linarith)
    norm_num at this ⊢; linarith
  have As1 : A * s ≤ 29.6183 := by
    have := mul_le_mul A2 s2 (by norm_num at s1; linarith) (by norm_num)
    norm_num at this ⊢; linarith
  have As2 : 58.97 ≤ 3/5 * A * (1 - s) := by
    norm_num at A1 A2 As1 ⊢; nlinarith
  rw [u0, u1, u2]
  refine ⟨?_, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> norm_num at * <;> linarith

/-- 压低项的下界与上界。 -/
theorem smDrag_bounds {A s g t : ℝ} (hin : MeasuredAtMZ A s g) (ht : 0 ≤ t) (hT : t ≤ 1.0302) :
    0.88 - 0.4 * t ≤ smDrag A s g t ∧ smDrag A s g t ≤ 2 := by
  obtain ⟨a0, ⟨a1, b1⟩, ⟨a2, b2⟩⟩ := smInverse_bounds hin ht hT
  have h2 := tangent (m := 12) (by linarith) (by norm_num) b2
  have h1 : 1 / 33.3 ≤ 1 / smInverse A s g t 1 := one_div_le_one_div_of_le (by linarith) b1
  have h0 : 0 ≤ 1 / smInverse A s g t 0 := one_div_nonneg.2 (by linarith)
  have c0 : 1 / smInverse A s g t 0 ≤ 1 / 50 := one_div_le_one_div_of_le (by norm_num) a0
  have c1 : 1 / smInverse A s g t 1 ≤ 1 / 25 := one_div_le_one_div_of_le (by norm_num) a1
  have c2 : 1 / smInverse A s g t 2 ≤ 1 / 8 := one_div_le_one_div_of_le (by norm_num) a2
  unfold smDrag
  constructor <;> linarith

theorem topInit_le {x : ℝ} (h : x ≤ 0.941 ^ 2 / (4 * Real.pi)) : x ≤ 0.0705 := by
  have p1 := Real.pi_gt_d4
  refine h.trans ?_
  rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith

/-- 标准模型跑动的围栏：y(t) ≤ 0.0705 exp(-0.56 t + 0.2 t²)。
y' 只需在 y ≤ 0.0705 时不超过方程右端加上 y / 1000。 -/
theorem topSM_fence {A s g τ : ℝ} (hin : MeasuredAtMZ A s g) (hτ : τ ≤ 1.0302) {Y Y' : ℝ → ℝ}
    (hY : ∀ t ∈ Set.Icc 0 τ, HasDerivWithinAt Y (Y' t) (Set.Icc 0 τ) t)
    (hY' : ∀ t ∈ Set.Icc 0 τ, Y t ≤ 0.0705 → Y' t ≤ Y t * (9/2 * Y t - smDrag A s g t + 1/1000))
    (h0 : Y 0 ≤ 0.0705) :
    ∀ t ∈ Set.Icc 0 τ, Y t ≤ 0.0705 * Real.exp (-(0.56 * t - 0.2 * t ^ 2)) := by
  have hB (t : ℝ) : HasDerivAt (fun t : ℝ => 0.0705 * Real.exp (-(0.56 * t - 0.2 * t ^ 2)))
      (0.0705 * Real.exp (-(0.56 * t - 0.2 * t ^ 2)) * (-0.56 + 0.4 * t)) t := by
    have h := (((hasDerivAt_id t).const_mul (0.56 : ℝ)).sub
      (((hasDerivAt_id t).pow 2).const_mul (0.2 : ℝ))).neg.exp.const_mul (0.0705 : ℝ)
    exact h.congr_deriv (by simp; ring)
  intro t ht
  refine image_le_of_deriv_right_lt_deriv_boundary'
    (fun x hx => (hY x hx).continuousWithinAt)
    (fun x hx => (hY x ⟨hx.1, hx.2.le⟩).mono_of_mem_nhdsWithin
      (Filter.mem_of_superset (Icc_mem_nhdsGE hx.2) (Set.Icc_subset_Icc_left hx.1)))
    (by simpa using h0) (fun x _ => (hB x).continuousAt.continuousWithinAt)
    (fun x _ => (hB x).hasDerivWithinAt) (fun x hx he => ?_) ht
  have hx' : x ∈ Set.Icc 0 τ := ⟨hx.1, hx.2.le⟩
  have hx1 := hx.2.le.trans hτ
  have hE := Real.exp_pos (-(0.56 * x - 0.2 * x ^ 2))
  have hE1 : Real.exp (-(0.56 * x - 0.2 * x ^ 2)) ≤ 1 := by
    rw [Real.exp_le_one_iff]
    have := mul_nonneg hx.1 (show 0 ≤ 0.56 - 0.2 * x by norm_num at hx1 ⊢; linarith)
    linarith
  have hYs : Y x ≤ 0.0705 := by rw [he]; linarith
  have hYp : 0 < Y x := by rw [he]; positivity
  have hdr := (smDrag_bounds hin hx.1 hx1).1
  refine (hY' x hx' hYs).trans_lt ?_
  rw [← he]
  exact mul_lt_mul_of_pos_left (by linarith) hYp

/-- 树图匹配：y_t^MSSM = y_t^SM / sin²β，sin²β = tan²β / (1 + tan²β)。 -/
noncomputable def topAtScale (tb Y : ℝ) : ℝ := Y * ((1 + tb ^ 2) / tb ^ 2)

/-- 把标准模型的上界、匹配因子 R 与初值要求 M 合在一起。 -/
theorem topScale_le {τ Y R M : ℝ} (h1 : Y ≤ 0.0705 * Real.exp (-(0.56 * τ - 0.2 * τ ^ 2)))
    (hR : 0 ≤ R) (hM : 0 ≤ M) (hq : 0.0705 * R * M ≤ 0.56 * τ - 0.2 * τ ^ 2 + 1) :
    Y * R * M ≤ 1 := by
  have h2 := Real.add_one_le_exp (0.56 * τ - 0.2 * τ ^ 2)
  have hE := Real.exp_pos (-(0.56 * τ - 0.2 * τ ^ 2))
  calc Y * R * M ≤ 0.0705 * Real.exp (-(0.56 * τ - 0.2 * τ ^ 2)) * R * M := by gcongr
    _ = Real.exp (-(0.56 * τ - 0.2 * τ ^ 2)) * (0.0705 * R * M) := by ring
    _ ≤ Real.exp (-(0.56 * τ - 0.2 * τ ^ 2)) * Real.exp (0.56 * τ - 0.2 * τ ^ 2) :=
        mul_le_mul_of_nonneg_left (hq.trans h2) hE.le
    _ = 1 := by rw [← Real.exp_add]; simp

/-- **tan β ≥ 3 时初值满足要求**：由 M_t 处的测量值出发，y_t(M_S) (14 + 3.6 σ) ≤ 1。 -/
theorem topAtScale_ok {A s g S tb : ℝ} {Y : ℝ → ℝ} (hin : MeasuredAtMZ A s g)
    (hS : S ∈ Set.Icc (1000 : ℝ) 1e5) (hσ : 1 / (2 * Real.pi) * Real.log (S / 1000) ≤ 0.75)
    (hY : TopSM A s g (topLength S) Y) (htb : 3 ≤ tb) :
    topAtScale tb (Y (topLength S)) *
      (14 + 3.6 * (1 / (2 * Real.pi) * Real.log (S / 1000))) ≤ 1 := by
  have hS0 : 0 < S := by have := hS.1; linarith
  have hσ0 : 0 ≤ 1 / (2 * Real.pi) * Real.log (S / 1000) :=
    mul_nonneg (by positivity) (Real.log_nonneg (by have := hS.1; linarith))
  obtain ⟨T1, T2⟩ := topLength_bounds hS0
  set σ := 1 / (2 * Real.pi) * Real.log (S / 1000)
  set τ := topLength S
  have hτ : τ ≤ 1.0302 := by norm_num at *; linarith
  have hτ0 : 0 ≤ τ := by norm_num at *; linarith
  have h1 := topSM_fence hin hτ hY.solves
    (fun t ht _ => mul_le_mul_of_nonneg_left (by linarith) (hY.pos t ht).le) (topInit_le hY.init_le) τ
    ⟨hτ0, le_rfl⟩
  have hR0 : 0 ≤ (1 + tb ^ 2) / tb ^ 2 := by positivity
  have hR : (1 + tb ^ 2) / tb ^ 2 ≤ 10/9 := by
    rw [div_le_iff₀ (by positivity)]; nlinarith
  have hlin : 0 ≤ 14 + 3.6 * σ := by positivity
  refine topScale_le h1 hR0 hlin ?_
  have hq : 0.0705 * (10/9) * (14 + 3.6 * σ) ≤ 0.56 * τ - 0.2 * τ ^ 2 + 1 := by
    have m1 := mul_nonneg (sub_nonneg.2 T1) (sub_nonneg.2 hτ)
    have m2 := mul_nonneg hσ0 (sub_nonneg.2 hσ)
    norm_num at *; nlinarith
  refine le_trans ?_ hq
  gcongr

/-- 第 8 节的模型，但顶夸克汤川耦合由方程决定，不再假定上限。 -/
structure TopModel (S H tb : ℝ) : Prop where
  exists_run : ∃ (A s g a5 L V Sig : ℝ) (m : Fin 4 → ℝ) (Y : ℝ → ℝ) (u y : ℝ → Fin 3 → ℝ),
    MeasuredAtMZ A s g ∧ L ∈ Set.Icc (1e16 : ℝ) 3e16 ∧ 0 < V ∧ 0 < Sig ∧ 0 < H ∧
    HeavyScalars S m ∧ TopSM A s g (topLength S) Y ∧ TopRun (runFrom S L) u y ∧
    u 0 = startAtScale A s g S m ∧ y 0 0 = topAtScale tb (Y (topLength S)) ∧
    GauginoUnified m u ∧
    Matching 3 a5 (u (runFrom S L) 0) (u (runFrom S L) 1) (u (runFrom S L) 2) L L L V Sig H

/-- **tan β ≥ 3 时，汤川耦合的假定可以由方程推出**，所以第 8 节的结论全部适用。 -/
theorem TopModel.unified {S H tb : ℝ} (h : TopModel S H tb) (htb : 3 ≤ tb) :
    UnifiedModel S H := by
  obtain ⟨A, s, g, a5, L, V, Sig, m, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy, hG,
    hmatch⟩ := h.exists_run
  have hG' : GauginoUnified m fun _ => startAtScale A s g S m := by
    simpa [GauginoUnified, hu] using hG
  obtain ⟨hσ, -, ⟨-, b1⟩, ⟨-, b2⟩⟩ := startAtScale_bounds hin hm hG'
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hrun' := hrun.toTwoLoopRun hσ (runFrom_bounds hS0 hL).2 (by rw [hu]; exact b1)
    (by rw [hu]; exact b2) (by rw [hy]; exact topAtScale_ok hin hm.scale hσ.2 hY htb)
  exact ⟨A, s, g, a5, L, V, Sig, m, u, y, hin, hL, hV, hSig, hH, hm, hrun',
    fun i => by rw [hu], hG, hmatch⟩

/-- tan β ≥ 3 时标量超粒子质量的下限（对第 8 节的模型）。 -/
theorem scalar_mass_lower_bound_tan3 {S H K tb : ℝ} (hU : UnifiedModel S H) (htb : 3 ≤ tb)
    (hK : K ∈ Set.Icc (0 : ℝ) 1) (h : superKLimitKaon ≤ lifetimeKaon K tb S H) :
    4000 < S ∧ (5 ≤ tb → 6000 < S) ∧ (10 ≤ tb → 11000 < S) := by
  have htb0 : 0 ≤ tb := by linarith
  refine ⟨?_, (scalar_mass_lower_bound hU hK htb0 h).2⟩
  have hs : sin2beta tb ≤ 3/5 := by
    rw [sin2beta, div_le_iff₀ (by positivity)]; nlinarith
  have hs0 := sin2beta_nonneg htb0
  have hc : K * sin2beta tb ^ 4 ≤ (3/5) ^ 4 := by
    calc K * sin2beta tb ^ 4 ≤ 1 * (3/5) ^ 4 := by gcongr; exact hK.2
      _ = _ := one_mul _
  have := scalar_mass_gt (a := 4) hU hK.1 h (by norm_num) (by norm_num) hc (by norm_num)
  linarith

/-- **标量超粒子质量的下限，不再假定汤川耦合的上限**（K ≤ 1，tan β ≥ 3）：
M_S > 4 TeV；tan β ≥ 5 时 M_S > 6 TeV；tan β ≥ 10 时 M_S > 11 TeV。 -/
theorem scalar_mass_lower_bound_top {S H K tb : ℝ} (hM : TopModel S H tb) (htb : 3 ≤ tb)
    (hK : K ∈ Set.Icc (0 : ℝ) 1) (h : superKLimitKaon ≤ lifetimeKaon K tb S H) :
    4000 < S ∧ (5 ≤ tb → 6000 < S) ∧ (10 ≤ tb → 11000 < S) :=
  scalar_mass_lower_bound_tan3 (hM.unified htb) htb hK h

/-- **物理初值下的朗道极点**：第 8 节的任何质量谱，只要 y_t(M_S) ≥ 0.115，
联立方程就没有能延伸到统一能标的解。 -/
theorem top_landau_pole_physical {A s g S L : ℝ} {m : Fin 4 → ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (hm : HeavyScalars S m)
    (hG : GauginoUnified m u) (hu : u 0 = startAtScale A s g S m) (hy : 0.115 ≤ y 0 0) :
    ¬ TopRun (runFrom S L) u y := by
  intro h
  have hG' : GauginoUnified m fun _ => startAtScale A s g S m := by
    simpa [GauginoUnified, hu] using hG
  obtain ⟨⟨-, hσ⟩, b0, ⟨b1, -⟩, ⟨b2, -⟩⟩ := startAtScale_bounds hin hm hG'
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hT := (runFrom_bounds hS0 hL).1
  refine top_landau_pole ?_ h ?_ (by rw [hu]; exact b1) (by rw [hu]; exact b2) hy
  · norm_num at *; linarith
  · rw [hu]; norm_num at *; linarith

/-! ### 联立方程解的存在性 -/

/-- 有界且对 x 全局 Lipschitz 的方程在整个区间上有解。 -/
theorem ode_exists {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    {T : ℝ} (hT : 0 ≤ T) {F : ℝ → E → E} {K L : NNReal}
    (lip : ∀ t ∈ Set.Icc 0 T, LipschitzWith K (F t))
    (cont : ∀ x, ContinuousOn (fun t => F t x) (Set.Icc 0 T))
    (bd : ∀ t ∈ Set.Icc 0 T, ∀ x, ‖F t x‖ ≤ L) (c : E) :
    ∃ f : ℝ → E, f 0 = c ∧
      ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt f (F t (f t)) (Set.Icc 0 T) t := by
  have hpl : IsPicardLindelof F (⟨0, le_rfl, hT⟩ : Set.Icc (0 : ℝ) T) c (L * T.toNNReal) 0 L K :=
    ⟨fun t ht => (lip t ht).lipschitzOnWith, fun x _ => cont x, fun t ht x _ => bd t ht x,
      by simp [hT]⟩
  exact hpl.exists_eq_forall_mem_Icc_hasDerivWithinAt₀

/-- 截断的 exp(-ℓ)：不超过 c。 -/
noncomputable def cap (c l : ℝ) : ℝ := Real.exp (min (-l) (Real.log c))

theorem cap_pos (c l : ℝ) : 0 < cap c l := Real.exp_pos _

theorem cap_le {c : ℝ} (hc : 0 < c) (l : ℝ) : cap c l ≤ c := by
  have := Real.exp_le_exp.2 (min_le_right (-l) (Real.log c))
  rwa [Real.exp_log hc] at this

theorem cap_eq {c l : ℝ} (hc : 0 < c) (h : Real.exp (-l) ≤ c) : cap c l = Real.exp (-l) := by
  rw [cap, min_eq_left]; rwa [Real.le_log_iff_exp_le hc]

theorem cap_lipschitz {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (a b : ℝ) :
    |cap c a - cap c b| ≤ |a - b| := by
  have key {x y : ℝ} (hx : x ≤ 0) (hxy : y ≤ x) : |Real.exp x - Real.exp y| ≤ |x - y| := by
    rw [abs_of_nonneg (sub_nonneg.2 (Real.exp_le_exp.2 hxy)), abs_of_nonneg (sub_nonneg.2 hxy)]
    have h1 := Real.add_one_le_exp (y - x)
    have h2 : Real.exp y = Real.exp x * Real.exp (y - x) := by rw [← Real.exp_add]; congr 1; ring
    have h3 := Real.exp_le_one_iff.2 hx
    have h4 := Real.exp_pos x
    rw [h2]
    nlinarith [mul_nonneg h4.le (by linarith : 0 ≤ Real.exp (y - x) - (y - x + 1)),
      mul_nonneg (sub_nonneg.2 h3) (sub_nonneg.2 hxy)]
  have hl := Real.log_nonpos hc.le hc1
  have h1 : |cap c a - cap c b| ≤ |min (-a) (Real.log c) - min (-b) (Real.log c)| := by
    rcases le_total (min (-b) (Real.log c)) (min (-a) (Real.log c)) with h | h
    · exact key ((min_le_right _ _).trans hl) h
    · rw [abs_sub_comm, abs_sub_comm (min (-a) _)]; exact key ((min_le_right _ _).trans hl) h
  refine h1.trans ((abs_min_sub_min_le_max _ _ _ _).trans ?_)
  rw [sub_self, abs_zero, max_eq_left (abs_nonneg _), neg_sub_neg, abs_sub_comm]

/-- 标准模型的顶夸克汤川方程有解，初值取 arXiv:1307.3536 的中心值 0.9369。 -/
theorem topSM_exists {A s g τ : ℝ} (hin : MeasuredAtMZ A s g) (hτ0 : 0 ≤ τ) (hτ : τ ≤ 1.0302) :
    ∃ Y, TopSM A s g τ Y := by
  have hi : (0.9369 : ℝ) ^ 2 / (4 * Real.pi) ≤ 0.941 ^ 2 / (4 * Real.pi) := by gcongr; norm_num
  have hp : (0 : ℝ) < 0.9369 ^ 2 / (4 * Real.pi) := by positivity
  have hc : (0 : ℝ) < 0.0705 := by norm_num
  have inv {t} (ht : t ∈ Set.Icc 0 τ) := smInverse_bounds hin ht.1 (ht.2.trans hτ)
  have dc : ContinuousOn (smDrag A s g) (Set.Icc 0 τ) := by
    have h (i) : ContinuousOn (fun t => smInverse A s g t i) (Set.Icc 0 τ) := by
      unfold smInverse; fun_prop
    have h' (i) (hne : ∀ t ∈ Set.Icc 0 τ, smInverse A s g t i ≠ 0) :
        ContinuousOn (fun t => 1 / smInverse A s g t i) (Set.Icc 0 τ) :=
      continuousOn_const.div (h i) hne
    have h0 := h' 0 fun t ht => by have := (inv ht).1; linarith
    have h1 := h' 1 fun t ht => by have := (inv ht).2.1.1; linarith
    have h2 := h' 2 fun t ht => by have := (inv ht).2.2.1; linarith
    unfold smDrag; fun_prop
  obtain ⟨l, hl0, hl⟩ := ode_exists (K := 5) (L := 3) hτ0
    (F := fun t l => smDrag A s g t - 9/2 * cap 0.0705 l)
    (fun t _ => LipschitzWith.of_dist_le_mul fun a b => by
      have := cap_lipschitz hc (by norm_num) a b
      rw [Real.dist_eq, Real.dist_eq, show ((5 : NNReal) : ℝ) = 5 from rfl,
        show smDrag A s g t - 9/2 * cap 0.0705 a - (smDrag A s g t - 9/2 * cap 0.0705 b) =
          -(9/2) * (cap 0.0705 a - cap 0.0705 b) by ring, abs_mul]
      have h9 : |(-(9/2) : ℝ)| = 9/2 := by norm_num
      rw [h9]; linarith [abs_nonneg (a - b)])
    (fun l => dc.sub continuousOn_const)
    (fun t ht l => by
      obtain ⟨b1, b2⟩ := smDrag_bounds hin ht.1 (ht.2.trans hτ)
      have h1 := cap_pos 0.0705 l
      have h2 := cap_le hc l
      have h3 := ht.2.trans hτ
      rw [Real.norm_eq_abs, abs_le, show ((3 : NNReal) : ℝ) = 3 from rfl]
      norm_num at *; constructor <;> linarith)
    (-Real.log (0.9369 ^ 2 / (4 * Real.pi)))
  have hY (t) (ht : t ∈ Set.Icc 0 τ) := (hl t ht).neg.exp
  have h0 : Real.exp (-l 0) = 0.9369 ^ 2 / (4 * Real.pi) := by
    rw [hl0, neg_neg, Real.exp_log hp]
  have hle := topSM_fence hin hτ (Y := fun t => Real.exp (-l t)) hY
    (fun t _ h => by
      rw [cap_eq hc h]; simp only [Pi.neg_apply]; linarith [Real.exp_pos (-l t)]) (by rw [h0]; exact topInit_le hi)
  refine ⟨fun t => Real.exp (-l t), ⟨fun _ _ => Real.exp_pos _, by rw [h0]; exact hi, fun t ht => ?_⟩⟩
  have hs : Real.exp (-l t) ≤ 0.0705 := by
    refine (hle t ht).trans ?_
    have h3 := ht.2.trans hτ
    have : Real.exp (-(0.56 * t - 0.2 * t ^ 2)) ≤ 1 := by
      rw [Real.exp_le_one_iff]
      have := mul_nonneg ht.1 (show 0 ≤ 0.56 - 0.2 * t by norm_num at h3 ⊢; linarith)
      linarith
    linarith
  exact (hY t ht).congr_deriv (by rw [cap_eq hc hs]; simp only [Pi.neg_apply]; ring)

/-- **联立方程有解**：只计顶夸克（y_b = y_τ = 0），初值留有余量即可。 -/
theorem topRun_exists {T σ y0 : ℝ} (hT0 : 0 ≤ T) (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75)
    (hT : T ≤ 4.95 - σ) {c : Fin 3 → ℝ} (h0 : 10 + 6.85 * T ≤ c 0) (h1 : 10 + 1.41 * T ≤ c 1)
    (h1' : c 1 ≤ 30.8 + 19/6 * σ) (h2 : 10 ≤ c 2) (h2' : c 2 ≤ 11.57 + 7 * σ)
    (hy0 : 0 < y0) (hy1 : y0 * (14 + 3.6 * σ) ≤ 1) :
    ∃ u y, TopRun T u y ∧ u 0 = c ∧ y 0 0 = y0 := by
  have hc : (0 : ℝ) < 0.096 := by norm_num
  have nn (l : ℝ) (f : Fin 3) : 0 ≤ (![cap 0.096 l, 0, 0] : Fin 3 → ℝ) f := by
    have := cap_pos 0.096 l
    fin_cases f <;> simp; linarith
  have sl (l : ℝ) : ∑ f, (![cap 0.096 l, 0, 0] : Fin 3 → ℝ) f ≤ 1/10 := by
    have := cap_le hc l
    simp [Fin.sum_univ_three]; norm_num at this ⊢; linarith
  have drag (v : Fin 3 → ℝ) : 0 ≤ topDrag (cut v) ∧ topDrag (cut v) ≤ 0.93 := by
    have a (i) := cut_inv_nonneg v i
    have b (i) := cut_inv_le v i
    unfold topDrag
    constructor <;> linarith [a 0, a 1, a 2, b 0, b 1, b 2]
  obtain ⟨f, hf0, hf⟩ := ode_exists (E := (Fin 3 → ℝ) × ℝ) (K := 16) (L := 8) hT0
    (F := fun _ x => (betaTwo (cut x.1) ![cap 0.096 x.2, 0, 0],
      topDrag (cut x.1) - 6 * cap 0.096 x.2))
    (fun _ _ => LipschitzWith.of_dist_le_mul fun a b => by
      have hN1 : ‖a.1 - b.1‖ ≤ ‖a - b‖ := norm_fst_le (a - b)
      have hN2 : |a.2 - b.2| ≤ ‖a - b‖ := norm_snd_le (a - b)
      have hN := norm_nonneg (a - b)
      have hq := (cap_lipschitz hc (by norm_num) a.2 b.2).trans hN2
      obtain ⟨k1, k2⟩ := kappa_bounds
      rw [dist_eq_norm, dist_eq_norm, show ((16 : NNReal) : ℝ) = 16 from rfl]
      refine (norm_prod_le_iff).2 ⟨?_, ?_⟩
      · have s1 := (betaTwo_cut_lipschitz ![cap 0.096 a.2, 0, 0] Set.univ).dist_le_mul a.1
          (Set.mem_univ _) b.1 (Set.mem_univ _)
        rw [dist_eq_norm, dist_eq_norm, show ((5 : NNReal) : ℝ) = 5 from rfl] at s1
        have s2 : ‖betaTwo (cut b.1) ![cap 0.096 a.2, 0, 0]
            - betaTwo (cut b.1) ![cap 0.096 b.2, 0, 0]‖ ≤ ‖a - b‖ := by
          obtain ⟨E0, E1, E2⟩ := betaTwo_eq (cut b.1) ![cap 0.096 a.2, 0, 0]
          obtain ⟨F0, F1, F2⟩ := betaTwo_eq (cut b.1) ![cap 0.096 b.2, 0, 0]
          set k := 1 / (4 * Real.pi)
          have hk0 : 0 ≤ k := by norm_num at k1; linarith
          have bd {r : ℝ} (hr0 : 0 ≤ r) (hr : r ≤ 6) :
              |k * r * (cap 0.096 a.2 - cap 0.096 b.2)| ≤ ‖a - b‖ := by
            have hkr : k * r ≤ 1 := by
              have := mul_le_mul k2 hr hr0 (by norm_num); norm_num at this; linarith
            rw [abs_mul, abs_of_nonneg (mul_nonneg hk0 hr0)]
            exact (mul_le_of_le_one_left (abs_nonneg _) hkr).trans hq
          refine (pi_norm_le_iff_of_nonneg hN).2 fun i => ?_
          rw [Real.norm_eq_abs, Pi.sub_apply]
          fin_cases i
          · show |betaTwo _ _ 0 - betaTwo _ _ 0| ≤ _
            rw [E0, F0]; convert bd (r := 26/5) (by norm_num) (by norm_num) using 2; simp; ring
          · show |betaTwo _ _ 1 - betaTwo _ _ 1| ≤ _
            rw [E1, F1]; convert bd (r := 6) (by norm_num) (by norm_num) using 2; simp; ring
          · show |betaTwo _ _ 2 - betaTwo _ _ 2| ≤ _
            rw [E2, F2]; convert bd (r := 4) (by norm_num) (by norm_num) using 2; simp; ring
        have s3 := norm_sub_le_norm_sub_add_norm_sub (betaTwo (cut a.1) ![cap 0.096 a.2, 0, 0])
          (betaTwo (cut b.1) ![cap 0.096 a.2, 0, 0]) (betaTwo (cut b.1) ![cap 0.096 b.2, 0, 0])
        show ‖betaTwo (cut a.1) ![cap 0.096 a.2, 0, 0]
          - betaTwo (cut b.1) ![cap 0.096 b.2, 0, 0]‖ ≤ _
        linarith
      · have d (i) := abs_le.1 ((cut_inv_lipschitz a.1 b.1 i).trans hN1)
        have q := abs_le.1 hq
        show |topDrag (cut a.1) - 6 * cap 0.096 a.2 - (topDrag (cut b.1) - 6 * cap 0.096 b.2)| ≤ _
        unfold topDrag
        rw [abs_le]
        constructor <;> linarith [(d 0).1, (d 0).2, (d 1).1, (d 1).2, (d 2).1, (d 2).2, q.1, q.2])
    (fun _ => continuousOn_const)
    (fun _ _ x => by
      rw [show ((8 : NNReal) : ℝ) = 8 from rfl]
      refine (norm_prod_le_iff).2 ⟨?_, ?_⟩
      · obtain ⟨⟨a, a'⟩, ⟨b, b'⟩, ⟨d, d'⟩⟩ := betaTwo_cut_bounds x.1 (nn x.2) (sl x.2)
        refine (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun i => ?_
        rw [Real.norm_eq_abs, abs_le]
        fin_cases i <;> constructor <;> norm_num at * <;> linarith
      · obtain ⟨a, b⟩ := drag x.1
        have h3 := cap_pos 0.096 x.2
        have h4 := cap_le hc x.2
        show |topDrag (cut x.1) - 6 * cap 0.096 x.2| ≤ 8
        rw [abs_le]; norm_num at *; constructor <;> linarith)
    (c, -Real.log y0)
  set u : ℝ → Fin 3 → ℝ := fun t => (f t).1
  set l : ℝ → ℝ := fun t => (f t).2
  have hu0 : u 0 = c := by show (f 0).1 = c; rw [hf0]
  have hl0 : l 0 = -Real.log y0 := by show (f 0).2 = _; rw [hf0]
  have hdu (t) (ht : t ∈ Set.Icc 0 T) (i) : HasDerivWithinAt (fun x => u x i)
      (betaTwo (cut (u t)) ![cap 0.096 (l t), 0, 0] i) (Set.Icc 0 T) t :=
    (hasDerivWithinAt_pi.1 ((hasFDerivAt_fst (𝕜 := ℝ) (p := f t)).comp_hasDerivWithinAt t
      (hf t ht))) i
  have hdl (t) (ht : t ∈ Set.Icc 0 T) : HasDerivWithinAt l
      (topDrag (cut (u t)) - 6 * cap 0.096 (l t)) (Set.Icc 0 T) t :=
    (hasFDerivAt_snd (𝕜 := ℝ) (p := f t)).comp_hasDerivWithinAt t (hf t ht)
  have pert := cut_solution_perturbative (y := fun t => ![cap 0.096 (l t), 0, 0]) hdu
    (fun t _ => nn (l t)) (fun t _ => sl (l t)) (by rwa [hu0]) (by rwa [hu0]) (by rwa [hu0])
  have hrun : TwoLoopRun T u fun t => ![cap 0.096 (l t), 0, 0] :=
    ⟨fun t ht i => by have := hdu t ht i; rwa [cut_eq (pert t ht)] at this, pert,
      fun t _ => nn (l t), fun t _ => sl (l t)⟩
  have up := twoLoop_upper hrun
  have he0 : Real.exp (-l 0) = y0 := by rw [hl0, neg_neg, Real.exp_log hy0]
  have hlt := top_fence hσ hT (u := u) (y := fun t => Real.exp (-l t)) (b := fun _ => 0)
    (fun t ht => (hdl t ht).neg.exp)
    (fun t ht h => by rw [cap_eq hc h.le, cut_eq (pert t ht)]; simp only [Pi.neg_apply]; ring) pert
    (fun t ht => by have := (up t ht).1; rw [hu0] at this; linarith)
    (fun t ht => by have := (up t ht).2; rw [hu0] at this; linarith)
    (fun _ _ => by norm_num) (by rw [he0]; exact hy1)
  refine ⟨u, fun t => ![Real.exp (-l t), 0, 0], ⟨fun t ht i => ?_, fun t ht => ?_, pert,
    fun t ht i => ?_, fun t _ => by norm_num⟩, hu0, by simpa using he0⟩
  · have := hrun.solves t ht i
    rwa [cap_eq hc (hlt t ht).le] at this
  · refine ((hdl t ht).neg.exp).congr_deriv ?_
    rw [cap_eq hc (hlt t ht).le, cut_eq (pert t ht)]; simp
  · have := (Real.exp_pos (-l t)).le
    fin_cases i <;> simp [this]

/-- 示例质量谱下，对 1–100 TeV 的每个 M_S 与每个 tan β ≥ 3，模型的跑动部分都存在。 -/
theorem topModel_run_exists {S L tb : ℝ} (hS : S ∈ Set.Icc (1000 : ℝ) 1e5)
    (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (htb : 3 ≤ tb) {A s g : ℝ} (hin : MeasuredAtMZ A s g) :
    ∃ Y u y, TopSM A s g (topLength S) Y ∧ TopRun (runFrom S L) u y ∧
      u 0 = startAtScale A s g S (sampleSpectrum S) ∧
      y 0 0 = topAtScale tb (Y (topLength S)) := by
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨hσ, b0, ⟨b1, b1'⟩, ⟨b2, b2'⟩⟩ := startAtScale_bounds hin hm hG
  have hS0 : 0 < S := by have := hS.1; linarith
  obtain ⟨T1, T2⟩ := runFrom_bounds hS0 hL
  obtain ⟨t1, t2⟩ := topLength_bounds hS0
  obtain ⟨s0, s1⟩ := hσ
  have hτ0 : 0 ≤ topLength S := by norm_num at *; linarith
  have hτ : topLength S ≤ 1.0302 := by norm_num at *; linarith
  obtain ⟨Y, hY⟩ := topSM_exists hin hτ0 hτ
  have hYpos := hY.pos (topLength S) ⟨hτ0, le_rfl⟩
  have hok := topAtScale_ok hin hS s1 hY htb
  have hpos : 0 < topAtScale tb (Y (topLength S)) := by unfold topAtScale; positivity
  obtain ⟨u, y, hrun, hu, hy⟩ := topRun_exists (T := runFrom S L) (by norm_num at *; linarith)
    ⟨s0, s1⟩ T2 (by norm_num at *; linarith) (by norm_num at *; linarith) b1' b2 b2' hpos hok
  exact ⟨Y, u, y, hY, hrun, hu, hy⟩

/-- **第 10 节的模型在每个 M_S 与每个 tan β ≥ 3 处都存在**。 -/
theorem topModel_exists {S tb : ℝ} (hS : S ∈ Set.Icc (1000 : ℝ) 1e5) (htb : 3 ≤ tb) :
    ∃ H, TopModel S H tb := by
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨Y, u, y, hY, hrun, hu, hy⟩ := topModel_run_exists hS hL htb hin
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom S 2e16) 0)
    (u (runFrom S 2e16) 1) (u (runFrom S 2e16) 2) (L := 2e16) (by norm_num)
  exact ⟨H, ⟨_, _, _, a5, _, V, Sig, _, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy,
    by simpa [GauginoUnified, hu] using hG, hmatch⟩⟩

/-- **与实验相容的例子**：M_S = 100 TeV、tan β = 3、K = 1 时，
`scalar_mass_lower_bound_top` 的全部前提可以同时满足。 -/
theorem surviving_topModel_exists :
    ∃ H, TopModel 1e5 H 3 ∧ superKLimitKaon ≤ lifetimeKaon 1 3 1e5 H := by
  have hS : (1e5 : ℝ) ∈ Set.Icc (1000 : ℝ) 1e5 := by norm_num
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨Y, u, y, hY, hrun, hu, hy⟩ := topModel_run_exists hS hL le_rfl hin
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom 1e5 2e16) 0)
    (u (runFrom 1e5 2e16) 1) (u (runFrom 1e5 2e16) 2) (L := 2e16) (by norm_num)
  refine ⟨H, ⟨_, _, _, a5, _, V, Sig, _, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy,
    by simpa [GauginoUnified, hu] using hG, hmatch⟩, ?_⟩
  obtain ⟨hσ, -, ⟨-, b1⟩, ⟨-, b2⟩⟩ := startAtScale_bounds hin hm hG
  have hrun' := hrun.toTwoLoopRun hσ (runFrom_bounds (by norm_num) hL).2 (by rw [hu]; exact b1)
    (by rw [hu]; exact b2) (by rw [hy]; exact topAtScale_ok hin hS hσ.2 hY le_rfl)
  have hH2 := sample_triplet_ge hin hm hrun' hu hV hSig hH hmatch
  calc superKLimitKaon ≤ 1 * 4e35 * (3/5) ^ 4 * (1e5 / 1e5) ^ 2 * (2e16 / 1e16) ^ 2 := by
        unfold superKLimitKaon; norm_num
    _ ≤ lifetimeKaon 1 3 1e5 H := by
        have : sin2beta 3 = 3/5 := by norm_num [sin2beta]
        unfold lifetimeKaon; rw [this]; gcongr

/-! ## 11. 底夸克与 τ 的汤川耦合方程

第 10 节把 y_b + y_τ ≤ 1/250 当作假定。这里让三个汤川耦合 y = (y_t, y_b, y_τ) 都满足单圈方程，
系数由超势中的粒子内容算出（与 arXiv:hep-ph/9311340 式 (4.11)、(4.13)、(4.15) 一致）：

  y_t' = y_t (6 y_t + y_b - (16/3) α₃ - 3 α₂ - (13/15) α₁)
  y_b' = y_b (6 y_b + y_t + y_τ - (16/3) α₃ - 3 α₂ - (7/15) α₁)
  y_τ' = y_τ (4 y_τ + 3 y_b - 3 α₂ - (9/5) α₁)

初值由标准模型的三条单圈方程（arXiv:hep-ph/0207271 式 (3)–(5)）从 M_t 跑到 M_S，再用树图匹配：
y_t 乘以 1 / sin²β，y_b 与 y_τ 乘以 1 / cos²β = 1 + tan²β。

假定（assumed）：只保留第三代；汤川方程取单圈；忽略 M_S 处的阈值修正
（对底夸克，它随 tan β 增大，可能不小）；3 ≤ tan β ≤ 30。
上限 30 来自第 6 节 Σ y ≤ 1/10 的框架：tan β 更大时初值就接近或超过这个界。 -/

/-- 超势的三个汤川项 Q u H_u、Q d H_d、L e H_d，用 `chiral` 中的序号表示。 -/
def superpotential : Fin 3 → List ℕ := ![[0, 1, 5], [0, 2, 6], [3, 4, 6]]

/-- `chiral` 中的第 n 个多重态。 -/
def field (n : ℕ) : ℚ × ℚ × ℚ × ℚ := chiral.getD n (1, 1, 0, 0)

/-- 多重态的分量数（色 × 弱同位旋）。 -/
def fieldDim (n : ℕ) : ℚ := (field n).1 * (field n).2.1

/-- 汤川项的分量数：Q u H_u 与 Q d H_d 为 6，L e H_d 为 2。 -/
def termDim (f : Fin 3) : ℚ := ((superpotential f).map fieldDim).foldr max 0

/-- 汤川耦合的规范系数：2 Σ C_i(φ)，对汤川项中的三个场求和。 -/
def dMSSM (f i : Fin 3) : ℚ := 2 * ((superpotential f).map fun n => casimir (field n) i).sum

/-- 汤川耦合的相互系数：对两个汤川项共有的场 φ，求 (g 项分量数) / dim φ 之和。 -/
def nMSSM (f g : Fin 3) : ℚ :=
  (((superpotential f).filter (· ∈ superpotential g)).map fun n => termDim g / fieldDim n).sum

/-- 与文献中的规范系数一致。 -/
theorem dMSSM_eq : dMSSM = ![![13/15, 3, 16/3], ![7/15, 3, 16/3], ![9/5, 3, 0]] := by
  decide +kernel

/-- 与文献中的汤川系数一致。 -/
theorem nMSSM_eq : nMSSM = ![![6, 1, 0], ![1, 6, 1], ![0, 3, 4]] := by decide +kernel

/-- 标准模型的规范系数（arXiv:hep-ph/0207271 式 (3)–(5)）。 -/
def dSM : Fin 3 → Fin 3 → ℚ := ![![17/20, 9/4, 8], ![1/4, 9/4, 8], ![9/4, 9/4, 0]]

/-- 标准模型的汤川系数（同上，由 3/2 (F†F - H†H) + Y₂(S) 取第三代得到）。 -/
def nSM : Fin 3 → Fin 3 → ℚ := ![![9/2, 3/2, 1], ![3/2, 9/2, 1], ![3, 3, 5/2]]

/-- 汤川耦合的对数导数：y_f' = y_f (Σ_g N_fg y_g - Σ_i D_fi / u_i)。 -/
noncomputable def yukawaRate (N D : Fin 3 → Fin 3 → ℚ) (u y : Fin 3 → ℝ) (f : Fin 3) : ℝ :=
  ∑ g, (N f g : ℝ) * y g - ∑ i, (D f i : ℝ) * (1 / u i)

theorem rateMSSM_eq (u y : Fin 3 → ℝ) :
    yukawaRate nMSSM dMSSM u y 0 = 6 * y 0 + y 1 - topDrag u ∧
    yukawaRate nMSSM dMSSM u y 1 =
      6 * y 1 + y 0 + y 2 - (16/3 * (1 / u 2) + 3 * (1 / u 1) + 7/15 * (1 / u 0)) ∧
    yukawaRate nMSSM dMSSM u y 2 = 4 * y 2 + 3 * y 1 - (3 * (1 / u 1) + 9/5 * (1 / u 0)) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [yukawaRate, nMSSM_eq, dMSSM_eq, Fin.sum_univ_three, topDrag] <;> ring

theorem rateSM_eq (A s g t : ℝ) (y : Fin 3 → ℝ) :
    yukawaRate nSM dSM (smInverse A s g t) y 0 =
      9/2 * y 0 + 3/2 * y 1 + y 2 - smDrag A s g t ∧
    yukawaRate nSM dSM (smInverse A s g t) y 1 = 3/2 * y 0 + 9/2 * y 1 + y 2 -
      (8 * (1 / smInverse A s g t 2) + 9/4 * (1 / smInverse A s g t 1)
        + 1/4 * (1 / smInverse A s g t 0)) ∧
    yukawaRate nSM dSM (smInverse A s g t) y 2 = 3 * y 0 + 3 * y 1 + 5/2 * y 2 -
      (9/4 * (1 / smInverse A s g t 1) + 9/4 * (1 / smInverse A s g t 0)) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [yukawaRate, nSM, dSM, Fin.sum_univ_three, smDrag] <;> ring

/-- 规范耦合（双圈）与三个汤川耦合（单圈）的联立方程。汤川耦合不再有任何上限假定。 -/
structure YukawaRun (T : ℝ) (u y : ℝ → Fin 3 → ℝ) : Prop where
  gauge : ∀ t ∈ Set.Icc 0 T, ∀ i,
    HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (y t) i) (Set.Icc 0 T) t
  yukawa : ∀ t ∈ Set.Icc 0 T, ∀ f,
    HasDerivWithinAt (fun x => y x f) (y t f * yukawaRate nMSSM dMSSM (u t) (y t) f)
      (Set.Icc 0 T) t
  perturbative : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i
  yukawa_nonneg : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f

/-! ### 不变盒：汤川耦合始终留在 y_f < c_f 内 -/

/-- 首次到达引理的三分量形式。 -/
theorem lt_of_first_hit_vec {T : ℝ} {c : Fin 3 → ℝ} (hc : ∀ f, 0 < c f) {y : ℝ → Fin 3 → ℝ}
    (hy : ∀ f, ContinuousOn (fun t => y t f) (Set.Icc 0 T)) (h0 : ∀ f, y 0 f ≤ c f)
    (h : ∀ s ∈ Set.Icc 0 T, (∀ t ∈ Set.Icc 0 s, ∀ f, y t f ≤ c f) → ∀ f, y s f < c f) :
    ∀ t ∈ Set.Icc 0 T, ∀ f, y t f < c f := by
  have le (t : ℝ) : max (max (y t 0 / c 0) (y t 1 / c 1)) (y t 2 / c 2) ≤ 1 ↔
      ∀ f, y t f ≤ c f := by
    rw [max_le_iff, max_le_iff, div_le_one (hc 0), div_le_one (hc 1), div_le_one (hc 2)]
    exact ⟨fun ⟨⟨a, b⟩, d⟩ f => by fin_cases f <;> assumption, fun H => ⟨⟨H 0, H 1⟩, H 2⟩⟩
  have lt (t : ℝ) : max (max (y t 0 / c 0) (y t 1 / c 1)) (y t 2 / c 2) < 1 ↔
      ∀ f, y t f < c f := by
    rw [max_lt_iff, max_lt_iff, div_lt_one (hc 0), div_lt_one (hc 1), div_lt_one (hc 2)]
    exact ⟨fun ⟨⟨a, b⟩, d⟩ f => by fin_cases f <;> assumption, fun H => ⟨⟨H 0, H 1⟩, H 2⟩⟩
  have key := lt_of_first_hit (T := T) (c := 1)
    (f := fun t => max (max (y t 0 / c 0) (y t 1 / c 1)) (y t 2 / c 2))
    ((((hy 0).div_const _).sup ((hy 1).div_const _)).sup ((hy 2).div_const _)) ((le 0).2 h0)
    (fun s hs H => (lt s).2 (h s hs fun t ht => (le t).1 (H t ht)))
  exact fun t ht => (lt t).1 (key t ht)

/-- 只要求方程在盒内成立的联立方程；存在性证明中的截断方程也满足它。 -/
structure BoxRun (c : Fin 3 → ℝ) (T : ℝ) (u y : ℝ → Fin 3 → ℝ) : Prop where
  cont : ∀ f, ContinuousOn (fun t => y t f) (Set.Icc 0 T)
  gauge : ∀ t ∈ Set.Icc 0 T, (∀ f, y t f ≤ c f) → ∀ i,
    HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (y t) i) (Set.Icc 0 T) t
  yukawa : ∀ t ∈ Set.Icc 0 T, (∀ f, y t f ≤ c f) → ∀ f,
    HasDerivWithinAt (fun x => y x f) (y t f * yukawaRate nMSSM dMSSM (u t) (y t) f)
      (Set.Icc 0 T) t
  perturbative : ∀ t ∈ Set.Icc 0 T, ∀ i, 10 ≤ u t i
  yukawa_nonneg : ∀ t ∈ Set.Icc 0 T, ∀ f, 0 ≤ y t f

theorem YukawaRun.box {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (h : YukawaRun T u y) (c : Fin 3 → ℝ) :
    BoxRun c T u y :=
  ⟨fun f t ht => (h.yukawa t ht f).continuousWithinAt, fun t ht _ => h.gauge t ht,
    fun t ht _ => h.yukawa t ht, h.perturbative, h.yukawa_nonneg⟩

/-- y_t 的屏障 B 所需的不等式：在屏障上 1/y_t 的增长快于 B。 -/
def BarrierIneq (σ b : ℝ) (B B' : ℝ → ℝ) : Prop :=
  ∀ t, 0 ≤ t → t ≤ 4.95 - σ → ∀ v : Fin 3 → ℝ, (∀ i, 10 ≤ v i) →
    v 1 ≤ 30.8 + 19/6 * σ - 0.95 * t → v 2 ≤ 11.57 + 7 * σ + 3.04 * t →
    6 + (b - topDrag v) * B t + B' t < 0

/-- **不变盒定理**。 -/
theorem box_invariant {T σ : ℝ} {c : Fin 3 → ℝ} {u y : ℝ → Fin 3 → ℝ} {B B' : ℝ → ℝ}
    (h : BoxRun c T u y) (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (hT : T ≤ 4.95 - σ)
    (h1 : u 0 1 ≤ 30.8 + 19/6 * σ) (h2 : u 0 2 ≤ 11.57 + 7 * σ) (hc : ∀ f, 0 < c f)
    (hsum : c 0 + c 1 + c 2 ≤ 1/10) (hcb : 6 * c 1 + c 0 + c 2 ≤ 27/100)
    (hcτ : 4 * c 2 + 3 * c 1 ≤ 9/100)
    (hB : ∀ t, HasDerivAt B (B' t) t) (hB1 : ∀ t, 0 ≤ t → t ≤ 4.95 - σ → 1 < c 0 * B t)
    (hineq : BarrierIneq σ (c 1) B B')
    (h0 : y 0 0 * B 0 ≤ 1) (hyb : y 0 1 < c 1) (hyτ : y 0 2 < c 2) :
    ∀ t ∈ Set.Icc 0 T, ∀ f, y t f < c f := by
  intro t ht
  have hT0 : 0 ≤ T := ht.1.trans ht.2
  revert t
  obtain ⟨s0, s1⟩ := hσ
  have small {t} (ht : t ∈ Set.Icc 0 T) (hle : y t 0 * B t ≤ 1) : y t 0 < c 0 := by
    have hb := hB1 t ht.1 (ht.2.trans hT)
    have hBt : 0 < B t := (pos_iff_pos_of_mul_pos (by linarith)).1 (hc 0)
    exact lt_of_mul_lt_mul_right (hle.trans_lt hb) hBt.le
  refine lt_of_first_hit_vec hc h.cont (fun f => ?_) fun s hs H => ?_
  · fin_cases f
    · exact (small ⟨le_rfl, hT0⟩ h0).le
    · exact hyb.le
    · exact hyτ.le
  have sub : Set.Icc 0 s ⊆ Set.Icc 0 T := Set.Icc_subset_Icc_right hs.2
  have run : TwoLoopRun s u y :=
    ⟨fun t ht i => (h.gauge t (sub ht) (H t ht) i).mono sub, fun t ht => h.perturbative t (sub ht),
      fun t ht => h.yukawa_nonneg t (sub ht), fun t ht => by
        rw [Fin.sum_univ_three]; linarith [H t ht 0, H t ht 1, H t ht 2]⟩
  have up := twoLoop_upper run
  have dy (t) (ht : t ∈ Set.Icc 0 s) (f) := (h.yukawa t (sub ht) (H t ht) f).mono sub
  -- 规范项的下界
  have drag (t) (ht : t ∈ Set.Icc 0 s) :
      5 / 166 ≤ 1 / u t 1 ∧ 5 / 148 ≤ 1 / u t 2 ∧ 0 ≤ 1 / u t 0 := by
    have p := h.perturbative t (sub ht)
    have t0 := ht.1
    have t1 := ht.2.trans (hs.2.trans hT)
    refine ⟨(le_div_iff₀ (by linarith [p 1])).2 ?_, (le_div_iff₀ (by linarith [p 2])).2 ?_,
      one_div_nonneg.2 (by linarith [p 0])⟩
    · have := (up t ht).1; norm_num at *; linarith
    · have := (up t ht).2; norm_num at *; linarith
  -- y_b 与 y_τ 单调不增
  have dec (f) (hr : ∀ t ∈ Set.Icc 0 s, yukawaRate nMSSM dMSSM (u t) (y t) f ≤ 0) :
      y s f ≤ y 0 f := by
    have := growth_le (p := 0) (q := 0) (fun t ht => dy t ht f)
      (fun t ht => by
        have := mul_nonpos_of_nonneg_of_nonpos (h.yukawa_nonneg t (sub ht) f) (hr t ht)
        linarith) s ⟨hs.1, le_rfl⟩
    linarith
  intro f
  fin_cases f
  · show y s 0 < c 0
    refine small hs (fence_mul (fun t ht => dy t ht 0) hB h0 (fun t ht he => ?_) s ⟨hs.1, le_rfl⟩)
    have t1 := ht.2.trans (hs.2.trans hT)
    have hBt : 0 < B t := (pos_iff_pos_of_mul_pos (by linarith [hB1 t ht.1 t1])).1 (hc 0)
    have hy0 : 0 < y t 0 := (pos_iff_pos_of_mul_pos (by rw [he]; norm_num)).2 hBt
    have hi := hineq t ht.1 t1 (u t) (h.perturbative t (sub ht))
      (by linarith [(up t ht).1]) (by linarith [(up t ht).2])
    have hb := mul_le_mul_of_nonneg_right (H t ht 1) hBt.le
    rw [(rateMSSM_eq (u t) (y t)).1]
    have e : y t 0 * (6 * y t 0 + y t 1 - topDrag (u t)) * B t + y t 0 * B' t =
        y t 0 * (6 * (y t 0 * B t) + (y t 1 * B t - topDrag (u t) * B t) + B' t) := by ring
    rw [e, he]
    exact mul_neg_of_pos_of_neg hy0 (by linarith)
  · show y s 1 < c 1
    refine (dec 1 fun t ht => ?_).trans_lt hyb
    obtain ⟨a, b, d⟩ := drag t ht
    rw [(rateMSSM_eq (u t) (y t)).2.1]
    linarith [H t ht 0, H t ht 1, H t ht 2]
  · show y s 2 < c 2
    refine (dec 2 fun t ht => ?_).trans_lt hyτ
    obtain ⟨a, b, d⟩ := drag t ht
    rw [(rateMSSM_eq (u t) (y t)).2.2]
    linarith [H t ht 1, H t ht 2]

/-- 大 tan β 时 1/y_t 的下界函数，由数值搜索得到，正确性由下面两条引理证明。 -/
noncomputable def wideBarrier (σ t : ℝ) : ℝ :=
  16 + 4 * σ + 1.8 * t - 0.4 * t ^ 2 - 1.5 * σ * t

theorem wideBarrier_ge {σ t : ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (ht : 0 ≤ t)
    (hT : t ≤ 4.95 - σ) : 14 ≤ wideBarrier σ t := by
  obtain ⟨s0, s1⟩ := hσ
  have hr : 0 ≤ 4.95 - σ - t := by linarith
  have := mul_nonneg ht hr
  have := mul_nonneg hr s0
  have := mul_nonneg hr hr
  have := mul_nonneg s0 s0
  have := sq_nonneg (0.75 - σ)
  unfold wideBarrier
  linarith

theorem wideBarrier_deriv (σ t : ℝ) :
    HasDerivAt (wideBarrier σ) (1.8 - 0.8 * t - 1.5 * σ) t := by
  have h1 := (hasDerivAt_id t).const_mul (1.8 - 1.5 * σ)
  have h2 := ((hasDerivAt_id t).pow 2).const_mul (-0.4 : ℝ)
  have h := (h1.add h2).const_add (16 + 4 * σ)
  refine (h.congr_deriv ?_).congr_of_eventuallyEq (Filter.Eventually.of_forall fun x => ?_)
  · simp; ring
  · simp [wideBarrier]; ring

theorem wideBarrier_ineq {σ : ℝ} (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) :
    BarrierIneq σ 0.0172 (wideBarrier σ) (fun t => 1.8 - 0.8 * t - 1.5 * σ) := by
  intro t ht hT u hu h1 h2
  have hz := wideBarrier_ge hσ ht hT
  obtain ⟨s0, s1⟩ := hσ
  have hr : 0 ≤ 4.95 - σ - t := by linarith
  have hk : 0 ≤ 0.75 - σ := by linarith
  have a0 : 0 ≤ 1 / u 0 := one_div_nonneg.2 (by linarith [hu 0])
  have a1 := tangent (m := 30) (by linarith [hu 1]) (by norm_num) h1
  have hU : 0 < 11.57 + 7 * σ + 3.04 * t := by positivity
  have a2 : 1 / (11.57 + 7 * σ + 3.04 * t) ≤ 1 / u 2 :=
    one_div_le_one_div_of_le (by linarith [hu 2]) h2
  have hc : 16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
      (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 0.0172) ≤ topDrag u - 0.0172 := by
    unfold topDrag; linarith
  have key : (6 + (1.8 - 0.8 * t - 1.5 * σ)) * (11.57 + 7 * σ + 3.04 * t) <
      (16/3 + (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 0.0172)
        * (11.57 + 7 * σ + 3.04 * t)) * wideBarrier σ t := by
    have p1 := mul_nonneg ht ht
    have p2 := mul_nonneg ht hr
    have p3 := mul_nonneg ht s0
    have p4 := mul_nonneg s0 s0
    have p5 := mul_nonneg p1 hr
    have p6 := mul_nonneg p1 hk
    have p7 := mul_nonneg p2 s0
    have p8 := mul_nonneg ht p4
    have p9 := mul_nonneg p1 p2
    have p10 := mul_nonneg (mul_nonneg p1 ht) hk
    have p11 := mul_nonneg p1 (mul_nonneg hk hk)
    have p12 := mul_nonneg p3 (mul_nonneg hk hk)
    have p13 := mul_nonneg (mul_nonneg hr s0) p4
    have p14 := mul_nonneg (mul_nonneg p4 s0) hk
    have p15 := mul_nonneg (mul_nonneg hk hk) (mul_nonneg hk hk)
    unfold wideBarrier
    linarith
  have h3 : 6 + (1.8 - 0.8 * t - 1.5 * σ) < (16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
      (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 0.0172)) * wideBarrier σ t := by
    have e : (16/3 * (1 / (11.57 + 7 * σ + 3.04 * t)) +
        (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 0.0172)) * wideBarrier σ t =
        (16/3 + (3 * (2 / 30 - (30.8 + 19/6 * σ - 0.95 * t) / 900) - 0.0172)
          * (11.57 + 7 * σ + 3.04 * t)) * wideBarrier σ t / (11.57 + 7 * σ + 3.04 * t) := by
      field_simp
    rw [e, lt_div_iff₀ hU]; exact key
  have h4 := mul_le_mul_of_nonneg_right hc (show 0 ≤ wideBarrier σ t by linarith)
  show 6 + (0.0172 - topDrag u) * wideBarrier σ t + (1.8 - 0.8 * t - 1.5 * σ) < 0
  linarith

/-- 安全初值：小 tan β（用第 10 节的屏障）或大 tan β（用 `wideBarrier`）。 -/
def SafeStart (σ : ℝ) (z : Fin 3 → ℝ) : Prop :=
  (z 0 * (14 + 3.6 * σ) ≤ 1 ∧ z 1 < 0.0024 ∧ z 2 < 0.0013) ∨
    (z 0 * (16 + 4 * σ) ≤ 1 ∧ z 1 < 0.0172 ∧ z 2 < 0.0088)

/-- 安全初值对应一个不变盒，盒内 Σ y ≤ 1/10。 -/
theorem SafeStart.box {σ : ℝ} {z : Fin 3 → ℝ} (hz : SafeStart σ z)
    (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) :
    ∃ c : Fin 3 → ℝ, (∀ f, 0 < c f ∧ c f ≤ 1) ∧ c 0 + c 1 + c 2 ≤ 1/10 ∧
      ∀ (T : ℝ) (u y : ℝ → Fin 3 → ℝ), BoxRun c T u y → T ≤ 4.95 - σ →
        u 0 1 ≤ 30.8 + 19/6 * σ → u 0 2 ≤ 11.57 + 7 * σ → y 0 = z →
        ∀ t ∈ Set.Icc 0 T, ∀ f, y t f < c f := by
  rcases hz with ⟨a, b, d⟩ | ⟨a, b, d⟩
  · refine ⟨![0.096, 0.0024, 0.0013], fun f => by fin_cases f <;> norm_num, by norm_num [Matrix.cons_val_two],
      fun T u y h hT h1 h2 hy => ?_⟩
    refine box_invariant h hσ hT h1 h2 (fun f => by fin_cases f <;> norm_num)
      (by norm_num [Matrix.cons_val_two]) (by norm_num [Matrix.cons_val_two])
      (by norm_num [Matrix.cons_val_two]) (topBarrier_deriv σ) (fun t t0 t1 => ?_)
      (fun t t0 t1 v hv h1 h2 => topBarrier_ineq hσ t0 t1 hv h1 h2 (by norm_num))
      (by rw [hy]; simpa [topBarrier] using a) (by rw [hy]; simpa using b) (by rw [hy]; simpa using d)
    have := topBarrier_ge hσ t0 t1
    show 1 < 0.096 * topBarrier σ t
    norm_num at *; linarith
  · refine ⟨![0.072, 0.0172, 0.0088], fun f => by fin_cases f <;> norm_num, by norm_num [Matrix.cons_val_two],
      fun T u y h hT h1 h2 hy => ?_⟩
    refine box_invariant h hσ hT h1 h2 (fun f => by fin_cases f <;> norm_num)
      (by norm_num [Matrix.cons_val_two]) (by norm_num [Matrix.cons_val_two])
      (by norm_num [Matrix.cons_val_two]) (wideBarrier_deriv σ) (fun t t0 t1 => ?_)
      (wideBarrier_ineq hσ)
      (by rw [hy]; simpa [wideBarrier] using a) (by rw [hy]; simpa using b) (by rw [hy]; simpa using d)
    have := wideBarrier_ge hσ t0 t1
    show 1 < 0.072 * wideBarrier σ t
    norm_num at *; linarith

/-- **由方程推出全部汤川耦合的界**：初值安全时，联立方程的每个解都满足 `TwoLoopRun`。 -/
theorem YukawaRun.toTwoLoopRun {T σ : ℝ} {u y : ℝ → Fin 3 → ℝ} (h : YukawaRun T u y)
    (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75) (hT : T ≤ 4.95 - σ) (h1 : u 0 1 ≤ 30.8 + 19/6 * σ)
    (h2 : u 0 2 ≤ 11.57 + 7 * σ) (h0 : SafeStart σ (y 0)) : TwoLoopRun T u y := by
  obtain ⟨c, -, hsum, hbox⟩ := h0.box hσ
  have hy := hbox T u y (h.box c) hT h1 h2 rfl
  refine ⟨h.gauge, h.perturbative, h.yukawa_nonneg, fun t ht => ?_⟩
  rw [Fin.sum_univ_three]; linarith [hy t ht 0, hy t ht 1, hy t ht 2]

/-- **朗道极点**：y_t(0) ≥ 0.115 时，不论 y_b 与 y_τ 多大，联立方程在长度 T ≥ 4 的区间上没有解。 -/
theorem yukawa_landau_pole {T : ℝ} {u y : ℝ → Fin 3 → ℝ} (hT : 4 ≤ T) (h : YukawaRun T u y)
    (h0 : 54.1 ≤ u 0 0) (h1 : 30 ≤ u 0 1) (h2 : 10 ≤ u 0 2) (hy : 0.115 ≤ y 0 0) : False :=
  landau_core hT h.gauge
    (fun t ht => by have := h.yukawa t ht 0; rwa [(rateMSSM_eq (u t) (y t)).1] at this)
    h.perturbative h.yukawa_nonneg h0 h1 h2 hy

/-! ### 初值：标准模型的三条汤川方程 -/

/-- 标准模型单圈汤川耦合，从 M_t 跑动长度 τ；Y_f = m_f / v，v = 174 GeV。初值上限：
* 顶夸克 Y_t ≤ 0.941：同 `TopSM`；
* 底夸克 m_b ≤ 2.84 GeV：arXiv:0712.1419 表 II 的 m_b(m_t) = 2.75 ± 0.09 GeV
  （取在 m_t(m_t) ≈ 163 GeV 处；m_b 随能标下降，用在 M_t 处更宽松）；
* τ：m_τ ≤ 1.76 GeV：同文表 III 的 m_τ(m_t) = 1.742 GeV，余量为 assumed。 -/
structure YukawaSM (A s g τ : ℝ) (Y : ℝ → Fin 3 → ℝ) : Prop where
  pos : ∀ t ∈ Set.Icc 0 τ, ∀ f, 0 < Y t f
  init_top : Y 0 0 ≤ 0.941 ^ 2 / (4 * Real.pi)
  init_bottom : Y 0 1 ≤ (2.84 / 174) ^ 2 / (4 * Real.pi)
  init_tau : Y 0 2 ≤ (1.76 / 174) ^ 2 / (4 * Real.pi)
  solves : ∀ t ∈ Set.Icc 0 τ, ∀ f,
    HasDerivWithinAt (fun x => Y x f)
      (Y t f * yukawaRate nSM dSM (smInverse A s g t) (Y t) f) (Set.Icc 0 τ) t

/-- 标准模型跑动的不变盒。 -/
noncomputable def smBox : Fin 3 → ℝ := ![0.071, 2.2e-5, 1e-5]

theorem smBox_pos (f : Fin 3) : 0 < smBox f := by fin_cases f <;> norm_num [smBox]

theorem bottomInit_le {x : ℝ} (h : x ≤ (2.84 / 174) ^ 2 / (4 * Real.pi)) : x ≤ 2.121e-5 := by
  have p1 := Real.pi_gt_d4
  refine h.trans ?_
  rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith

theorem tauInit_le {x : ℝ} (h : x ≤ (1.76 / 174) ^ 2 / (4 * Real.pi)) : x ≤ 8.15e-6 := by
  have p1 := Real.pi_gt_d4
  refine h.trans ?_
  rw [div_le_iff₀ (by positivity)]; norm_num at *; linarith

/-- 盒内 y_b 与 y_τ 的对数导数的上界。 -/
theorem rateSM_le {A s g t : ℝ} (hin : MeasuredAtMZ A s g) (ht : 0 ≤ t) (hT : t ≤ 1.0302)
    {z : Fin 3 → ℝ} (hz : ∀ f, z f ≤ smBox f) :
    yukawaRate nSM dSM (smInverse A s g t) z 1 ≤ -0.44 ∧
      yukawaRate nSM dSM (smInverse A s g t) z 2 ≤ 0.146 := by
  obtain ⟨a0, ⟨a1, b1⟩, ⟨a2, b2⟩⟩ := smInverse_bounds hin ht hT
  have z0 : z 0 ≤ 0.071 := hz 0
  have z1 : z 1 ≤ 2.2e-5 := hz 1
  have z2 : z 2 ≤ 1e-5 := hz 2
  have h0 : 0 ≤ 1 / smInverse A s g t 0 := one_div_nonneg.2 (by linarith)
  have h1 : 1 / 33.3 ≤ 1 / smInverse A s g t 1 := one_div_le_one_div_of_le (by linarith) b1
  have h2 : 1 / 16.56 ≤ 1 / smInverse A s g t 2 :=
    one_div_le_one_div_of_le (by linarith) (by norm_num at *; linarith)
  obtain ⟨-, E1, E2⟩ := rateSM_eq A s g t z
  rw [E1, E2]
  constructor <;> linarith

/-- 导数不超过 k y 的函数增长不快于 exp(k t)。 -/
theorem exp_growth_le {T k : ℝ} {f f' : ℝ → ℝ}
    (hf : ∀ t ∈ Set.Icc 0 T, HasDerivWithinAt f (f' t) (Set.Icc 0 T) t)
    (hb : ∀ t ∈ Set.Icc 0 T, f' t ≤ k * f t) :
    ∀ t ∈ Set.Icc 0 T, f t ≤ f 0 * Real.exp (k * t) := by
  intro t ht
  have hE (x : ℝ) : HasDerivAt (fun x => Real.exp (-(k * x))) (Real.exp (-(k * x)) * -k) x := by
    simpa using ((hasDerivAt_id x).const_mul k).neg.exp
  have h := growth_le (p := 0) (q := 0) (fun x hx => (hf x hx).mul (hE x).hasDerivWithinAt)
    (fun x hx => by
      have := mul_le_mul_of_nonneg_right (hb x hx) (Real.exp_pos (-(k * x))).le
      linarith) t ht
  have h' : f t * Real.exp (-(k * t)) ≤ f 0 := by simpa using h
  have := mul_le_mul_of_nonneg_right h' (Real.exp_pos (k * t)).le
  rwa [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one] at this

/-- 只要求方程在盒内成立的标准模型方程；存在性证明中的截断方程也满足它。 -/
structure BoxSM (A s g τ : ℝ) (Y : ℝ → Fin 3 → ℝ) : Prop where
  nonneg : ∀ t ∈ Set.Icc 0 τ, ∀ f, 0 ≤ Y t f
  cont : ∀ f, ContinuousOn (fun t => Y t f) (Set.Icc 0 τ)
  init_top : Y 0 0 ≤ 0.941 ^ 2 / (4 * Real.pi)
  init_bottom : Y 0 1 ≤ (2.84 / 174) ^ 2 / (4 * Real.pi)
  init_tau : Y 0 2 ≤ (1.76 / 174) ^ 2 / (4 * Real.pi)
  solves : ∀ t ∈ Set.Icc 0 τ, (∀ f, Y t f ≤ smBox f) → ∀ f,
    HasDerivWithinAt (fun x => Y x f)
      (Y t f * yukawaRate nSM dSM (smInverse A s g t) (Y t) f) (Set.Icc 0 τ) t

theorem YukawaSM.box {A s g τ : ℝ} {Y : ℝ → Fin 3 → ℝ} (h : YukawaSM A s g τ Y) :
    BoxSM A s g τ Y :=
  ⟨fun t ht f => (h.pos t ht f).le, fun f t ht => (h.solves t ht f).continuousWithinAt,
    h.init_top, h.init_bottom, h.init_tau, fun t ht _ => h.solves t ht⟩

/-- 标准模型的汤川耦合始终在盒内，并且 y_t、y_b 衰减，y_τ 至多缓慢增长。 -/
theorem BoxSM.bounds {A s g τ : ℝ} {Y : ℝ → Fin 3 → ℝ} (h : BoxSM A s g τ Y)
    (hin : MeasuredAtMZ A s g) (hτ : τ ≤ 1.0302) :
    ∀ t ∈ Set.Icc 0 τ, (∀ f, Y t f < smBox f) ∧
      Y t 0 ≤ 0.0705 * Real.exp (-(0.56 * t - 0.2 * t ^ 2)) ∧
      Y t 1 ≤ 2.121e-5 * Real.exp (-0.44 * t) ∧ Y t 2 ≤ 8.15e-6 + 1.5e-6 * t := by
  have i0 := topInit_le h.init_top
  have i1 := bottomInit_le h.init_bottom
  have i2 := tauInit_le h.init_tau
  -- 盒内的界
  have step (s') (hs : s' ∈ Set.Icc 0 τ) (H : ∀ t ∈ Set.Icc 0 s', ∀ f, Y t f ≤ smBox f) :
      Y s' 0 ≤ 0.0705 * Real.exp (-(0.56 * s' - 0.2 * s' ^ 2)) ∧
      Y s' 1 ≤ 2.121e-5 * Real.exp (-0.44 * s') ∧ Y s' 2 ≤ 8.15e-6 + 1.5e-6 * s' := by
    have sub : Set.Icc 0 s' ⊆ Set.Icc 0 τ := Set.Icc_subset_Icc_right hs.2
    have dy (t) (ht : t ∈ Set.Icc 0 s') (f) := (h.solves t (sub ht) (H t ht) f).mono sub
    have rt (t) (ht : t ∈ Set.Icc 0 s') :=
      rateSM_le hin ht.1 ((ht.2.trans hs.2).trans hτ) (H t ht)
    refine ⟨?_, ?_, ?_⟩
    · refine topSM_fence hin (hs.2.trans hτ) (fun t ht => dy t ht 0) (fun t ht _ => ?_) i0 s'
        ⟨hs.1, le_rfl⟩
      refine mul_le_mul_of_nonneg_left ?_ (h.nonneg t (sub ht) 0)
      have b1 : Y t 1 ≤ 2.2e-5 := H t ht 1
      have b2 : Y t 2 ≤ 1e-5 := H t ht 2
      rw [(rateSM_eq A s g t (Y t)).1]
      norm_num at *; linarith
    · have := exp_growth_le (k := -0.44) (fun t ht => dy t ht 1) (fun t ht => by
        have := mul_le_mul_of_nonneg_left (rt t ht).1 (h.nonneg t (sub ht) 1)
        linarith) s' ⟨hs.1, le_rfl⟩
      exact this.trans (mul_le_mul_of_nonneg_right i1 (Real.exp_pos _).le)
    · have := growth_le (p := 1.5e-6) (q := 0) (fun t ht => dy t ht 2) (fun t ht => by
        have n2 := h.nonneg t (sub ht) 2
        have b2 : Y t 2 ≤ 1e-5 := H t ht 2
        have := mul_le_mul_of_nonneg_left (rt t ht).2 n2
        norm_num at *; linarith) s' ⟨hs.1, le_rfl⟩
      linarith
  have box : ∀ t ∈ Set.Icc 0 τ, ∀ f, Y t f < smBox f := by
    intro t ht
    have hτ0 : 0 ≤ τ := ht.1.trans ht.2
    refine lt_of_first_hit_vec smBox_pos h.cont (fun f => ?_) (fun s' hs H f => ?_) t ht
    · fin_cases f
      · show Y 0 0 ≤ 0.071; linarith
      · show Y 0 1 ≤ 2.2e-5; linarith
      · show Y 0 2 ≤ 1e-5; linarith
    · obtain ⟨b0, b1, b2⟩ := step s' hs H
      have h3 := hs.2.trans hτ
      have e0 : Real.exp (-(0.56 * s' - 0.2 * s' ^ 2)) ≤ 1 := by
        rw [Real.exp_le_one_iff]
        have := mul_nonneg hs.1 (show 0 ≤ 0.56 - 0.2 * s' by norm_num at h3 ⊢; linarith)
        linarith
      have e1 : Real.exp (-0.44 * s') ≤ 1 := by
        rw [Real.exp_le_one_iff]; linarith [hs.1]
      fin_cases f
      · show Y s' 0 < 0.071; linarith
      · show Y s' 1 < 2.2e-5; linarith
      · show Y s' 2 < 1e-5; linarith
  exact fun t ht => ⟨box t ht, step t ht fun x hx f =>
    (box x ⟨hx.1, hx.2.trans ht.2⟩ f).le⟩

/-- 树图匹配：y_t 除以 sin²β，y_b 与 y_τ 除以 cos²β。 -/
noncomputable def yukawaAtScale (tb : ℝ) (Y : Fin 3 → ℝ) : Fin 3 → ℝ :=
  ![topAtScale tb (Y 0), Y 1 * (1 + tb ^ 2), Y 2 * (1 + tb ^ 2)]

/-- **3 ≤ tan β ≤ 30 时初值是安全的**，由 M_t 附近的质量测量值推出。 -/
theorem yukawaAtScale_safe {A s g S tb : ℝ} {Y : ℝ → Fin 3 → ℝ} (hin : MeasuredAtMZ A s g)
    (hS : S ∈ Set.Icc (1000 : ℝ) 1e5) (hσ : 1 / (2 * Real.pi) * Real.log (S / 1000) ≤ 0.75)
    (hY : YukawaSM A s g (topLength S) Y) (htb : tb ∈ Set.Icc (3 : ℝ) 30) :
    SafeStart (1 / (2 * Real.pi) * Real.log (S / 1000))
      (yukawaAtScale tb (Y (topLength S))) := by
  have hS0 : 0 < S := by have := hS.1; linarith
  have hσ0 : 0 ≤ 1 / (2 * Real.pi) * Real.log (S / 1000) :=
    mul_nonneg (by positivity) (Real.log_nonneg (by have := hS.1; linarith))
  obtain ⟨T1, T2⟩ := topLength_bounds hS0
  obtain ⟨t3, t30⟩ := htb
  set σ := 1 / (2 * Real.pi) * Real.log (S / 1000)
  set τ := topLength S
  have hτ : τ ≤ 1.0302 := by norm_num at *; linarith
  have hτ1 : 0.2785 ≤ τ := by linarith
  have hτ0 : 0 ≤ τ := by norm_num at *; linarith
  obtain ⟨-, b0, b1, b2⟩ := hY.box.bounds hin hτ τ ⟨hτ0, le_rfl⟩
  have p1 := (hY.pos τ ⟨hτ0, le_rfl⟩ 1).le
  have p2 := (hY.pos τ ⟨hτ0, le_rfl⟩ 2).le
  have m1 := mul_nonneg (sub_nonneg.2 T1) (sub_nonneg.2 hτ)
  have m2 := mul_nonneg hσ0 (sub_nonneg.2 hσ)
  have hR0 : 0 ≤ (1 + tb ^ 2) / tb ^ 2 := by positivity
  -- y_b 在 M_S 处的上界
  have hb : Y τ 1 ≤ 1.9e-5 := by
    have h1 := Real.add_one_le_exp (0.44 * τ)
    have hpos := Real.exp_pos (-0.44 * τ)
    have h2 : Real.exp (-0.44 * τ) * Real.exp (0.44 * τ) = 1 := by
      rw [← Real.exp_add]; ring_nf; simp
    have h3 : Real.exp (-0.44 * τ) * 1.1225 ≤ 1 := by
      rw [← h2]; exact mul_le_mul_of_nonneg_left (by norm_num at *; linarith) hpos.le
    norm_num at *; linarith
  have ht : Y τ 2 ≤ 9.7e-6 := by norm_num at *; linarith
  have bd {r : ℝ} (hr : 1 + tb ^ 2 ≤ r) :
      Y τ 1 * (1 + tb ^ 2) ≤ 1.9e-5 * r ∧ Y τ 2 * (1 + tb ^ 2) ≤ 9.7e-6 * r :=
    ⟨mul_le_mul hb hr (by positivity) (by norm_num), mul_le_mul ht hr (by positivity) (by norm_num)⟩
  by_cases hc : tb ≤ 11
  · left
    obtain ⟨c1, c2⟩ := bd (r := 122) (by nlinarith)
    refine ⟨?_, ?_, ?_⟩
    · have hR : (1 + tb ^ 2) / tb ^ 2 ≤ 10/9 := by
        rw [div_le_iff₀ (by positivity)]; nlinarith
      have hlin : 0 ≤ 14 + 3.6 * σ := by positivity
      refine topScale_le b0 hR0 hlin (le_trans (b := 0.0705 * (10/9) * (14 + 3.6 * σ)) ?_ ?_)
      · gcongr
      · norm_num at *; nlinarith
    · show Y τ 1 * (1 + tb ^ 2) < 0.0024; linarith
    · show Y τ 2 * (1 + tb ^ 2) < 0.0013; linarith
  · right
    have hc' := not_le.1 hc
    obtain ⟨c1, c2⟩ := bd (r := 901) (by nlinarith)
    refine ⟨?_, ?_, ?_⟩
    · have hR : (1 + tb ^ 2) / tb ^ 2 ≤ 122/121 := by
        rw [div_le_iff₀ (by positivity)]; nlinarith
      have hlin : 0 ≤ 16 + 4 * σ := by positivity
      refine topScale_le b0 hR0 hlin (le_trans (b := 0.0705 * (122/121) * (16 + 4 * σ)) ?_ ?_)
      · gcongr
      · norm_num at *; nlinarith
    · show Y τ 1 * (1 + tb ^ 2) < 0.0172; linarith
    · show Y τ 2 * (1 + tb ^ 2) < 0.0088; linarith

/-- 第 8 节的模型，三个汤川耦合都由方程决定，不再假定任何上限。 -/
structure YukawaModel (S H tb : ℝ) : Prop where
  exists_run : ∃ (A s g a5 L V Sig : ℝ) (m : Fin 4 → ℝ) (Y u y : ℝ → Fin 3 → ℝ),
    MeasuredAtMZ A s g ∧ L ∈ Set.Icc (1e16 : ℝ) 3e16 ∧ 0 < V ∧ 0 < Sig ∧ 0 < H ∧
    HeavyScalars S m ∧ YukawaSM A s g (topLength S) Y ∧ YukawaRun (runFrom S L) u y ∧
    u 0 = startAtScale A s g S m ∧ y 0 = yukawaAtScale tb (Y (topLength S)) ∧
    GauginoUnified m u ∧
    Matching 3 a5 (u (runFrom S L) 0) (u (runFrom S L) 1) (u (runFrom S L) 2) L L L V Sig H

/-- **3 ≤ tan β ≤ 30 时，第 6–9 节对汤川耦合的假定全部由方程推出**，所以第 8 节的结论适用。 -/
theorem YukawaModel.unified {S H tb : ℝ} (h : YukawaModel S H tb)
    (htb : tb ∈ Set.Icc (3 : ℝ) 30) : UnifiedModel S H := by
  obtain ⟨A, s, g, a5, L, V, Sig, m, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy, hG,
    hmatch⟩ := h.exists_run
  have hG' : GauginoUnified m fun _ => startAtScale A s g S m := by
    simpa [GauginoUnified, hu] using hG
  obtain ⟨hσ, -, ⟨-, b1⟩, ⟨-, b2⟩⟩ := startAtScale_bounds hin hm hG'
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hrun' := hrun.toTwoLoopRun hσ (runFrom_bounds hS0 hL).2 (by rw [hu]; exact b1)
    (by rw [hu]; exact b2) (by rw [hy]; exact yukawaAtScale_safe hin hm.scale hσ.2 hY htb)
  exact ⟨A, s, g, a5, L, V, Sig, m, u, y, hin, hL, hV, hSig, hH, hm, hrun',
    fun i => by rw [hu], hG, hmatch⟩

/-- **标量超粒子质量的下限，汤川耦合完全由方程决定**（K ≤ 1，3 ≤ tan β ≤ 30）：
M_S > 4 TeV；tan β ≥ 5、10、20 时分别为 6、11、21 TeV。 -/
theorem scalar_mass_lower_bound_yukawa {S H K tb : ℝ} (hM : YukawaModel S H tb)
    (htb : tb ∈ Set.Icc (3 : ℝ) 30) (hK : K ∈ Set.Icc (0 : ℝ) 1)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) :
    4000 < S ∧ (5 ≤ tb → 6000 < S) ∧ (10 ≤ tb → 11000 < S) ∧ (20 ≤ tb → 21000 < S) := by
  have hU := hM.unified htb
  obtain ⟨h4, h5, h10⟩ := scalar_mass_lower_bound_tan3 hU htb.1 hK h
  refine ⟨h4, h5, h10, fun h20 => ?_⟩
  have hs : sin2beta tb ≤ 1/10 := by
    rw [sin2beta, div_le_iff₀ (by positivity)]; nlinarith
  have hs0 := sin2beta_nonneg (by linarith : 0 ≤ tb)
  have hc : K * sin2beta tb ^ 4 ≤ (1/10) ^ 4 := by
    calc K * sin2beta tb ^ 4 ≤ 1 * (1/10) ^ 4 := by gcongr; exact hK.2
      _ = _ := one_mul _
  have := scalar_mass_gt (a := 21) hU hK.1 h (by norm_num) (by norm_num) hc (by norm_num)
  linarith

/-- **物理初值下的朗道极点**：y_t(M_S) ≥ 0.115 时，不论 y_b 与 y_τ 多大，
联立方程都没有能延伸到统一能标的解。 -/
theorem yukawa_landau_pole_physical {A s g S L : ℝ} {m : Fin 4 → ℝ} {u y : ℝ → Fin 3 → ℝ}
    (hin : MeasuredAtMZ A s g) (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (hm : HeavyScalars S m)
    (hG : GauginoUnified m u) (hu : u 0 = startAtScale A s g S m) (hy : 0.115 ≤ y 0 0) :
    ¬ YukawaRun (runFrom S L) u y := by
  intro h
  have hG' : GauginoUnified m fun _ => startAtScale A s g S m := by
    simpa [GauginoUnified, hu] using hG
  obtain ⟨⟨-, hσ⟩, b0, ⟨b1, -⟩, ⟨b2, -⟩⟩ := startAtScale_bounds hin hm hG'
  have hS0 : 0 < S := by have := hm.scale.1; linarith
  have hT := (runFrom_bounds hS0 hL).1
  refine yukawa_landau_pole ?_ h ?_ (by rw [hu]; exact b1) (by rw [hu]; exact b2) hy
  · norm_num at *; linarith
  · rw [hu]; norm_num at *; linarith

/-! ### 联立方程解的存在性 -/

/-- 逐分量截断的 exp(-ℓ)。 -/
noncomputable def capV (c l : Fin 3 → ℝ) (f : Fin 3) : ℝ := cap (c f) (l f)

theorem capV_lipschitz {c : Fin 3 → ℝ} (hc : ∀ f, 0 < c f ∧ c f ≤ 1) (a b : Fin 3 → ℝ)
    (f : Fin 3) : |capV c a f - capV c b f| ≤ ‖a - b‖ :=
  (cap_lipschitz (hc f).1 (hc f).2 _ _).trans (norm_le_pi_norm (a - b) f)

theorem capV_eq {c l : Fin 3 → ℝ} (hc : ∀ f, 0 < c f ∧ c f ≤ 1)
    (h : ∀ f, Real.exp (-l f) ≤ c f) : capV c l = fun f => Real.exp (-l f) :=
  funext fun f => cap_eq (hc f).1 (h f)

theorem smBox_ok (f : Fin 3) : 0 < smBox f ∧ smBox f ≤ 1 := by
  fin_cases f <;> norm_num [smBox]

/-- **标准模型的三条汤川方程有解**，初值取文献中心值 Y_t = 0.9369、m_b = 2.75 GeV、
m_τ = 1.7422 GeV。 -/
theorem yukawaSM_exists {A s g τ : ℝ} (hin : MeasuredAtMZ A s g) (hτ0 : 0 ≤ τ)
    (hτ : τ ≤ 1.0302) : ∃ Y, YukawaSM A s g τ Y := by
  have inv {t} (ht : t ∈ Set.Icc 0 τ) := smInverse_bounds hin ht.1 (ht.2.trans hτ)
  have ic (i) : ContinuousOn (fun t => 1 / smInverse A s g t i) (Set.Icc 0 τ) := by
    have hsc : ContinuousOn (fun t => smInverse A s g t i) (Set.Icc 0 τ) := by
      unfold smInverse; fun_prop
    refine continuousOn_const.div hsc fun t ht => ?_
    obtain ⟨a, ⟨b, -⟩, ⟨d, -⟩⟩ := inv ht
    fin_cases i
    · show smInverse A s g t 0 ≠ 0; linarith
    · show smInverse A s g t 1 ≠ 0; linarith
    · show smInverse A s g t 2 ≠ 0; linarith
  have cpos (l : Fin 3 → ℝ) (f) : 0 < capV smBox l f := cap_pos _ _
  have cle (l : Fin 3 → ℝ) (f) : capV smBox l f ≤ smBox f := cap_le (smBox_ok f).1 _
  let z : Fin 3 → ℝ := ![0.9369 ^ 2 / (4 * Real.pi), (2.75 / 174) ^ 2 / (4 * Real.pi),
    (1.7422 / 174) ^ 2 / (4 * Real.pi)]
  have hz (f) : 0 < z f := by
    have := Real.pi_pos
    fin_cases f <;> simp [z] <;> positivity
  obtain ⟨l, hl0, hl⟩ := ode_exists (E := Fin 3 → ℝ) (K := 9) (L := 3) hτ0
    (F := fun t l f => -yukawaRate nSM dSM (smInverse A s g t) (capV smBox l) f)
    (fun t _ => LipschitzWith.of_dist_le_mul fun a b => by
      have hN := norm_nonneg (a - b)
      have q (f) := abs_le.1 (capV_lipschitz smBox_ok a b f)
      obtain ⟨E0, E1, E2⟩ := rateSM_eq A s g t (capV smBox a)
      obtain ⟨F0, F1, F2⟩ := rateSM_eq A s g t (capV smBox b)
      rw [dist_eq_norm, dist_eq_norm, show ((9 : NNReal) : ℝ) = 9 from rfl]
      refine (pi_norm_le_iff_of_nonneg (by positivity)).2 fun f => ?_
      rw [Real.norm_eq_abs, Pi.sub_apply, abs_le]
      have q0 := q 0
      have q1 := q 1
      have q2 := q 2
      fin_cases f <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]
      · rw [E0, F0]; constructor <;> linarith [q0.1, q0.2, q1.1, q1.2, q2.1, q2.2]
      · rw [E1, F1]; constructor <;> linarith [q0.1, q0.2, q1.1, q1.2, q2.1, q2.2]
      · rw [E2, F2]; constructor <;> linarith [q0.1, q0.2, q1.1, q1.2, q2.1, q2.2])
    (fun l => continuousOn_pi.2 fun f => by
      have := ic 0
      have := ic 1
      have := ic 2
      simp only [yukawaRate, Fin.sum_univ_three]
      fun_prop)
    (fun t ht l => by
      obtain ⟨a0, ⟨a1, -⟩, ⟨a2, -⟩⟩ := inv ht
      have h0 : 0 ≤ 1 / smInverse A s g t 0 := one_div_nonneg.2 (by linarith)
      have h1 : 0 ≤ 1 / smInverse A s g t 1 := one_div_nonneg.2 (by linarith)
      have h2 : 0 ≤ 1 / smInverse A s g t 2 := one_div_nonneg.2 (by linarith)
      have g0 : 1 / smInverse A s g t 0 ≤ 1 / 50 := one_div_le_one_div_of_le (by norm_num) a0
      have g1 : 1 / smInverse A s g t 1 ≤ 1 / 25 := one_div_le_one_div_of_le (by norm_num) a1
      have g2 : 1 / smInverse A s g t 2 ≤ 1 / 8 := one_div_le_one_div_of_le (by norm_num) a2
      have q0 := cpos l 0
      have q1 := cpos l 1
      have q2 := cpos l 2
      have r0 : capV smBox l 0 ≤ 0.071 := cle l 0
      have r1 : capV smBox l 1 ≤ 2.2e-5 := cle l 1
      have r2 : capV smBox l 2 ≤ 1e-5 := cle l 2
      obtain ⟨E0, E1, E2⟩ := rateSM_eq A s g t (capV smBox l)
      rw [show ((3 : NNReal) : ℝ) = 3 from rfl]
      refine (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun f => ?_
      rw [Real.norm_eq_abs, abs_le]
      fin_cases f <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]
      · rw [E0, smDrag]; constructor <;> linarith
      · rw [E1]; constructor <;> linarith
      · rw [E2]; constructor <;> linarith)
    (fun f => -Real.log (z f))
  have he0 (f) : Real.exp (-l 0 f) = z f := by rw [hl0, neg_neg, Real.exp_log (hz f)]
  have dl (t) (ht : t ∈ Set.Icc 0 τ) (f) :=
    ((hasDerivWithinAt_pi.1 (hl t ht)) f).neg.exp
  have eq (t) (h : ∀ f, Real.exp (-l t f) ≤ smBox f) (ht : t ∈ Set.Icc 0 τ) (f) :
      HasDerivWithinAt (fun x => Real.exp (-l x f)) (Real.exp (-l t f) *
        yukawaRate nSM dSM (smInverse A s g t) (fun f => Real.exp (-l t f)) f)
        (Set.Icc 0 τ) t := by
    have := dl t ht f
    rw [capV_eq smBox_ok h] at this
    simpa using this
  have hbox : BoxSM A s g τ fun t f => Real.exp (-l t f) := by
    have hp := Real.pi_pos
    refine ⟨fun t _ f => (Real.exp_pos _).le, fun f t ht => (dl t ht f).continuousWithinAt,
      ?_, ?_, ?_, fun t ht h f => eq t h ht f⟩
    · show Real.exp (-l 0 0) ≤ _
      rw [he0]; show 0.9369 ^ 2 / (4 * Real.pi) ≤ _; gcongr; norm_num
    · show Real.exp (-l 0 1) ≤ _
      rw [he0]; show (2.75 / 174) ^ 2 / (4 * Real.pi) ≤ _; gcongr; norm_num
    · show Real.exp (-l 0 2) ≤ _
      rw [he0]; show (1.7422 / 174) ^ 2 / (4 * Real.pi) ≤ _; gcongr; norm_num
  exact ⟨fun t f => Real.exp (-l t f), fun t _ f => Real.exp_pos _, hbox.init_top,
    hbox.init_bottom, hbox.init_tau,
    fun t ht f => eq t (fun f => ((hbox.bounds hin hτ t ht).1 f).le) ht f⟩

/-- 双圈方程右端对汤川耦合的 Lipschitz 估计。 -/
theorem betaTwo_yukawa_lipschitz (v : Fin 3 → ℝ) {y z : Fin 3 → ℝ} {δ : ℝ} (hδ : 0 ≤ δ)
    (h : ∀ f, |y f - z f| ≤ δ) : ‖betaTwo v y - betaTwo v z‖ ≤ 2 * δ := by
  obtain ⟨E0, E1, E2⟩ := betaTwo_eq v y
  obtain ⟨F0, F1, F2⟩ := betaTwo_eq v z
  obtain ⟨k1, k2⟩ := kappa_bounds
  have a0 := abs_le.1 (h 0)
  have a1 := abs_le.1 (h 1)
  have a2 := abs_le.1 (h 2)
  set k := 1 / (4 * Real.pi)
  have hk0 : 0 ≤ k := by norm_num at k1; linarith
  have bd {x : ℝ} (hx : |x| ≤ 14 * δ) : |k * x| ≤ 2 * δ := by
    rw [abs_mul, abs_of_nonneg hk0]
    have := mul_le_mul k2 hx (abs_nonneg x) (by norm_num)
    norm_num at this; linarith
  refine (pi_norm_le_iff_of_nonneg (by positivity)).2 fun i => ?_
  rw [Real.norm_eq_abs, Pi.sub_apply]
  fin_cases i <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]
  · rw [E0, F0]
    convert bd (x := 26/5 * (y 0 - z 0) + 14/5 * (y 1 - z 1) + 18/5 * (y 2 - z 2))
      (abs_le.2 ⟨by linarith, by linarith⟩) using 2; ring
  · rw [E1, F1]
    convert bd (x := 6 * (y 0 - z 0) + 6 * (y 1 - z 1) + 2 * (y 2 - z 2))
      (abs_le.2 ⟨by linarith, by linarith⟩) using 2; ring
  · rw [E2, F2]
    convert bd (x := 4 * (y 0 - z 0) + 4 * (y 1 - z 1))
      (abs_le.2 ⟨by linarith, by linarith⟩) using 2; ring

/-- **六个耦合的联立方程有解**，只要初值安全并留有余量。 -/
theorem yukawaRun_exists {T σ : ℝ} (hT0 : 0 ≤ T) (hσ : σ ∈ Set.Icc (0 : ℝ) 0.75)
    (hT : T ≤ 4.95 - σ) {v z : Fin 3 → ℝ} (h0 : 10 + 6.85 * T ≤ v 0) (h1 : 10 + 1.41 * T ≤ v 1)
    (h1' : v 1 ≤ 30.8 + 19/6 * σ) (h2 : 10 ≤ v 2) (h2' : v 2 ≤ 11.57 + 7 * σ)
    (hz : ∀ f, 0 < z f) (hs : SafeStart σ z) :
    ∃ u y, YukawaRun T u y ∧ u 0 = v ∧ y 0 = z := by
  obtain ⟨c, hc, hsum, hinv⟩ := hs.box hσ
  have cpos (l : Fin 3 → ℝ) (f) : 0 < capV c l f := cap_pos _ _
  have cle (l : Fin 3 → ℝ) (f) : capV c l f ≤ c f := cap_le (hc f).1 _
  have csum (l : Fin 3 → ℝ) : ∑ f, capV c l f ≤ 1/10 := by
    rw [Fin.sum_univ_three]; linarith [cle l 0, cle l 1, cle l 2]
  obtain ⟨F, hF0, hF⟩ := ode_exists (E := (Fin 3 → ℝ) × (Fin 3 → ℝ)) (K := 18) (L := 8) hT0
    (F := fun _ x => (betaTwo (cut x.1) (capV c x.2),
      fun f => -yukawaRate nMSSM dMSSM (cut x.1) (capV c x.2) f))
    (fun _ _ => LipschitzWith.of_dist_le_mul fun a b => by
      have hN1 : ‖a.1 - b.1‖ ≤ ‖a - b‖ := norm_fst_le (a - b)
      have hN2 : ‖a.2 - b.2‖ ≤ ‖a - b‖ := norm_snd_le (a - b)
      have hN := norm_nonneg (a - b)
      have q (f) := (capV_lipschitz hc a.2 b.2 f).trans hN2
      rw [dist_eq_norm, dist_eq_norm, show ((18 : NNReal) : ℝ) = 18 from rfl]
      refine (norm_prod_le_iff).2 ⟨?_, ?_⟩
      · have s1 := (betaTwo_cut_lipschitz (capV c a.2) Set.univ).dist_le_mul a.1
          (Set.mem_univ _) b.1 (Set.mem_univ _)
        rw [dist_eq_norm, dist_eq_norm, show ((5 : NNReal) : ℝ) = 5 from rfl] at s1
        have s2 := betaTwo_yukawa_lipschitz (cut b.1) hN q
        have s3 := norm_sub_le_norm_sub_add_norm_sub (betaTwo (cut a.1) (capV c a.2))
          (betaTwo (cut b.1) (capV c a.2)) (betaTwo (cut b.1) (capV c b.2))
        show ‖betaTwo (cut a.1) (capV c a.2) - betaTwo (cut b.1) (capV c b.2)‖ ≤ _
        linarith
      · have d (i) := abs_le.1 ((cut_inv_lipschitz a.1 b.1 i).trans hN1)
        have d0 := d 0
        have d1 := d 1
        have d2 := d 2
        have q0 := abs_le.1 (q 0)
        have q1 := abs_le.1 (q 1)
        have q2 := abs_le.1 (q 2)
        obtain ⟨E0, E1, E2⟩ := rateMSSM_eq (cut a.1) (capV c a.2)
        obtain ⟨F0, F1, F2⟩ := rateMSSM_eq (cut b.1) (capV c b.2)
        refine (pi_norm_le_iff_of_nonneg (by positivity)).2 fun f => ?_
        rw [Real.norm_eq_abs]
        show |-yukawaRate nMSSM dMSSM (cut a.1) (capV c a.2) f
          - -yukawaRate nMSSM dMSSM (cut b.1) (capV c b.2) f| ≤ _
        rw [abs_le]
        fin_cases f <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]
        · rw [E0, F0, topDrag, topDrag]
          constructor <;> linarith [d0.1, d0.2, d1.1, d1.2, d2.1, d2.2, q0.1, q0.2, q1.1, q1.2]
        · rw [E1, F1]
          constructor <;>
            linarith [d0.1, d0.2, d1.1, d1.2, d2.1, d2.2, q0.1, q0.2, q1.1, q1.2, q2.1, q2.2]
        · rw [E2, F2]
          constructor <;> linarith [d0.1, d0.2, d1.1, d1.2, q1.1, q1.2, q2.1, q2.2])
    (fun _ => continuousOn_const)
    (fun _ _ x => by
      rw [show ((8 : NNReal) : ℝ) = 8 from rfl]
      refine (norm_prod_le_iff).2 ⟨?_, ?_⟩
      · obtain ⟨⟨a, a'⟩, ⟨b, b'⟩, ⟨d, d'⟩⟩ :=
          betaTwo_cut_bounds x.1 (fun f => (cpos x.2 f).le) (csum x.2)
        refine (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun i => ?_
        rw [Real.norm_eq_abs, abs_le]
        fin_cases i <;> constructor <;> norm_num at * <;> linarith
      · have p (i) := cut_inv_nonneg x.1 i
        have r (i) := cut_inv_le x.1 i
        have p0 := p 0
        have p1 := p 1
        have p2 := p 2
        have r0 := r 0
        have r1 := r 1
        have r2 := r 2
        have w0 := cpos x.2 0
        have w1 := cpos x.2 1
        have w2 := cpos x.2 2
        have ws := csum x.2
        rw [Fin.sum_univ_three] at ws
        obtain ⟨E0, E1, E2⟩ := rateMSSM_eq (cut x.1) (capV c x.2)
        refine (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun f => ?_
        rw [Real.norm_eq_abs]
        show |-yukawaRate nMSSM dMSSM (cut x.1) (capV c x.2) f| ≤ 8
        rw [abs_le]
        fin_cases f <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]
        · rw [E0, topDrag]; constructor <;> linarith
        · rw [E1]; constructor <;> linarith
        · rw [E2]; constructor <;> linarith)
    (v, fun f => -Real.log (z f))
  set u : ℝ → Fin 3 → ℝ := fun t => (F t).1
  set l : ℝ → Fin 3 → ℝ := fun t => (F t).2
  have hu0 : u 0 = v := by show (F 0).1 = v; rw [hF0]
  have hl0 : l 0 = fun f => -Real.log (z f) := by show (F 0).2 = _; rw [hF0]
  have he0 : (fun f => Real.exp (-l 0 f)) = z := by
    funext f; rw [hl0]; show Real.exp (- -Real.log (z f)) = z f; rw [neg_neg, Real.exp_log (hz f)]
  have du (t) (ht : t ∈ Set.Icc 0 T) (i) : HasDerivWithinAt (fun x => u x i)
      (betaTwo (cut (u t)) (capV c (l t)) i) (Set.Icc 0 T) t :=
    (hasDerivWithinAt_pi.1 ((hasFDerivAt_fst (𝕜 := ℝ) (p := F t)).comp_hasDerivWithinAt t
      (hF t ht))) i
  have dl (t) (ht : t ∈ Set.Icc 0 T) (f) : HasDerivWithinAt (fun x => l x f)
      (-yukawaRate nMSSM dMSSM (cut (u t)) (capV c (l t)) f) (Set.Icc 0 T) t :=
    (hasDerivWithinAt_pi.1 ((hasFDerivAt_snd (𝕜 := ℝ) (p := F t)).comp_hasDerivWithinAt t
      (hF t ht))) f
  have pert := cut_solution_perturbative (y := fun t => capV c (l t)) du
    (fun t _ f => (cpos (l t) f).le) (fun t _ => csum (l t)) (by rwa [hu0]) (by rwa [hu0])
    (by rwa [hu0])
  have gau (t) (ht : t ∈ Set.Icc 0 T) (h : ∀ f, Real.exp (-l t f) ≤ c f) (i) :
      HasDerivWithinAt (fun x => u x i) (betaTwo (u t) (fun f => Real.exp (-l t f)) i)
        (Set.Icc 0 T) t := by
    have := du t ht i
    rwa [capV_eq hc h, cut_eq (pert t ht)] at this
  have yuk (t) (ht : t ∈ Set.Icc 0 T) (h : ∀ f, Real.exp (-l t f) ≤ c f) (f) :
      HasDerivWithinAt (fun x => Real.exp (-l x f)) (Real.exp (-l t f) *
        yukawaRate nMSSM dMSSM (u t) (fun f => Real.exp (-l t f)) f) (Set.Icc 0 T) t := by
    have := (dl t ht f).neg.exp
    rw [capV_eq hc h, cut_eq (pert t ht)] at this
    simpa using this
  have hbox : BoxRun c T u fun t f => Real.exp (-l t f) :=
    ⟨fun f t ht => (dl t ht f).neg.exp.continuousWithinAt, gau, yuk, pert,
      fun t _ f => (Real.exp_pos _).le⟩
  have hlt := hinv T u _ hbox hT (by rw [hu0]; exact h1') (by rw [hu0]; exact h2') he0
  exact ⟨u, fun t f => Real.exp (-l t f), ⟨fun t ht => gau t ht fun f => (hlt t ht f).le,
    fun t ht => yuk t ht fun f => (hlt t ht f).le, pert, fun t _ f => (Real.exp_pos _).le⟩,
    hu0, he0⟩

/-- 示例质量谱下，对 1–100 TeV 的每个 M_S 与 3 ≤ tan β ≤ 30，模型的跑动部分都存在。 -/
theorem yukawaModel_run_exists {S L tb : ℝ} (hS : S ∈ Set.Icc (1000 : ℝ) 1e5)
    (hL : L ∈ Set.Icc (1e16 : ℝ) 3e16) (htb : tb ∈ Set.Icc (3 : ℝ) 30) {A s g : ℝ}
    (hin : MeasuredAtMZ A s g) :
    ∃ Y u y, YukawaSM A s g (topLength S) Y ∧ YukawaRun (runFrom S L) u y ∧
      u 0 = startAtScale A s g S (sampleSpectrum S) ∧
      y 0 = yukawaAtScale tb (Y (topLength S)) := by
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨hσ, b0, ⟨b1, b1'⟩, ⟨b2, b2'⟩⟩ := startAtScale_bounds hin hm hG
  have hS0 : 0 < S := by have := hS.1; linarith
  obtain ⟨T1, T2⟩ := runFrom_bounds hS0 hL
  obtain ⟨t1, t2⟩ := topLength_bounds hS0
  have hσ' := hσ
  obtain ⟨s0, s1⟩ := hσ
  have hτ0 : 0 ≤ topLength S := by norm_num at *; linarith
  have hτ : topLength S ≤ 1.0302 := by norm_num at *; linarith
  obtain ⟨Y, hY⟩ := yukawaSM_exists hin hτ0 hτ
  have hp := hY.pos (topLength S) ⟨hτ0, le_rfl⟩
  have htb0 : 0 < tb := by linarith [htb.1]
  have hpos (f) : 0 < yukawaAtScale tb (Y (topLength S)) f := by
    have p0 := hp 0
    have p1 := hp 1
    have p2 := hp 2
    fin_cases f
    · show 0 < topAtScale tb (Y (topLength S) 0); unfold topAtScale; positivity
    · show 0 < Y (topLength S) 1 * (1 + tb ^ 2); positivity
    · show 0 < Y (topLength S) 2 * (1 + tb ^ 2); positivity
  obtain ⟨u, y, hrun, hu, hy⟩ := yukawaRun_exists (T := runFrom S L) (by norm_num at *; linarith)
    hσ' T2 (by norm_num at *; linarith) (by norm_num at *; linarith) b1' b2 b2' hpos
    (yukawaAtScale_safe hin hS s1 hY htb)
  exact ⟨Y, u, y, hY, hrun, hu, hy⟩

/-- **第 11 节的模型在每个 M_S 与每个 3 ≤ tan β ≤ 30 处都存在**。 -/
theorem yukawaModel_exists {S tb : ℝ} (hS : S ∈ Set.Icc (1000 : ℝ) 1e5)
    (htb : tb ∈ Set.Icc (3 : ℝ) 30) : ∃ H, YukawaModel S H tb := by
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨Y, u, y, hY, hrun, hu, hy⟩ := yukawaModel_run_exists hS hL htb hin
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom S 2e16) 0)
    (u (runFrom S 2e16) 1) (u (runFrom S 2e16) 2) (L := 2e16) (by norm_num)
  exact ⟨H, ⟨_, _, _, a5, _, V, Sig, _, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy,
    by simpa [GauginoUnified, hu] using hG, hmatch⟩⟩

/-- **与实验相容的例子**：M_S = 100 TeV、tan β = 5、K = 1 时，
`scalar_mass_lower_bound_yukawa` 的全部前提可以同时满足。 -/
theorem surviving_yukawaModel_exists :
    ∃ H, YukawaModel 1e5 H 5 ∧ superKLimitKaon ≤ lifetimeKaon 1 5 1e5 H := by
  have hS : (1e5 : ℝ) ∈ Set.Icc (1000 : ℝ) 1e5 := by norm_num
  have htb : (5 : ℝ) ∈ Set.Icc (3 : ℝ) 30 := by norm_num
  have hin : MeasuredAtMZ 127.925 0.23119 0.1179 := by norm_num [MeasuredAtMZ]
  have hL : (2e16 : ℝ) ∈ Set.Icc (1e16 : ℝ) 3e16 := by norm_num
  obtain ⟨hm, hG⟩ := sampleSpectrum_ok hin hS
  obtain ⟨Y, u, y, hY, hrun, hu, hy⟩ := yukawaModel_run_exists hS hL htb hin
  obtain ⟨a5, V, Sig, H, hV, hSig, hH, hmatch⟩ := matching_exists (u (runFrom 1e5 2e16) 0)
    (u (runFrom 1e5 2e16) 1) (u (runFrom 1e5 2e16) 2) (L := 2e16) (by norm_num)
  refine ⟨H, ⟨_, _, _, a5, _, V, Sig, _, Y, u, y, hin, hL, hV, hSig, hH, hm, hY, hrun, hu, hy,
    by simpa [GauginoUnified, hu] using hG, hmatch⟩, ?_⟩
  obtain ⟨hσ, -, ⟨-, b1⟩, ⟨-, b2⟩⟩ := startAtScale_bounds hin hm hG
  have hrun' := hrun.toTwoLoopRun hσ (runFrom_bounds (by norm_num) hL).2 (by rw [hu]; exact b1)
    (by rw [hu]; exact b2) (by rw [hy]; exact yukawaAtScale_safe hin hS hσ.2 hY htb)
  have hH2 := sample_triplet_ge hin hm hrun' hu hV hSig hH hmatch
  calc superKLimitKaon ≤ 1 * 4e35 * (5/13) ^ 4 * (1e5 / 1e5) ^ 2 * (2e16 / 1e16) ^ 2 := by
        unfold superKLimitKaon; norm_num
    _ ≤ lifetimeKaon 1 5 1e5 H := by
        have : sin2beta 5 = 5/13 := by norm_num [sin2beta]
        unfold lifetimeKaon; rw [this]; gcongr

end GrandUnification

#print axioms GrandUnification.not_settled_by_logic
#print axioms GrandUnification.embed_eq_one_iff
#print axioms GrandUnification.fiveBar_hypercharge
#print axioms GrandUnification.ten_hypercharge
#print axioms GrandUnification.generation_charge
#print axioms GrandUnification.anomaly_free
#print axioms GrandUnification.charge_quantization
#print axioms GrandUnification.weinberg_angle
#print axioms GrandUnification.standardModel_not_unified
#print axioms GrandUnification.mssm_can_unify
#print axioms GrandUnification.fit_unique
#print axioms GrandUnification.minimalSU5_massX
#print axioms GrandUnification.minimalSU5_excluded
#print axioms GrandUnification.mssm_dimensionSix_allowed
#print axioms GrandUnification.massX_lower_bound
#print axioms GrandUnification.triplet_relation
#print axioms GrandUnification.tripletMass_unique
#print axioms GrandUnification.sin2beta_eq
#print axioms GrandUnification.lowScaleSUSY_excluded
#print axioms GrandUnification.tripletMass_lower_bound
#print axioms GrandUnification.superpartner_lower_bound
#print axioms GrandUnification.highScaleSUSY_allowed
#print axioms GrandUnification.bTwo_eq
#print axioms GrandUnification.bMSSM_from_chiral
#print axioms GrandUnification.twoLoop_drop
#print axioms GrandUnification.matching_exists
#print axioms GrandUnification.tripletMass_twoLoop
#print axioms GrandUnification.lowScaleSUSY_excluded_twoLoop
#print axioms GrandUnification.threshold_sum
#print axioms GrandUnification.tripletMass_spectrum
#print axioms GrandUnification.gaugino_invariant
#print axioms GrandUnification.gluino_wino_ratio
#print axioms GrandUnification.gauginoUnified_excluded
#print axioms GrandUnification.twoLoop_drop_scale
#print axioms GrandUnification.tripletMass_scale_log_le
#print axioms GrandUnification.gluino_wino_ratio_scale
#print axioms GrandUnification.tripletMass_scale
#print axioms GrandUnification.scalar_mass_criterion
#print axioms GrandUnification.scalar_mass_lower_bound
#print axioms GrandUnification.twoLoop_exists
#print axioms GrandUnification.twoLoop_unique
#print axioms GrandUnification.twoLoop_exists_physical
#print axioms GrandUnification.twoLoop_exists_TeV
#print axioms GrandUnification.unifiedModel_exists
#print axioms GrandUnification.surviving_model_exists
#print axioms GrandUnification.TopRun.toTwoLoopRun
#print axioms GrandUnification.top_landau_pole
#print axioms GrandUnification.topAtScale_ok
#print axioms GrandUnification.scalar_mass_lower_bound_top
#print axioms GrandUnification.top_landau_pole_physical
#print axioms GrandUnification.topModel_exists
#print axioms GrandUnification.surviving_topModel_exists
#print axioms GrandUnification.dMSSM_eq
#print axioms GrandUnification.nMSSM_eq
#print axioms GrandUnification.YukawaRun.toTwoLoopRun
#print axioms GrandUnification.yukawa_landau_pole
#print axioms GrandUnification.yukawaAtScale_safe
#print axioms GrandUnification.scalar_mass_lower_bound_yukawa
#print axioms GrandUnification.yukawa_landau_pole_physical
#print axioms GrandUnification.yukawaSM_exists
#print axioms GrandUnification.yukawaModel_exists
#print axioms GrandUnification.surviving_yukawaModel_exists
