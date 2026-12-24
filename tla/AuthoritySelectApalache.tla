---- MODULE AuthoritySelectApalache ----
\* Apalache (SMT) second engine on tla/AuthoritySelect.tla — §6.8's authority-selection MUST.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.5 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Same override, same reason, and the SUBJECT is what carries it: `docs/CORROBORATION.md`
\* holds `authority-select` with BOTH of its files at one snapshot. Re-pinned 2026-11-28 from
\* `v0.8.2.25` to `v0.8.3.39` together with the TLC module, whose header carries the
\* transcription, the two adopted findings, and the two candidate text inconsistencies. Retargeting one file of a
\* multi-engine subject would publish two engines over two texts as agreement, which is the
\* failure AGENTS.md's retarget rule names. See AuthoritySelect.tla's header for why the rule
\* modeled here does not exist at the core pin at all.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* WHAT THE SECOND ENGINE BUYS, AND WHAT IT DOES NOT.
\*
\* BUYS: §6.8's rows are STRUCTURAL claims about which authority a check consults, and a
\* structural claim should hold for a dispatch chain of ANY length, not just the 3-hop chain
\* TLC enumerates. `MisclassificationCostsAvailabilityOnly` is the one that most wants this:
\* it quantifies over all three readings of the discriminator, and as a bounded result it is a
\* statement about chains of three. Proved inductive it is a statement about the rule.
\*
\* DOES NOT BUY: independence from the transcription. This is the same author's reading of the
\* same §6.8 text as the TLC module, so a misreading survives both (`docs/CORROBORATION.md`,
\* docs/DISCIPLINE-CHARTER.md D16's counter-clause). It also does not buy a second READER, and it cannot reach
\* the 5th wall — whether the three rows as transcribed are what the section means.
\*
\* ⭐ AND D16'S OWN ADVICE WAS FOLLOWED AND CAME BACK EMPTY, WHICH IS WORTH RECORDING RATHER
\* THAN OMITTING. The rule is "point the second engine at the first one's `Init`, not at its
\* invariants" — five times now that has found what the first engine structurally could not.
\* Here it finds nothing, because `AuthoritySelect.tla`'s `Init` restricts NOTHING: the chain
\* starts empty and each hop's origin, provenance and path are chosen freely, which is already
\* wider than any implementation. The domain restriction this module DOES carry is the hop
\* COUNT, and that is exactly what induction removes. A session that reports only the times the
\* technique paid is reporting a selected sample.
\*
\* THE STRENGTHENING is `DecisionSound`: a decided hop carries exactly the verdict `Decide`
\* computes for it, and an undecided hop is untouched. It is sound because a hop's inputs
\* (origin / prov / path) never change once it has arrived — `Check` writes only `outcome`.
\* It is also STRONG ENOUGH ON ITS OWN: every property here follows from it, because each is a
\* statement about what `Decide` returns. So `IndInit` is `TypeOK /\ DecisionSound` for every
\* row rather than one strengthened init per invariant, and ONE closure row covers them all.
\*
\* v0.8.3.39 ADDS A FIFTH CONSTANT, `MaxScope`, AND IT IS NOT A CONTROL — each value is a
\* legal handler (no `max_scope`; a declared one extending the own grant; an empty own grant
\* with none). The closure is therefore run once PER VALUE (ConstInitOK, ConstInitMaxScope,
\* ConstInitEmptyBound): `DecisionSound` does not mention `MaxScope`, but `Decide` does, so a
\* closure under one bound shape says nothing about another.
\*
\* v0.8.5 ADDS A SIXTH, `PeerRootReach`, AND IT IS A CONTROL. Row 3 now ends the peer-root
\* state at "the dispatch the peer itself makes"; through v0.8.4.18 `Spawn` could label a
\* sub-dispatch peer-root and no property looked at it (the TLC module's header). The
\* strengthening gains one conjunct, conditional on the constant: no sub-dispatch is
\* peer-root. `SubDispatchChecked` follows from it, because every branch of `AuthSetUnder`
\* but row 3's is non-empty.
EXTENDS Integers, FiniteSets

CONSTANTS
  \* @type: Str;
  AuthoritySource,   \* "selected" | "propagated" | "grant"
  \* @type: Str;
  Discriminator,     \* "serves" | "derivation" | "initiator"
  \* @type: Str;
  Row1Authorities,   \* "both" | "caller-only" | "grant-only" | "propagated-principal"
  \* @type: Bool;
  PeerRootChecked,   \* §6.8 row 3: FALSE = no check, which is the rule
  \* @type: Str;
  PeerRootReach,     \* "dispatch" (v0.8.5 row 3: "the dispatch the peer itself makes, and no
                     \* other") | "chain" (control: a sub-dispatch inherits peer-root)
  \* @type: Str;
  MaxScope           \* "none" | "declared" | "emptyNone" — the serve bound's shape

H       == {1, 2, 3}
Origins == {"unused", "caller", "armed", "standing", "autonomous", "peerroot"}
Provs   == {"none", "named", "derived", "own"}
Paths   == {"pc", "pg", "pb", "px", "pa", "ps", "pn"}
Outcomes == {"pending", "allow", "deny"}

\* Abstract path coverage — overlapping, NOT nested. See the TLC module for the seven points.
\* (D11, as in the TLC module: coverage here is by a grant that survived v0.8.4 §6.3's skip
\* "if not constraints_declared(grant, handler_pattern, local_peer_id, local_peer_id):
\* continue"; §5.6 constraints themselves are not modelled.)
\* §6.3 `serve_bound`: "The manifest's max_scope when declared; otherwise the handler's own
\* grant", and an absent grant gives "{data: {grants: []}}".
\* @type: Str => Bool;
InGrant(p) == MaxScope # "emptyNone" /\ p \in {"pg", "pb"}
\* @type: Str => Bool;
InBound(p) ==
  IF MaxScope = "none" THEN InGrant(p)
  ELSE IF MaxScope = "declared" THEN (InGrant(p) \/ p = "px")
  ELSE FALSE

\* @type: (Str, Str) => Bool;
Covers(a, p) ==
  IF a = "caller" THEN p \in {"pc", "pb", "px"}
  ELSE IF a = "grant" THEN InGrant(p)
  ELSE IF a = "bound" THEN InBound(p)
  ELSE IF a = "armed" THEN p \in {"pg", "pa"}
  ELSE IF a = "stale" THEN p = "ps"
  ELSE FALSE

VARIABLES
  \* @type: Int -> Str;
  origin,
  \* @type: Int -> Str;
  prov,
  \* @type: Int -> Str;
  path,
  \* @type: Int -> Str;
  outcome

\* The annotation is REQUIRED here and is not boilerplate: all four variables have the same
\* type, so Snowcat cannot tell a 4-tuple from a `Seq` and refuses the module ("Found 2
\* matching operator signatures").
\* @type: <<Int -> Str, Int -> Str, Int -> Str, Int -> Str>>;
vars == << origin, prov, path, outcome >>

\* @type: Int => Bool;
Live(h) == origin[h] = "caller"
\* @type: Int => Bool;
Armed(h) == origin[h] = "armed"
\* @type: Int => Bool;
Ext(h) == origin[h] \in {"caller", "armed", "standing"}

\* The value in `ctx.caller_capability` at this hop — propagated unchanged, for attribution.
\* @type: Int => Str;
PropAt(h) == IF Ext(h) THEN "caller" ELSE "stale"

\* Row 1's principal — §6.3 `check_caller_path`: the live caller's verified capability, or a
\* standing capability a principal armed — "never a propagated one".
\* @type: Int => Str;
Principal(h) == IF Armed(h) THEN "armed" ELSE "caller"

\* @type: (Str, Int) => Bool;
Row1Under(disc, h) ==
  IF disc = "serves" THEN ((Live(h) \/ Armed(h)) /\ prov[h] \in {"named", "derived"})
  ELSE IF disc = "derivation" THEN prov[h] = "named"
  ELSE Ext(h)

\* @type: (Str, Str, Str, Int) => Set(Str);
AuthSetUnder(src, disc, r1, h) ==
  IF origin[h] = "peerroot" /\ ~PeerRootChecked
    THEN {}
  ELSE IF src = "propagated" THEN {PropAt(h)}
  ELSE IF src = "grant" THEN {"grant"}
  ELSE IF Row1Under(disc, h)
    THEN (IF r1 = "both" THEN {Principal(h), "bound"}
          ELSE IF r1 = "caller-only" THEN {Principal(h)}
          ELSE IF r1 = "propagated-principal" THEN {PropAt(h), "bound"}
          ELSE {"grant"})
  ELSE {"grant"}

\* @type: (Str, Str, Str, Int) => Str;
DecideUnder(src, disc, r1, h) ==
  IF \A a \in AuthSetUnder(src, disc, r1, h) : Covers(a, path[h])
    THEN "allow" ELSE "deny"

\* @type: Int => Set(Str);
AuthSet(h) == AuthSetUnder(AuthoritySource, Discriminator, Row1Authorities, h)
\* @type: Int => Str;
Decide(h) == DecideUnder(AuthoritySource, Discriminator, Row1Authorities, h)

\* @type: Int => Str;
SpecVerdict(h) == DecideUnder("selected", "serves", "both", h)
\* @type: Int => Set(Str);
SpecAuths(h) == AuthSetUnder("selected", "serves", "both", h)
\* @type: Int => Str;
V21Verdict(h) == DecideUnder("selected", "derivation", "both", h)
\* @type: Int => Str;
PropVerdict(h) == DecideUnder("propagated", "serves", "both", h)
\* @type: Int => Set(Str);
PropAuths(h) == AuthSetUnder("propagated", "serves", "both", h)

\* §6.3: "an access that exercises a principal's authority (§6.8 row 1)".
\* @type: Int => Bool;
Serves(h) == (Live(h) \/ Armed(h)) /\ prov[h] \in {"named", "derived"}
\* @type: Int => Bool;
InScope(h) == origin[h] # "unused" /\ origin[h] # "peerroot"

\* ----- the §6.8 properties (transcribed from AuthoritySelect.tla) -----
NoDeputySubstitution ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ ~Serves(h))
                 => Covers("grant", path[h])

CallerFacingNeedsCaller ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ Serves(h))
                 => Covers(Principal(h), path[h])

Row1CeilingHolds ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ Serves(h))
                 => Covers("bound", path[h])

ServeBoundCeilsRow1 ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h))
                 => (IF Serves(h) THEN Covers("bound", path[h]) ELSE Covers("grant", path[h]))

