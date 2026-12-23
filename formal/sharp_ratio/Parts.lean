import Sums
import Merging

namespace SharpRatio.Network
open Finset
open scoped Classical
variable {V E C : Type} [Fintype V] [Fintype E] (G : Network V E C)

omit [Fintype V] [Fintype E] in
private theorem groupWitness {e : E} (m : G.Maximal e) : ∃ v, G.Group e v := by
  obtain ⟨t,ex,h⟩ := m.1.2
  exact ⟨t,t,_,ex,h,.nil⟩

private theorem parts {I : Type} [DecidableEq I] (s : Finset I) (P : I → V → Prop)
    (nonempty : ∀ i ∈ s, ∃ v, P i v)
    (unique : ∀ i ∈ s, ∀ j ∈ s, ∀ v, P i v → P j v → i = j) :
    ∃ L : Finset (Finset V), Merging.partition (univ.filter fun v => ∃ i ∈ s, P i v) L ∧
      L.card = s.card ∧ (∑ A ∈ L, (G.entries (· ∈ A)).card) = ∑ i ∈ s, (G.entries (P i)).card := by
  let F := fun i => univ.filter (P i)
  have inj : Set.InjOn F ↑s := by
    intro i hi j hj eq
    obtain ⟨v,hv⟩ := nonempty i hi
    have mem : v ∈ F i := mem_filter.mpr ⟨mem_univ _,hv⟩
    rw [eq] at mem
    exact unique i hi j hj v hv (mem_filter.mp mem).2
  refine ⟨s.image F,⟨?_,?_,?_⟩,card_image_of_injOn inj,?_⟩
  · intro v
    simp [F]
  · intro A ha
    obtain ⟨i,hi,rfl⟩ := mem_image.mp ha
    obtain ⟨v,hv⟩ := nonempty i hi
    exact ⟨v,mem_filter.mpr ⟨mem_univ _,hv⟩⟩
  · intro A ha B hb ne v va vb
    obtain ⟨i,hi,rfl⟩ := mem_image.mp ha
    obtain ⟨j,hj,rfl⟩ := mem_image.mp hb
    exact ne (congrArg F (unique i hi j hj v (mem_filter.mp va).2 (mem_filter.mp vb).2))
  · rw [sum_image inj]
    simp [F]

private theorem withExtra (s : Finset E) (P : V → Prop) (has : ∃ v, P v)
    (maxi : ∀ e ∈ s, G.Maximal e)
    (apart : ∀ e ∈ s, ∀ v, G.Group e v → ¬ P v) :
    ∃ L : Finset (Finset V), Merging.partition
      (univ.filter fun v => P v ∨ ∃ e ∈ s, G.Group e v) L ∧
      L.card = s.card+1 ∧ (∑ A ∈ L, (G.entries (· ∈ A)).card) =
        (G.entries P).card + ∑ e ∈ s, (G.entries (G.Group e)).card := by
  obtain ⟨L,hp,count,cost⟩ := parts G s G.Group
    (fun e he => groupWitness G (maxi e he))
    (fun i hi j hj _ => separate (maxi i hi) (maxi j hj))
  let A := univ.filter P
  have dis : ∀ B ∈ L, ∀ v ∈ B, v ∉ A := by
    intro B hb v hv ha
    obtain ⟨e,he,g⟩ := (mem_filter.mp ((hp.1 v).mpr ⟨B,hb,hv⟩)).2
    exact apart e he v g (mem_filter.mp ha).2
  obtain ⟨v,hv⟩ := has
  have va : v ∈ A := mem_filter.mpr ⟨mem_univ _,hv⟩
  have no : A ∉ L := fun h => dis A h v va va
  refine ⟨insert A L,⟨?_,?_,?_⟩,by rw [card_insert_of_notMem no,count],?_⟩
  · intro w
    have h := hp.1 w
    simp [A] at h ⊢
    exact or_congr_right h
  · intro B hb
    rcases mem_insert.mp hb with rfl|h
    · exact ⟨v,va⟩
    exact hp.2.1 B h
  · intro B hb D hd ne w wb wd
    rcases mem_insert.mp hb with rfl|h <;> rcases mem_insert.mp hd with rfl|g
    · exact ne rfl
    · exact dis D g w wd wb
    · exact dis B h w wb wd
    · exact hp.2.2 B h D g ne w wb wd
  · rw [sum_insert no,cost]
    simp [A]

theorem firstParts (unlive : ∃ v, ¬ G.Live v) :
    ∃ L : Finset (Finset V), Merging.partition
      (univ.filter fun v => G.Merged v ∨ ∃ e ∈ G.untouched, G.Group e v) L ∧
      L.card = G.untouched.card+1 ∧ (∑ A ∈ L, (G.entries (· ∈ A)).card) =
        (G.entries G.Merged).card + ∑ e ∈ G.untouched, (G.entries (G.Group e)).card := by
  obtain ⟨v,h⟩ := unlive
  exact withExtra G _ _ ⟨v,.inl h⟩ (fun _ he => (mem_filter.mp he).2.1)
    (fun _ he _ => outsideMerged (mem_filter.mp he).2.1 (mem_filter.mp he).2.2)

theorem secondParts (unlive : ∃ v, ¬ G.Live v) :
    ∃ L : Finset (Finset V), Merging.partition
      (univ.filter fun v => G.Wide v ∨ ∃ e ∈ G.survivors, G.Group e v) L ∧
      L.card = G.survivors.card+1 ∧ (∑ A ∈ L, (G.entries (· ∈ A)).card) =
        (G.entries G.Wide).card + ∑ e ∈ G.survivors, (G.entries (G.Group e)).card := by
  obtain ⟨v,h⟩ := unlive
  exact withExtra G _ _ ⟨v,G.regions.inside _ (.inl h)⟩ (fun _ he => (mem_filter.mp he).2.1)
    (fun _ he _ => survivorOutside (mem_filter.mp he).2)

noncomputable def maximalList : Finset E := univ.filter G.Maximal

theorem liveParts :
    ∃ L : Finset (Finset V), Merging.partition
      (univ.filter fun v => ∃ e ∈ G.maximalList, G.Group e v) L ∧
      L.card = (G.maximalList).card ∧ (∑ A ∈ L, (G.entries (· ∈ A)).card) =
        ∑ e ∈ G.maximalList, (G.entries (G.Group e)).card := by
  let s : Finset E := G.maximalList
  have h (e : E) (he : e ∈ s) : G.Maximal e := (mem_filter.mp (show e ∈ univ.filter G.Maximal from he)).2
  have uniq : ∀ i ∈ s, ∀ j ∈ s, ∀ v, G.Group i v → G.Group j v → i = j :=
    fun i hi j hj v => separate (h i hi) (h j hj)
  simpa only [s] using parts G s G.Group (fun e he => groupWitness G (h e he)) uniq

#print axioms firstParts
#print axioms secondParts
#print axioms liveParts
end SharpRatio.Network
