import Repair
import Incidence
import Factors
import CountFactors

namespace SharpRatio.Hall
open Finset Incidence
open scoped Classical
variable {E V : Type} [Fintype E] [Fintype V] [DecidableEq V]
  {u v : E → V} {p : E → Prop} {A : Finset V} {l : V → Finset V}

theorem exits (u v : E → V) (p : E → Prop) {k : ℕ}
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k) (S : Finset V) :
    S.card*k ≤ (N u v p S).card*k + (out u v p S).card := by
  have sub : univ.filter (fun i => u i ∈ S) ⊆
      univ.filter (fun i => v i ∈ N u v p S) ∪ out u v p S := by
    intro i hi
    by_cases h : v i ∈ N u v p S
    · exact mem_union_left _ (mem_filter.mpr ⟨mem_univ _,h⟩)
    exact mem_union_right _ (mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hi).2,h⟩)
  have le := (card_le_card sub).trans (card_union_le _ _)
  rwa [countRows u S k left,countRows v _ k right] at le

theorem Region.distinct (L : Region u v p A l)
    {M : Finset E} (hm : Matching u v (fun _=>True) M) (size : M.card = Fintype.card V)
    {i j : E} (pair : M.filter (fun e => ¬ p e) = {i,j}) (ne : i ≠ j) :
    l (u i) ≠ l (u j) := by
  have sub := exactTwo p hm size A L.tight (by rw [pair,card_pair ne])
  rw [pair] at sub
  have h := separate p hm size pair ne
  intro eq
  obtain ⟨S,hs,x,y⟩ := ((L.cls _ (mem_filter.mp (sub (by simp : i ∈ ({i,j} : Finset E)))).2.1
    _ (mem_filter.mp (sub (by simp : j ∈ ({i,j} : Finset E)))).2.1).mp eq).resolve_left h.1
  exact (h.2 S hs).elim x y

theorem links {B : Finset V} {r : V → Finset V}
    (L : Region u v p A l) (R : Region v u p B r) {k b : ℕ}
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k)
    (few : (univ.filter fun i => ¬ p i).card + b + 2 ≤ 3*k) :
    ∃ T S : Finset E, S ⊆ T ∧ k+2+b ≤ T.card ∧ 2*(b+2) ≤ S.card ∧
      (∀ i ∈ T, u i ∈ A ∧ v i ∈ B) ∧
      ∀ i ∈ S, ∃ j ∈ T, l (u i) ≠ l (u j) ∧ r (v i) ≠ r (v j) := by
  let D := univ.filter fun i => ¬ p i
  let T := out u v p A ∩ out v u p B
  have many : k+2+b ≤ T.card := by
    have x := exits u v p left right A
    have y := exits v u p right left B
    rw [L.tight,Nat.add_mul] at x
    rw [R.tight,Nat.add_mul] at y
    have sub : out u v p A ∪ out v u p B ⊆ D := by
      intro i hi
      exact mem_filter.mpr ⟨mem_univ _,(mem_union.mp hi).elim (outside p A) (outside p B)⟩
    have := card_le_card sub
    have := card_union_add_card_inter (out u v p A) (out v u p B)
    change D.card + b + 2 ≤ 3*k at few
    unfold T
    omega
  obtain ⟨f,hf⟩ := factors u v k left right
  let M := fun j => univ.filter fun i => f i = j
  let F := fun j => D.filter fun i => f i = j
  have eq (j) : F j = (M j).filter fun i => ¬ p i := by
    ext i
    simp [F,D,M,and_comm]
  have two (j) : 2 ≤ (F j).card := by
    have h := count p (hf j).1 (hf j).2 A
    have sub : M j ∩ out u v p A ⊆ F j := by
      rw [eq]
      intro i hi
      exact mem_filter.mpr ⟨(mem_inter.mp hi).1,outside p A (mem_inter.mp hi).2⟩
    rw [L.tight] at h
    change _ ≤ _ + (M j ∩ out u v p A).card at h
    have := card_le_card sub
    omega
  have rev (j) : Matching v u (fun _=>True) (M j) :=
    ⟨(hf j).1.1,(hf j).1.2.2,(hf j).1.2.1⟩
  have inside (j) (h : (F j).card = 2) : F j ⊆ T := by
    rw [eq] at h ⊢
    exact subset_inter (exactTwo p (hf j).1 (hf j).2 A L.tight h)
      (exactTwo p (rev j) (hf j).2 B R.tight h)
  let S := D.filter fun i => (F (f i)).card = 2
  have inc (i) (hi : i ∈ S) : i ∈ F (f i) :=
    mem_filter.mpr ⟨(mem_filter.mp hi).1,rfl⟩
  refine ⟨T,S,fun i hi => inside _ (mem_filter.mp hi).2 (inc i hi),many,
    countFactors f D two few,?_,?_⟩
  · intro i hi
    exact ⟨(mem_filter.mp (mem_inter.mp hi).1).2.1,(mem_filter.mp (mem_inter.mp hi).2).2.1⟩
  intro i hi
  have h : (F (f i)).card = 2 := (mem_filter.mp hi).2
  obtain ⟨j,hj,ne⟩ := exists_mem_ne (show 1 < (F (f i)).card by omega) i
  have pair : F (f i) = {i,j} := by
    symm
    exact eq_of_subset_of_card_le (insert_subset_iff.mpr ⟨inc i hi,singleton_subset_iff.mpr hj⟩)
      (by rw [h,card_pair ne.symm])
  rw [eq] at pair
  exact ⟨j,inside _ h hj,L.distinct (hf _).1 (hf _).2 pair ne.symm,
    R.distinct (rev _) (hf _).2 pair ne.symm⟩

#print axioms links
end SharpRatio.Hall