\* Holds only where the serve bound is the own grant (MaxScope "none"; vacuously "emptyNone").
HandlerGrantIsAlwaysCeiling ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h)) => Covers("grant", path[h])

\* §6.8: "Where the serve bound is the default … an access wrongly placed in row 1 can only be
\* refused, never over-authorized." Quantified over all three readings of the discriminator,
\* so its green is a claim about the RULE — and unbounded here rather than over chains of three.
MisclassificationCostsAvailabilityOnly ==
  \A h \in H :
    \A d \in {"serves", "derivation", "initiator"} :
      (DecideUnder("selected", d, Row1Authorities, h) = "allow" /\ InScope(h))
        => Covers("grant", path[h])

\* §6.8: "A declared `max_scope` gives the property up on the paths it adds beyond the own
\* grant, and only there".
MisclassificationConfinedToDeclaredReach ==
  \A h \in H :
    \A d \in {"serves", "derivation", "initiator"} :
      (DecideUnder("selected", d, Row1Authorities, h) = "allow" /\ InScope(h))
        => (Covers("grant", path[h]) \/ Covers("bound", path[h]))

NoStaleTokenAuthority ==
  \A h \in H : (origin[h] # "unused") => ("stale" \notin AuthSet(h))

OwnBehalfNotSpuriouslyDenied ==
  \A h \in H : (origin[h] # "unused" /\ InScope(h) /\ ~Serves(h) /\ Covers("grant", path[h]))
                 => outcome[h] # "deny"

PeerRootNeverDenied ==
  \A h \in H : (origin[h] = "peerroot") => outcome[h] # "deny"

\* §6.8 row 3 at v0.8.5: a sub-dispatch "is §5.2 state (b)", so the check runs on it.
SubDispatchChecked ==
  \A h \in H : (h > 1 /\ origin[h] # "unused") => AuthSet(h) # {}

EmptyBoundServesNothing ==
  (MaxScope = "emptyNone") =>
    \A h \in H : (InScope(h) /\ Serves(h)) => outcome[h] # "allow"

EmptyGrantActsForNoOne ==
  (MaxScope = "emptyNone") =>
    \A h \in H : (InScope(h) /\ ~Serves(h)) => outcome[h] # "allow"

\* ----- non-vacuity witnesses (each asserted IN ORDER TO BE VIOLATED) -----
WitnessDerivedAllowed ==
  ~(\E h \in H : prov[h] = "derived" /\ Serves(h) /\ outcome[h] = "allow")

WitnessStandingLeg ==
  ~(\E h \in H : origin[h] = "standing" /\ outcome[h] # "pending")

WitnessAdvanceDispatch ==
  ~(\E h \in H : Armed(h) /\ prov[h] = "own" /\ outcome[h] = "allow")

WitnessArmedAllowed ==
  ~(\E h \in H : Armed(h) /\ Serves(h) /\ outcome[h] = "allow")

\* §6.8's own wire-invisibility sentence: both readings allow, and differ only in which
\* authority was consulted.
WitnessSilentSubstitution ==
  ~(\E h \in H :
      /\ origin[h] # "unused"
      /\ SpecVerdict(h) = "allow"
      /\ PropVerdict(h) = "allow"
      /\ SpecAuths(h) # PropAuths(h))

\* A sub-dispatch beneath a peer-root hop is reached and decided.
WitnessSubDispatchUnderPeerRoot ==
  ~(\E h \in H : h > 1 /\ origin[1] = "peerroot" /\ outcome[h] # "pending")

WitnessReadingsDiverge ==
  ~(\E h \in H : origin[h] # "unused" /\ SpecVerdict(h) # V21Verdict(h))

\* §6.8: "a misfiled own-behalf access on such a path is authorized by a principal's
\* capability". Asserted under ConstInitMaxScope.
WitnessMisfiledOnDeclaredReach ==
  ~(\E h \in H :
      \E d \in {"serves", "derivation", "initiator"} :
        /\ InScope(h)
        /\ ~Serves(h)
        /\ DecideUnder("selected", d, Row1Authorities, h) = "allow"
        /\ ~Covers("grant", path[h]))

\* ----- the inductive strengthening -----
\* A decided hop carries exactly the verdict the rule computes for it; an unused slot is
\* undecided and carries the defaults. Sound because `Check` writes only `outcome`, and
\* `Decide(h)` reads only slot h's own inputs and the constants.
DecisionSound ==
  /\ \A h \in H : (outcome[h] # "pending") => (outcome[h] = Decide(h))
  /\ \A h \in H : (origin[h] = "unused") => (outcome[h] = "pending")
  /\ \A h \in H : (origin[h] = "unused") => (prov[h] = "none" /\ path[h] = "pn")
  /\ \A h \in H : (origin[h] # "unused") => (prov[h] # "none")
  \* v0.8.5 row 3: no sub-dispatch is peer-root. Closed because `Spawn` draws from
  \* `SubOrigins` and `Originate` writes only slot 1.
  /\ (PeerRootReach = "dispatch") => (\A h \in H : (h > 1) => (origin[h] # "peerroot"))

TypeOK ==
  /\ origin  \in [H -> Origins]
  /\ prov    \in [H -> Provs]
  /\ path    \in [H -> Paths]
  /\ outcome \in [H -> Outcomes]

IndInit == TypeOK /\ DecisionSound

\* ----- transitions -----
Init ==
  /\ origin  = [h \in H |-> "unused"]
  /\ prov    = [h \in H |-> "none"]
  /\ path    = [h \in H |-> "pn"]
  /\ outcome = [h \in H |-> "pending"]

Originate ==
  /\ origin[1] = "unused"
  /\ \E o \in Origins \ {"unused"} : \E v \in Provs \ {"none"} : \E p \in Paths :
       /\ origin' = [origin EXCEPT ![1] = o]
       /\ prov'   = [prov   EXCEPT ![1] = v]
       /\ path'   = [path   EXCEPT ![1] = p]
  /\ UNCHANGED outcome

\* A sub-dispatch's origin; see the TLC module.
\* @type: Int => Set(Str);
SubOrigins(q) ==
  IF PeerRootReach = "chain" /\ origin[q] = "peerroot"
    THEN {"peerroot"}
    ELSE Origins \ {"unused", "peerroot"}

Spawn(h) ==
  /\ origin[h] = "unused"
  /\ \E q \in H :
       /\ q < h
       /\ outcome[q] = "allow"
       /\ \E o \in SubOrigins(q) : \E v \in Provs \ {"none"} : \E p \in Paths :
            /\ origin' = [origin EXCEPT ![h] = o]
            /\ prov'   = [prov   EXCEPT ![h] = v]
            /\ path'   = [path   EXCEPT ![h] = p]
  /\ UNCHANGED outcome

Check(h) ==
  /\ origin[h] # "unused"
  /\ outcome[h] = "pending"
  /\ outcome' = [outcome EXCEPT ![h] = Decide(h)]
  /\ UNCHANGED << origin, prov, path >>

Next ==
  \/ Originate
  \/ \E h \in H : (Spawn(h) \/ Check(h))
  \/ UNCHANGED vars

\* ----- constant inits -----
\* §6.8 as written at v0.8.3.39, the serve bound at its default (the own grant).
ConstInitOK ==
  /\ AuthoritySource = "selected" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"

\* §6.8 as written, for a handler that declares `max_scope` beyond its own grant. Not a control.
ConstInitMaxScope ==
  /\ AuthoritySource = "selected" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "declared" /\ PeerRootReach = "dispatch"

\* §6.8 as written, for a handler with an empty own grant and no `max_scope`. Not a control.
ConstInitEmptyBound ==
  /\ AuthoritySource = "selected" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "emptyNone" /\ PeerRootReach = "dispatch"

\* Controls — each weakens the model AWAY from §6.8, and each names a reading the section or
\* §6.3 records somebody holding or forbids by name.
ConstInitBugPropagated ==
  /\ AuthoritySource = "propagated" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"       /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
ConstInitBugGrant ==
  /\ AuthoritySource = "grant" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"  /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
ConstInitBugDerivation ==
  /\ AuthoritySource = "selected" /\ Discriminator = "derivation"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
ConstInitBugInitiator ==
  /\ AuthoritySource = "selected" /\ Discriminator = "initiator"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
ConstInitBugFlat ==
  /\ AuthoritySource = "selected"   /\ Discriminator = "serves"
  /\ Row1Authorities = "grant-only" /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
\* §6.8 row 3 at v0.8.5: "A sub-dispatch a handler makes beneath it ... is not one".
ConstInitBugPeerRootReach ==
  /\ AuthoritySource = "selected" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "chain"
ConstInitBugPeerRoot ==
  /\ AuthoritySource = "selected" /\ Discriminator = "serves"
  /\ Row1Authorities = "both"     /\ PeerRootChecked = TRUE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
\* §6.8 row 1: "never a propagated one".
ConstInitBugPropagatedPrincipal ==
  /\ AuthoritySource = "selected"             /\ Discriminator = "serves"
  /\ Row1Authorities = "propagated-principal" /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"

\* WERE FINDING cinits through v0.8.2.25 (ConstInitFindingSignature / ConstInitFindingDeputy).
\* The text adopted both at 0.8.3.1 — §6.3 "ONE CALL OF THIS FUNCTION EVALUATES ONE AUTHORITY,
\* so row 1 is never a single call", §6.8 "Omitting the ceiling and misreading the
\* discriminator are each a defect alone; together they are an escalation" — so they are now
\* controls, renamed to say so.
ConstInitBugSignature ==
  /\ AuthoritySource = "selected"    /\ Discriminator = "serves"
  /\ Row1Authorities = "caller-only" /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
ConstInitBugDeputy ==
  /\ AuthoritySource = "selected"    /\ Discriminator = "initiator"
  /\ Row1Authorities = "caller-only" /\ PeerRootChecked = FALSE
  /\ MaxScope = "none" /\ PeerRootReach = "dispatch"
====
