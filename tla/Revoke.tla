---- MODULE Revoke ----
\* TRACK PIN: v0.8.5 (spec-data/MODELING-PIN)
\*
\* Revocation as a convergent Layer-1 input, verdict determinism, and the declared propagation
\* bound (§5.10), with §5.5's validity predicate as the temporal input. Phase 1 increment 5
\* (PHASE1-SCOPE.md subsystem F); re-transcribed 2026-11-28 to
\* spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, and re-validated against
\* spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md, not from any summary of either.
\*
\* WHAT MOVED (v0.8.2 -> v0.8.3.39), and what this module did about each:
\*   * §5.5 Validity [MUST] (0.8.3.26) replaced the δ window: "A time-bounded statement with
\*     interval `[start, end)` is valid at a verifier iff **`start < end` and `start − S ≤ now <
\*     end + S`**, with `now` the verifier's clock and `S` its skew ... A capability or link:
\*     `start = not_before` if present else `created_at`; `end = expires_at` (absent: no end).
\*     An empty interval is expired (**403 `capability_expired`**) whatever its start.
\*     Otherwise, below `start − S` is not yet valid (**403 `capability_not_yet_valid`**), and at
\*     or past `end + S` is expired." (0.8.4.13's wording; 0.8.4.11 fixed the order of the four
\*     tests, which moves only codes, and this module's verdict is a Boolean.)
\*     v0.8.2's window was closed at the top (`[not_before − δ, expires_at + δ]`); the live one
\*     is half-open and requires a non-empty interval. TTLok below is the live predicate; the
\*     cap's interval is now [1, 2) (it was the single instant 1, which is an EMPTY interval
\*     under the live text and would have made every invariant here vacuous).
\*   * The tolerance clause this module cited as "§5.10" lives under §6.2, at v0.8.2 and live.
\*     Live §6.2 "Cross-clock temporal model (normative)": "**The tolerance is the
\*     verifier's declared skew `S` (§5.5 Validity)**, applied symmetrically at both ends of the
\*     interval; it is a Layer-1 input alongside `t`, and two peers with different declared `S`
\*     may permissibly differ at the boundary, the same way different `t` does (§5.10)."
\*     The variable is renamed `delta` -> `skew` and the constant `DeltaVals` -> `SkewVals`.
\*   * v0.8.2's "`δ = 0` reproduces today's exact behavior" is gone. RevokeDeltaZero stays as a
\*     model self-check (see TTLok), re-cited to §5.5/§5.6.
\*   * The `supports_revocation` tier is gone from §5.1 and §5.10. Live §5.1: "Every peer checks
\*     every link"; live §5.10: "Every peer checks markers (§5.1)". Both peers here check.
\*   * §5.1's revocation model is markers only: "A capability is revoked when a marker exists at
\*     `system/capability/revocations/{hex(h)}` for its content hash `h`, or for the content hash
\*     of any link in its chain. A capability's storage path is an index, and **as to
\*     revocation** a missing or rebound path is evidence of nothing." `markerWritten` is that
\*     marker; nothing here models removing a path.
\*
\* WHAT THIS MODULE KEEPS, and what it does not. §5.1's MECHANISM — every link of a chain,
\* `minted_under`, issuance records, marker-before-index, and the restart branches — is
\* tla/RevokeChain.tla's, at one peer. This module is the CROSS-PEER layer §5.10 puts around the
\* verdict: (1) once a peer has observed a marker the cap never passes there again (§5.1); (2) the
\* Layer-1 verdict is a function of the chain, `t`, the declared `S` and the observed markers only
\* — Layer-2 local policy never modulates it (§5.10); (3) the declared
\* `revocation_propagation_bound` is honored and bounds the exposure window (§5.10); (4) a
\* written marker is eventually observed by every peer (§5.10 "convergent").
\*
\* D11 — NOT IN THE MODEL. The chain's structure (linkage, attenuation, caveats, signatures:
\* §5.5, §5.6, §5.7 — Lean's) is the opaque `ChainValid`. One cap with one fixed interval; `t`
\* and `S` are what vary. Every link of a chain is judged by the same predicate (§5.5), so one
\* interval stands for the chain's. `created_at` ≤ `start` is ASSUMED: 0.8.4's §5.5 adds "A link
\* whose `created_at` is later than `now + S` is 403 `capability_not_yet_valid`, whatever its
\* `not_before` `[MUST]`", and with `created_at` ≤ `start` (`not_before` absent, so `start` IS
\* `created_at`; or `not_before` at or after it) that line never fires where the interval test
\* does not, so it adds no verdict here. A cap whose `not_before` is earlier than its
\* `created_at` -- the only case where the line refuses what the interval admits -- is outside
\* the model. No `expires_at`-absent cap (no end). §5.5's 300 s ceiling on
\* `S` is not modeled (SkewVals is small). The 403 codes that distinguish not-yet-valid from
\* expired, and §5.5's order of the four tests that decides between them, are modeled NOWHERE in
\* this repository (tla/RefusalOrder.tla is §4.7's connect path, not §5.2's order); here a verdict
\* is a Boolean. Store failures reading a marker (§5.1 `marker_exists`: "a store failure on this
\* read is 500 storage_error (§3.3), never an absent marker") are assumed away.
EXTENDS Naturals

CONSTANTS HonorRevocation,   \* TRUE = §5.1: an observed marker makes the cap fail every check;
                             \*        FALSE = negative control: revocation ignored.
          LeakLayer1,        \* FALSE = §5.10: Layer-1 verdict ignores local policy; TRUE =
                             \*         negative control: a local banlist (Layer 2) modulates
                             \*         the Layer-1 verdict -> cross-peer determinism breaks.
          NoConverge,        \* FALSE = §5.10: a written marker is eventually observed by all peers;
                             \*         TRUE = LIVENESS negative control: a peer never observes the
                             \*         marker (non-convergent) -> RevocationConverges fails.
          PropBound,         \* §5.10 B — the declared `revocation_propagation_bound`, in ticks.
          MaxTick,           \* clock horizon (keeps TLC exhaustive)
          SkewVals,          \* §5.5 — the set of skews `S` a verifier may DECLARE ("declared in
                             \* its documentation and its `hello` (`skew_ms`)"), in the unit of
                             \* `t`. {0,1} is the smallest set that lets two peers declare
                             \* DIFFERENT `S`, which is the case §6.2's "may permissibly differ"
                             \* is about; {0} is RevokeDeltaZero.
          ExpiresAt,         \* §5.5 `end = expires_at`. 2 = the cap's interval [1, 2). 1 = an
                             \* EMPTY interval (`start = end`), RevokeEmptyInterval[Bug].
          IntervalGuard,     \* TRUE  = §5.5: the `start < end` conjunct is checked.
                             \* FALSE = negative control: it is dropped (RevokeEmptyIntervalBug).
          BoundedPropagation \* TRUE  = §5.10: a peer that commits to a finite
                             \*         revocation_propagation_bound and, as "A peer that commits
                             \*         to a bound declares it and honors it `[MUST]`" requires,
                             \*         observes a marker within B of the marker becoming
                             \*         observable at its authoritative source.
                             \* FALSE = a peer that commits to NO bound. CONFORMANT since
                             \*         v0.8.4.20. §5.10 went from what v0.8.2 through 0.8.4.18
                             \*         said, "MUST declare a finite `revocation_propagation_bound`",
                             \*         to the pin's "A peer MAY commit to a finite
                             \*         `revocation_propagation_bound`". Such a
                             \*         peer "still checks every marker it holds (§5.1) and MUST
                             \*         NOT advertise reason-about-able revocation. Its exposure
                             \*         is bounded by each capability's TTL alone." BoundHonored
                             \*         and ExposureBounded are the committing peer's obligations,
                             \*         and they FAIL of this one, which is what the text says of
                             \*         it. RevokeUnboundedBug keeps its name (a model file name
                             \*         is public surface); it is no longer a defect.

Peers == {"A", "B"}

(*--algorithm revoke
variables
  markerWritten = FALSE,                  \* §5.1: a marker exists at system/capability/revocations/{hex(h)}
  revObserved = [p \in Peers |-> FALSE],  \* §5.10: has peer p OBSERVED the marker? (async-convergent)
  t           = [p \in Peers |-> 1],      \* §5.10: each peer's once-per-verdict evaluation timestamp
  banned      = [p \in Peers |-> FALSE],  \* §5.10 Layer-2: a purely-local banlist bit (policy state)
  \* §5.5/§6.2: each verifier's DECLARED skew `S`. Sampled once per peer, not once per verdict:
  \* `t` is sampled per verdict, `S` is a declaration that holds across them. §6.2: "it is a
  \* Layer-1 input alongside `t`", which is why it belongs in the determinism antecedent below and
  \* not in the Layer-2 policy state that `banned` models.
  skew        = [p \in Peers |-> 0],
  \* §5.10 revocation-propagation bound. NOTE a DIFFERENT time axis from `t`: `t` is the
  \* per-verdict evaluation timestamp (a Layer-1 INPUT), `clock` measures PROPAGATION LATENCY —
  \* how long a marker takes to reach a peer. The two names exist to keep them apart.
  clock       = 0,                        \* discrete propagation clock
  markerAt    = 0,                        \* tick at which the marker became observable at source
  obsAt       = [p \in Peers |-> 0];      \* tick at which peer p observed it

define
  \* §5.5/§5.6 structural verdict — Lean's, abstracted as an opaque always-valid chain here.
  ChainValid == TRUE

  \* §5.5: "`start = not_before` if present else `created_at`; `end = expires_at`". One cap,
  \* minted once: start = 1, end = ExpiresAt (2 in every cfg but the empty-interval pair).
  NotBefore == 1

  \* §5.5 Validity, transcribed from the predicate:
  \*   "valid at a verifier iff `start < end` and `start − S ≤ now < end + S`"
  \* `start − S ≤ now` is written `start ≤ now + S` (Naturals). With IntervalGuard = FALSE the
  \* `start < end` conjunct is dropped: RevokeEmptyIntervalBug.
  \*
  \* RevokeDeltaZero (SkewVals = {0}) re-runs the full green set with every S = 0, where this is
  \* `1 <= t[p] /\ t[p] < 2`, i.e. t[p] = 1: §5.6 "A capability is expired at or past
  \* `expires_at + S`" at S = 0 is "at or past `expires_at`", and nothing else may move. It is
  \* now a self-check on this transcription, not on a sentence of the spec (v0.8.2's "`δ = 0`
  \* reproduces today's exact behavior" is gone).
  TTLok(p) == /\ (IF IntervalGuard THEN NotBefore < ExpiresAt ELSE TRUE)  \* start < end
              /\ NotBefore <= t[p] + skew[p]                              \* start − S ≤ now
              /\ t[p] < ExpiresAt + skew[p]                               \* now < end + S

  \* §5.5's pseudocode, transcribed separately as its four DENY lines (the first is 0.8.4's):
  \*   "if current.data.created_at > t + S: return DENY       ; 403 capability_not_yet_valid"
  \*   "if end is not null and start >= end: return DENY      ; 403 capability_expired"
  \*   "if t < start - S: return DENY                         ; 403 capability_not_yet_valid"
  \*   "if end is not null and t >= end + S: return DENY      ; 403 capability_expired"
  \* Under D11's `created_at` ≤ `start`, the first line implies the third (created_at > t + S
  \* gives start > t + S), so the disjunction below carries three disjuncts for four lines: the
  \* `created_at` line is absorbed by `t[p] + skew[p] < NotBefore`, exactly, at the model's
  \* `start` = `created_at`. Within that assumption the predicate and the pseudocode are still
  \* two statements of one rule in the same section; this asks that our transcriptions of them
  \* agree. Green rows only. Outside it (a `not_before` before `created_at`) they are not one
  \* rule -- the predicate admits what the first line refuses -- and this module does not look.
  PseudocodeAgrees ==
    \A p \in Peers :
      TTLok(p) <=> ~(\/ NotBefore >= ExpiresAt
                     \/ t[p] + skew[p] < NotBefore
                     \/ t[p] >= ExpiresAt + skew[p])

  \* §5.10 Layer-1 verdict: a function of (chain, `t`, observed markers) only — with `S` a
  \* Layer-1 input alongside `t` (§6.2). The HonorRevocation and LeakLayer1 switches drive two
  \* negative controls; in the correct model the local banlist (Layer 2) has NO effect.
  Verdict1(p) == /\ ChainValid
                 /\ TTLok(p)
                 /\ (IF HonorRevocation THEN ~revObserved[p] ELSE TRUE)
                 /\ (IF LeakLayer1      THEN ~banned[p]      ELSE TRUE)

  \* §5.1: once a peer has observed the marker, the cap fails every subsequent check there.
  RevokedNeverPasses == \A p \in Peers : revObserved[p] => ~Verdict1(p)

  \* §5.10: "the verdict MUST be identical across conformant peers given the same Layer 1 state
  \* **and the same evaluation timestamp `t`**", "including the same set of *observed*
  \* revocation entries". Divergence on different observed state, different `t` or different
  \* declared `S` is permitted (antecedent false).
  \*
  \* `skew` is in the antecedent because §6.2 puts it there: "two peers with different declared
  \* `S` may permissibly differ at the boundary, the same way different `t` does (§5.10)".
  \* `RevokeDeltaBlindBug` is the antecedent without it, run as a control.
  VerdictFnOfLayer1 ==
    (t["A"] = t["B"] /\ skew["A"] = skew["B"] /\ revObserved["A"] = revObserved["B"])
      => (Verdict1("A") = Verdict1("B"))

  \* NEGATIVE CONTROL — the defect is a verifier that APPLIES a skew without DECLARING it. §5.5
  \* requires `S` "declared in its documentation and its `hello` (`skew_ms`)", and §6.2 makes it
  \* "a Layer-1 input alongside `t`"; an undeclared `S` makes the verdict a function of hidden
  \* state, which §5.10's determinism MUST forbids. This is the antecedent blind to `skew`, and it
  \* MUST be violated once `skew` can differ. It now fires at BOTH ends of the interval: at
  \* t = 0 (S = 1 admits, S = 0 is not yet valid) and at t = 2 (S = 1 admits, S = 0 expired).
  \*
  \* D13: a violation says two peers agreeing on `t` and observed state still disagreed; it does
  \* not by itself say `skew` caused it. WitnessDeltaDivergence is the measurement.
  VerdictFnOfLayer1_DeltaBlind ==
    (t["A"] = t["B"] /\ revObserved["A"] = revObserved["B"]) => (Verdict1("A") = Verdict1("B"))

  \* NON-VACUITY WITNESS — `skew` actually changes a verdict, ALL ELSE EQUAL. Asserted as an
  \* invariant that MUST FAIL: two peers agreeing on `t` and on observed-revocation state,
  \* declaring DIFFERENT `S`, reaching DIFFERENT verdicts.
  \*
  \* THE `revObserved` CONJUNCT IS THE WHOLE WITNESS. Its first draft lacked it and TLC satisfied
  \* the property with peers that differed on OBSERVED REVOCATION, `skew` differing only
  \* incidentally — caught by reading the trace, not the exit status.
  WitnessDeltaDivergence ==
    ~(/\ t["A"] = t["B"]
      /\ revObserved["A"] = revObserved["B"]
      /\ skew["A"] # skew["B"]
      /\ Verdict1("A") # Verdict1("B"))

  \* NON-VACUITY WITNESS — the LOWER boundary is inclusive and is moved by `S`. §5.5: "valid ...
  \* iff ... `start − S ≤ now`"; "Otherwise, below `start − S` is not yet valid". MUST FAIL: a reachable
  \* state in which a peer evaluates at t = start − S with S > 0 (so `t` is before `start`) and
  \* the verdict passes. Without it, a transcription that left `S` off the lower end, or made it
  \* strict, could keep every other row as it is (the skew witness can fire at the upper end).
  WitnessLowerBoundary ==
    ~(\E p \in Peers : /\ t[p] < NotBefore
                       /\ t[p] + skew[p] = NotBefore
                       /\ Verdict1(p))

  \* §5.5: "An empty interval is expired (403 `capability_expired`) whatever its start"; §5.6 rule
  \* 2: `ttl_ms: 0` "yields `expires_at = created_at`" (at v0.8.4 §5.6 added that such a token
  \* "is therefore expired at every instant"; 0.8.4.13 leaves it to §5.5).
  \* With ExpiresAt = NotBefore no verdict passes, at any `t` and any declared `S`. Holds
  \* vacuously when the interval is non-empty; asserted on the empty-interval cfg pair.
  \* NOTE it is the `start < end` conjunct, and only S > 0, that make this load-bearing: at S = 0
  \* `start ≤ now < end` is empty anyway when start = end.
  EmptyIntervalNeverPasses ==
    (NotBefore >= ExpiresAt) => (\A p \in Peers : ~Verdict1(p))

  \* §5.10 — THE BOUND IS HONORED. Once the marker is observable at its authoritative source,
  \* every peer that committed to a finite bound B has observed it by B ticks later: the
  \* "honors it" of "A peer that commits to a bound declares it and honors it `[MUST]`". (At
  \* 0.8.4.18 this was the "honor" half of a floor every peer owed: "have, declare, and honor".)
  BoundHonored ==
    (markerWritten /\ clock > markerAt + PropBound) => (\A p \in Peers : revObserved[p])

  \* §5.10 — "Given a declared bound `B`, the revocation exposure window for a cap verified at
  \* this peer is `min(TTL_granularity, B)` — a reason-about-able quantity." A revoked cap can
  \* still pass only inside that window: the B term is the clock bound below; the TTL term is
  \* TTLok, which Verdict1 carries.
  ExposureBounded ==
    \A p \in Peers : (markerWritten /\ Verdict1(p)) => (clock <= markerAt + PropBound)
end define;

\* Each peer samples its per-verdict `t`, its declared `S` and its (irrelevant-to-Layer-1) local
\* policy state, then asynchronously observes the marker once it is written (§5.10).
\* `t` ranges over {0..3}: start − S, start, end, end + S for S \in {0, 1}.
fair process peerproc \in Peers
begin
  PSample:
    with tv \in {0, 1, 2, 3}, bv \in {TRUE, FALSE}, sv \in SkewVals do
      t[self] := tv || banned[self] := bv || skew[self] := sv;
    end with;
  PSync:
    either
      await markerWritten;            \* §5.10: observation is async — converges once the marker exists
      revObserved[self] := TRUE ||    \* monotonic: markers are content-addressed (§5.10)
      obsAt[self] := clock;           \* §5.10: record WHEN, for the propagation-bound check
    or
      await NoConverge;               \* LIVENESS NEG CONTROL: peer finishes blind, never observing the marker
      skip;
    end either;
end process;

\* The revoker writes the marker (§5.1: "Every operation that revokes ... writes a marker").
\* markerAt records the tick at which it becomes observable AT ITS AUTHORITATIVE SOURCE — the
\* start of the §5.10 propagation window.
fair process revoker = "rev"
begin
  RWrite:
    markerWritten := TRUE || markerAt := clock;
end process;

\* §5.10 propagation clock.
\*
\* MODELING NOTE (D11 — declare the device): a DEADLINE in an untimed TLA+ model is expressed
\* by refusing to advance the clock past it. While a peer that declares and honors a finite
\* bound B has not observed a marker that became observable B ticks ago, time cannot pass —
\* i.e. the peer's sync/subscription cadence is what makes the bound real. This models a peer
\* that HONORS its bound; it does not prove any cadence achieves it (a deployment property).
\* With BoundedPropagation = FALSE the guard is absent: §5.10's "otherwise unbounded" window.
\* WHAT BRINGS THE MARKER is not modeled either way. §5.10: "Core alone brings a peer no marker
\* from another, so honoring a bound rests on the mechanism that does, sync or subscription."
\* The guard below stands for that mechanism's cadence; this module has no sync and no
\* subscription (D11).
fair process ticker = "clk"
begin
  Tick:
    while clock < MaxTick do
      await ~(BoundedPropagation /\ markerWritten
              /\ clock >= markerAt + PropBound
              /\ \E p \in Peers : ~revObserved[p]);
      clock := clock + 1;
    end while;
end process;

end algorithm; *)
\* BEGIN TRANSLATION
\* Hand-maintained to match the algorithm above at the 2026-11-28 re-pin (the chksum was dropped
\* rather than left stale); `make translate SPEC=Revoke` regenerates it.
VARIABLES pc, markerWritten, revObserved, t, banned, skew, clock, markerAt,
          obsAt

(* define statement *)
ChainValid == TRUE

NotBefore == 1

TTLok(p) == /\ (IF IntervalGuard THEN NotBefore < ExpiresAt ELSE TRUE)
            /\ NotBefore <= t[p] + skew[p]
            /\ t[p] < ExpiresAt + skew[p]

PseudocodeAgrees ==
  \A p \in Peers :
    TTLok(p) <=> ~(\/ NotBefore >= ExpiresAt
                   \/ t[p] + skew[p] < NotBefore
                   \/ t[p] >= ExpiresAt + skew[p])

Verdict1(p) == /\ ChainValid
               /\ TTLok(p)
               /\ (IF HonorRevocation THEN ~revObserved[p] ELSE TRUE)
               /\ (IF LeakLayer1      THEN ~banned[p]      ELSE TRUE)

RevokedNeverPasses == \A p \in Peers : revObserved[p] => ~Verdict1(p)

VerdictFnOfLayer1 ==
  (t["A"] = t["B"] /\ skew["A"] = skew["B"] /\ revObserved["A"] = revObserved["B"])
    => (Verdict1("A") = Verdict1("B"))

VerdictFnOfLayer1_DeltaBlind ==
  (t["A"] = t["B"] /\ revObserved["A"] = revObserved["B"]) => (Verdict1("A") = Verdict1("B"))

WitnessDeltaDivergence ==
  ~(/\ t["A"] = t["B"]
    /\ revObserved["A"] = revObserved["B"]
    /\ skew["A"] # skew["B"]
    /\ Verdict1("A") # Verdict1("B"))

WitnessLowerBoundary ==
  ~(\E p \in Peers : /\ t[p] < NotBefore
                     /\ t[p] + skew[p] = NotBefore
                     /\ Verdict1(p))

EmptyIntervalNeverPasses ==
  (NotBefore >= ExpiresAt) => (\A p \in Peers : ~Verdict1(p))

BoundHonored ==
  (markerWritten /\ clock > markerAt + PropBound) => (\A p \in Peers : revObserved[p])

ExposureBounded ==
  \A p \in Peers : (markerWritten /\ Verdict1(p)) => (clock <= markerAt + PropBound)


vars == << pc, markerWritten, revObserved, t, banned, skew, clock, markerAt,
           obsAt >>

ProcSet == (Peers) \cup {"rev"} \cup {"clk"}

Init == (* Global variables *)
        /\ markerWritten = FALSE
        /\ revObserved = [p \in Peers |-> FALSE]
        /\ t = [p \in Peers |-> 1]
        /\ banned = [p \in Peers |-> FALSE]
        /\ skew = [p \in Peers |-> 0]
        /\ clock = 0
        /\ markerAt = 0
        /\ obsAt = [p \in Peers |-> 0]
        /\ pc = [self \in ProcSet |-> CASE self \in Peers -> "PSample"
                                        [] self = "rev" -> "RWrite"
                                        [] self = "clk" -> "Tick"]

PSample(self) == /\ pc[self] = "PSample"
                 /\ \E tv \in {0, 1, 2, 3}:
                      \E bv \in {TRUE, FALSE}:
                        \E sv \in SkewVals:
                          /\ banned' = [banned EXCEPT ![self] = bv]
                          /\ skew' = [skew EXCEPT ![self] = sv]
                          /\ t' = [t EXCEPT ![self] = tv]
                 /\ pc' = [pc EXCEPT ![self] = "PSync"]
                 /\ UNCHANGED << markerWritten, revObserved, clock, markerAt,
                                 obsAt >>

PSync(self) == /\ pc[self] = "PSync"
               /\ \/ /\ markerWritten
                     /\ /\ obsAt' = [obsAt EXCEPT ![self] = clock]
                        /\ revObserved' = [revObserved EXCEPT ![self] = TRUE]
                  \/ /\ NoConverge
                     /\ TRUE
                     /\ UNCHANGED <<revObserved, obsAt>>
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << markerWritten, t, banned, skew, clock,
                               markerAt >>

peerproc(self) == PSample(self) \/ PSync(self)

RWrite == /\ pc["rev"] = "RWrite"
          /\ /\ markerAt' = clock
             /\ markerWritten' = TRUE
          /\ pc' = [pc EXCEPT !["rev"] = "Done"]
          /\ UNCHANGED << revObserved, t, banned, skew, clock, obsAt >>

revoker == RWrite

Tick == /\ pc["clk"] = "Tick"
        /\ IF clock < MaxTick
              THEN /\ ~(BoundedPropagation /\ markerWritten
                        /\ clock >= markerAt + PropBound
                        /\ \E p \in Peers : ~revObserved[p])
                   /\ clock' = clock + 1
                   /\ pc' = [pc EXCEPT !["clk"] = "Tick"]
              ELSE /\ pc' = [pc EXCEPT !["clk"] = "Done"]
                   /\ clock' = clock
        /\ UNCHANGED << markerWritten, revObserved, t, banned, skew, markerAt,
                        obsAt >>

ticker == Tick

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == revoker \/ ticker
           \/ (\E self \in Peers: peerproc(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Peers : WF_vars(peerproc(self))
        /\ WF_vars(revoker)
        /\ WF_vars(ticker)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* ===== Liveness (checked as PROPERTY; needs the WF supplied by `fair process`) =====

\* §5.10: "revocation markers are designed to converge" — a written marker is eventually
\* observed by every peer.
RevocationConverges == markerWritten ~> (\A p \in Peers : revObserved[p])

\* NON-VACUITY WITNESS (PROPERTIES.md §C.4 / RevokeWitness.cfg). Asserted as an invariant that
\* MUST FAIL: a reachable state in which a marker was written and observed by every peer, so the
\* revocation properties above are not vacuously true of a model in which nothing is revoked.
WitnessRevocationObserved == ~(markerWritten /\ \A p \in Peers : revObserved[p])
====
