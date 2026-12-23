import Hall
namespace SharpRatio.Incidence
open Finset
open scoped Classical
variable {E V : Type} [Fintype E] [Fintype V] [DecidableEq E] [DecidableEq V]

noncomputable def out (u v : E → V) (p : E → Prop) (S : Finset V) : Finset E :=
  univ.filter fun i => u i ∈ S ∧ v i ∉ Hall.N u v p S

variable {u v : E → V} {M : Finset E} (p : E → Prop)
    (hm : Hall.Matching u v (fun _ => True) M) (size : M.card = Fintype.card V)
include hm size

theorem count (S : Finset V) :
    S.card ≤ (Hall.N u v p S).card + (M ∩ out u v p S).card := by
  have all : M.image u = univ := eq_univ_of_card _ (by rw [card_image_of_injOn hm.2.1, size])
  let D := M.filter (fun i => v i ∈ Hall.N u v p S)
  have small : D.card ≤ (Hall.N u v p S).card := by
    rw [← card_image_of_injOn (f := v) (s := D) (hm.2.2.mono (coe_subset.mpr (filter_subset _ _)))]
    apply card_le_card
    intro a ha
    obtain ⟨i,hi,rfl⟩ := mem_image.mp ha
    exact (mem_filter.mp hi).2
  have sub : S ⊆ (D ∪ (M ∩ out u v p S)).image u := by
    intro a ha
    obtain ⟨i,hi,rfl⟩ := mem_image.mp (show a ∈ M.image u by rw [all]; exact mem_univ _)
    apply mem_image_of_mem
    by_cases h : v i ∈ Hall.N u v p S
    · exact mem_union_left _ (mem_filter.mpr ⟨hi,h⟩)
    · exact mem_union_right _ (mem_inter.mpr ⟨hi,mem_filter.mpr ⟨mem_univ _,ha,h⟩⟩)
  exact (card_le_card sub).trans (card_image_le.trans ((card_union_le _ _).trans
    (Nat.add_le_add_right small _)))

omit hm size [DecidableEq E] in
theorem outside (S : Finset V) {i : E} (hi : i ∈ out u v p S) : ¬ p i := by
  obtain ⟨_,h,g⟩ := mem_filter.mp hi
  intro pi
  exact g ((Hall.memN _ _ _ _ _).mpr ⟨i,h,pi,rfl⟩)

theorem exactTwo (S : Finset V) (hS : S.card = (Hall.N u v p S).card+2)
    (two : (M.filter fun i => ¬ p i).card = 2) :
    M.filter (fun i => ¬ p i) ⊆ out u v p S := by
  have sub : M ∩ out u v p S ⊆ M.filter fun i => ¬ p i := by
    intro i hi
    exact mem_filter.mpr ⟨(mem_inter.mp hi).1,outside p S (mem_inter.mp hi).2⟩
  have := count p hm size S
  rw [← eq_of_subset_of_card_le sub (by omega)]
  exact inter_subset_right

theorem separate {i j : E} (pair : M.filter (fun e => ¬ p e) = {i,j}) (ne : i ≠ j) :
    u i ≠ u j ∧ ∀ T : Finset V, T.card = (Hall.N u v p T).card + 1 → u i ∈ T ∨ u j ∈ T := by
  have sub : ({i,j} : Finset E) ⊆ M := by rw [← pair]; exact filter_subset _ _
  refine ⟨fun eq => ne (hm.2.1 (sub (by simp)) (sub (by simp)) eq), ?_⟩
  intro T hT
  have := count p hm size T
  obtain ⟨e,he⟩ := card_pos.mp (show 0 < (M ∩ out u v p T).card by omega)
  obtain ⟨m,o⟩ := mem_inter.mp he
  have h : e ∈ ({i,j} : Finset E) := by
    rw [← pair]
    exact mem_filter.mpr ⟨m,outside p T o⟩
  have t := (mem_filter.mp o).2.1
  simp only [mem_insert,mem_singleton] at h
  rcases h with rfl | rfl
  · exact .inl t
  · exact .inr t

#print axioms count
#print axioms outside
#print axioms exactTwo
#print axioms separate
end SharpRatio.Incidence
