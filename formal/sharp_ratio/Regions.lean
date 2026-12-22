import Hall
import Mathlib.Data.Finset.Max

namespace SharpRatio.Hall
open Finset
variable {E V : Type} [Fintype V] [DecidableEq V]
  (u v : E → V) (single : E → Prop)

theorem neighbor_submod (S T : Finset V) :
    (N u v single (S ∩ T)).card + (N u v single (S ∪ T)).card ≤
      (N u v single S).card + (N u v single T).card := by
  rw [← card_union_add_card_inter (N u v single S) (N u v single T), Nat.add_comm]
  apply Nat.add_le_add <;> apply card_le_card
  · intro y hy
    obtain ⟨i, hi, hs, hv⟩ := (memN _ _ _ _ _).mp hy
    rcases mem_union.mp hi with hi | hi
    · exact mem_union.mpr (.inl ((memN _ _ _ _ _).mpr ⟨i, hi, hs, hv⟩))
    · exact mem_union.mpr (.inr ((memN _ _ _ _ _).mpr ⟨i, hi, hs, hv⟩))
  · intro y hy
    obtain ⟨i, hi, hs, hv⟩ := (memN _ _ _ _ _).mp hy
    exact mem_inter.mpr ⟨(memN _ _ _ _ _).mpr ⟨i, (mem_inter.mp hi).1, hs, hv⟩,
      (memN _ _ _ _ _).mpr ⟨i, (mem_inter.mp hi).2, hs, hv⟩⟩

/-- A deficient-by-one set needs one of the two holes. A common omitted
vertex in the minimum deficient-by-two region prevents the union from
having deficiency two. Hence intersections witness transitivity. -/
theorem regions
    (le : ∀ S : Finset V, S.card ≤ (N u v single S).card + 2)
    (ex : ∃ S : Finset V, S.card = (N u v single S).card + 2) :
    ∃ (A : Finset V) (cl : V → Finset V),
      A.card = (N u v single A).card + 2 ∧
      (∀ S : Finset V, S.card = (N u v single S).card + 2 → A ⊆ S) ∧
      ∀ x ∈ A, ∀ y ∈ A, cl x = cl y ↔ x = y ∨
        ∃ S : Finset V, S.card = (N u v single S).card + 1 ∧ x ∉ S ∧ y ∉ S := by
  classical
  let D := univ.filter (fun S : Finset V => S.card = (N u v single S).card + 2)
  have hD : D.Nonempty := by
    obtain ⟨S,h⟩ := ex
    exact ⟨S, mem_filter.mpr ⟨mem_univ _,h⟩⟩
  obtain ⟨A,hA,hmin⟩ := exists_min_image D Finset.card hD
  have defA : A.card = (N u v single A).card + 2 := (mem_filter.mp hA).2
  have minA : ∀ S : Finset V, S.card = (N u v single S).card + 2 → A ⊆ S := by
    intro S h
    have sub := neighbor_submod u v single A S
    have eq := card_union_add_card_inter A S
    have hu := le (A ∪ S)
    have hi := le (A ∩ S)
    have he : (A ∩ S).card = (N u v single (A ∩ S)).card + 2 := by omega
    have hm := hmin (A ∩ S) (mem_filter.mpr ⟨mem_univ _,he⟩)
    have e : A ∩ S = A := eq_of_subset_of_card_le inter_subset_left hm
    intro x hx
    exact (mem_inter.mp (show x ∈ A ∩ S by rw [e]; exact hx)).2
  let R := fun x y : V => x = y ∨
    ∃ S : Finset V, S.card = (N u v single S).card + 1 ∧ x ∉ S ∧ y ∉ S
  have sym : ∀ x y, R x y → R y x := by
    rintro x y (rfl | ⟨S,h,hx,hy⟩)
    · exact .inl rfl
    · exact .inr ⟨S,h,hy,hx⟩
  have trans : ∀ x y z, y ∈ A → R x y → R y z → R x z := by
    intro x y z hy h1 h2
    rcases h1 with rfl | ⟨S,hS,hx,hys⟩
    · exact h2
    rcases h2 with rfl | ⟨T,hT,hyt,hz⟩
    · exact .inr ⟨S,hS,hx,hys⟩
    have strict (U : Finset V) (hu : y ∉ U) : U.card ≤ (N u v single U).card + 1 := by
      have hh := le U
      by_contra h
      exact hu (minA U (by omega) hy)
    have hu := strict (S ∪ T) (by simp [hys,hyt])
    have hi := strict (S ∩ T) (by simp [hys])
    have sub := neighbor_submod u v single S T
    have eq := card_union_add_card_inter S T
    exact .inr ⟨S ∩ T, by omega, fun h => hx (mem_inter.mp h).1,
      fun h => hz (mem_inter.mp h).2⟩
  refine ⟨A, fun x => A.filter (R x), defA, minA, ?_⟩
  intro x hx y hy
  change A.filter (R x) = A.filter (R y) ↔ R x y
  constructor
  · intro h
    have mem : y ∈ A.filter (R x) := h.symm ▸ mem_filter.mpr ⟨hy, show R y y from .inl rfl⟩
    exact (mem_filter.mp mem).2
  · intro h
    ext z
    simp only [mem_filter]
    exact and_congr_right fun _ => ⟨trans y x z hx (sym _ _ h), trans x y z hy h⟩

omit [DecidableEq V] in
theorem nmono {S T : Finset V} (h : S ⊆ T) : N u v single S ⊆ N u v single T := by
  intro y hy
  obtain ⟨i, hi, hs, hv⟩ := (memN _ _ _ _ _).mp hy
  exact (memN _ _ _ _ _).mpr ⟨i,h hi,hs,hv⟩

theorem contains (le : ∀ S : Finset V, S.card ≤ (N u v single S).card + 2)
    (A : Finset V) (eq : A.card = (N u v single A).card + 2)
    (small : ∀ S : Finset V, S.card = (N u v single S).card + 2 → A ⊆ S)
    (S : Finset V) (one : S.card = (N u v single S).card + 1) (miss : ¬ A ⊆ S) :
    (S ∪ A).card = (N u v single (S ∪ A)).card + 2 := by
  have ne : (S ∩ A).card ≠ (N u v single (S ∩ A)).card + 2 :=
    fun e => miss ((small _ e).trans inter_subset_left)
  have sub := neighbor_submod u v single S A
  have h := card_union_add_card_inter S A
  have i := le (S ∩ A)
  have j := le (S ∪ A)
  omega

#print axioms nmono
#print axioms contains
#print axioms neighbor_submod
#print axioms regions
end SharpRatio.Hall

