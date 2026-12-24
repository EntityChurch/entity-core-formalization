/-
  entity-core-formalization — what a grant is FOR, for any number of entries and links.

  WHAT THIS ANSWERS. arch ROUTING-2026-12-14-h asks for core `-P` DRAFT 3's entry selection to
  be checked against M1–M5 before it folds (FM-14h-1), and whether §5.6 `grant_covered_by`
  gives M2's step (FM-14h-2). `tla/GrantUnion.tla` decides both at a bound — grants of two and
  three entries, chains of three links — over handler terms written out. This file is the
  other half: the same rule, for EVERY grant length and EVERY chain length, over a handler
  left abstract except for what it must promise.

  THE RULE, transcribed from -P DRAFT 3 §1 (protocol `dev` @ 64fb9e7): "Each access has one
  authorizing entry: the first entry, in order, that admits it. When none admits it, and the
  handler narrows for some term rather than refusing ..., the authorizing entry is the first
  that admits everything else, and its terms narrow the access ... Otherwise the access is
  refused" — `p3Answer`, two `List.find?`s, `none` for a refusal. "An access an entry admits
  is answered as asked: a term that narrows bounds it at what the request asked for, never at
  a larger value the entry allows" — `Handler.bounded_at_ask`.

  WHAT A HANDLER MUST PROMISE, and nothing more is assumed of it:
    * `bounded_at_ask`  an entry that admits the ask answers exactly the ask (DRAFT 3's
                        sentence; DRAFT 2 broke it, `tla/GrantUnion.tla` `GrantUnionEntryBound`);
    * `narrow_strict`   an entry that does not admit the ask never answers as asked (it
                        refuses, or narrows below the ask) — what "admits" MEANS.
  and, for delegation only, `CoverMonotone`: an entry §5.6 accepts as covering another admits
  whatever that one admits. -P §8 asserts it ("covering is monotone in admission"); §5.6 does
  not establish it, because it lets a child ADD a constraint key, and two landed handlers
  admit MORE with a key than without (`tla/GrantUnion.tla` `GrantUnionComputeCover`,
  `GrantUnionQueryCover`). `m3_needs_coverMonotone` shows it cannot be dropped.

  RESULTS.
    admitted_iff              under the rule, a grant admits an ask as asked iff SOME entry
                              does — order and the other entries are irrelevant (the Requirement)
    m1_add_never_removes      M1, inserting an entry anywhere
    m4_order_free             M4, any permutation
    m3_holder_admits_delegate M3, given CoverMonotone
    m2_root_admits_link       M2, every link of a valid chain of any length, given CoverMonotone
    m3_needs_coverMonotone    without CoverMonotone, M3 fails for some one-entry holder

  D11 — NOT HERE. What any entry admits (the handler is abstract: the TLC model writes terms
  out); M5 (a property of `p3Answer`'s shape — every answer is `h.answer e q` for one `e` —
  visible in its definition and checked in TLC beside the `merge` control); refusal codes;
  WHICH entry narrows (order-dependent on purpose, -P P-8; `tla/GrantUnion.tla`
  `GrantUnionNarrowWitness`); the landed first-passes rule (TLC's controls).
-/

namespace EntityCoreFormalization.GrantUnion

/-- A handler's reading of grant entries `E` against asks `Q`, answering `A`. -/
structure Handler (E Q A : Type) where
  admits   : E → Q → Bool   -- passes, and every term admits the ask
  narrowOK : E → Q → Bool   -- passes, and every REFUSING term admits the ask
  answer   : E → Q → A      -- what the entry answers when it authorizes the access
  asAsked  : Q → A
  bounded_at_ask : ∀ e q, admits e q = true → answer e q = asAsked q
  narrow_strict  : ∀ e q, admits e q = false → answer e q ≠ asAsked q

variable {E Q A : Type}

/-- -P DRAFT 3 §1. `none` is a refusal. -/
def p3Answer (h : Handler E Q A) (g : List E) (q : Q) : Option A :=
  match g.find? (fun e => h.admits e q) with
  | some e => some (h.answer e q)
  | none   => (g.find? (fun e => h.narrowOK e q)).map (fun e => h.answer e q)

/-- The grant answers the ask as asked. -/
def Admitted (h : Handler E Q A) (g : List E) (q : Q) : Prop :=
  p3Answer h g q = some (h.asAsked q)

theorem admitted_iff (h : Handler E Q A) (g : List E) (q : Q) :
    Admitted h g q ↔ ∃ e ∈ g, h.admits e q = true := by
  unfold Admitted p3Answer
  cases hf : g.find? (fun e => h.admits e q) with
  | some e =>
    have hmem := List.mem_of_find?_eq_some hf
    have hadm : h.admits e q = true := by simpa using List.find?_some hf
    simp [h.bounded_at_ask e q hadm]
    exact ⟨e, hmem, hadm⟩
  | none =>
    have hnone := List.find?_eq_none.mp hf
    constructor
    · intro hans
      cases hn : g.find? (fun e => h.narrowOK e q) with
      | none => simp [hn] at hans
      | some e =>
        have hmem := List.mem_of_find?_eq_some hn
        have hnot : h.admits e q = false := by simpa using hnone e hmem
        simp [hn] at hans
        exact absurd hans (h.narrow_strict e q hnot)
    · rintro ⟨e, hmem, hadm⟩
      have := hnone e hmem
      simp [hadm] at this

/-- M1: adding an entry to a grant, anywhere, never removes an access it admitted. -/
theorem m1_add_never_removes (h : Handler E Q A) (g₁ g₂ : List E) (e : E) (q : Q) :
    Admitted h (g₁ ++ g₂) q → Admitted h (g₁ ++ e :: g₂) q := by
  simp only [admitted_iff]
  rintro ⟨x, hx, hadm⟩
  refine ⟨x, ?_, hadm⟩
  simp only [List.mem_append, List.mem_cons] at hx ⊢
  rcases hx with hx | hx
  · exact Or.inl hx
  · exact Or.inr (Or.inr hx)

/-- M4: whether an access is admitted does not depend on entry order. -/
theorem m4_order_free (h : Handler E Q A) {g g' : List E} (hp : g.Perm g') (q : Q) :
    Admitted h g q ↔ Admitted h g' q := by
  simp only [admitted_iff]
  constructor
  · rintro ⟨x, hx, hadm⟩; exact ⟨x, hp.mem_iff.mp hx, hadm⟩
  · rintro ⟨x, hx, hadm⟩; exact ⟨x, hp.mem_iff.mpr hx, hadm⟩

/-- §5.6 `grant_covered_by`, per child entry: some parent entry covers it. -/
def ValidChild (covers : E → E → Prop) (child parent : List E) : Prop :=
  ∀ c ∈ child, ∃ p ∈ parent, covers p c

/-- The premise -P §8 states and §5.6 does not establish. -/
def CoverMonotone (h : Handler E Q A) (covers : E → E → Prop) : Prop :=
  ∀ p c q, covers p c → h.admits c q = true → h.admits p q = true

/-- M3: a holder admits every access its valid delegate admits. -/
theorem m3_holder_admits_delegate (h : Handler E Q A) (covers : E → E → Prop)
    (hm : CoverMonotone h covers) {child parent : List E} (hv : ValidChild covers child parent)
    (q : Q) : Admitted h child q → Admitted h parent q := by
  simp only [admitted_iff]
  rintro ⟨c, hc, hadm⟩
  obtain ⟨p, hp, hcov⟩ := hv c hc
  exact ⟨p, hp, hm p c q hcov hadm⟩

/-- A chain, root first, each link a valid child of the one before. -/
def ValidChain (covers : E → E → Prop) : List (List E) → Prop
  | [] => True
  | [_] => True
  | p :: c :: rest => ValidChild covers c p ∧ ValidChain covers (c :: rest)

/-- M2: every access any link of a valid chain admits — the leaf included — the root admits. -/
theorem m2_root_admits_link (h : Handler E Q A) (covers : E → E → Prop)
    (hm : CoverMonotone h covers) (q : Q) :
    ∀ (links : List (List E)) (root : List E), ValidChain covers (root :: links) →
      ∀ l ∈ links, Admitted h l q → Admitted h root q := by
  intro links
  induction links with
  | nil => intro _ _ l hl; simp at hl
  | cons c rest ih =>
    intro root hv l hl hadm
    have hv1 : ValidChild covers c root := hv.1
    have hv2 : ValidChain covers (c :: rest) := hv.2
    have hc : Admitted h c q := by
      rcases List.mem_cons.mp hl with rfl | hl'
      · exact hadm
      · exact ih c hv2 l hl' hadm
    exact m3_holder_admits_delegate h covers hm hv1 q hc

/-- The premise cannot be dropped: where it fails, a one-entry delegate exceeds its holder. -/
theorem m3_needs_coverMonotone (h : Handler E Q A) (covers : E → E → Prop)
    (hn : ¬ CoverMonotone h covers) :
    ∃ p c q, ValidChild covers [c] [p] ∧ Admitted h [c] q ∧ ¬ Admitted h [p] q := by
  unfold CoverMonotone at hn
  obtain ⟨p, hn⟩ := Classical.not_forall.mp hn
  obtain ⟨c, hn⟩ := Classical.not_forall.mp hn
  obtain ⟨q, hn⟩ := Classical.not_forall.mp hn
  have hcov : covers p c := Classical.byContradiction fun hc => hn fun h' => absurd h' hc
  have hadm : h.admits c q = true :=
    Classical.byContradiction fun ha => hn fun _ h' => absurd h' ha
  have hnot : ¬ h.admits p q = true := fun hp => hn fun _ _ => hp
  refine ⟨p, c, q, ?_, ?_, ?_⟩
  · intro x hx; simp at hx; subst hx; exact ⟨p, by simp, hcov⟩
  · exact (admitted_iff h [c] q).mpr ⟨c, by simp, hadm⟩
  · rw [admitted_iff]; simpa using hnot

#print axioms admitted_iff
#print axioms m1_add_never_removes
#print axioms m4_order_free
#print axioms m3_holder_admits_delegate
#print axioms m2_root_admits_link
#print axioms m3_needs_coverMonotone

end EntityCoreFormalization.GrantUnion
