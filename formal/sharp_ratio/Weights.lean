import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

namespace SharpWeights

open Finset

/-- Double count the incidences of witnesses with indexed cuts.
Duplicate cuts and overlaps are allowed. -/
theorem cover_bound {I J : Type*} (cuts : Finset I) (ws : Finset J)
    (w : J → ℕ) (size : I → ℕ) (hits : I → J → ℕ)
    (cover : ∀ j ∈ ws, ∃ i ∈ cuts, 2 ≤ hits i j)
    (localBound : ∀ i ∈ cuts, (∑ j ∈ ws, if 2 ≤ hits i j then w j else 0) < size i) :
    ∑ j ∈ ws, w j ≤ ∑ i ∈ cuts, (size i - 1) := by
  calc
    _ ≤ ∑ j ∈ ws, ∑ i ∈ cuts, if 2 ≤ hits i j then w j else 0 := by
      apply sum_le_sum
      intro j hj
      obtain ⟨i, hi, h⟩ := cover j hj
      have b := single_le_sum (f := fun i => if 2 ≤ hits i j then w j else 0)
        (fun _ _ => Nat.zero_le _) hi
      simpa only [ite_eq_left h] using b
    _ = ∑ i ∈ cuts, ∑ j ∈ ws, if 2 ≤ hits i j then w j else 0 := sum_comm
    _ ≤ _ := sum_le_sum fun i hi => Nat.le_sub_one_of_lt (localBound i hi)

/-- The core routes imply this inequality for at least two core vertices. -/
theorem heavy_core (a b k F : ℕ) (lo : 2 ≤ a+b) (hi : a+b ≤ k)
    (routes : k*(a+b) ≤ F + 2*a*b) : 2*k - 2 ≤ F := by
  have p : 0 ≤ ((a : ℤ) - b)^2 := sq_nonneg _
  have q := Nat.mul_le_mul_right (a+b-2) hi
  have t : (a+b)*(a+b-2) + (a+b)*2 = (a+b)*(a+b) := by
    rw [← Nat.mul_add, Nat.sub_add_cancel lo]
  have u : k*(a+b-2)+k*2 = k*(a+b) := by
    rw [← Nat.mul_add, Nat.sub_add_cancel lo]
  have v : 4*a*b ≤ (a+b)*(a+b) := by
    exact_mod_cast (show 4*(a:ℤ)*b ≤ (a+b)*(a+b) by nlinarith)
  have g := Nat.mul_le_mul_right (a+b-2) (lo.trans hi)
  have l : 2 + (a+b-2) = a+b := by omega
  apply Nat.sub_le_iff_le_add.mpr
  nlinarith only [l,g,q,t,u,v,routes]

#print axioms cover_bound
#print axioms heavy_core

def cross (a b : Bool) : ℕ := if a = b then 0 else 1

/-- Number of arrow crossings for a module with no split pair. -/
def boundary (x y u v w a b c d : Bool) : ℕ :=
  cross x a + cross a u + cross x b + cross b c + cross c v +
  cross y a + cross a b + cross b d + cross d w

def weight (a b c d : Bool) : ℕ :=
  3 * a.toNat + (b || c).toNat + (b || d).toNat

theorem strict_module : ∀ a b c d : Bool,
    (a || b || c || d) = true →
    weight a b c d < boundary false false false false false a b c d := by
  decide

/- Adding one core vertex, the change in crossings minus covered
weight is at least −3 per module. The two baseline arrows at x
and the one at each of y,u,v,w are counted in the singleton star. -/
set_option maxRecDepth 4000 in
set_option maxHeartbeats 1400000 in
theorem singleton_module : ∀ x y u v w a b c d : Bool,
    x.toNat + y.toNat + u.toNat + v.toNat + w.toNat ≤ 1 →
    2*x.toNat + y.toNat + u.toNat + v.toNat + w.toNat + weight a b c d ≤
      boundary x y u v w a b c d + 3 := by
  decide

theorem split_parity (outsideHits : ℕ) (h : outsideHits % 2 = 0) :
    2 ≤ outsideHits + 1 ↔ 2 ≤ outsideHits := by
  omega

theorem split_forest (k j f F : ℕ) (hj : 2 ≤ j) (hk : 9 ≤ k)
    (forest : k*j + 2*f ≤ F + 2*(j+f-1)) : 2*k-3 < F := by
  have h := Nat.mul_le_mul_left (k-2) hj
  rw [Nat.sub_mul, Nat.sub_mul] at h
  omega

theorem one_core_total {I : Type*} (mods : Finset I) (k F W : ℕ)
    (base boundary weight : I → ℕ)
    (hk : 3 * mods.card + 3 ≤ k)
    (localCost : ∀ i ∈ mods, base i + weight i ≤ boundary i + 3)
    (decomp : k + (∑ i ∈ mods, boundary i) + W ≤
      F + ∑ i ∈ mods, (base i + weight i)) : W + 3 ≤ F := by
  have h : (∑ i ∈ mods, (base i + weight i)) ≤ ∑ i ∈ mods, (boundary i + 3) := sum_le_sum localCost
  have hh : (∑ i ∈ mods, (boundary i + 3)) = (∑ i ∈ mods, boundary i) + 3 * mods.card := by
    rw [sum_add_distrib, sum_const, Nat.mul_comm 3]
    rfl
  rw [hh] at h
  omega

#print axioms strict_module
#print axioms singleton_module
#print axioms split_parity
#print axioms split_forest
#print axioms one_core_total

end SharpWeights
