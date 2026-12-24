---- MODULE RevokeChain ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* Revocation over EVERY link of a chain, through `minted_under`, and across a loss of state, at
\* one peer. Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md §5.1, not from any
\* summary of it; re-validated against spec-data/v0.8.4/ and spec-data/v0.8.4.13/ENTITY-CORE-PROTOCOL.md:
\*
\*   "A capability is revoked when a marker exists ... for its content hash h, or for the content
\*    hash of any link in its chain." "is_revoked ... Every peer checks every link" -- Revoked.
\*   "An operation that revokes writes the marker before it removes any index of the token
\*    [MUST]" -- Revoke is two steps, MarkerFirst orders them, a crash may fall
\*    between.
\*   "Issuance records [MUST]. Every root whose granter is the local peer ... is
\*    recorded" ; "The record is read at root trust (§5.5)" ; "A peer MAY drop a record at any
\*    time" ; "A record never un-revokes" -- RootTrusted, DropRecord.
\*   "Across a restart, one of two [MUST]. Either every revocation marker the peer
\*    wrote survives the restart, or none of the authority a marker can end does: no issuance
\*    record, and no stored entry carrying minted_under (§6.2)." "On the second branch, every
\*    root the peer mints after the start MUST differ from every root it minted before" (the
\*    16-byte nonce, §3.6) -- Restart, Remint.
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
\*
\* WHAT IS CLAIMED. §1.12 P-6 ("through a chain none of whose links is revoked"), P-12 ("Losing
\* state never widens what a peer honors"), for any revoke of a root. (Until 0.8.4.10 this also
\* claimed the withdrawal half of §4.2, "a token a fresh mint replaces is revoked"; 0.8.4.10 says
\* "A mint revokes nothing `[MUST]`", and tla/TokenReplace.tla is archived.)
\*
\* THE CONFIGURATION ROOT (ConfigRoot). §5.1: "Authority the peer derives from its own
\* configuration at every start MAY omit it [the nonce]: that act issues it again, under new
\* records, and a revocation of it that must outlive a restart belongs in the configuration.
\* Losing state is then always safe (§1.12 P-12)." P-12's row: "honors at most what it honored
\* before", unscoped. RevokeChainConfigRoot asks whether a `revoke` of such authority, on
\* branch 2, is undone by the restart.
\*
\* D11 -- NOT IN THE MODEL. Signatures, scope and attenuation (§5.5, §5.6: Lean's, and
\* ChainValid's here is "every link resolves"); delegation caveats (none is carried, so §6.2 rule 4
\* refuses no mint here: tla/MintDepth.tla's); expiry and clocks (wave 2c; tla/Once.tla, archived to
\* docs/archive/models/once/ when `once` left the core at 0.8.3.40);
\* store failures (500 storage_error is a refusal, never an absent marker -- assumed); the
\* request's view and `included` (a link resolves iff it exists); K-of-N roots; remote granters
\* (every root here is the local peer's). One peer. The delegation forest is fixed at Init, and
\* Init ranges over EVERY forest of N tokens: the depth sweep is the Init, not a constant.
\* ALSO NOT IN THE MODEL (§6.8 item 5): two of the facts the provenance check re-reads
\* NARROW what is honored and are not carried. "A chain that is no longer held is not valid" --
\* every chain here stays held -- and every link's validity interval (§5.5) is never read. Both
\* can only add refusals; what the model honors is a superset of what the text would.

EXTENDS Naturals, FiniteSets

CONSTANTS
  N,             \* tokens minted before the run: 1..N, each with a parent in 0..t-1 (0 = root)
  Checker,       \* "every-link" (the text); controls: "leaf-only", "root-only", "leaf-and-root"
  MarkerFirst,   \* TRUE: the text's order. FALSE: control -- the index is removed first
  Branch,        \* restart: "persist" (branch 1), "drop" (branch 2), "lose-markers" (control:
                 \* markers lost, authority kept -- neither branch)
  FreshRemint,   \* TRUE: a root minted after the start is a NEW token (the nonce). FALSE:
                 \* control -- it can be the same bytes as a root minted before
  MaxRestarts,
  ConfigRoot     \* TRUE: token 1 (always a root) is authority "the peer derives from its own
                 \* configuration at every start" -- §5.1 lets it omit the nonce, so every start
                 \* re-issues the SAME bytes under a new record

Tok == 1..N
VARIABLES parent, markers, records, entries, indexed, revokedEver, pc, target, restarts,
          revokedRun     \* revoked since the last start (for -39-C C2's "until the peer next starts")

vars == <<parent, markers, records, entries, indexed, revokedEver, pc, target, restarts, revokedRun>>

RECURSIVE Chain(_)
Chain(t) == IF parent[t] = 0 THEN {t} ELSE {t} \cup Chain(parent[t])

RECURSIVE RootOf(_)
RootOf(t) == IF parent[t] = 0 THEN t ELSE RootOf(parent[t])

Roots == {t \in Tok : parent[t] = 0}

\* is_revoked, as the checker reads it.
Revoked(t) ==
  CASE Checker = "every-link" -> \E l \in Chain(t) : l \in markers
    [] Checker = "leaf-only"  -> t \in markers
    [] Checker = "root-only"  -> RootOf(t) \in markers
    [] Checker = "leaf-and-root" -> t \in markers \/ RootOf(t) \in markers
       \* keystone's plant, TestS7IntermediateLink (protocol-generator/go/src/peer/
       \* revocation_every_link_test.go): reads the presented token and the root, and is
       \* wrong only when an INTERMEDIATE link is revoked -- so it needs a chain of three.

\* §5.5 root trust, its own step after revocation (§5.2 step 4b): the root's record is held.
RootTrusted(t) == RootOf(t) \in records

Honored(t) == ~Revoked(t) /\ RootTrusted(t)

\* §6.2 rule 3 and §6.8 item 5: a stored entry minted under u grants only while no link of u's
\* chain is revoked. It does not read u's root's issuance record (§5.1; 0.8.4.10).
EntryHonored(u) == u \in entries /\ ~Revoked(u)

Init ==
  /\ parent \in {f \in [Tok -> 0..N] : \A t \in Tok : f[t] < t}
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

RevokeStep ==
  /\ pc \in {"first", "second"}
  /\ IF (pc = "first") = MarkerFirst THEN WriteMarker ELSE RemoveIndex
  /\ pc' = IF pc = "first" THEN "second" ELSE "idle"
  /\ target' = IF pc = "first" THEN target ELSE 0
  /\ UNCHANGED <<parent, records, entries, restarts>>

DropRecord(r) ==
  /\ r \in records
  /\ records' = records \ {r}
  /\ UNCHANGED <<parent, markers, entries, indexed, revokedEver, pc, target, restarts, revokedRun>>

Restart ==
  /\ restarts < MaxRestarts
  /\ restarts' = restarts + 1
  /\ revokedRun' = {}
  /\ pc' = "idle" /\ target' = 0
  /\ CASE Branch = "persist"      -> UNCHANGED <<markers, records, entries>>
       [] Branch = "drop"         -> /\ markers' = {} /\ entries' = {}
                                     /\ records' = IF ConfigRoot THEN {1} ELSE {}
       [] Branch = "lose-markers" -> /\ markers' = {} /\ UNCHANGED <<records, entries>>
  /\ UNCHANGED <<parent, indexed, revokedEver>>

\* After a start, the peer mints a root. FreshRemint: new bytes, outside Tok, so nothing here
\* can present it and it is not modeled further. Control: the SAME bytes as an earlier root r,
\* so its record comes back under r's hash.
Remint(r) ==
  /\ ~FreshRemint /\ restarts > 0 /\ r \in Roots /\ r \notin records
  /\ records' = records \cup {r}
  /\ UNCHANGED <<parent, markers, entries, indexed, revokedEver, pc, target, restarts, revokedRun>>

Next ==
  \/ \E t \in Tok : RevokeStart(t)
  \/ RevokeStep
  \/ \E r \in Tok : DropRecord(r)
  \/ Restart
  \/ \E r \in Tok : Remint(r)

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ markers \subseteq Tok /\ records \subseteq Tok /\ entries \subseteq Tok
  /\ indexed \subseteq Tok /\ revokedEver \subseteq Tok /\ revokedRun \subseteq revokedEver
  /\ pc \in {"idle", "first", "second"} /\ target \in 0..N /\ restarts \in 0..MaxRestarts

\* P-6 + P-12: a token any link of whose chain was ever revoked is never honored again -- not
\* after a restart, not through a dropped-and-restored record.
RevokedNeverHonored ==
  \A t \in Tok : (\E l \in Chain(t) : l \in revokedEver) => ~Honored(t)

\* §6.2 rule 3: revoking the caller's token (or any link above it) revokes what it minted.
MintedUnderFollows ==
  \A u \in Tok : (\E l \in Chain(u) : l \in revokedEver) => ~EntryHonored(u)

\* -39-C C2 (DRAFT 1, protocol `48f15b9`), P-12 as proposed: "honors at most what it honored
\* before, except authority its configuration issues again at start, which is issued anew and
\* whose revocation across a restart is the configuration's (§5.1)", with §5.1's added sentence
\* "On the second branch, a revocation of such authority holds until the peer next starts, and no
\* longer." Read literally: the exempt revocation is one OF the configuration authority (token 1)
\* and it is exempt only after a start. Every other revocation is still never undone, and a
\* revocation of token 1 holds within its run.
ConfigAuth(l) == ConfigRoot /\ l = 1
P12AsProposed ==
  /\ \A t \in Tok : (\E l \in Chain(t) : l \in revokedRun) => ~Honored(t)
  /\ \A t \in Tok : (\E l \in Chain(t) : l \in revokedEver /\ ~ConfigAuth(l)) => ~Honored(t)
\* The same, with the exception widened to what is delegated from the configuration authority:
\* a revocation of ANY link of a chain rooted at token 1 lapses at the next start.
P12ConfigChain ==
  /\ \A t \in Tok : (\E l \in Chain(t) : l \in revokedRun) => ~Honored(t)
  /\ \A t \in Tok : (\E l \in Chain(t) : l \in revokedEver /\ ~(ConfigRoot /\ RootOf(l) = 1)) => ~Honored(t)

\* Withdrawal can always name what it must end: a token still honored is still indexed.
HonoredIsNameable == \A t \in Tok : Honored(t) => t \in indexed

\* Non-vacuity: a delegated token is honored, then refused because an ANCESTOR was revoked.
WitnessAncestorRevoked ==
  ~(\E t \in Tok : parent[t] # 0 /\ t \notin revokedEver
                   /\ (\E l \in Chain(t) : l \in revokedEver) /\ ~Honored(t))
\* Non-vacuity: something is honored at all.
WitnessSomethingHonored == \A t \in Tok : ~Honored(t)
====
