import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card

/-! Deficits of edge colorings, with each parallel copy indexed separately. -/
namespace SharpRatio.Budgets
open Finset
variable {E C : Type*} (all : Finset E) (c : E → C)

def single (e : E) := ∀ a ∈ all, c a = c e → a = e

variable [DecidableEq C]

def deficit := all.card - (all.image c).card

def fiber (i : C) := all.filter fun e => c e = i

def repeated := all.filter fun e => 1 < (fiber all c (c e)).card

def excess := ∑ i ∈ all.image c, ((fiber all c i).card - 2)

theorem repeated_iff {e : E} (he : e ∈ all) :
    e ∈ repeated all c ↔ ¬ single all c e := by
  rw [repeated, mem_filter, and_iff_right he, one_lt_card]
  constructor
  · rintro ⟨a,ha,b,hb,ne⟩ h
    obtain ⟨ma,ea⟩ := mem_filter.mp ha
    obtain ⟨mb,eb⟩ := mem_filter.mp hb
    exact ne ((h a ma ea).trans (h b mb eb).symm)
  · intro h
    by_contra n
    apply h
    intro a ha eq
    by_contra ne
    exact n ⟨a,mem_filter.mpr ⟨ha,eq⟩,e,mem_filter.mpr ⟨he,rfl⟩,ne⟩

theorem identity :
    (repeated all c).card + excess all c = 2 * deficit all c := by
  have h : (repeated all c).card =
      ∑ i ∈ all.image c, ((repeated all c).filter fun e => c e = i).card :=
    card_eq_sum_card_fiberwise (fun _ he => mem_image_of_mem c (mem_filter.mp he).1)
  have eq : (repeated all c).card + excess all c + 2 * (all.image c).card =
      2 * all.card := by
    rw [h, excess, ← sum_add_distrib, Nat.mul_comm 2, ← sum_const_nat
      (s := all.image c) (f := fun _ => 2) (fun _ _ => rfl), ← sum_add_distrib]
    conv_rhs => rw [card_eq_sum_card_image c all, show ∀ n : ℕ, 2*n=n+n from fun n => by omega, ← sum_add_distrib]
    apply sum_congr rfl
    intro i hi
    obtain ⟨e,he,rfl⟩ := mem_image.mp hi
    have pos : 0 < (fiber all c (c e)).card :=
      card_pos.mpr ⟨e,mem_filter.mpr ⟨he,rfl⟩⟩
    have f : ((repeated all c).filter fun a => c a = c e) =
        if 1 < (fiber all c (c e)).card then fiber all c (c e) else ∅ := by
      ext a
      by_cases ha : c a = c e
      · by_cases gt : 1 < (fiber all c (c e)).card
        · rw [ite_eq_left gt, mem_filter, repeated, mem_filter, ha, and_iff_left rfl, and_iff_left gt]
          simp [fiber, ha]
        · simp [repeated,ha,gt]
      · split <;> simp [fiber,ha]
    rw [f]
    change _ = (fiber all c (c e)).card + (fiber all c (c e)).card
    split
    · omega
    · rw [card_empty]; omega
  unfold deficit
  omega

theorem few {k s : ℕ} (hd : deficit all c = k + s) (low : 2*s ≤ k-2) (hk : 3 ≤ k) :
    (repeated all c).card < 3*k ∧
    (repeated all c).card + excess all c + 2 ≤ 3*k := by
  have := identity all c
  omega

#print axioms repeated_iff
#print axioms identity
#print axioms few

section Split
variable [DecidableEq E]

/-- Discarding edges never raises the deficit. -/
theorem monotone {S : Finset E} (sub : S ⊆ all) :
    deficit S c ≤ deficit all c := by
  have count : (all.image c).card ≤ (S.image c).card + (all \ S).card := by
    have eq : all.image c = (S.image c) ∪ ((all \ S).image c) := by
      rw [← image_union, union_sdiff_of_subset sub]
    rw [eq]
    exact le_trans (card_union_le _ _) (Nat.add_le_add_left card_image_le _)
  rw [card_sdiff_of_subset sub] at count
  have := card_le_card sub
  unfold deficit
  omega

/-- Every exit color already occurs on a retained internal arc.
The inequality only needs a representative, not its uniqueness. -/
theorem exit_budget (inner exits keep : Finset E)
    (inside : inner ⊆ all) (out : exits ⊆ all) (dis : Disjoint inner exits)
    (ret : keep ⊆ inner) (reps : inner.image c ⊆ keep.image c)
    (blocked : exits.image c ⊆ inner.image c) :
    exits.card + (inner \ keep).card ≤ deficit all c := by
  have smaller := monotone all c (union_subset inside out)
  have h : ((inner ∪ exits).image c).card ≤ keep.card := by
    rw [image_union]
    exact le_trans (card_le_card (union_subset reps (Subset.trans blocked reps))) card_image_le
  unfold deficit at smaller ⊢
  rw [card_union_of_disjoint dis] at smaller
  rw [card_sdiff_of_subset ret]
  have := card_le_card ret
  omega

#print axioms monotone
#print axioms exit_budget
end Split
end SharpRatio.Budgets
