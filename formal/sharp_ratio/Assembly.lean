import Sums
import Bounds
import Hall
import Budgets

namespace SharpRatio
open Finset
open scoped Classical
variable {V E C X : Type} [Fintype E] [Fintype V]

theorem singletonNear [DecidableEq V] [DecidableEq C] (u v : E → V) (c : E → C)
    {k s : ℕ} (hk : 3 ≤ k) (low : 2*s ≤ k-2)
    (hd : Budgets.deficit univ c = k+s)
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k) :
    ∃ M, Hall.Matching u v (Budgets.single univ c) M ∧ Fintype.card V ≤ M.card + 2 := by
  apply Hall.near u v _ k left right
  have eq : univ.filter (fun i => ¬ Budgets.single univ c i) = Budgets.repeated univ c := by
    ext i
    rw [Budgets.repeated_iff _ _ (mem_univ i), mem_filter, and_iff_right (mem_univ i)]
  rw [eq]
  exact (Budgets.few univ c hd low hk).1

omit [Fintype V] in
theorem directedBound [Fintype X] (G : Network V E C) (S : G.Setup) (tail : X → V)
    (onto : ∀ t c, G.exitAt t c → ∃ x, tail x = t)
    {k s δ : ℕ}
    (budget : Fintype.card X + (univ.filter (fun f => ¬ G.keep f)).card ≤ k+s)
    (first : δ + G.untouched.card + 1 + 2*k ≤ 2*(Fintype.card X +
      (G.entries G.Merged).card + ∑ e ∈ G.untouched, (G.entries (G.Group e)).card))
    (second : δ + G.survivors.card + 1 + 2*k ≤ 2*(Fintype.card X +
      (G.entries G.Wide).card + ∑ e ∈ G.survivors, (G.entries (G.Group e)).card)) :
    δ ≤ k+3*s := by
  have h := G.exitCount tail onto
  have f := G.firstSum
  have g := G.secondSum S
  have sub : G.survivors ⊆ G.untouched := fun i hi =>
    mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hi).2.1,(mem_filter.mp hi).2.2.1⟩
  have sub' : G.untouched ⊆ univ.filter G.Maximal :=
    fun i hi => mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hi).2.1⟩
  have := card_le_card sub
  have le := card_le_card sub'
  apply Bounds.cover_bound (k:=k) (s:=s)
  refine ⟨_,_,(univ.filter G.Maximal).card,Fintype.card X - (univ.filter G.Maximal).card,
    budget, by omega, .inr ⟨(univ.filter G.Maximal).card-G.untouched.card,
    G.untouched.card-G.survivors.card,?_,?_,?_⟩⟩ <;> omega

#print axioms singletonNear
#print axioms directedBound
/- Without unreachable vertices there is no extra merged-shore discount. -/
omit [Fintype V] in
theorem liveBound [Fintype X] (G : Network V E C) (live : ∀ v, G.Live v)
    {k s δ : ℕ}
    (budget : Fintype.card X + (univ.filter (fun f => ¬ G.keep f)).card ≤ k+s)
    (groups : (univ.filter G.Maximal).card ≤ Fintype.card X)
    (cost : δ + (univ.filter G.Maximal).card + 2*k ≤ 2*(Fintype.card X +
      ∑ e ∈ univ.filter G.Maximal, (G.entries (G.Group e)).card)) :
    δ ≤ k+3*s := by
  have eq : G.untouched = univ.filter G.Maximal := by
    ext e
    have no : ¬ G.Contact e := by
      rintro ⟨i,h,_⟩
      exact h (live _)
    simp [Network.untouched,no]
  have h := G.firstSum
  rw [eq] at h
  omega

#print axioms liveBound
end SharpRatio
