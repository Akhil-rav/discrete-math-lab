import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card

/-! Lemma 2, from the compatible link classes and factor counts to contradiction. -/
namespace SharpRatio.Grid

variable {E L R C : Type*}

/-- Equalities of coordinates encode incompatibility. Two link pairs of
different colors force every link into one of those two colors. -/
theorem two_colors (l : E → L) (r : E → R) (c : E → C)
    (a b d e x : E)
    (ab : l a ≠ l b ∧ r a ≠ r b ∧ c a = c b)
    (de : l d ≠ l e ∧ r d ≠ r e ∧ c d = c e)
    (diff : c a ≠ c d)
    (rule : ∀ i j, l i ≠ l j → r i ≠ r j → c i = c j) :
    c x = c a ∨ c x = c d := by
  have share : ∀ i j, c i ≠ c j → l i = l j ∨ r i = r j := by
    intro i j h
    by_contra h'
    exact h (rule i j (fun p => h' (.inl p)) (fun p => h' (.inr p)))
  have ad := share a d diff
  have ae := share a e (by rw [← de.2.2]; exact diff)
  have bd := share b d (by rw [← ab.2.2]; exact diff)
  have be := share b e (by rw [← ab.2.2, ← de.2.2]; exact diff)
  by_contra h
  have xa := share x a (fun p => h (.inl p))
  have xb := share x b (fun p => h (.inl (p.trans ab.2.2.symm)))
  have xd := share x d (fun p => h (.inr p))
  have xe := share x e (fun p => h (.inr (p.trans de.2.2.symm)))
  grind only

open Finset

/-- E indexes just the links, parallel copies included. S is the subset
used by factors with exactly two nonsingle edges. The partner supplied for
each member is the other link of its factor. Excess counts only link copies,
so the global excess is an admissible budget. -/
theorem impossible [Fintype E] [DecidableEq C]
    (l : E → L) (r : E → R) (c : E → C) (S : Finset E)
    (rule : ∀ i j, l i ≠ l j → r i ≠ r j → c i = c j)
    (mate : ∀ i ∈ S, ∃ j, l i ≠ l j ∧ r i ≠ r j ∧ c i = c j)
    {k b : ℕ} (hk : 3 ≤ k)
    (many : k+2+b ≤ (univ : Finset E).card) (used : 2*(b+2) ≤ S.card)
    (budget : (∑ v ∈ univ.image c, ((univ.filter (fun x => c x = v)).card - 2)) ≤ b) :
    False := by
  classical
  let cost := fun v => (univ.filter (fun x => c x = v)).card - 2
  have small : ∀ T : Finset C, T ⊆ univ.image c → ∑ v ∈ T, cost v ≤ b := by
    intro T h
    have H : (∑ v ∈ univ.image c, cost v) ≤ b := budget
    rw [← sum_sdiff h] at H
    exact le_trans (Nat.le_add_left _ _) H
  obtain ⟨a,ha⟩ := card_pos.mp (show 0 < S.card by omega)
  have aa : c a ∈ univ.image c := mem_image_of_mem _ (mem_univ _)
  have other : ∃ d ∈ S, c a ≠ c d := by
    by_contra! h
    have sub : S ⊆ univ.filter (fun x => c x = c a) := by
      intro i hi
      exact mem_filter.mpr ⟨mem_univ _, (h i hi).symm⟩
    have H := small {c a} (singleton_subset_iff.mpr aa)
    rw [sum_singleton] at H
    dsimp [cost] at H
    have := card_le_card sub
    omega
  obtain ⟨d,hd,diff⟩ := other
  obtain ⟨u,au⟩ := mate a ha
  obtain ⟨v,dv⟩ := mate d hd
  have dd : c d ∈ univ.image c := mem_image_of_mem _ (mem_univ _)
  have H := small {c a, c d} (insert_subset_iff.mpr ⟨aa, singleton_subset_iff.mpr dd⟩)
  rw [sum_insert (by simpa using diff), sum_singleton] at H
  dsimp [cost] at H
  have sub : (univ : Finset E) ⊆
      (univ.filter (fun x => c x = c a)) ∪ (univ.filter (fun x => c x = c d)) := by
    intro x _
    simpa only [mem_union, mem_filter, mem_univ, true_and] using
      two_colors l r c a u d v x au dv diff rule
  have total := le_trans (card_le_card sub) (card_union_le _ _)
  omega

#print axioms two_colors
#print axioms impossible
end SharpRatio.Grid
