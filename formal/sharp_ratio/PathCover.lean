import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Charging
import Merging

namespace SharpRatio.Merging
open Finset

variable {V E C I : Type}
    (G : Network V E C) (edges : Finset E)

/-- A walk that goes from outside to inside has a forward crossing. -/
theorem crossing {a b : V} (path : G.Reach (· ∈ edges) a b)
    (inside : V → Prop) (start : ¬ inside a) (finish : inside b) :
    ∃ e ∈ edges, ¬ inside (G.src e) ∧ inside (G.dst e) := by
  induction path with
  | nil => exact False.elim (start finish)
  | @step e _ he ih =>
    by_cases h : inside (G.src e)
    · exact ih h
    · exact ⟨e,he,h,finish⟩

variable [DecidableEq V] [DecidableEq E]

/-- An arbitrary family of arc sets is allowed. It suffices for each
to support a walk from x to y visiting the union of the shores. -/
theorem pathCover (x y : V) (S : Finset V) (L : Finset (Finset V))
    (part : partition S L) (left : x ∉ S) (right : y ∉ S)
    (reachable : ∀ v ∈ S, G.Reach (· ∈ edges) x v)
    (matching : I → Finset E) (valid : ∀ i, matching i ⊆ edges)
    (visit : ∀ i, ∃ w ∈ S, G.Reach (· ∈ matching i) x w ∧
      G.Reach (· ∈ matching i) w y) :
    ∃ R, partition S R ∧ separate (boundary edges G.src G.dst) R ∧
      cost (boundary edges G.src G.dst) R ≤ cost (boundary edges G.src G.dst) L ∧
      ∀ i, ∃ A ∈ R, 2 ≤ ((matching i) ∩ boundary edges G.src G.dst A).card := by
  classical
  let visits := fun i => S.filter (fun v => G.Reach (· ∈ matching i) x v ∧
    G.Reach (· ∈ matching i) v y)
  refine merge_cover edges G.src G.dst S L part ?_ visits matching ?_ ?_
  · rintro A sub ⟨w,hw⟩
    obtain ⟨e,he,src,dst⟩ := crossing G edges (reachable w (sub hw))
      (· ∈ A) (fun h => left (sub h)) hw
    exact ⟨e, mem_filter.mpr ⟨he,.inr ⟨dst,src⟩⟩⟩
  · intro i
    obtain ⟨w,hw,p⟩ := visit i
    exact ⟨w,hw,mem_filter.mpr ⟨hw,p⟩⟩
  · rintro i A sub ⟨w,hw,vis⟩
    obtain ⟨_,p,q⟩ := mem_filter.mp vis
    obtain ⟨e,he,se,de⟩ := crossing G _ p (· ∈ A) (fun h => left (sub h)) hw
    obtain ⟨f,hf,sf,df⟩ := crossing G _ q (· ∉ A) (fun h => h hw)
      (fun h => right (sub h))
    have me : e ∈ matching i ∩ boundary edges G.src G.dst A :=
      mem_inter.mpr ⟨he,mem_filter.mpr ⟨valid i he,.inr ⟨de,se⟩⟩⟩
    have mf : f ∈ matching i ∩ boundary edges G.src G.dst A :=
      mem_inter.mpr ⟨hf,mem_filter.mpr ⟨valid i hf,.inl ⟨not_not.mp sf,df⟩⟩⟩
    exact one_lt_card.mpr ⟨e,me,f,mf,fun h => df (h ▸ de)⟩

#print axioms pathCover

def incoming (A : Finset V) := edges.filter fun e => G.dst e ∈ A ∧ G.src e ∉ A

omit [DecidableEq E] in
/-- Arc counts include multiplicities because each copy has its own ID. -/
theorem balanced (A : Finset V)
    (bal : ∀ v ∈ A, (edges.filter (fun e => G.src e = v)).card =
      (edges.filter (fun e => G.dst e = v)).card) :
    (boundary edges G.src G.dst A).card = 2 * (incoming G edges A).card := by
  have card (P : E → Prop) [DecidablePred P] :
      (edges.filter P).card = ∑ i ∈ edges, if P i then 1 else 0 := by
    rw [← Finset.sum_filter]
    simp
  have count (f : E → V) :
      (∑ v ∈ A, (edges.filter (fun e => f e = v)).card) =
      ∑ e ∈ edges, if f e ∈ A then 1 else 0 := by
    simp only [card]
    rw [Finset.sum_comm]
    apply sum_congr rfl
    intro i _
    by_cases hi : f i ∈ A
    · rw [sum_eq_single_of_mem (f i) hi]
      · simp [hi]
      · intro b _ ne
        simp [Ne.symm ne]
    · rw [ite_eq_right hi]
      apply sum_eq_zero
      intro b hb
      have ne : f i ≠ b := fun eq => hi (eq.symm ▸ hb)
      simp [ne]
  have h := sum_congr (s₁ := A) rfl bal
  rw [count G.src, count G.dst] at h
  have eq : (boundary edges G.src G.dst A).card +
        (∑ e ∈ edges, if G.dst e ∈ A then 1 else 0) =
      (incoming G edges A).card + (incoming G edges A).card +
        (∑ e ∈ edges, if G.src e ∈ A then 1 else 0) := by
    unfold boundary incoming
    simp only [card, ← Finset.sum_add_distrib]
    apply sum_congr rfl
    intro i _
    by_cases a : G.src i ∈ A <;> by_cases b : G.dst i ∈ A <;> simp [a,b]
  omega

#print axioms balanced
/-- The directed form of Lemma 3. The sets indexed by I need only
contain walks through the chosen union. -/
theorem lemma3 (x y : V) (S : Finset V) (L : Finset (Finset V))
    (part : partition S L) (left : x ∉ S) (right : y ∉ S)
    (reachable : ∀ v ∈ S, G.Reach (· ∈ edges) x v)
    (bal : ∀ v ∈ S, (edges.filter (fun e => G.src e = v)).card =
      (edges.filter (fun e => G.dst e = v)).card)
    (matching : I → Finset E) (valid : ∀ i, matching i ⊆ edges)
    (visit : ∀ i, ∃ w ∈ S, G.Reach (· ∈ matching i) x w ∧
      G.Reach (· ∈ matching i) w y) :
    ∃ R, partition S R ∧ separate (boundary edges G.src G.dst) R ∧
      cost (boundary edges G.src G.dst) R ≤ ∑ A ∈ L, (2*(incoming G edges A).card-1) ∧
      (∀ A ∈ R, (boundary edges G.src G.dst A).Nonempty) ∧
      ∀ i, ∃ A ∈ R, 2 ≤ ((matching i) ∩ boundary edges G.src G.dst A).card := by
  obtain ⟨R,hp,dis,c,hits⟩ := pathCover G edges x y S L part left right reachable
    matching valid visit
  refine ⟨R,hp,dis,le_trans c (le_of_eq ?_),?_,hits⟩
  · unfold cost
    apply sum_congr rfl
    intro A ha
    rw [balanced G edges A (fun v hv => bal v ((part.1 v).mpr ⟨A,ha,hv⟩))]
  · intro A ha
    obtain ⟨w,hw⟩ := hp.2.1 A ha
    have sub : A ⊆ S := fun v hv => (hp.1 v).mpr ⟨A,ha,hv⟩
    obtain ⟨e,he,s,d⟩ := crossing G edges (reachable w (sub hw))
      (· ∈ A) (fun h => left (sub h)) hw
    exact ⟨e,mem_filter.mpr ⟨he,.inr ⟨d,s⟩⟩⟩

#print axioms lemma3
end SharpRatio.Merging
