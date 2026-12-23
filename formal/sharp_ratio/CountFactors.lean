import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Hall

namespace SharpRatio.Hall
open Finset

theorem countFactors {E : Type} {k b : ℕ} (f : E → Fin k) (R : Finset E)
    (two : ∀ j, 2 ≤ (R.filter (fun i => f i = j)).card)
    (few : R.card + b + 2 ≤ 3*k) :
    2*(b+2) ≤ (R.filter (fun i => (R.filter (fun x => f x = f i)).card = 2)).card := by
  classical
  let S := R.filter (fun i => (R.filter (fun x => f x = f i)).card = 2)
  have total (A : Finset E) : (∑ j : Fin k, (A.filter (fun i => f i = j)).card) = A.card := by
    let row := fun j => A.filter (fun i => f i = j)
    have eq : A = univ.biUnion row := by ext i; simp [row]
    have dis : (↑(univ : Finset (Fin k)) : Set (Fin k)).PairwiseDisjoint row := by
      intro a _ d _ ne
      exact disjoint_left.mpr fun i ha hd => ne
        ((mem_filter.mp ha).2.symm.trans (mem_filter.mp hd).2)
    exact ((congrArg Finset.card eq).trans (card_biUnion dis)).symm
  have bound (j : Fin k) (_ : j ∈ univ) : 6 ≤
      2 * (R.filter (fun i => f i = j)).card + (S.filter (fun i => f i = j)).card := by
    have := two j
    by_cases h : (R.filter (fun i => f i = j)).card = 2
    · have eq : S.filter (fun i => f i = j) = R.filter (fun i => f i = j) := by
        ext i
        by_cases g : f i = j <;> simp [S,g,h]
      rw [eq,h]
    omega
  have h := sum_le_sum bound
  rw [sum_add_distrib, ← mul_sum, total, total, sum_const,card_univ,Fintype.card_fin] at h
  change k * 6 ≤ 2 * R.card + S.card at h
  change 2*(b+2) ≤ S.card
  omega

#print axioms countFactors
end SharpRatio.Hall
