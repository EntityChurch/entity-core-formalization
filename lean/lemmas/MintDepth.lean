/-
  entity-core-formalization — core `-N`'s depth arithmetic, for every chain length and depth.

  WHAT THIS ANSWERS. arch ROUTING-2026-12-09-f asks for `-N`'s carried depth to be modeled
  before it folds (FM-09f-1, `-N` section 9 item 1, its fold condition): `min over j of (D_j − (j + 1))`
  against the two off-by-one candidates `D_j − j` and `D_j − (j + 2)`. `tla/MintDepth.tla`
  decides it at a bound — chains of up to four links, depths up to five, mints and delegations
  composed three deep. This file is the arithmetic for EVERY chain and EVERY depth.

  THE TEXT. §5.5 at the pin calls `check_delegation_caveats(parent, current, i)` with
  `parent = chain[i + 1]` and `i` the child's index from the leaf, and §5.7 refuses on
  "if depth >= caveats.max_delegation_depth: return false" (`checkDC`). So a descendant standing
  `h` links below the leaf's position — `h = 0` for a direct child of the leaf — is checked
  against link `j` at depth `h + j` (`below`). `-N` (protocol `dev` @ d7d1926) adds to
  §5.7 `mint_caveats`: "depth = MIN_DEFINED(depth, c.max_delegation_depth - (j + 1))", admitted iff
  "check_delegation_caveats(chain[j], child, j)" for every `j` — `carryAt C 1` and `below C 0`.

  RESULTS.
    below_append      a chain's verdict splits at any link: what is above, and what is below
    carry_exact       section 9 item 1's claim at every offset: given the mint is admitted there, the
                      carried depth admits a child `k` hops down iff §5.5 admits it `k + 1`
                      hops further below the presented chain
    mint_depth        the claim as `-N` states it, for `request`'s mint (offset 0)
    handler_mint      a handler's own mint, one hop below its grant (`-N` section 10.2), offset 1
    off_low, off_high `D_j − j` admits a child the chain refuses; `D_j − (j + 2)` refuses one it
                      admits — so neither candidate satisfies `carry_exact`

  D11 — NOT HERE. `no_delegation` and an unreadable caveat are one value, `deny` (each refuses
  every child, §5.7); a link carries one caveat; `max_delegation_ttl` and every lifetime; the
  descendants' own caveats (common to both sides of every equation, so they cancel); which
  peer, scope, signature. Composition over many mints follows from `carry_exact` and
  `below_append` and is checked at a bound in TLC, not stated here.
-/

namespace EntityCoreFormalization.MintDepth

/-- A link's `delegation_caveats`: absent, a denial (`no_delegation: true`, or a key or value this
    verifier does not understand), or `max_delegation_depth: d`. -/
inductive Cav where
  | none
  | deny
  | depth (d : Nat)
  deriving DecidableEq, Repr

/-- §5.7 `check_delegation_caveats`, the depth half: a parent's caveats against a child at `h`. -/
def checkDC : Cav → Nat → Bool
  | .none,    _ => true
  | .deny,    _ => false
  | .depth d, h => decide (h < d)

/-- A descendant standing `h` links below the position of a direct child of the leaf, against the
    presented chain `[leaf, ..., root]`: link `j` is checked at depth `h + j` (§5.5). -/
def below : List Cav → Nat → Bool
  | [],      _ => true
  | c :: cs, h => checkDC c h && below cs (h + 1)

def minOpt : Option Nat → Option Nat → Option Nat
  | some a, some b => some (min a b)
  | some a, none   => some a
  | none,   b      => b

/-- `mint_caveats`' first loop, at hop offset `s` from the leaf: link `j` contributes `D_j − (s + j)`.
    `-N`'s formula is `s = 1`; the two candidates are `s = 0` and `s = 2`. -/
def terms : List Cav → Nat → Option Nat
  | [],              _ => none
  | .depth d :: cs,  s => minOpt (some (d - s)) (terms cs (s + 1))
  | _ :: cs,         s => terms cs (s + 1)

/-- What the minted root carries: `max_delegation_depth` when some link has one, otherwise nothing. -/
def carryAt (C : List Cav) (s : Nat) : Cav :=
  match terms C s with
  | some m => .depth m
  | none   => .none

theorem below_append (X C : List Cav) (h : Nat) :
    below (X ++ C) h = (below X h && below C (h + X.length)) := by
  induction X generalizing h with
  | nil => simp [below]
  | cons x xs ih =>
    simp only [List.cons_append, below, ih, Bool.and_assoc, List.length_cons]
    congr 3
    omega

