import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card

namespace SharpRatio.Merging
open Finset
variable {V E : Type} [DecidableEq V] [DecidableEq E]

def cost (b : Finset V → Finset E) (L : Finset (Finset V)) : Nat :=
  ∑ A ∈ L, ((b A).card - 1)

def partition (S : Finset V) (L : Finset (Finset V)) : Prop :=
  (∀ v, v ∈ S ↔ ∃ A ∈ L, v ∈ A) ∧
  (∀ A ∈ L, A.Nonempty) ∧
  ∀ A ∈ L, ∀ B ∈ L, A ≠ B → ∀ v ∈ A, v ∉ B

def separate (b : Finset V → Finset E) (L : Finset (Finset V)) : Prop :=
  ∀ A ∈ L, ∀ B ∈ L, A ≠ B → ∀ e ∈ b A, e ∉ b B

theorem merge (b : Finset V → Finset E) (S : Finset V)
    (positive : ∀ A ⊆ S, A.Nonempty → (b A).Nonempty)
    (cancel : ∀ A B, (∀ v ∈ A, v ∉ B) →
      b (A ∪ B) ⊆ (b A \ b B) ∪ (b B \ b A))
    (L : Finset (Finset V)) (part : partition S L) :
    ∃ R, partition S R ∧ separate b R ∧ cost b R ≤ cost b L := by
  classical
  by_cases done : separate b L
  · exact ⟨L, part, done, Nat.le_refl _⟩
  unfold separate at done
  simp only [not_forall, not_not] at done
  obtain ⟨A,hA,B,hB,ne,e,ha,hb⟩ := done
  let D := (L.erase A).erase B
  let K := insert (A ∪ B) D
  have mem (X : Finset V) : X ∈ K ↔ X = A ∪ B ∨ X ≠ B ∧ X ≠ A ∧ X ∈ L := by
    simp [K,D]
  obtain ⟨cover,pos,dis⟩ := part
  have pk : partition S K := by
    unfold partition
    simp only [mem]
    refine ⟨?_, ?_, ?_⟩
    · intro v
      rw [cover]
      constructor
      · rintro ⟨X,hx,hv⟩
        by_cases a : X = A
        · exact ⟨A ∪ B, Or.inl rfl, mem_union.mpr (.inl (a ▸ hv))⟩
        by_cases t : X = B
        · exact ⟨A ∪ B, Or.inl rfl, mem_union.mpr (.inr (t ▸ hv))⟩
        exact ⟨X,.inr ⟨t,a,hx⟩,hv⟩
      · rintro ⟨X,(rfl|⟨_,_,hx⟩),hv⟩
        · rcases mem_union.mp hv with l|r
          · exact ⟨A,hA,l⟩
          · exact ⟨B,hB,r⟩
        exact ⟨X,hx,hv⟩
    · rintro X (rfl|⟨_,_,hx⟩)
      · exact (pos A hA).mono subset_union_left
      exact pos X hx
    · rintro X (rfl|⟨xb,xa,hx⟩) Y (rfl|⟨yb,ya,hy⟩) diff v hv hv'
      · exact diff rfl
      · rcases mem_union.mp hv with l|r
        · exact dis Y hy A hA ya v hv' l
        · exact dis Y hy B hB yb v hv' r
      · rcases mem_union.mp hv' with l|r
        · exact dis X hx A hA xa v hv l
        · exact dis X hx B hB xb v hv r
      exact dis X hx Y hy diff v hv hv'
  have lt : cost b K < cost b L := by
    let f := fun X => (b X).card - 1
    have h1 := sum_erase_add L f hA
    have h2 := sum_erase_add (L.erase A) f (show B ∈ L.erase A from
      mem_erase.mpr ⟨Ne.symm ne,hB⟩)
    have no : A ∪ B ∉ D := by
      intro bad
      obtain ⟨_,hh⟩ := mem_erase.mp bad
      obtain ⟨neq,h⟩ := mem_erase.mp hh
      obtain ⟨v,hv⟩ := pos A hA
      exact dis _ h A hA neq v (mem_union.mpr (.inl hv)) hv
    have bound := card_le_card (cancel A B (dis A hA B hB ne))
    have sub := card_union_le (b A \ b B) (b B \ b A)
    have l := card_lt_card (show b A \ b B ⊂ b A from
      ⟨sdiff_subset, fun h => (mem_sdiff.mp (h ha)).2 hb⟩)
    have r := card_lt_card (show b B \ b A ⊂ b B from
      ⟨sdiff_subset, fun h => (mem_sdiff.mp (h hb)).2 ha⟩)
    have p := card_pos.mpr (positive (A ∪ B)
      (fun v hv => (pk.1 v).mpr ⟨_,mem_insert_self _ _,hv⟩)
      ((pos A hA).mono subset_union_left))
    unfold cost
    rw [show K = insert (A ∪ B) D from rfl, sum_insert no]
    unfold D
    simp only [f] at h1 h2
    omega
  obtain ⟨R,hp,hs,hc⟩ := merge b S positive cancel K pk
  exact ⟨R,hp,hs,Nat.le_trans hc (Nat.le_of_lt lt)⟩
termination_by cost b L
decreasing_by exact lt

/-- Parallel edge copies are indexed separately by E. -/
def boundary (edges : Finset E) (u v : E → V) (A : Finset V) : Finset E :=
  edges.filter fun e => (u e ∈ A ∧ v e ∉ A) ∨ (v e ∈ A ∧ u e ∉ A)

theorem cancel_boundary (edges : Finset E) (u v : E → V)
    (A B : Finset V) (dis : ∀ w ∈ A, w ∉ B) :
    boundary edges u v (A ∪ B) ⊆
      (boundary edges u v A \ boundary edges u v B) ∪
      (boundary edges u v B \ boundary edges u v A) := by
  intro e h
  have l := dis (u e)
  have r := dis (v e)
  simp only [boundary, mem_filter, mem_union, mem_sdiff] at h ⊢
  grind

/-- If every matching visits the union and visiting any nonempty subshore
forces two hits, the merged boundaries give a disjoint cover. -/
theorem merge_cover {I : Type} (edges : Finset E) (u v : E → V)
    (S : Finset V) (L : Finset (Finset V)) (part : partition S L)
    (positive : ∀ A ⊆ S, A.Nonempty → (boundary edges u v A).Nonempty)
    (visits : I → Finset V) (matching : I → Finset E)
    (hit : ∀ i, ∃ w ∈ S, w ∈ visits i)
    (cross : ∀ i A, A ⊆ S → (∃ w ∈ A, w ∈ visits i) →
      2 ≤ ((matching i) ∩ boundary edges u v A).card) :
    ∃ R, partition S R ∧ separate (boundary edges u v) R ∧
      cost (boundary edges u v) R ≤ cost (boundary edges u v) L ∧
      ∀ i, ∃ A ∈ R, 2 ≤ ((matching i) ∩ boundary edges u v A).card := by
  obtain ⟨R,p,d,c⟩ := merge _ S positive (cancel_boundary edges u v) L part
  refine ⟨R,p,d,c,?_⟩
  intro i
  obtain ⟨w,hs,hv⟩ := hit i
  obtain ⟨A,ha,hw⟩ := (p.1 w).mp hs
  exact ⟨A,ha,cross i A (fun z hz => (p.1 z).mpr ⟨A,ha,hz⟩) ⟨w,hw,hv⟩⟩

#print axioms merge
#print axioms merge_cover
end SharpRatio.Merging
