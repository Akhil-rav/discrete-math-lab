import Completion
import Regions

namespace SharpRatio.Hall
open Finset
variable {V E : Type} [Fintype V] [DecidableEq V] (u v : E → V) (p : E → Prop)

structure Region (A : Finset V) (l : V → Finset V) : Prop where
  bound : ∀ S : Finset V, S.card ≤ (N u v p S).card + 2
  tight : A.card = (N u v p A).card + 2
  least : ∀ S : Finset V, S.card = (N u v p S).card + 2 → A ⊆ S
  cls : ∀ x ∈ A, ∀ y ∈ A, l x = l y ↔ x = y ∨ ∃ S : Finset V,
    S.card = (N u v p S).card + 1 ∧ x ∉ S ∧ y ∉ S

theorem dual (S : Finset V) :
    (N v u p (N u v p S)ᶜ).card + S.card ≤ Fintype.card V := by
  have sub : N v u p (N u v p S)ᶜ ⊆ Sᶜ := by
    intro x hx
    obtain ⟨i,hi,hp,rfl⟩ := (memN _ _ _ _ _).mp hx
    exact mem_compl.mpr fun h => mem_compl.mp hi ((memN _ _ _ _ _).mpr ⟨i,h,hp,rfl⟩)
  have := card_le_card sub
  have := card_add_card_compl S
  omega

variable {u v p} {A B : Finset V} {l r : V → Finset V}
theorem Region.outside (R : Region v u p B r) (S : Finset V)
    (hs : S.card = (N u v p S).card + 2) : B ⊆ (N u v p S)ᶜ := by
  apply R.least
  have := dual u v p S
  have := card_add_card_compl (N u v p S)
  have := R.bound (N u v p S)ᶜ
  omega

theorem repair (L : Region u v p A l) (R : Region v u p B r)
    {i j : E} (ai : u i ∈ A) (aj : u j ∈ A) (bi : v i ∈ B) (bj : v j ∈ B)
    (dl : l (u i) ≠ l (u j)) (dr : r (v i) ≠ r (v j)) (S : Finset V) :
    S.card ≤ (N u v (fun e => p e ∨ e = i ∨ e = j) S).card := by
  classical
  let T := N u v p S
  let U := N u v (fun e => p e ∨ e = i ∨ e = j) S
  change S.card ≤ U.card
  have sub : T ⊆ U := by
    intro x hx
    obtain ⟨e,he,hp,rfl⟩ := (memN _ _ _ _ _).mp hx
    exact (memN _ _ _ _ _).mpr ⟨e,he,.inl hp,rfl⟩
  have addi (h : u i ∈ S) : v i ∈ U := (memN _ _ _ _ _).mpr ⟨i,h,.inr (.inl rfl),rfl⟩
  have addj (h : u j ∈ S) : v j ∈ U := (memN _ _ _ _ _).mpr ⟨j,h,.inr (.inr rfl),rfl⟩
  have le : S.card ≤ T.card + 2 := L.bound S
  have le' := card_le_card sub
  by_contra bad
  by_cases two : S.card = T.card + 2
  · have inside := L.least S two
    have outside := R.outside S two
    have hi : v i ∉ T := mem_compl.mp (outside bi)
    have hj : v j ∉ T := mem_compl.mp (outside bj)
    have ne : v i ≠ v j := fun h => dr (congrArg r h)
    have count := card_le_card (insert_subset_iff.mpr ⟨addi (inside ai),
      insert_subset_iff.mpr ⟨addj (inside aj),sub⟩⟩)
    rw [card_insert_of_notMem (by simp [ne,hi]),card_insert_of_notMem hj] at count
    omega
  have one : S.card = T.card + 1 := by omega
  have eq : T = U := eq_of_subset_of_card_le sub (by omega)
  by_cases all : A ⊆ S
  · have hi : v i ∈ T := eq.symm ▸ addi (all ai)
    have hj : v j ∈ T := eq.symm ▸ addj (all aj)
    have d := dual u v p S
    have c := card_add_card_compl T
    have b := R.bound Tᶜ
    change (N v u p Tᶜ).card + S.card ≤ Fintype.card V at d
    have nt : (Tᶜ).card ≠ (N v u p Tᶜ).card + 2 := fun h =>
      mem_compl.mp (R.least _ h bi) hi
    exact dr ((R.cls _ bi _ bj).mpr (.inr ⟨Tᶜ,by omega,by simp [hi],by simp [hj]⟩))
  have out := R.outside _ (contains u v p L.bound A L.tight L.least S one all)
  have miss (x : V) (hx : x ∈ B) (hu : x ∈ U) : False :=
    mem_compl.mp (out hx) (nmono u v p subset_union_left (show x ∈ T by rwa [eq]))
  exact dl ((L.cls _ ai _ aj).mpr (.inr ⟨S,one,fun h => miss _ bi (addi h),
    fun h => miss _ bj (addj h)⟩))

#print axioms repair
end SharpRatio.Hall