private theorem checkDC_carry_none {C : List Cav} {s : Nat} (hn : terms C s = none) (k : Nat) :
    checkDC (carryAt C s) k = true := by
  simp [carryAt, hn, checkDC]

/-- section 9 item 1 at every offset. If the minted authority is admitted as a child at offset `o`, the
    depth it carries admits a child `k` hops below it exactly when §5.5 would admit that child
    `o + 1 + k` links below the leaf's child position against the presented chain. -/
theorem carry_exact (C : List Cav) (o : Nat) (hadm : below C o = true) (k : Nat) :
    checkDC (carryAt C (o + 1)) k = below C (o + 1 + k) := by
  induction C generalizing o with
  | nil => simp [carryAt, terms, checkDC, below]
  | cons c cs ih =>
    simp only [below, Bool.and_eq_true] at hadm
    obtain ⟨hc, hcs⟩ := hadm
    have ih' := ih (o + 1) hcs
    have e : o + 1 + 1 + k = o + 1 + k + 1 := by omega
    rw [e] at ih'
    cases c with
    | none =>
      simp only [carryAt, terms, below, checkDC, Bool.true_and] at ih' ⊢
      exact ih'
    | deny => simp [checkDC] at hc
    | depth d =>
      simp only [checkDC, decide_eq_true_eq] at hc
      simp only [below, checkDC]
      cases ht : terms cs (o + 1 + 1) with
      | none =>
        have hb : below cs (o + 1 + k + 1) = true := by
          rw [← ih']; exact checkDC_carry_none ht k
        simp only [carryAt, terms, ht, minOpt, hb, Bool.and_true]
        apply decide_eq_decide.mpr
        omega
      | some m =>
        have hm : checkDC (carryAt cs (o + 1 + 1)) k = decide (k < m) := by
          simp [carryAt, ht, checkDC]
        rw [hm] at ih'
        simp only [carryAt, terms, ht, minOpt, ← ih']
        rw [Bool.eq_iff_iff]
        simp only [decide_eq_true_eq, Bool.and_eq_true]
        omega

/-- `-N` section 9 item 1 as stated, for `request`'s mint: "a descendant `k` hops below the minted root is
    admitted under its carried depth iff it would be admitted `d_j + k` hops below every link `j`
    of the presented chain". The mint is admitted iff `below C 0` (`mint_caveats`' second loop). -/
theorem mint_depth (C : List Cav) (hadm : below C 0 = true) (k : Nat) :
    checkDC (carryAt C 1) k = below C (1 + k) := by
  have := carry_exact C 0 hadm k
  simpa using this

/-- `-N` section 10.2: a handler's own mint reads "the grant followed by the chain its `minted_under`
    names", the grant carrying no caveats. It is admitted iff `below C 1`, and stands one hop deeper
    than `request`'s. -/
theorem handler_mint (C : List Cav) (hadm : below C 1 = true) (k : Nat) :
    checkDC (carryAt (Cav.none :: C) 1) k = below C (2 + k) := by
  have h : carryAt (Cav.none :: C) 1 = carryAt C 2 := by simp [carryAt, terms]
  rw [h]
  have := carry_exact C 1 hadm k
  have e : 1 + 1 + k = 2 + k := by omega
  rw [e] at this
  exact this

/-- `D_j − j` (offset 0): a leaf with `max_delegation_depth: 1` mints a root carrying 1, whose first
    child is admitted; §5.5 refuses it (`-N` section 9 item 1: "carries one hop too many"). -/
theorem off_low :
    below [Cav.depth 1] 0 = true ∧ checkDC (carryAt [Cav.depth 1] 0) 0 = true ∧
      below [Cav.depth 1] 1 = false := by decide

/-- `D_j − (j + 2)` (offset 2): a leaf with `max_delegation_depth: 2` mints a root carrying 0, whose
    first child is refused; §5.5 admits it ("one too few"). -/
theorem off_high :
    below [Cav.depth 2] 0 = true ∧ checkDC (carryAt [Cav.depth 2] 2) 0 = false ∧
      below [Cav.depth 2] 1 = true := by decide

#print axioms below_append
#print axioms carry_exact
#print axioms mint_depth
#print axioms handler_mint
#print axioms off_low
#print axioms off_high

end EntityCoreFormalization.MintDepth
