import Avoidance
import Charging

namespace SharpRatio
open Finset Hall
open scoped Classical
variable {E V C : Type} [Fintype E] [Fintype V] [DecidableEq V]
  {u v : E → V} {c : E → C} {M : Finset E}

/-- Keep loops in the ambient edge type. A matched right endpoint
is identified with its left partner. The free right endpoint is none. -/
noncomputable def contract (u v : E → V) (c : E → C) (M : Finset E) (x : V) :
    Network (Option V) E C where
  src e := some (u e)
  dst e := if h : ∃ i ∈ M, v i = v e then some (u h.choose) else none
  color := c
  root := some x
  exitAt _ _ := False
  keep _ := True

theorem contraction (hm : Matching u v (Budgets.single univ c) M)
    (size : M.card + 1 = Fintype.card V) (avoid : Avoid u v c) :
    ∃ x : V, x ∉ M.image u ∧
      (∀ P, (contract u v c M x).Palette P →
        ¬ (contract u v c M x).Reach P (some x) none) ∧
      (∀ F, Matching u v (fun _ => True) F → F.card = Fintype.card V →
        (contract u v c M x).Reach (· ∈ F) (some x) none) := by
  classical
  have card : (M.image u).card + 1 = Fintype.card V := by
    rwa [card_image_of_injOn hm.2.1]
  obtain ⟨x,hx⟩ := card_pos.mp (show 0 < ((M.image u)ᶜ).card by
    have := card_add_card_compl (M.image u); omega)
  have free := mem_compl.mp hx
  have all : insert x (M.image u) = univ := eq_univ_of_card _ (by
    rw [card_insert_of_notMem free]; exact card)
  let G := contract u v c M x
  have dst (e i : E) (hi : i ∈ M) (eq : v i = v e) : G.dst e = some (u i) := by
    have h : ∃ i ∈ M, v i = v e := ⟨i,hi,eq⟩
    simp only [G,contract,dite_eq_left h]
    rw [hm.2.2 h.choose_spec.1 hi (h.choose_spec.2.trans eq.symm)]
  refine ⟨x,free,?_,?_⟩
  · intro P palette path
    let p := fun e => e ∈ M ∨ P e
    have hall : ∀ S : Finset V, S.card ≤ (N u v p S).card + 0 := by
      intro S
      by_contra bad
      let D := M.filter fun i => u i ∈ S
      have sub : D.image v ⊆ N u v p S := by
        intro y hy
        obtain ⟨i,hi,rfl⟩ := mem_image.mp hy
        exact (memN _ _ _ _ _).mpr ⟨i,(mem_filter.mp hi).2,.inl (mem_filter.mp hi).1,rfl⟩
      have bound := card_le_card sub
      rw [card_image_of_injOn (hm.2.2.mono (coe_subset.mpr (filter_subset _ _)))] at bound
      have inc : S ⊆ insert x (D.image u) := by
        intro y hy
        rcases mem_insert.mp (show y ∈ insert x (M.image u) by rw [all]; simp) with h|h
        · exact mem_insert.mpr (.inl h)
        obtain ⟨i,hi,rfl⟩ := mem_image.mp h
        exact mem_insert.mpr (.inr (mem_image_of_mem _ (mem_filter.mpr ⟨hi,hy⟩)))
      have le := (card_le_card inc).trans (card_insert_le _ _)
      change D.card ≤ _ at bound
      have im : (D.image u).card ≤ D.card := card_image_le (s:=D) (f:=u)
      have start : x ∈ S := by
        by_contra no
        have small : S ⊆ D.image u := fun y hy =>
          (mem_insert.mp (inc hy)).resolve_left (fun h => no (h ▸ hy))
        have smallLe : S.card ≤ (D.image u).card := card_le_card small
        omega
      have eq := eq_of_subset_of_card_le sub (by
        rw [card_image_of_injOn (hm.2.2.mono (coe_subset.mpr (filter_subset _ _)))]; change _ ≤ D.card; omega)
      have closed : ∀ z, G.Reach P (some x) z → ∃ y ∈ S, z = some y := by
        intro z hz
        induction hz with
        | nil => exact ⟨x,start,rfl⟩
        | @step e _ he ih =>
          obtain ⟨y,hy,h⟩ := ih
          have ue : u e = y := Option.some.inj h
          have ve : v e ∈ N u v p S := (memN _ _ _ _ _).mpr ⟨e,ue.symm ▸ hy,.inr he,rfl⟩
          rw [← eq] at ve
          obtain ⟨i,hi,hv⟩ := mem_image.mp ve
          exact ⟨u i,(mem_filter.mp hi).2,dst e i (mem_filter.mp hi).1 hv⟩
      obtain ⟨_,_,h⟩ := closed none path
      contradiction
    obtain ⟨F,hF,le⟩ := defect u v p hall
    have mx := card_le_univ (F.image u)
    rw [card_image_of_injOn hF.2.1] at mx
    apply avoid F ⟨fun _ _ => trivial,hF.2⟩ (by omega)
    intro i hi j hj eq
    rcases hF.1 i hi with a|a
    · exact (hm.1 i a j (mem_univ _) eq.symm).symm
    rcases hF.1 j hj with b|b
    · exact hm.1 j b i (mem_univ _) eq
    exact palette i j a b eq
  intro F hF sz
  by_contra no
  let S := univ.filter fun y => G.Reach (· ∈ F) (some x) (some y)
  let D := F.filter fun e => u e ∈ S
  let T := M.filter fun i => u i ∈ S
  have onto : F.image u = univ := eq_univ_of_card _ (by rw [card_image_of_injOn hF.2.1,sz])
  have sub : S ⊆ D.image u := by
    intro y hy
    obtain ⟨i,hi,rfl⟩ := mem_image.mp (show y ∈ F.image u by rw [onto]; simp)
    exact mem_image_of_mem _ (mem_filter.mpr ⟨hi,hy⟩)
  have sub' : D.image v ⊆ T.image v := by
    intro y hy
    obtain ⟨e,he,rfl⟩ := mem_image.mp hy
    have step : G.Reach (· ∈ F) (some x) (G.dst e) :=
      .step (mem_filter.mp (mem_filter.mp he).2).2 (mem_filter.mp he).1
    by_cases h : ∃ i ∈ M, v i = v e
    · obtain ⟨i,hi,eq⟩ := h
      rw [dst e i hi eq] at step
      exact mem_image.mpr ⟨i,mem_filter.mpr ⟨hi,mem_filter.mpr ⟨mem_univ _,step⟩⟩,eq⟩
    simp only [G,contract,dite_eq_right h] at step
    exact False.elim (no step)
  have ssub : T.image u ⊂ S := by
    refine ⟨?_,fun h => free ?_⟩
    · intro y hy
      obtain ⟨i,hi,rfl⟩ := mem_image.mp hy
      exact (mem_filter.mp hi).2
    exact image_mono u (show T ⊆ M from filter_subset _ _)
      (h (mem_filter.mpr ⟨mem_univ _,.nil⟩))
  have a := (card_le_card sub).trans card_image_le
  have b := (card_le_card sub').trans card_image_le
  have d := card_lt_card ssub
  rw [card_image_of_injOn (hF.2.2.mono (coe_subset.mpr (filter_subset _ _)))] at b
  rw [card_image_of_injOn (hm.2.1.mono (coe_subset.mpr (filter_subset _ _)))] at d
  change D.card ≤ T.card at b
  change T.card < S.card at d
  omega

#print axioms contraction
end SharpRatio
