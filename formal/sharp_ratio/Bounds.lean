import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! Numerical implications of the two-cover argument and the sharp family.
The hypotheses specify the estimates that must be obtained from the graph. -/
namespace SharpRatio.Bounds

/-- Entry counts in §§3–4. Here `t + a = q` and `l` counts absorbed groups.
The condition on m and l makes the group counts exact. Budget terms
are moved across inequalities to avoid underflow. The second disjunct represents nonempty U. -/
def CoverCounts (k s δ : ℕ) : Prop :=
  ∃ q h t a : ℕ, q + h ≤ k + s ∧ t + a = q ∧
    (δ + t + 2*k ≤ 2*(t+h+q) ∨
     ∃ m l : ℕ, m+l ≤ t ∧
       δ + (t-m+1) + 2*k ≤ 2*(t+h+q) ∧
       δ + (t-m-l+1) + 2*k ≤ 2*(q + (t-m-l) + a + 2*h))

/-- The two displayed estimates (1) and (2), plus their sum. -/
theorem two_covers {k s δ q h t a m l : ℕ}
    (budget : q+h ≤ k+s) (groups : t+a=q) (sizes : m+l ≤ t)
    (first : δ + (t-m+1) + 2*k ≤ 2*(t+h+q))
    (second : δ + (t-m-l+1) + 2*k ≤ 2*(q + (t-m-l) + a + 2*h)) :
    δ+a+h+1 ≤ k+3*s+m ∧ δ+m+l+1 ≤ k+3*s+h+a ∧
    2*δ+2+l ≤ 2*(k+3*s) := by
  omega

theorem cover_bound {k s δ : ℕ} (c : CoverCounts k s δ) :
    δ ≤ k+3*s := by
  obtain ⟨q,h,t,a,budget,groups,hc⟩ := c
  rcases hc with empty | ⟨m,l,sizes,first,second⟩
  · omega
  · have := (two_covers budget groups sizes first second).2.2
    omega

/-- Combination with the two-star bound. The small-degree exception is k=2,
τ=2. Only the low-deficit range needs directed covers. -/
theorem upper {k τ γ δ : ℕ}
    (degree : k ≤ τ) (order : γ ≤ δ) (stars : δ+1 ≤ 2*k)
    (cycle : k=2 → τ=2 → δ ≤ 2)
    (directed : ∀ s : ℕ, τ=k+s → 3 ≤ k → 3*s+1 < k → CoverCounts k s δ) :
    δ ≤ min (2*k-1) (3*τ-2*k) ∧ 2*δ+1 ≤ 3*τ ∧ 2*γ+1 ≤ 3*τ := by
  by_cases low : 3 ≤ k ∧ 3*(τ-k)+1 < k
  · have := cover_bound (directed (τ-k) (by omega) low.1 low.2)
    omega
  · by_cases special : k=2 ∧ τ=2
    · have := cycle special.1 special.2
      omega
    · omega

/-- For a family with the proposed color and cut certificates, the
degree-sensitive upper bound forces equality of all the estimates. -/
theorem exact_values {k r τ γ δ : ℕ} (color : τ ≤ k+r)
    (lower : k+3*r ≤ γ) (order : γ ≤ δ) (bound : δ+2*k ≤ 3*τ) :
    τ=k+r ∧ γ=k+3*r ∧ δ=k+3*r := by
  omega

/-- Strict ratio bound in the reals, for either cut parameter. -/
theorem strict_ratio {d τ : ℕ} (estimate : 2*d+1 ≤ 3*τ) :
    (d : ℝ) / τ < 3/2 := by
  have pos : 0 < τ := by omega
  have h : 2*(d : ℝ)+1 ≤ 3*(τ : ℝ) := by exact_mod_cast estimate
  apply (div_lt_iff₀ (by exact_mod_cast pos : (0 : ℝ) < τ)).2
  linarith

noncomputable def exampleRatio (r : ℕ) : ℝ := (6*(r : ℝ)+3)/(4*(r : ℝ)+3)

/-- Any r > 3/(8ε) works, including all sufficiently large r. -/
theorem near_limit {ε : ℝ} (pos : 0 < ε) {r : ℕ}
    (large : 3/(8*ε) < (r : ℝ)) :
    3/2 - ε < exampleRatio r ∧ exampleRatio r < 3/2 := by
  have h := (div_lt_iff₀ (by positivity : 0 < 8*ε)).mp large
  have hr : 0 < 4*(r : ℝ)+3 := by positivity
  unfold exampleRatio
  constructor
  · apply (lt_div_iff₀ hr).2
    linarith
  · apply (div_lt_iff₀ hr).2
    linarith

/-- Apply separately to each ratio set once the host realizations and
strict upper bound have been established. -/
theorem sharp_supremum (S : Set ℝ)
    (upperBound : ∀ x ∈ S, x < 3/2)
    (family : ∀ r : ℕ, 2 ≤ r → exampleRatio r ∈ S) :
    IsLUB S (3/2) := by
  constructor
  · exact fun x hx => (upperBound x hx).le
  · intro y hy
    by_contra! h
    have pos : 0 < 3/2-y := by linarith
    obtain ⟨n,hn⟩ := exists_nat_gt (3/(8*(3/2-y)))
    have big : 3/(8*(3/2-y)) < ((n+2 : ℕ) : ℝ) := by
      push_cast
      linarith
    have better := (near_limit pos big).1
    have ub : exampleRatio (n+2) ≤ y := hy (family (n+2) (by omega))
    linarith

#print axioms two_covers
#print axioms cover_bound
#print axioms upper
#print axioms exact_values
#print axioms strict_ratio
#print axioms near_limit
#print axioms sharp_supremum

end SharpRatio.Bounds
