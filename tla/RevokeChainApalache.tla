---- MODULE RevokeChainApalache ----
\* Apalache (SMT) second engine on tla/RevokeChain.tla -- revocation over EVERY link of a chain,
\* through `minted_under`, and across a loss of state, at one peer.
\*
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\*
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, re-validated against
\* spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md, read against the text and not against the first
\* engine's paraphrase of it. Verbatim:
\*
\*   §5.1 "A capability is revoked when a marker exists at
\*    `system/capability/revocations/{hex(h)}` for its content hash `h`, or for the content hash
\*    of any link in its chain." ; "`is_revoked` algorithm `[MUST]`. Every peer checks every
\*    link" -- Revoked, InChain.
\*   §5.1 "An operation that revokes writes the marker before it removes any index of the token
\*    `[MUST]`." -- RevokeStep, two steps; MarkerFirst orders them.
\*   §5.1 "Issuance records `[MUST]`. Every root whose granter is the local peer ...
\*    is recorded" ; "The record is read at root trust (§5.5), as its own step after revocation
\*    (§5.2 step 4b)." ; "A peer MAY drop a record at any time" ; "A record never un-revokes: a
\*    root with a marker on any link of its chain is revoked whether or not its record is bound."
\*    -- RootTrusted, DropRecord.
\*   §5.1 "Across a restart, one of two `[MUST]`. Either every revocation marker the
\*    peer wrote survives the restart, or none of the authority a marker can end does: no
\*    issuance record, and no stored entry carrying `minted_under` (§6.2)." ; "On the second
\*    branch, every root the peer mints after the start MUST differ from every root it minted
\*    before." -- Restart, Remint.
\*   §5.1 "Authority the peer derives from its own configuration at every start MAY omit it: that
\*    act issues it again, under new records, and a revocation of it that must outlive a restart
\*    belongs in the configuration. Losing state is then always safe (§1.12 P-12)." -- ConfigRoot.
\*   §6.2 rule 3: an entry minted at a caller's request records the presented capability as
\*    `minted_under`, and "whatever reads it — dispatch reading a handler's grant (§6.8 item 5),
\*    a mint reading a policy entry — checks every link of its chain for validity (§5.5
\*    *Validity*) and revocation (§5.1 `is_revoked`). Revoking the caller's token revokes what
\*    it minted." -- EntryHonored.
\*   §6.8 item 5, which says what that check reads: "What the check re-reads are the facts about
\*    that chain that can change after the mint: that it is still held, every link's revocation
\*    (§5.1 `is_revoked`), and every link's validity interval (§5.5 *Validity*). The root's
\*    issuance record is not among them (§5.1)." And §5.1: "A stored entry carrying
\*    `minted_under` (§6.2) does not read its root's record." -- EntryHonored carries the
\*    revocation half; the other two are D11 below.
\*    (0.8.4.10, core -F. At v0.8.4 item 5 also re-read "the root's issuance record (§5.5 Root
\*    trust)", against §5.1's sentence above, and EntryHonored read the record. It no longer
\*    does. No verdict rests on it: every property's antecedent is a revoked link whose marker
\*    every text branch keeps, and the controls fail through a PRESENTED token's Honored, which
\*    still reads the record at root trust.)
\*   §1.12 P-6 "A request executes only under authority its author holds, through a chain none
\*    of whose links is revoked or expired" ; P-12 "Losing state never widens what a peer
\*    honors. ... honors at most what it honored before".
\*
\* WHAT A SECOND ENGINE BUYS HERE. TLC enumerates every forest of 4 tokens and every run of that
\* model up to two restarts. This module proves the three green claims (and P12ConfigChain)
\* INDUCTIVE: from every state the strengthening describes, over runs of ANY length -- with the
\* forest still symbolic, so every forest of 4 at once. Independent METHOD, same transcription
\* author: a shared misreading of §5.1 survives both engines (the 5th wall,
\* ../docs/ASSURANCE-MAP.md), and no engine moves it.
\*
\* ═══ THE ENCODING: `Chain` AND `RootOf` AS A LADDER OF STATE VARIABLES ════════════════════
\* RevokeChain.tla defines both by `RECURSIVE`, which Apalache does not support. Following
\* ../docs/agents/memory/APALACHE-ENCODING.md, the recursion becomes a ladder of STATE VARIABLES,
\* each one application of the step to the level below, written as FUNCTION CONSTRUCTORS:
\*   parent           -- the first ancestor (the first rung is the forest itself)
\*   up2 = StepUp(parent), up3 = StepUp(up2)  -- the 2nd and 3rd ancestors (0 past the root)
\*   rootOf           -- the last non-zero rung
\* `Chain(t)` is then {t, parent[t], up2[t], up3[t]} minus 0, written as the predicate
\* `InChain(t, l)`. The forest is fixed at Init, so the ladder is fixed too: `Next` leaves it
\* UNCHANGED, and the obligations below are properties of the Init alone.
\*
\* EVERY LADDER DEPTH IS A CLAIM, so the depth is checked, not asserted. Three rows carry it:
\*   UnrollDeep           -- the walk has reached 0 one rung past the top (`up3`): no chain is
\*                           longer than the ladder. Fails at N = 5 (ConstInitLadderShort).
\*   LadderIsFixedPoint   -- the ladder's InChain and rootOf SATISFY RevokeChain.tla's two
\*                           defining equations ("a solution exists, and the ladder is it").
\*   FixedPointUniqueChain / FixedPointUniqueRoot -- each equation has ONLY ONE solution, so the
\*                           ladder's answer is THE `Chain` / `RootOf` TLC evaluates rather than
\*                           an answer. Written universally: `\E f \in [S -> T]` inside an
\*                           invariant is rejected by the encoder, the universal is skolemized.
\* Neither failure would print anything -- a short ladder computes a wrong set silently -- which
\* is why they are rows (tla/AttestRevokeApalache.tla's pattern, one layer simpler: this is a
\* single recursion over a well-founded pointer, not a mutual one).
\*
\* ═══ THE STRENGTHENING ═══════════════════════════════════════════════════════════════════
\* (each in IndInit; IndInit itself is a base row from Init, so it is SATISFIABLE and the step
\*  rows are not vacuous)
\*   TargetOK            -- a revoking operation in flight names a token; idle names none.
\*   PcMarked            -- under the text's order, the index-removal step finds its marker
\*                          already written.
\*   RunMarked           -- every revocation since the last start still has its marker.
\*   LostOnlyWithAuthority -- a revocation whose marker is gone leaves no issuance record but
\*                          the configuration's (none at all when ConfigRoot = FALSE). This is
\*                          §5.1's "one of two" restated as a state property.
\*   UnindexedIsMarked   -- a token no longer indexed is marked, or nothing is trusted at all.
\* From these: a revoked link is either marked (so is_revoked fires) or lost with every record
\* (so root trust fails) -- RevokedNeverHonored. Under ConfigRoot the lost case leaves {1}, and
\* every token honored through {1} is rooted at 1, so a lost revocation off that chain still
\* refuses -- P12ConfigChain.
\*
\* D11 -- NOT IN THE MODEL. RevokeChain.tla's boundary, unchanged: signatures, scope and
\* attenuation (§5.5, §5.6: Lean's; chain validity here is "every link resolves"); expiry and
\* clocks; store failures (500 storage_error is a refusal, never an absent marker -- assumed);
\* the request's view and `included` (a link resolves iff it exists); K-of-N roots; remote
\* granters (every root here is the local peer's); one peer; the delegation forest fixed at
\* Init. Added by this port: the ladder is cut for N = 4 (MaxN), and checked to be exact there;
\* the inductive proof is over runs of any length but restarts stay bounded by MaxRestarts,
\* which the strengthening never reads. A fresh remint is a token outside Tok, so it is not
\* modeled further (as in the first engine). Re-issue of the configuration root does NOT
\* re-index it -- the first engine does not either, and HonoredIsNameable is not claimed under
\* ConfigRoot by either engine.
\* ALSO NOT IN THE MODEL (§6.8 item 5): two of the facts the provenance check re-reads
\* NARROW what is honored and are not carried. "A chain that is no longer held is not valid" --
\* every chain here stays held -- and every link's validity interval (§5.5) is never read. Both
\* can only add refusals; what the model honors is a superset of what the text would.
EXTENDS Naturals

CONSTANTS
  \* tokens minted before the run: 1..N, each with a parent in 0..t-1 (0 = root)
  \* @type: Int;
  N,
  \* "every-link" (the text); controls: "leaf-only", "root-only", "leaf-and-root"
  \* @type: Str;
  Checker,
  \* TRUE: the text's order. FALSE: control -- the index is removed first
  \* @type: Bool;
  MarkerFirst,
  \* restart: "persist" (branch 1), "drop" (branch 2), "lose-markers" (control: markers lost,
  \* authority kept -- neither branch)
  \* @type: Str;
  Branch,
  \* TRUE: a root minted after the start is a NEW token (the nonce). FALSE: control -- it can
  \* be the same bytes as a root minted before
  \* @type: Bool;
  FreshRemint,
  \* @type: Int;
  MaxRestarts,
  \* TRUE: token 1 (always a root) is authority "the peer derives from its own configuration
  \* at every start" -- re-issued with the SAME bytes each start
  \* @type: Bool;
  ConfigRoot

VARIABLES
  \* @type: Int -> Int;
  parent,
  \* @type: Set(Int);
  markers,
  \* @type: Set(Int);
  records,
  \* @type: Set(Int);
  entries,
  \* @type: Set(Int);
  indexed,
  \* @type: Set(Int);
  revokedEver,
  \* @type: Str;
  pc,
  \* @type: Int;
  target,
  \* @type: Int;
  restarts,
  \* revoked since the last start (for -39-C C2's "until the peer next starts")
  \* @type: Set(Int);
  revokedRun,
  \* THE LADDER (see header). Fixed at Init; Next leaves it UNCHANGED.
  \* @type: Int -> Int;
  up2,
  \* @type: Int -> Int;
  up3,
  \* @type: Int -> Int;
  rootOf

\* @type: <<Int -> Int, Int -> Int, Int -> Int>>;
ladder == << up2, up3, rootOf >>
vars == << parent, markers, records, entries, indexed, revokedEver, pc, target, restarts,
           revokedRun, up2, up3, rootOf >>

\* The ladder is cut to what N = 4 needs: a chain of four tokens has three ancestors at most.
\* Checked by UnrollDeep / LadderIsFixedPoint, and shown to fail at N = 5 (ConstInitLadderShort).
MaxN == 4
Tok  == 1..N

\* ---------------------------------------------------------------------------------------
\* THE LADDER. Replaces RevokeChain.tla's
\*   RECURSIVE Chain(_)  Chain(t)  == IF parent[t] = 0 THEN {t} ELSE {t} \cup Chain(parent[t])
\*   RECURSIVE RootOf(_) RootOf(t) == IF parent[t] = 0 THEN t ELSE RootOf(parent[t])
\* ---------------------------------------------------------------------------------------

\* One rung: the next ancestor of every token, 0 once past the root. A FUNCTION CONSTRUCTOR,
\* not the pointwise `\A t : next[t] = ...`, which Apalache's assignment solver does not
\* recognise as an assignment ("up2' is used before it is assigned").
\* @type: (Int -> Int) => Int -> Int;
StepUp(prev) == [t \in Tok |-> IF prev[t] = 0 THEN 0 ELSE parent[prev[t]]]

\* The root is the last non-zero rung. Exact iff UnrollDeep.
\* @type: Int -> Int;
RootFrom == [t \in Tok |-> IF parent[t] = 0 THEN t
                           ELSE IF up2[t] = 0 THEN parent[t]
                           ELSE IF up3[t] = 0 THEN up2[t]
                           ELSE up3[t]]

\* `l \in Chain(t)`, as a predicate over the rungs. `l` ranges over Tok, so the 0 sentinel a
\* rung carries past the root never matches.
\* @type: (Int, Int) => Bool;
InChain(t, l) == l = t \/ l = parent[t] \/ l = up2[t] \/ l = up3[t]

RootOf(t) == rootOf[t]

\* `\E l \in Chain(t) : l \in X`, rewritten as a quantifier over Tok guarded by the predicate:
\* the set form would make the encoder construct Chain(t) as a value before quantifying over it.
\* @type: (Int, Set(Int)) => Bool;
ChainHits(t, X) == \E l \in Tok : InChain(t, l) /\ l \in X

Roots == {t \in Tok : parent[t] = 0}

\* is_revoked, as the checker reads it. RevokeChain.tla's CASE (no OTHER) becomes an IF chain;
\* an unknown Checker revokes nothing, so a typo makes the green rows FAIL rather than pass, and
\* TypeOK (in IndInit) names the four values.
Revoked(t) ==
  IF Checker = "every-link" THEN ChainHits(t, markers)
  ELSE IF Checker = "leaf-only" THEN t \in markers
  ELSE IF Checker = "root-only" THEN RootOf(t) \in markers
  ELSE IF Checker = "leaf-and-root" THEN t \in markers \/ RootOf(t) \in markers
       \* keystone's plant, TestS7IntermediateLink (protocol-generator/go/src/peer/
       \* revocation_every_link_test.go): wrong only when an INTERMEDIATE link is revoked.
  ELSE FALSE

\* §5.5 root trust, its own step after revocation (§5.2 step 4b): the root's record is held.
RootTrusted(t) == RootOf(t) \in records

Honored(t) == ~Revoked(t) /\ RootTrusted(t)

\* §6.2 rule 3 and §6.8 item 5: a stored entry minted under u grants only while no link of u's
\* chain is revoked. It does not read u's root's issuance record (§5.1; 0.8.4.10).
EntryHonored(u) == u \in entries /\ ~Revoked(u)

\* What a branch-2 restart leaves recorded: the configuration's re-issue, or nothing.
\* @type: Set(Int);
ConfigRecords == IF ConfigRoot THEN {1} ELSE {}

\* ---------------------------------------------------------------------------------------
\* THE TRANSITION SYSTEM -- RevokeChain.tla's, action for action.
\* ---------------------------------------------------------------------------------------

\* RevokeChain.tla writes `parent \in {f \in [Tok -> 0..N] : \A t \in Tok : f[t] < t}`. Here
\* the filter is a separate conjunct: a comprehension over a function set is a value the
\* encoder would have to construct. Same set of forests.
Init ==
  /\ parent \in [Tok -> 0..N]
  /\ \A t \in Tok : parent[t] < t
  /\ up2 = StepUp(parent)
  /\ up3 = StepUp(up2)
  /\ rootOf = RootFrom
  /\ markers = {}
  /\ records = {t \in Tok : parent[t] = 0}
  /\ entries = Tok                  \* an entry minted under each token (the worst case)
  /\ indexed = Tok
  /\ revokedEver = {}
  /\ revokedRun = {}
  /\ pc = "idle" /\ target = 0
  /\ restarts = 0

\* A revoking operation on token t (revoke, EXTENSION-ROLE's unassign, EXTENSION-IDENTITY's cascade).
RevokeStart(t) ==
  /\ pc = "idle" /\ t \in indexed
  /\ pc' = "first" /\ target' = t
  /\ UNCHANGED <<parent, markers, records, entries, indexed, revokedEver, restarts, revokedRun>>

WriteMarker == /\ markers' = markers \cup {target}
               /\ revokedEver' = revokedEver \cup {target}
               /\ revokedRun' = revokedRun \cup {target}
               /\ UNCHANGED indexed
RemoveIndex == /\ indexed' = indexed \ {target}
               /\ UNCHANGED <<markers, revokedEver, revokedRun>>

\* RevokeChain.tla's `IF (pc = "first") = MarkerFirst THEN WriteMarker ELSE RemoveIndex`, as a
\* guarded disjunction: each disjunct is an assignment the solver recognises on its own.
RevokeStep ==
  /\ pc \in {"first", "second"}
  /\ \/ (pc = "first") = MarkerFirst /\ WriteMarker
     \/ (pc = "first") # MarkerFirst /\ RemoveIndex
  /\ pc' = IF pc = "first" THEN "second" ELSE "idle"
  /\ target' = IF pc = "first" THEN target ELSE 0
  /\ UNCHANGED <<parent, records, entries, restarts>>

DropRecord(r) ==
  /\ r \in records
  /\ records' = records \ {r}
  /\ UNCHANGED <<parent, markers, entries, indexed, revokedEver, pc, target, restarts, revokedRun>>

\* RevokeChain.tla's CASE over Branch, as a guarded disjunction (same three arms).
Restart ==
  /\ restarts < MaxRestarts
  /\ restarts' = restarts + 1
  /\ revokedRun' = {}
  /\ pc' = "idle" /\ target' = 0
  /\ \/ Branch = "persist"      /\ UNCHANGED <<markers, records, entries>>
     \/ Branch = "drop"         /\ markers' = {} /\ entries' = {} /\ records' = ConfigRecords
     \/ Branch = "lose-markers" /\ markers' = {} /\ UNCHANGED <<records, entries>>
  /\ UNCHANGED <<parent, indexed, revokedEver>>

\* After a start, the peer mints a root. FreshRemint: new bytes, outside Tok, so nothing here
\* can present it and it is not modeled further. Control: the SAME bytes as an earlier root r.
Remint(r) ==
  /\ ~FreshRemint /\ restarts > 0 /\ parent[r] = 0 /\ r \notin records
  /\ records' = records \cup {r}
  /\ UNCHANGED <<parent, markers, entries, indexed, revokedEver, pc, target, restarts, revokedRun>>

Next ==
  /\ \/ \E t \in Tok : RevokeStart(t)
     \/ RevokeStep
     \/ \E r \in Tok : DropRecord(r)
     \/ Restart
     \/ \E r \in Tok : Remint(r)
  /\ UNCHANGED ladder

\* ---------------------------------------------------------------------------------------
\* THE PROPERTIES -- RevokeChain.tla's, same names, same readings.
\* ---------------------------------------------------------------------------------------

\* RevokeChain.tla's TypeOK, plus the forest's range and the constants' vocabularies. Written
\* with `\in SUBSET Tok` (Tok is a constant range after the cinit) so that IndInit can use it as
\* an assignment.
TypeOK ==
  /\ Checker \in {"every-link", "leaf-only", "root-only", "leaf-and-root"}
  /\ Branch \in {"persist", "drop", "lose-markers"}
  /\ parent \in [Tok -> 0..N]
  /\ markers \in SUBSET Tok /\ records \in SUBSET Tok /\ entries \in SUBSET Tok
  /\ indexed \in SUBSET Tok /\ revokedEver \in SUBSET Tok
  /\ revokedRun \in SUBSET Tok /\ revokedRun \subseteq revokedEver
  /\ pc \in {"idle", "first", "second"} /\ target \in 0..N /\ restarts \in 0..MaxRestarts

\* P-6 + P-12: a token any link of whose chain was ever revoked is never honored again -- not
\* after a restart, not through a dropped-and-restored record.
RevokedNeverHonored ==
  \A t \in Tok : ChainHits(t, revokedEver) => ~Honored(t)

\* §6.2 rule 3: revoking the caller's token (or any link above it) revokes what it minted.
MintedUnderFollows ==
  \A u \in Tok : ChainHits(u, revokedEver) => ~EntryHonored(u)

\* -39-C C2 (DRAFT 1), P-12 as proposed: the exempt revocation is one OF the configuration
\* authority (token 1), and only after a start. See RevokeChain.tla for the proposed words.
ConfigAuth(l) == ConfigRoot /\ l = 1
P12AsProposed ==
  /\ \A t \in Tok : ChainHits(t, revokedRun) => ~Honored(t)
  /\ \A t \in Tok : (\E l \in Tok : InChain(t, l) /\ l \in revokedEver /\ ~ConfigAuth(l))
                      => ~Honored(t)
\* The same, with the exception widened to what is delegated from the configuration authority
\* -- the form architecture ruled into -39-C DRAFT 2 (W-1): a revocation of ANY link of a chain
\* rooted at token 1 lapses at the next start.
P12ConfigChain ==
  /\ \A t \in Tok : ChainHits(t, revokedRun) => ~Honored(t)
  /\ \A t \in Tok : (\E l \in Tok : InChain(t, l) /\ l \in revokedEver
                                    /\ ~(ConfigRoot /\ RootOf(l) = 1))
                      => ~Honored(t)

\* Withdrawal can always name what it must end: a token still honored is still indexed.
HonoredIsNameable == \A t \in Tok : Honored(t) => t \in indexed

\* Non-vacuity: a delegated token is honored, then refused because an ANCESTOR was revoked.
WitnessAncestorRevoked ==
  ~(\E t \in Tok : parent[t] # 0 /\ t \notin revokedEver
                   /\ ChainHits(t, revokedEver) /\ ~Honored(t))
\* Non-vacuity: something is honored at all. Its violation is also the proof that Init admits a
\* state -- an over-constrained Init would make every green here hold vacuously.
WitnessSomethingHonored == \A t \in Tok : ~Honored(t)

\* ---------------------------------------------------------------------------------------
\* THE ENCODING'S OWN OBLIGATIONS -- green rows, and the premise of every other green here.
\* ---------------------------------------------------------------------------------------

\* The ladder is deep enough: one rung past the top is past every root.
UnrollDeep == \A t \in Tok : up3[t] = 0 \/ parent[up3[t]] = 0

\* RevokeChain.tla's two defining equations, with the unknown as a parameter. `Chain` is in its
\* membership form over Tok \X Tok, because a set-valued unknown would need SUBSET in the
\* uniqueness check below.
\* @type: (<<Int, Int>> -> Bool) => Bool;
IsChainFP(f) ==
  \A t \in Tok : \A l \in Tok :
    f[<<t, l>>] = IF parent[t] = 0 THEN l = t ELSE (l = t \/ f[<<parent[t], l>>])

\* @type: (Int -> Int) => Bool;
IsRootFP(r) == \A t \in Tok : r[t] = IF parent[t] = 0 THEN t ELSE r[parent[t]]

\* @type: <<Int, Int>> -> Bool;
ChainFn == [p \in Tok \X Tok |-> InChain(p[1], p[2])]

\* The ladder SATISFIES both equations: a solution exists, and three rungs are enough to be one.
\* Fails at N = 5 -- ConstInitLadderShort.
LadderIsFixedPoint == IsChainFP(ChainFn) /\ IsRootFP(rootOf)

\* ...and each equation has exactly one solution, so the ladder is RevokeChain.tla's Chain and
\* RootOf and not merely consistent with them. Two operators rather than one conjunction: the
\* negation of a conjunction of universals is a disjunction of existentials, which is not the
\* shape the skolemizer is known to take in this repo.
FixedPointUniqueChain ==
  \A f, g \in [Tok \X Tok -> BOOLEAN] : (IsChainFP(f) /\ IsChainFP(g)) => f = g
FixedPointUniqueRoot ==
  \A r, s \in [Tok -> Tok] : (IsRootFP(r) /\ IsRootFP(s)) => r = s

\* ---------------------------------------------------------------------------------------
\* THE STRENGTHENING (header).
\* ---------------------------------------------------------------------------------------
ParentOK  == \A t \in Tok : parent[t] < t
LadderOK  == up2 = StepUp(parent) /\ up3 = StepUp(up2) /\ rootOf = RootFrom

TargetOK  == (pc = "idle") = (target = 0)
PcMarked  == (MarkerFirst /\ pc = "second") => target \in markers
RunMarked == revokedRun \subseteq markers
LostOnlyWithAuthority ==
  \A l \in Tok : (l \in revokedEver /\ l \notin markers) => records \subseteq ConfigRecords
UnindexedIsMarked ==
  \A t \in Tok : t \notin indexed => (t \in markers \/ records = {})

\* For ConstInitOK and ConstInitDrop (ConfigRoot = FALSE, FreshRemint, MarkerFirst, every-link).
IndInit ==
  /\ TypeOK /\ ParentOK /\ LadderOK
  /\ TargetOK /\ PcMarked /\ RunMarked /\ LostOnlyWithAuthority /\ UnindexedIsMarked
  /\ RevokedNeverHonored /\ MintedUnderFollows /\ HonoredIsNameable

\* For ConstInitC2ConfigChain. UnindexedIsMarked is NOT preserved there (a revoked, unindexed
\* configuration root comes back honored after a branch-2 restart) and P12ConfigChain does not
\* need it, so it is left out rather than weakened.
IndInitC2 ==
  /\ TypeOK /\ ParentOK /\ LadderOK
  /\ TargetOK /\ PcMarked /\ RunMarked /\ LostOnlyWithAuthority
  /\ P12ConfigChain

\* ----- constant inits -- one per RevokeChain*.cfg, same constants -----
\* RevokeChain.cfg: §5.1 as written at 0.8.3.39, branch 1.
ConstInitOK ==
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE

\* RevokeChainDrop.cfg: branch 2.
ConstInitDrop ==
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "drop"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE

\* RevokeChainConfigRoot.cfg -- FINDING (text-permitted), nothing weakened: branch 2 with token
\* 1 derived from configuration. RevokedNeverHonored MUST be violated.
ConstInitConfigRoot ==
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "drop"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = TRUE

\* RevokeChainC2AsProposed.cfg -- FINDING on -39-C C2 DRAFT 1. P12AsProposed MUST be violated.
\* RevokeChainC2ConfigChain.cfg -- HOLDS: P12ConfigChain, the ruled (W-1) widening.
\* Same constants as ConstInitConfigRoot, as in the three cfgs; separate names so each row says
\* which cfg it is the twin of.
ConstInitC2AsProposed  == ConstInitConfigRoot
ConstInitC2ConfigChain == ConstInitConfigRoot

\* NEGATIVE CONTROLS -- each the cfg of the same name, one engine over.
ConstInitBugRootOnly ==      \* RevokeChainRootOnlyBug.cfg   -> RevokedNeverHonored
  /\ N = 4 /\ Checker = "root-only" /\ MarkerFirst = TRUE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
ConstInitBugLeafOnly ==      \* RevokeChainLeafOnlyBug.cfg   -> RevokedNeverHonored
  /\ N = 4 /\ Checker = "leaf-only" /\ MarkerFirst = TRUE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
ConstInitBugLeafRoot ==      \* RevokeChainLeafRootBug.cfg   -> RevokedNeverHonored
  /\ N = 4 /\ Checker = "leaf-and-root" /\ MarkerFirst = TRUE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
ConstInitBugIndexFirst ==    \* RevokeChainIndexFirstBug.cfg -> HonoredIsNameable
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = FALSE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
ConstInitBugLoseMarkers ==   \* RevokeChainLoseMarkersBug.cfg -> RevokedNeverHonored
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "lose-markers"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
ConstInitBugStaleRemint ==   \* RevokeChainStaleRemintBug.cfg -> RevokedNeverHonored
  /\ N = 4 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "drop"
  /\ FreshRemint = FALSE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE

\* GUARD CONTROL -- the ladder has TEETH one token past MaxN: at N = 5 a chain of five has a 4th
\* ancestor, so UnrollDeep and LadderIsFixedPoint MUST both fail. Without these rows MaxN = 4 is
\* a promise in a comment. Run them first if anyone raises N.
ConstInitLadderShort ==
  /\ N = 5 /\ Checker = "every-link" /\ MarkerFirst = TRUE /\ Branch = "persist"
  /\ FreshRemint = TRUE /\ MaxRestarts = 2 /\ ConfigRoot = FALSE
====
