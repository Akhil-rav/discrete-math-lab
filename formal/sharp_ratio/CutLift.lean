import Contraction
import Merging

namespace SharpRatio.CutLift
open Finset Merging
open scoped Classical
variable {E V C I : Type} [Fintype E] [Fintype V] [DecidableEq V]
  (u v : E → V)

noncomputable def rightNode (M : Finset E) (z : V) : Option V :=
  if h : ∃ i ∈ M, v i = z then some (u h.choose) else none

noncomputable def shore (M : Finset E) (A : Finset (Option V)) : Finset (V ⊕ V) :=
  univ.filter fun z => Sum.elim some (rightNode u v M) z ∈ A

noncomputable def original (S : Finset (V ⊕ V)) : Finset E :=
  boundary univ (fun e => Sum.inl (u e)) (fun e => Sum.inr (v e)) S

theorem boundary_eq (c : E → C) (M : Finset E) (x : V) (A : Finset (Option V)) :
    original u v (shore u v M A) =
      boundary univ (contract u v c M x).src (contract u v c M x).dst A := by
  ext e
  simp only [original, boundary, mem_filter, mem_univ, true_and, shore, Sum.elim_inl, Sum.elim_inr]
  rfl

theorem familyExact [DecidableEq E] (c : E → C) (M : Finset E) (x : V)
    (D : Finset (Finset (Option V))) {matching : I → Finset E}
    (dis : separate (boundary univ (contract u v c M x).src (contract u v c M x).dst) D)
    (ne : ∀ A ∈ D, (boundary univ (contract u v c M x).src (contract u v c M x).dst A).Nonempty)
    (hits : ∀ i, ∃ A ∈ D, 2 ≤ (matching i ∩ boundary univ (contract u v c M x).src
      (contract u v c M x).dst A).card) :
    ∃ L : Finset (Finset (V ⊕ V)), separate (original u v) L ∧
      cost (original u v) L = cost (boundary univ (contract u v c M x).src
        (contract u v c M x).dst) D ∧
      (∀ A ∈ L, (original u v A).Nonempty) ∧
      ∀ i, ∃ A ∈ L, 2 ≤ (matching i ∩ original u v A).card := by
  classical
  let F := shore u v M
  have eq := boundary_eq u v c M x
  have inj : Set.InjOn F ↑D := by
    intro A ha B hb same
    by_contra diff
    obtain ⟨e,he⟩ := ne A ha
    have copy := he
    rw [← eq A] at copy
    change e ∈ original u v (F A) at copy
    rw [same] at copy
    exact dis A ha B hb diff e he (eq B ▸ copy)
  refine ⟨D.image F,?_,?_,?_,?_⟩
  · rintro _ ha _ hb diff
    obtain ⟨A,hA,rfl⟩ := mem_image.mp ha
    obtain ⟨B,hB,rfl⟩ := mem_image.mp hb
    unfold F
    rw [eq,eq]
    exact dis A hA B hB (fun h => diff (congrArg F h))
  · unfold cost
    rw [sum_image inj]
    simp only [F,eq]
  · rintro _ ha
    obtain ⟨A,hA,rfl⟩ := mem_image.mp ha
    exact (eq A).symm ▸ ne A hA
  intro i
  obtain ⟨A,ha,h⟩ := hits i
  exact ⟨F A,mem_image_of_mem _ ha,(eq A).symm ▸ h⟩

theorem family [DecidableEq E] (c : E → C) (M : Finset E) (x : V)
    (D : Finset (Finset (Option V))) {matching : I → Finset E}
    (dis : separate (boundary univ (contract u v c M x).src (contract u v c M x).dst) D)
    (ne : ∀ A ∈ D, (boundary univ (contract u v c M x).src (contract u v c M x).dst A).Nonempty)
    (hits : ∀ i, ∃ A ∈ D, 2 ≤ (matching i ∩ boundary univ (contract u v c M x).src
      (contract u v c M x).dst A).card) :
    ∃ L : Finset (Finset (V ⊕ V)), separate (original u v) L ∧
      cost (original u v) L ≤ cost (boundary univ (contract u v c M x).src
        (contract u v c M x).dst) D ∧
      (∀ A ∈ L, (original u v A).Nonempty) ∧
      ∀ i, ∃ A ∈ L, 2 ≤ (matching i ∩ original u v A).card := by
  obtain ⟨L,sep,eq,nonempty,hit⟩ := familyExact u v c M x D dis ne hits
  exact ⟨L,sep,eq.le,nonempty,hit⟩

#print axioms familyExact
#print axioms boundary_eq
#print axioms family
end SharpRatio.CutLift
