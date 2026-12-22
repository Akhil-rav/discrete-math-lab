import Mathlib.Data.Fintype.Sum
import Mathlib.Combinatorics.Hall.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace SharpRatio.Hall
open Finset
variable {E V : Type} [Fintype V] [DecidableEq V]
  (u v : E → V) (single : E → Prop)

def Matching (M : Finset E) :=
  (∀ i ∈ M, single i) ∧ Set.InjOn u ↑M ∧ Set.InjOn v ↑M
noncomputable def N (S : Finset V) : Finset V := by
  classical
  exact univ.filter (fun y => ∃ i, u i ∈ S ∧ single i ∧ v i = y)

omit [DecidableEq V] in
theorem memN (S : Finset V) (y : V) :
    y ∈ N u v single S ↔ ∃ i, u i ∈ S ∧ single i ∧ v i = y := by
  classical
  simp [N]


theorem defect {d : ℕ} (hall : ∀ S : Finset V, S.card ≤ (N u v single S).card + d) :
    ∃ M, Matching u v single M ∧ Fintype.card V ≤ M.card + d := by
  classical
  let t := fun x : V => univ.filter (fun y : V ⊕ Fin d =>
    (∃ i, u i = x ∧ single i ∧ y = Sum.inl (v i)) ∨ (∃ j, y = Sum.inr j))
  have bound (S : Finset V) : S.card ≤ (S.biUnion t).card := by
    rcases S.eq_empty_or_nonempty with rfl | ⟨w,hw⟩
    · simp
    let A := (N u v single S).image (Sum.inl : V → V ⊕ Fin d)
    let B := univ.image (Sum.inr : Fin d → V ⊕ Fin d)
    have dis : Disjoint A B := by
      apply disjoint_left.mpr
      intro a ha hb
      obtain ⟨x,_,rfl⟩ := mem_image.mp ha
      simp [B] at hb
    have sub : A ∪ B ⊆ S.biUnion t := by
      intro a ha
      apply mem_biUnion.mpr
      rcases mem_union.mp ha with h | h
      · obtain ⟨y,hy,rfl⟩ := mem_image.mp h
        obtain ⟨i,hi,si,rfl⟩ := (memN u v single S y).mp hy
        exact ⟨_,hi,mem_filter.mpr ⟨mem_univ _,Or.inl ⟨i,rfl,si,rfl⟩⟩⟩
      · obtain ⟨j,_,rfl⟩ := mem_image.mp h
        exact ⟨_,hw,mem_filter.mpr ⟨mem_univ _,Or.inr ⟨j,rfl⟩⟩⟩
    have c := card_le_card sub
    rw [card_union_of_disjoint dis] at c
    simp only [A,B,card_image_of_injective _ Sum.inl_injective,
      card_image_of_injective _ Sum.inr_injective,card_univ,Fintype.card_fin] at c
    exact (hall S).trans c
  obtain ⟨f,inj,inc⟩ := (all_card_le_biUnion_card_iff_exists_injective t).mp bound
  let P := fun x => ∃ i, u i = x ∧ single i ∧ f x = Sum.inl (v i)
  let X := univ.filter P
  let Y := univ.filter (fun x => ¬ P x)
  have real (x : X) : P x := (mem_filter.mp x.property).2
  have dummy (x : Y) : ∃ j, f x = Sum.inr j :=
    (mem_filter.mp (inc x)).2.resolve_left (mem_filter.mp x.property).2
  unfold P at real
  choose e he using real
  choose j hj using dummy
  have je : Function.Injective j := by
    intro a b hab
    apply Subtype.ext
    exact inj ((hj a).trans (by rw [hab,hj b]))
  have cardY := Fintype.card_le_of_injective _ je
  rw [Fintype.card_coe,Fintype.card_fin] at cardY
  have l : Function.Injective (fun x => u (e x)) :=
    fun a b eq => Subtype.ext ((he a).1.symm.trans (eq.trans (he b).1))
  have r : Function.Injective (fun x => v (e x)) :=
    fun a b eq => Subtype.ext (inj ((he a).2.2.trans
      ((congrArg Sum.inl eq).trans (he b).2.2.symm)))
  refine ⟨X.attach.image e,⟨?_,?_,?_⟩,?_⟩
  · intro i hi
    obtain ⟨x,_,rfl⟩ := mem_image.mp hi
    exact (he x).2.1
  · intro i hi j' hj' eq
    obtain ⟨a,_,rfl⟩ := mem_image.mp hi
    obtain ⟨b,_,rfl⟩ := mem_image.mp hj'
    exact congrArg e (l eq)
  · intro i hi j' hj' eq
    obtain ⟨a,_,rfl⟩ := mem_image.mp hi
    obtain ⟨b,_,rfl⟩ := mem_image.mp hj'
    exact congrArg e (r eq)
  · rw [card_image_of_injective _ (show Function.Injective e from fun a b eq => l (congrArg u eq)),card_attach]
    have total : X.card + Y.card = Fintype.card V := (card_filter_add_card_filter_not P).trans card_univ
    omega
variable [Fintype E]

omit [Fintype V] in
theorem countRows (S : Finset V) (k : ℕ)
    (reg : ∀ a, (univ.filter (fun i => u i = a)).card = k) :
    (univ.filter (fun i => u i ∈ S)).card = S.card * k := by
  classical
  let row := fun a => univ.filter (fun i => u i = a)
  have eq : univ.filter (fun i => u i ∈ S) = S.biUnion row := by
    ext i
    simp [row]
  have dis : (↑S : Set V).PairwiseDisjoint row := by
    intro a _ b _ ne
    exact disjoint_left.mpr fun i ha hb => ne
      ((mem_filter.mp ha).2.symm.trans (mem_filter.mp hb).2)
  rw [eq,card_biUnion dis]
  simp [row,reg]

open scoped Classical

theorem near (k : ℕ)
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k)
    (few : (univ.filter (fun i => ¬ single i)).card < 3*k) :
    ∃ M, Matching u v single M ∧ Fintype.card V ≤ M.card + 2 := by
  apply defect
  intro S
  let T := N u v single S
  have sub : univ.filter (fun i => u i ∈ S) ⊆
      univ.filter (fun i => v i ∈ T) ∪ univ.filter (fun i => ¬ single i) := by
    intro i hi
    by_cases s : single i
    · exact mem_union.mpr (.inl (mem_filter.mpr ⟨mem_univ _,
        (memN u v single S _).mpr ⟨i,(mem_filter.mp hi).2,s,rfl⟩⟩))
    exact mem_union.mpr (.inr (mem_filter.mpr ⟨mem_univ _,s⟩))
  have le := (card_le_card sub).trans (card_union_le _ _)
  rw [countRows u S k left, countRows v T k right] at le
  change S.card ≤ T.card + 2
  apply Classical.byContradiction
  intro bad
  have := Nat.mul_le_mul_right k (show T.card + 3 ≤ S.card by omega)
  rw [Nat.add_mul] at this
  omega

#print axioms defect
#print axioms near
end SharpRatio.Hall
