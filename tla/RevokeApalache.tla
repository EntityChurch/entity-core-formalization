---- MODULE RevokeApalache ----
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\*
\* Apalache (SMT) cross-check of the Revoke module (tla/Revoke.tla), cross-check #A per
\* docs/HANDOFF-CROSSCHECK.md Track A. A typed HAND-PORT of Revoke's data layer (markerWritten,
\* revObserved, t, banned, skew) + the §5.10 Verdict1 definition, with §5.5's validity predicate
\* as its temporal input, + the safety invariants. Re-transcribed with tla/Revoke.tla on
\* 2026-11-28 to spec-data/v0.8.3.39/, and re-validated with it against spec-data/v0.8.4/ —
\* what moved is stated in that module's header and not repeated here. The pc/control structure is abstracted to the underlying data transitions
\* (Sample / Observe / Write) — the invariants are state predicates over the data.
\*
\* What this buys over TLC: TLC ENUMERATES states at the bound; Apalache proves the invariants
\* INDUCTIVE via Z3 —
\*   base:  Init        => Inv
\*   step:  Inv /\ Next  => Inv'
\* both NoError => the invariant holds for EVERY state symbolically. The negative-control
\* ConstInits make Apalache report a counterexample where TLC's controls do.
\*
\* D11 — as tla/Revoke.tla: one cap, interval [NotBefore, ExpiresAt), structure abstracted
\* (ChainValid), and `created_at` ≤ `start` assumed, so 0.8.4's `created_at > t + S` DENY line
\* is absorbed by the `start − S ≤ now` conjunct (Revoke.tla's PseudocodeAgrees comment). The propagation clock and the liveness property are not ported (TLC + Spin).
EXTENDS Integers

CONSTANTS
  \* @type: Bool;
  HonorRevocation,   \* §5.1: an observed marker makes the cap fail every check
  \* @type: Bool;
  LeakLayer1,        \* §5.10: FALSE = Layer-1 verdict ignores local policy (correct)
  \* @type: Int;
  ExpiresAt,         \* §5.5 `end = expires_at`: 2 = interval [1, 2); 1 = empty interval
  \* @type: Bool;
  IntervalGuard      \* §5.5: TRUE = the `start < end` conjunct is checked (correct)

Peers == {"A", "B"}

VARIABLES
  \* @type: Bool;
  markerWritten,
  \* @type: Str -> Bool;
  revObserved,
  \* @type: Str -> Int;
  t,
  \* @type: Str -> Bool;
  banned,
  \* @type: Str -> Int;
  \* §5.5/§6.2: each verifier's DECLARED skew `S` — §6.2 "a Layer-1 input alongside `t`".
  skew

vars == << markerWritten, revObserved, t, banned, skew >>

\* ----- §5.10 verdict (transcribed from Revoke.tla) -----
ChainValid == TRUE
\* §5.5 Validity: "valid at a verifier iff `start < end` and `start − S ≤ now < end + S`".
\* 0.8.4's fourth line, "if current.data.created_at > t + S: return DENY", needs no conjunct of
\* its own: NotBefore is `start` = `created_at` here (D11), so it is the second conjunct's test.
NotBefore  == 1
TTLok(p)   == /\ (IF IntervalGuard THEN NotBefore < ExpiresAt ELSE TRUE)
              /\ NotBefore <= t[p] + skew[p]
              /\ t[p] < ExpiresAt + skew[p]
Verdict1(p) == /\ ChainValid
               /\ TTLok(p)
               /\ (IF HonorRevocation THEN ~revObserved[p] ELSE TRUE)
               /\ (IF LeakLayer1      THEN ~banned[p]      ELSE TRUE)

\* §5.1: once observed, the cap fails every subsequent check.
RevokedNeverPasses == \A p \in Peers : revObserved[p] => ~Verdict1(p)

\* §5.10 cross-peer determinism MUST. `skew` is in the antecedent because §6.2 puts it there:
\* "two peers with different declared `S` may permissibly differ at the boundary, the same way
\* different `t` does (§5.10)".
VerdictFnOfLayer1 ==
  (t["A"] = t["B"] /\ skew["A"] = skew["B"] /\ revObserved["A"] = revObserved["B"])
    => (Verdict1("A") = Verdict1("B"))

\* §5.5: "An empty interval is expired (403 `capability_expired`) whatever its start". No verdict passes when
\* start >= end, at any `t` and any declared `S`.
EmptyIntervalNeverPasses ==
  (NotBefore >= ExpiresAt) => (\A p \in Peers : ~Verdict1(p))

\* ----- type/domain invariant (the inductive strengthening) -----
TypeOK ==
  /\ markerWritten \in BOOLEAN
  /\ revObserved \in [Peers -> BOOLEAN]
  /\ t \in [Peers -> 0..3]        \* reachable t domain (Init=1, Sample in 0..3) — §5.5 boundaries
  /\ banned \in [Peers -> BOOLEAN]
  /\ skew \in [Peers -> {0, 1}]   \* reachable S domain (Init=0, Sample in {0,1})

\* The invariants we prove inductive (TypeOK strengthens each to be inductive).
InvDet   == TypeOK /\ VerdictFnOfLayer1
InvRev   == TypeOK /\ RevokedNeverPasses
InvEmpty == TypeOK /\ EmptyIntervalNeverPasses

\* ----- transitions (data layer of Revoke.tla's PSample / PSync / RWrite) -----
Init ==
  /\ markerWritten = FALSE
  /\ revObserved = [p \in Peers |-> FALSE]
  /\ t = [p \in Peers |-> 1]
  /\ banned = [p \in Peers |-> FALSE]
  /\ skew = [p \in Peers |-> 0]

Sample(p) ==
  \E tv \in 0..3 : \E bv \in BOOLEAN : \E sv \in {0, 1} :
    /\ t' = [t EXCEPT ![p] = tv]
    /\ banned' = [banned EXCEPT ![p] = bv]
    /\ skew' = [skew EXCEPT ![p] = sv]
    /\ UNCHANGED << markerWritten, revObserved >>

Observe(p) ==
  /\ markerWritten
  /\ revObserved' = [revObserved EXCEPT ![p] = TRUE]
  /\ UNCHANGED << markerWritten, t, banned, skew >>

Write ==
  /\ markerWritten' = TRUE
  /\ UNCHANGED << revObserved, t, banned, skew >>

Next ==
  \/ Write
  \/ \E p \in Peers : (Sample(p) \/ Observe(p))
  \/ UNCHANGED vars

\* ----- inductive-step inits: arbitrary typed state satisfying the invariant -----
IndInitDet   == TypeOK /\ VerdictFnOfLayer1
IndInitRev   == TypeOK /\ RevokedNeverPasses
IndInitEmpty == TypeOK /\ EmptyIntervalNeverPasses

\* ----- constant inits (correct model + the negative controls) -----
\* §5.1 + §5.10 honored, interval [1, 2).
ConstInitOK ==
  /\ HonorRevocation = TRUE
  /\ LeakLayer1 = FALSE
  /\ ExpiresAt = 2
  /\ IntervalGuard = TRUE
\* neg ctrl: revocation ignored.
ConstInitBugRev ==
  /\ HonorRevocation = FALSE
  /\ LeakLayer1 = FALSE
  /\ ExpiresAt = 2
  /\ IntervalGuard = TRUE
\* neg ctrl: Layer-2 leaks into the verdict.
ConstInitBugLeak ==
  /\ HonorRevocation = TRUE
  /\ LeakLayer1 = TRUE
  /\ ExpiresAt = 2
  /\ IntervalGuard = TRUE
\* §5.5 empty interval (start = end), correct verifier: EmptyIntervalNeverPasses holds.
ConstInitEmpty ==
  /\ HonorRevocation = TRUE
  /\ LeakLayer1 = FALSE
  /\ ExpiresAt = 1
  /\ IntervalGuard = TRUE
\* neg ctrl: the `start < end` conjunct dropped on an empty interval; violated at S = 1, t in {0,1}.
ConstInitBugEmpty ==
  /\ HonorRevocation = TRUE
  /\ LeakLayer1 = FALSE
  /\ ExpiresAt = 1
  /\ IntervalGuard = FALSE
====
