import Hall
import Budgets

namespace SharpRatio
open Finset
variable {V E C : Type} [Fintype V]

def Avoid (u v : E → V) (c : E → C) :=
  ∀ M : Finset E, Hall.Matching u v (fun _ => True) M →
    M.card = Fintype.card V → ¬ Set.InjOn c ↑M

variable [Fintype E] [DecidableEq V] {u v : E → V} {c : E → C}

theorem Avoid.noPerfect (h : Avoid u v c) {M : Finset E}
    (hm : Hall.Matching u v (Budgets.single univ c) M) :
    M.card < Fintype.card V := by
  have le := card_le_univ (M.image u)
  rw [card_image_of_injOn hm.2.1] at le
  refine lt_of_le_of_ne le ?_
  intro eq
  apply h M ⟨fun _ _ => trivial, hm.2⟩ eq
  exact fun a _ b hb he => hm.1 b hb a (mem_univ _) he

/-- Two extra edges of distinct colors would give a rainbow completion if
they repaired every Hall obstruction in the single-edge subgraph. -/
theorem Avoid.agree (h : Avoid u v c) {i j : E}
    (hall : ∀ S : Finset V, S.card ≤
      (Hall.N u v (fun e => Budgets.single univ c e ∨ e = i ∨ e = j) S).card) :
    c i = c j := by
  obtain ⟨M, hm, large⟩ := Hall.defect u v
    (fun e => Budgets.single univ c e ∨ e = i ∨ e = j) (d := 0) hall
  have le := card_le_univ (M.image u)
  rw [card_image_of_injOn hm.2.1] at le
  by_contra diff
  apply h M ⟨fun _ _ => trivial, hm.2⟩ (le_antisymm le large)
  intro a ha b hb he
  rcases hm.1 a ha with s | rfl | rfl
  · exact (s b (mem_univ _) he.symm).symm
  · rcases hm.1 b hb with s | rfl | rfl
    · exact s _ (mem_univ _) he
    · rfl
    · exact (diff he).elim
  · rcases hm.1 b hb with s | rfl | rfl
    · exact s _ (mem_univ _) he
    · exact (diff he.symm).elim
    · rfl

#print axioms Avoid.noPerfect
#print axioms Avoid.agree
end SharpRatio
