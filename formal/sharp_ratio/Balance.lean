import Contraction

namespace SharpRatio
open Finset Hall
open scoped Classical
variable {E V C : Type} [Fintype E] [Fintype V] [DecidableEq V]
  {u v : E → V} {c : E → C} {M : Finset E}

/-- Balance by counting individual edge copies. Loops cancel in the two sums. -/
theorem contractBalance (hm : Matching u v (Budgets.single univ c) M)
    (size : M.card + 1 = Fintype.card V) {x : V} (free : x ∉ M.image u)
    {k : ℕ} (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k) :
    let G := contract u v c M x
    (∀ z : Option V, z ≠ some x → z ≠ none →
      (univ.filter (fun e => G.src e = z)).card = (univ.filter (fun e => G.dst e = z)).card) ∧
    (∀ S : Finset (Option V), some x ∈ S → none ∉ S →
      (univ.filter (fun e => G.src e ∈ S ∧ G.dst e ∉ S)).card =
      (univ.filter (fun e => G.src e ∉ S ∧ G.dst e ∈ S)).card + k) := by
  classical
  let G := contract u v c M x
  have all : insert x (M.image u) = univ := eq_univ_of_card _ (by
    rw [card_insert_of_notMem free,card_image_of_injOn hm.2.1,size])
  have bal : ∀ z : Option V, z ≠ some x → z ≠ none →
      (univ.filter (fun e => G.src e = z)).card = (univ.filter (fun e => G.dst e = z)).card := by
    rintro (_|a) ne notNone
    · contradiction
    obtain ⟨i,hi,rfl⟩ := mem_image.mp ((mem_insert.mp
      (show a ∈ insert x (M.image u) by rw [all]; simp)).resolve_left
        (fun h => ne (congrArg some h)))
    have eq : (univ.filter (fun e => G.dst e = some (u i))) =
        univ.filter (fun e => v e = v i) := by
      ext e
      simp only [mem_filter,mem_univ,true_and,G,contract]
      split
      next h =>
        rw [Option.some.injEq]
        constructor
        · intro he
          rw [← h.choose_spec.2,hm.2.1 h.choose_spec.1 hi he]
        · intro he
          exact congrArg u (hm.2.2 h.choose_spec.1 hi (h.choose_spec.2.trans he))
      next h =>
        exact iff_of_false (by simp) (fun he => h ⟨i,hi,he.symm⟩)
    rw [eq,right]
    simpa [G,contract] using left (u i)
  refine ⟨bal,?_⟩
  intro S hx hn
  have src : (univ.filter (fun e => G.src e = some x)).card = k := by
    simpa [G,contract] using left x
  have dst : (univ.filter (fun e => G.dst e = some x)).card = 0 := by
    apply card_eq_zero.mpr
    apply eq_empty_iff_forall_notMem.mpr
    intro e h
    have eq := (mem_filter.mp h).2
    simp only [G,contract] at eq
    split at eq
    next a => exact free (mem_image.mpr ⟨_,a.choose_spec.1,Option.some.inj eq⟩)
    next => contradiction
  have total (f : E → Option V) :
      (∑ z ∈ S, (univ.filter (fun e => f e = z)).card) =
      (univ.filter (fun e => f e ∈ S)).card := by
    rw [← sum_card_fiberwise_eq_card_filter]
  have flow : (univ.filter (fun e => G.src e ∈ S)).card =
      (univ.filter (fun e => G.dst e ∈ S)).card + k := by
    rw [← total,← total,← add_sum_erase _ _ hx,← add_sum_erase S
      (fun z => (univ.filter (fun e => G.dst e = z)).card) hx,src,dst]
    have same : (∑ z ∈ S.erase (some x), (univ.filter (fun e => G.src e = z)).card) =
        ∑ z ∈ S.erase (some x), (univ.filter (fun e => G.dst e = z)).card := by
      apply sum_congr rfl
      intro z hz
      exact bal z (mem_erase.mp hz).1 (fun h => hn (h ▸ (mem_erase.mp hz).2))
    rw [same,zero_add,Nat.add_comm]
  have a := card_filter_add_card_filter_not (s := univ.filter (fun e => G.src e ∈ S))
    (fun e => G.dst e ∈ S)
  have b := card_filter_add_card_filter_not (s := univ.filter (fun e => G.dst e ∈ S))
    (fun e => G.src e ∈ S)
  simp only [filter_filter] at a b
  have flip : (univ.filter (fun e => G.dst e ∈ S ∧ G.src e ∈ S)) = univ.filter (fun e => G.src e ∈ S ∧ G.dst e ∈ S) := by ext e; simp [and_comm]
  rw [flip] at b
  change (univ.filter (fun e => G.src e ∈ S ∧ G.dst e ∉ S)).card = (univ.filter (fun e => G.src e ∉ S ∧ G.dst e ∈ S)).card + k
  have incomingFlip : (univ.filter (fun e => G.dst e ∈ S ∧ G.src e ∉ S)) = univ.filter (fun e => G.src e ∉ S ∧ G.dst e ∈ S) := by ext e; simp [and_comm]
  rw [incomingFlip] at b
  omega

#print axioms contractBalance
end SharpRatio
