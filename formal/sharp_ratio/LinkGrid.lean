import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Grid
import Budgets
import Mathlib.Data.Fintype.Card

namespace SharpRatio
open Finset

/-- Restrict the grid obstruction to a selected set of links. Each
restricted color fiber injects into the full fiber, so the same budget
works even for colors that also occur outside the link set. -/
theorem linkGrid {E D C : Type*} [Fintype E] [DecidableEq C]
    (l r : E → D) (c : E → C) (T S : Finset E) (sub : S ⊆ T)
    (rule : ∀ i ∈ T, ∀ j ∈ T, l i ≠ l j → r i ≠ r j → c i = c j)
    (mate : ∀ i ∈ S, ∃ j ∈ T, l i ≠ l j ∧ r i ≠ r j)
    {k : ℕ} (hk : 3 ≤ k) (many : k+2+Budgets.excess univ c ≤ T.card)
    (used : 2*(Budgets.excess univ c+2) ≤ S.card) : False := by
  classical
  let U := univ.filter fun i : T => i.val ∈ S
  let d := fun i : T => c i.val
  apply Grid.impossible (fun i : T => l i.val) (fun i : T => r i.val) d U
    (fun i j => rule i i.property j j.property) _ hk
    (b := Budgets.excess univ c)
  · simpa using many
  · apply used.trans
    rw [← card_attach (s := S)]
    exact card_le_card_of_injOn (fun i : S => (⟨i.val, sub i.property⟩ : T))
      (s := S.attach) (t := U)
      (fun i _ => mem_filter.mpr ⟨mem_univ _, i.property⟩)
      (fun _ _ _ _ h => Subtype.ext (congrArg (fun z : T => z.val) h))
  · let f := fun i => (Budgets.fiber univ c i).card - 2
    have subColors : univ.image d ⊆ univ.image c := by
      intro a ha
      obtain ⟨i,_,rfl⟩ := mem_image.mp ha
      exact mem_image_of_mem c (mem_univ i.val)
    have bound : (∑ i ∈ univ.image d, f i) ≤ Budgets.excess univ c := by
      unfold Budgets.excess
      rw [← sum_sdiff subColors]
      exact Nat.le_add_left _ _
    apply le_trans _ bound
    apply sum_le_sum
    intro a _
    apply Nat.sub_le_sub_right
    exact card_le_card_of_injOn (fun i : T => i.val)
      (fun _ h => mem_filter.mpr ⟨mem_univ _, (mem_filter.mp h).2⟩)
      (fun _ _ _ _ h => Subtype.ext h)
  · intro i hi
    obtain ⟨j,hj,hl,hr⟩ := mate i (mem_filter.mp hi).2
    exact ⟨⟨j,hj⟩,hl,hr,rule i i.property j hj hl hr⟩

#print axioms linkGrid
end SharpRatio

