import Links
import LinkGrid

namespace SharpRatio
open Finset Hall Incidence
open scoped Classical
variable {E V C : Type} [Fintype E] [Fintype V] [DecidableEq V] [DecidableEq C]

private theorem twoBound (u v : E → V) (p : E → Prop) {k : ℕ}
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k)
    (few : (univ.filter fun i => ¬ p i).card < 3*k) (S : Finset V) :
    S.card ≤ (N u v p S).card + 2 := by
  have sub : out u v p S ⊆ univ.filter fun i => ¬ p i :=
    fun i hi => mem_filter.mpr ⟨mem_univ _,outside p S hi⟩
  have := card_le_card sub
  have := exits u v p left right S
  by_contra bad
  have := Nat.mul_le_mul_right k (show (N u v p S).card + 3 ≤ S.card by omega)
  rw [Nat.add_mul] at this
  omega

/-- Lemma 2. Edge indices distinguish parallel copies. The two parts
are separately indexed by V. No factorization or auxiliary regions are inputs. -/
theorem singletonAlmost (u v : E → V) (c : E → C)
    {k s : ℕ} (hk : 3 ≤ k) (low : 2*s ≤ k-2)
    (hd : Budgets.deficit univ c = k+s)
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k)
    (avoid : Avoid u v c) :
    ∃ M, Matching u v (Budgets.single univ c) M ∧ M.card + 1 = Fintype.card V := by
  let p := Budgets.single univ c
  have few := Budgets.few univ c hd low hk
  have eq : univ.filter (fun i => ¬ p i) = Budgets.repeated univ c := by
    ext i
    rw [Budgets.repeated_iff _ _ (mem_univ i),mem_filter,and_iff_right (mem_univ i)]
  rw [← eq] at few
  have le := twoBound u v p left right few.1
  have rev := twoBound v u p right left few.1
  suffices hall : ∀ S : Finset V, S.card ≤ (N u v p S).card + 1 by
    obtain ⟨M,hm,size⟩ := defect u v p hall
    have := avoid.noPerfect hm
    exact ⟨M,hm,by omega⟩
  intro W
  by_contra bad
  have w : W.card = (N u v p W).card + 2 := by have := le W; omega
  have z : ((N u v p W)ᶜ).card = (N v u p (N u v p W)ᶜ).card + 2 := by
    have := dual u v p W
    have := rev (N u v p W)ᶜ
    have := card_add_card_compl (N u v p W)
    omega
  obtain ⟨A,l,a,b,d⟩ := regions u v p le ⟨W,w⟩
  obtain ⟨B,r,e,f,g⟩ := regions v u p rev ⟨_,z⟩
  have L : Region u v p A l := ⟨le,a,b,d⟩
  have R : Region v u p B r := ⟨rev,e,f,g⟩
  obtain ⟨T,S,sub,many,used,inc,mate⟩ := links L R left right few.2
  apply linkGrid (l ∘ u) (r ∘ v) c T S sub _ mate hk many used
  intro i hi j hj dl dr
  exact avoid.agree (repair L R (inc i hi).1 (inc j hj).1 (inc i hi).2 (inc j hj).2 dl dr)

#print axioms singletonAlmost
end SharpRatio
