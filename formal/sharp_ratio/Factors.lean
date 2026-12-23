import Hall

namespace SharpRatio.Hall
open Finset
variable {V E : Type} [Fintype V] [DecidableEq V] (u v : E → V)

omit [Fintype V] in
private theorem rows (T : Finset E) (S : Finset V) (k : ℕ)
    (reg : ∀ a, (T.filter (fun i => u i = a)).card = k) :
    (T.filter (fun i => u i ∈ S)).card = S.card * k := by
  classical
  let row := fun a => T.filter (fun i => u i = a)
  have eq : T.filter (fun i => u i ∈ S) = S.biUnion row := by
    ext i
    simp [row, and_comm]
  have dis : (↑S : Set V).PairwiseDisjoint row := by
    intro a _ b _ ne
    exact disjoint_left.mpr fun i ha hb => ne
      ((mem_filter.mp ha).2.symm.trans (mem_filter.mp hb).2)
  rw [eq,card_biUnion dis]
  simp [row,reg]

private theorem remove [DecidableEq E] (T M : Finset E) (k : ℕ)
    (reg : ∀ a, (T.filter (fun i => u i = a)).card = k+1)
    (sub : M ⊆ T) (inj : Set.InjOn u ↑M) (size : M.card = Fintype.card V) :
    ∀ a, ((T \ M).filter (fun i => u i = a)).card = k := by
  intro a
  have all : M.image u = univ := eq_of_subset_of_card_le (subset_univ _) (by
    rw [card_image_of_injOn inj, card_univ, size])
  obtain ⟨i, hi, rfl⟩ := mem_image.mp (show a ∈ M.image u by rw [all]; exact mem_univ _)
  have eq : (T \ M).filter (fun j => u j = u i) = (T.filter (fun j => u j = u i)).erase i := by
    ext j
    simp only [mem_filter, mem_sdiff, mem_erase]
    exact ⟨fun h => ⟨fun e => h.1.2 (e.symm ▸ hi),h.1.1,h.2⟩,
      fun h => ⟨⟨h.2.1,fun hj => h.1 (inj hj hi h.2.2)⟩,h.2.2⟩⟩
  rw [eq, card_erase_of_mem (show i ∈ T.filter (fun j => u j = u i) from mem_filter.mpr ⟨sub hi,rfl⟩),reg,Nat.add_sub_cancel]

private theorem partitionEdges [DecidableEq E] (k : ℕ) (T : Finset E)
    (left : ∀ a, (T.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (T.filter (fun i => v i = a)).card = k) :
    ∃ f : E → ℕ, (∀ i ∈ T, f i < k) ∧ ∀ j < k,
      Matching u v (fun _ => True) (T.filter (fun i => f i = j)) ∧
      (T.filter (fun i => f i = j)).card = Fintype.card V := by
  induction k generalizing T with
  | zero =>
    refine ⟨fun _ => 0, ?_, fun j hj => by omega⟩
    intro i hi
    have := card_pos.mpr (show (T.filter (fun j => u j = u i)).Nonempty from
      ⟨i,mem_filter.mpr ⟨hi,rfl⟩⟩)
    rw [left] at this
    omega
  | succ k ih =>
    have hall : ∀ S : Finset V, S.card ≤ (N u v (fun i => i ∈ T) S).card + 0 := by
      intro S
      let W := N u v (fun i => i ∈ T) S
      have sub : T.filter (fun i => u i ∈ S) ⊆ T.filter (fun i => v i ∈ W) := by
        intro i hi
        obtain ⟨h,g⟩ := mem_filter.mp hi
        exact mem_filter.mpr ⟨h,(memN _ _ _ _ _).mpr ⟨i,g,h,rfl⟩⟩
      have le := card_le_card sub
      rw [rows u T S _ left, rows v T W _ right] at le
      exact Nat.le_of_mul_le_mul_right le (by omega)
    obtain ⟨M,⟨sub,inj,inj'⟩,sz⟩ := defect u v _ hall
    have le := card_le_univ (M.image u)
    rw [card_image_of_injOn inj] at le
    have size : M.card = Fintype.card V := by omega
    obtain ⟨f,hf,good⟩ := ih (T \ M) (remove u T M k left sub inj size)
      (remove v T M k right sub inj' size)
    let g := fun i => if i ∈ M then k else f i
    refine ⟨g,?_,?_⟩
    · intro i hi
      by_cases h : i ∈ M
      · simp [g,h]
      · simpa [g,h] using Nat.lt_succ_of_lt (hf i (mem_sdiff.mpr ⟨hi,h⟩))
    intro j hj
    by_cases e : j = k
    · subst j
      have eq : T.filter (fun i => g i = k) = M := by
        ext i
        by_cases h : i ∈ M
        · simp [g,h,sub i h]
        by_cases t : i ∈ T
        · simp [g,h,t,ne_of_lt (hf i (mem_sdiff.mpr ⟨t,h⟩))]
        simp [t,h]
      rw [eq]
      exact ⟨⟨fun _ _ => trivial,inj,inj'⟩,size⟩
    have eq : T.filter (fun i => g i = j) = (T \ M).filter (fun i => f i = j) := by
      ext i
      by_cases h : i ∈ M <;> simp [g,h,Ne.symm e]
    rw [eq]
    exact good j (by omega)

theorem factors [Fintype E] (k : ℕ)
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k) :
    ∃ f : E → Fin k, ∀ j, Matching u v (fun _ => True) (univ.filter (fun i => f i = j)) ∧
      (univ.filter (fun i => f i = j)).card = Fintype.card V := by
  classical
  obtain ⟨f,h,g⟩ := partitionEdges u v k univ left right
  refine ⟨fun i => ⟨f i,h i (mem_univ _)⟩,fun j => ?_⟩
  simpa only [Fin.ext_iff] using g j.val j.isLt

#print axioms factors
end SharpRatio.Hall
