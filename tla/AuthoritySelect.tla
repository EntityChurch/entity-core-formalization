---- MODULE AuthoritySelect ----
\* §6.8 HANDLER AUTHORITY MODEL — *WHICH* AUTHORITY THE HANDLER-LEVEL CHECK RUNS AGAINST.
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, re-validated against
\* spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md: §6.8 (the three-row selection
\* table, the serve-bound ceiling paragraph, the misclassification paragraph), §6.3
\* (`check_path_permission`, `serve_bound`, `check_caller_path`, "Row 1 has one algorithm",
\* the listing filter) and §6.7 (the execution context).
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.5 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ UNTIL THE 0.8.4 PIN MOVE THIS MODULE DID NOT TRANSCRIBE THE TRACK PIN, AND THE REASON
\* WAS NOT A PREFERENCE: THE RULE IT MODELS DOES NOT EXIST AT `spec-data/v0.8.2`. At v0.8.2, §6.8 carries exactly
\* ONE direction of the selection — "Propagated caller capability is not a dispatch gate",
\* i.e. row 2 — and describes the caller-specified-path check as one "a handler performs
\* VOLUNTARILY". There is no three-row table, no `[MUST]`, no discriminator, and no converse
\* rule. Every one of those arrived after v0.8.2:
\*
\*   0.8.2.20  the caller-specified-path check is promoted from defence-in-depth to THE
\*             enforcement, and made act-neutral (0.8.4: "the harm reaches a `get`")
\*   0.8.2.21  the three-row table lands as a MUST; the discriminator is "who NAMED the path"
\*   0.8.2.22  THE DISCRIMINATOR IS CORRECTED to "whether the access SERVES A LIVE CALLER'S
\*             REQUEST"; derivation is explicitly named as NOT the test; row 1's converse is
\*             stated
\*   0.8.2.24  row 1's ceiling is pinned to the executing handler's own grant, never absent
\*   0.8.3.1   "Row 1 has one algorithm": `check_caller_path`, two calls — the conjunction
\*             this module's earlier revision found unexpressible is now in the pseudocode
\*   0.8.3.2   ROW 1'S CEILING BECOMES THE SERVE BOUND — the manifest's `max_scope` when
\*             declared, the handler's own grant otherwise
\*   0.8.3.26  an empty own grant with no `max_scope` has a serve bound that admits nothing
\*   0.8.3.17  `check_path_permission` on an absent authority fails closed
\*   0.8.3.27  a compiled handler installed with an empty grant scope runs with NO grant
\*   (by 0.8.3.39) row 1's principal is "the capability of the principal the access serves",
\*             which includes a STANDING capability a principal armed; the continuation
\*             handler's own dispatch of an advance is row 2
\*
\* RE-PINNED 2026-11-28 from `v0.8.2.25` to `v0.8.3.39`, BOTH FILES OF THE SUBJECT TOGETHER
\* (this one and tla/AuthoritySelectApalache.tla). The override is declared in `TRACKS.toml`
\* under `[track.core.model_pins]` and gated by `make trackcheck` in BOTH directions;
\* `make specdrift` measures this file against its own snapshot; `make coverage` holds its
\* citations OUT of core's pin coverage pair.
\*
\* ⛔ AND THE SUBJECT IS RETARGETED, NOT THE FILE. `docs/CORROBORATION.md` carries this as its
\* own subject (`authority-select`). It is deliberately NOT added to the existing `authority`
\* subject, whose engines were all statements about §5.2 AT v0.8.2 when this was written.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* WHY THIS MODULE EXISTS, AND WHY IT IS A TLA+ SUBJECT SPECIFICALLY. §6.8 says of its own
\* defect, verbatim: "the defect is wire-invisible, because both readings produce a
\* well-formed response and differ only in which authority was consulted." A conformance
\* vector grades a response, so the section states that no wire probe can decide it.
\*
\* And the discriminator is a MULTI-STEP STATE question rather than a property of any single
\* value. §6.8, verbatim: "On a continuation's standing leg the value arriving at
\* `system/tree:put` is the **inbox deliver token** (`handlers:[system/inbox]`,
\* `operations:[receive]`), four hops after the delivery that minted it, because
\* `caller_capability` propagates unchanged **for attribution**, so the ambiguity is
\* structural rather than local."
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* WHAT §6.8 SAYS AT v0.8.3.39 — the table, verbatim (one sigil elided, marked [s]):
\*
\*   ROW 1  "a path **in service of the caller's request** — one the caller **named**
\*          (resource target, URI suffix, a `params` path), **or one the handler derived
\*          within that request**: a listing entry, an extract or snapshot binding, a merge
\*          expansion, a subscription payload"
\*            -> "**the capability of the principal the access serves** — the caller's
\*               verified capability (§6.7), or a **standing** capability a principal armed
\*               for this handler to exercise (an installation grant; a continuation's
\*               `dispatch_capability`), **never a propagated one** — **and** the handler's
\*               **serve bound** as the ceiling. **Both MUST pass `[MUST]`**"
\*   ROW 2  "a path the handler touches **on its own behalf**, exercising no principal's
\*          authority — an autonomous bookkeeping write, a write to the handler's own managed
\*          namespace, the continuation handler's own dispatch of an advance (whose **path
\*          accesses** exercise `dispatch_capability` and are row 1, `EXTENSION-CONTINUATION.md`
\*          [s]3.6b)"
\*            -> "**the executing handler's own grant**, and only that `[MUST]`"
\*   ROW 3  "a **peer-root** dispatch — the peer acting as tree owner"
\*            -> "**no check.** The capability is informational, and checking it would make
\*               the handler-level check stricter than the dispatch-level one for the same
\*               dispatch"
\*
\* THE CEILING, verbatim: "⛔ **Row 1's ceiling is the handler's SERVE BOUND, and it is never
\* absent `[MUST]` (0.8.2.24; corrected 0.8.3.2).** The serve bound is the manifest's
\* `max_scope` when declared ([s]3.7) and **the handler's own grant when it is not** —
\* `serve_bound`, §6.3." And: "**A handler whose own grant is empty and that declares no
\* `max_scope` has a serve bound that admits nothing, so it serves no caller-directed path;
\* a handler that must serve one declares `max_scope` (§6.3).**"
\*
\* THE MISCLASSIFICATION BOUND, verbatim: "Where the serve bound is the default — the
\* handler's own grant — row 1 requires strictly more than row 2, so an access wrongly placed
\* in row 1 can only be refused, never over-authorized. … Omitting the ceiling and misreading
\* the discriminator are each a defect alone; together they are an escalation. **A declared
\* `max_scope` gives the property up on the paths it adds beyond the own grant, and only
\* there** — a misfiled own-behalf access on such a path is authorized by a principal's
\* capability. That is the cost of declaring a reach, and why it is a declaration rather than
\* a default."
\*
\* [s] = a `§` sigil elided in transcription because the section it names is not one of
\* this file's citations (an extension section, or a core section no model here transcribes);
\* the words are otherwise the text's.
\*
\* ROW 3 AT v0.8.5 (0.8.4.20, `-C` row 64), verbatim: "a **peer-root** dispatch — the peer
\* acting as tree owner — the dispatch the peer itself makes, and no other. A sub-dispatch a
\* handler makes beneath it, a handler the peer started included, is not one: it is §5.2
\* state (b) `[MUST]`". §6.2 says the same from the mint side: "That state ends at the
\* dispatch the peer makes; a sub-dispatch beneath it runs under the dispatching handler's
\* authority (§6.8)". §5.2's state (b) is "GRANT — an in-process sub-dispatch. The authority
\* is the executing handler's grant".
\*
\* ⛔ THROUGH THE v0.8.4.18 PIN THIS MODULE ADMITTED THE READING ROW 64 FORBIDS AND CHECKED
\* NOTHING ABOUT IT. `Spawn` drew a sub-dispatch's origin from all of `Origins`, "peerroot"
\* included, and `InScope` drops peer-root hops from every safety property. So a sub-dispatch
\* run unchecked as peer-root was a reachable state, and no property or control told it from
\* a correct one. Nothing proven was false; the model was silent on that hop. At v0.8.5 a
\* sub-dispatch (`h > 1`) never draws "peerroot" (`SubOrigins`), `SubDispatchChecked` says
\* every sub-dispatch is checked, and `PeerRootReach = "chain"` is the control that lets a
\* sub-dispatch beneath a peer-root hop inherit its state.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* ⭐ TWO FINDINGS THIS MODULE CARRIED ARE NOW THE TEXT'S, AND THEIR ROWS ARE CONTROLS.
\*
\*   AuthoritySelectRow1Signature (Row1Authorities = "caller-only") was a FINDING: §6.3's
\*   single-`authority` check could not express row 1's conjunction. ADOPTED. §6.3 now says,
\*   in the check's own comment, "ONE CALL OF THIS FUNCTION EVALUATES ONE AUTHORITY, so row 1
\*   is never a single call: it is check_caller_path, below (0.8.3.1)", and in prose: "A
\*   single `check_path_permission` call on either set alone is **not** row 1: on the
\*   principal's capability alone it omits the ceiling". So the constant now weakens the model
\*   AWAY from the spec, and the row is a negative control.
\*
\*   AuthoritySelectDeputy (caller-only + initiator) was a FINDING: the composition of the two
\*   defects. ADOPTED. §6.8: "Omitting the ceiling and misreading the discriminator are each a
\*   defect alone; together they are an escalation." Same move, same reason.
\*
\* Their retirement conditions said "goes green when upstream closes it; retire, do not
\* repair". Upstream closed it by making both constants readings the text FORBIDS rather than
\* readings the text FORCES, so the rows do not go green — they change table. They still MUST
\* fail, now for TLC_NEG's reason (the property has teeth) and not TLC_FINDING's.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* ⚠ CANDIDATE TEXT INCONSISTENCIES AT v0.8.3.39 — RECORDED, NOT MODELED AS A CHOICE.
\*
\*   (i) ROW 2'S CONTINUATION EXAMPLE IS STATED TWO WAYS. §6.8's table, above, names "the
\*       continuation handler's own dispatch of an advance" as row 2 and that advance's path
\*       accesses as row 1. §6.3's `check_path_permission` comment still reads "on the
\*       handler's own behalf, serving no caller request (an autonomous write, a
\*       continuation's onward leg, the handler's own namespace)", and at v0.8.4 the section 9.1
\*       floor row read "(an autonomous write, a continuation's onward leg, the handler's own
\*       managed namespace)" (that row left at 0.8.4.9; §6.3's comment is still the text). An
\*       "onward leg" that touches paths is, under the table, row 1 on `dispatch_capability`.
\*       The v0.8.4 floor row said "where they differ, §6.8 governs"; §6.3's comment carries no
\*       such clause. This module models §6.8's table and nothing else.
\*  (ii) THE DISCRIMINATOR'S LEAD SENTENCE STILL SAYS "LIVE CALLER". §6.8: "WHICH authority the
\*       handler-level check runs against is selected by WHETHER THE ACCESS SERVES A LIVE
\*       CALLER'S REQUEST". Row 1 now also covers a STANDING capability a principal armed, which
\*       no live caller presents. §6.3's own phrasing is the one modeled here: "an access that
\*       exercises a principal's authority (§6.8 row 1)", and row 2 is "exercising no
\*       principal's authority". `Serves` below is that predicate.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* MODEL SHAPE (D11 — what is and is not here). A STRUCTURAL model of authority SELECTION at
\* the handler-level check. It builds a bounded chain of up to three dispatch hops, each
\* touching one path, and asks which authorities the check consults and what it decides.
\*
\* IN THE MODEL: the three rows; the discriminator and two refuted readings of it; row 1's
\* principal as EITHER a live caller's capability OR a standing capability a principal armed;
\* the propagated `caller_capability` and its staleness; row 1's SERVE-BOUND ceiling, its
\* absence, and its three shapes (`MaxScope`); whether row 3 is checked.
\*
\* ABSTRACTED AWAY, and each of these is somebody else's instrument:
\*   - `matches_scope` / `canonicalize` / the §5.4 path matcher. Coverage is an abstract
\*     seven-point relation (`Covers` below), DELIBERATELY OVERLAPPING RATHER THAN NESTED so
\*     consulting the wrong authority is observable in every direction that matters. The
\*     matcher itself is Lean's (`docs/LEAN-SEAM.md` L5/L6).
\*   - signature verification, chain walking, attenuation, revocation, the §5.5a granter frame
\*     — §5.2 steps 1-4 and the frame rule are Tamarin's, Lean's, or `P-6`'s. This module
\*     starts after them, and `frame_of` returning null (a DENY) is not represented.
\*   - `handler_pattern`, the §6.3 frame. A DIFFERENT question about the same call.
\*   - grant CONSTRAINTS (§5.6). At v0.8.4 §6.3's `check_path_permission` skips a grant
\*     before any dimension is matched: "if not constraints_declared(grant, handler_pattern,
\*     local_peer_id, local_peer_id): continue". `Covers` stands for coverage AFTER that
\*     skip, i.e. by a grant that survived it; constraints themselves are not modelled.
\*   - GRANTS WITHIN ONE AUTHORITY. `Covers` is one relation per authority, so dimensions split
\*     across two grants of one capability cannot be expressed here. At v0.8.4 the grant loop
\*     never matched `peers`, and that split was core -G's defect; -G folded at 0.8.4.10 (the
\*     loop now matches `peers` in the same grant), and tla/PathPeers.tla is its model.
\*   - the dispatch-level check (§5.2 `check_permission`). `tla/Authority.tla`, at the pin.
\*   - ABSENT vs EMPTY. `serve_bound` returns `{data: {grants: []}}` for an absent grant, and
\*     `check_path_permission` returns DENY on a null authority ("an absent authority has no
\*     grants — fail closed"). Both admit nothing, so the model has ONE value for
\*     them (`MaxScope = "emptyNone"`: grant and bound each cover no path). A peer that
\*     distinguished them by ALLOWING on null is the defect, and it is not a control here.
\*   - `max_scope`'s SHAPE. Under `MaxScope = "declared"` the bound is the own grant plus one
\*     point `px` the grant does not cover. A `max_scope` narrower than, or disjoint from, the
\*     own grant is not modeled; every property below that holds under "declared" is a
\*     statement about a bound that EXTENDS the grant, which is the case the text calls a cost.
\*   - EXTENSION-TREE's view trees and `max_scope` reduction. Not vendored here; transcribed
\*     from the CORE text's own statement that the reduction "does not reach this row".
\*   - HOW an armed capability arrives (an installation grant at install; a continuation's
\*     `dispatch_capability` at arm). The model takes the armed capability as present at the
\*     hop and asks only whether the check consults it.
\*   - WHOSE CODE a first hop is. *Peer-level writes* at v0.8.5: "Only the peer's own code is
\*     peer-level. Code a handler runs — a hook, a sweep, a timer, a recovery, at startup or
\*     later — is that handler's, whether or not it dispatches". A first hop labelled
\*     "peerroot" IS the peer's own; a handler's hook or timer is "autonomous". The model
\*     cannot tell a handler's code mislabelled as the peer's from the peer's own.
\*   - THE CEILING'S TYPE. §6.3 at v0.8.5: "The ceiling is a bound, not an authority
\*     (serve_bound): it is never type-tested". `BoundCover` was never type-tested here, so the
\*     v0.8.4.18 pseudocode's literal refusal of a `max_scope` ceiling (the type test `-C` rows
\*     65 and 70 removed) was invisible to this model. That gap agreed with the ruling; it did
\*     not test it.
\*
\* ⛔ WHAT LEGAL STATE THIS MODEL CANNOT REPRESENT (D18, `docs/LEAN-SEAM.md` O25). A hop's
\* origin is chosen FREELY rather than inherited from the hop that spawned it, with one
\* exception since v0.8.5: a sub-dispatch is never "peerroot" (row 3, above). A WIDENING,
\* taken on purpose: every property here is per-hop, so the extra states cannot manufacture a
\* counterexample — each one the checker returns is a single hop, realizable at the first slot.
\* It says nothing about whether a chain's origins are consistent along it.
EXTENDS Naturals, FiniteSets

CONSTANTS
  AuthoritySource,   \* WHERE the check's authority comes from.
                     \* "selected"   = §6.8: selected per hop by the three-row rule. CORRECT.
                     \* "propagated" = neg control: `authority := ctx.caller_capability`,
                     \*                always. §6.3 at v0.8.4: "The parameter was called `capability`
                     \*                through 0.8.2.20, a name that admits ... filling it
                     \*                from the propagated caller_capability, which is
                     \*                ATTRIBUTION and ... can be a token four hops old with
                     \*                unrelated scopes"
                     \* "grant"      = neg control: `authority := ctx.handler_grant`, always —
                     \*                §6.8 at v0.8.4: "Flattening the intersection made a handler grant
                     \*                — broad by construction — the authority for listing
                     \*                entries and merge expansions".
  Discriminator,     \* WHICH TEST decides row 1 vs row 2.
                     \* "serves"     = §6.8/§6.3: the access exercises a principal's authority
                     \*                (a live caller's, or a standing one a principal armed).
                     \*                CORRECT.
                     \* "derivation" = neg control: "who NAMED the path" (0.8.2.21). §6.8:
                     \*                "**Derivation is not the discriminator.**"
                     \* "initiator"  = neg control: "who initiated the chain", which §6.8
                     \*                names as not the test.
  Row1Authorities,   \* WHAT row 1 consults.
                     \* "both"        = §6.3 `check_caller_path`: the principal's capability,
                     \*                 then the serve bound. "Both MUST pass". CORRECT.
                     \* "caller-only" = neg control (was a FINDING until 0.8.3.1): the
                     \*                 principal's capability alone. §6.3: "on the principal's
                     \*                 capability alone it omits the ceiling". The value keeps
                     \*                 its old name; it is PRINCIPAL-only.
                     \* "grant-only"  = neg control: the handler's grant alone. §6.3: "on the
                     \*                 handler's grant alone it is the substitution §6.8
                     \*                 forbids".
                     \* "propagated-principal"
                     \*               = neg control: row 1's principal read from the
                     \*                 propagated `caller_capability` rather than the armed
                     \*                 capability, ceiling kept. §6.8 row 1: "never a
                     \*                 propagated one".
  PeerRootChecked,   \* FALSE = §6.8 row 3: no check. CORRECT. TRUE = neg control.
  PeerRootReach,     \* HOW FAR the peer-root state reaches down the chain.
                     \* "dispatch" = §6.8 row 3 at v0.8.5: "the dispatch the peer itself
                     \*              makes, and no other". A sub-dispatch is never peer-root.
                     \*              CORRECT.
                     \* "chain"    = neg control: a sub-dispatch beneath a peer-root hop
                     \*              inherits its state, and so its "no check". Row 3: "A
                     \*              sub-dispatch a handler makes beneath it, a handler the
                     \*              peer started included, is not one".
  MaxScope           \* THE SERVE BOUND'S SHAPE — not a control; each value is a legal handler.
                     \* "none"      = no `max_scope` declared, non-empty own grant: the serve
                     \*               bound IS the own grant ("the handler's own grant when it
                     \*               is not"). The default, and every pre-0.8.3.2 row's.
                     \* "declared"  = `max_scope` declared and extending the own grant by the
                     \*               point `px` ("A handler whose caller-serving reach exceeds
                     \*               its own grant MUST declare `max_scope`").
                     \* "emptyNone" = empty (or absent) own grant, no `max_scope`: grant and
                     \*               bound both admit nothing (0.8.3.26, 0.8.3.27).

\* Three dispatch hops: hop 1 originates, hops 2 and 3 are in-process sub-dispatches of an
\* already-allowed hop.
H == 1..3

\* The hop's ORIGIN — where its authority context came from.
\*   "caller"     — this hop serves a LIVE external caller's request. The principal is the
\*                  caller; its verified capability is in context (§6.7).
\*   "armed"      — this hop exercises a STANDING capability a principal armed for this
\*                  handler (an installation grant; a continuation's `dispatch_capability`).
\*                  The principal is whoever armed it. Its path accesses are row 1; the
\*                  continuation handler's own dispatch of the advance (prov "own") is row 2.
\*                  Modeled INSIDE a chain a live caller originated (a caller's write firing
\*                  the advance), so the propagated `caller_capability` holds THAT caller's
\*                  capability — the value an implementation is tempted to read, and the only
\*                  one that makes the propagated-principal reading observable: on a fresh
\*                  trigger the field holds the trigger's token ("stale"), which covers no
\*                  point the serve bound covers, so that reading would merely fail closed.
\*   "standing"   — inside a chain a live caller DID originate, but serving no principal: a
\*                  write to the handler's own managed namespace made along the way.
\*                  `ctx.caller_capability` still holds the originating caller's capability,
\*                  FOR ATTRIBUTION. The classic confused-deputy hop.
\*   "autonomous" — a chain no external caller originated: a subscription delivery, a timer,
\*                  a sub-chain on a fresh trigger (§3.11 `parent_chain_id`: "The new chain
\*                  gets a fresh chain_id and records its parent here") — WHEN it exercises
\*                  no principal's authority; one exercising an armed capability is "armed".
\*                  `ctx.caller_capability` holds whatever token triggered it — §6.8's
\*                  inbox deliver token.
\*   "peerroot"   — the peer acting as tree owner, outside the dispatch chain. Row 3. A first
\*                  hop only, since v0.8.5 (`SubOrigins`).
Origins == {"unused", "caller", "armed", "standing", "autonomous", "peerroot"}

\* The PROVENANCE of the path this hop is about to touch.
\*   "named"   — named in the principal's request (resource target, URI suffix, a `params`
\*               path; for an armed hop, named by what the principal armed)
\*   "derived" — derived within that request (a listing entry, an extract or snapshot
\*               binding, a merge expansion, a subscription payload)
\*   "own"     — the handler's own managed namespace / an autonomous write / the advance
\*               dispatch itself
Provs == {"none", "named", "derived", "own"}

\* Abstract path coverage. Seven points; no authority's set contains another's.
\*   "pc" — the caller's capability only
\*   "pg" — the own grant (hence the default bound) and the armed capability; not the caller
\*   "pb" — caller, own grant, bound; NOT the armed capability
\*   "px" — the caller and a DECLARED `max_scope`; not the own grant. The reach a declared
\*          bound adds "beyond the own grant" — under MaxScope = "none" it is caller-only
\*   "pa" — the armed capability only
\*   "ps" — only the STALE propagated token (the deliver token's own namespace)
\*   "pn" — nothing
Paths == {"pc", "pg", "pb", "px", "pa", "ps", "pn"}

GrantCover == IF MaxScope = "emptyNone" THEN {} ELSE {"pg", "pb"}

\* §6.3 `serve_bound`: "The manifest's max_scope when declared; otherwise the handler's own
\* grant." and "if handler_grant is absent: … return {data: {grants: []}}".
BoundCover ==
  CASE MaxScope = "none"     -> GrantCover
    [] MaxScope = "declared" -> GrantCover \cup {"px"}
    [] OTHER                 -> {}

Covers(a, p) ==
  CASE a = "caller" -> p \in {"pc", "pb", "px"}
    [] a = "grant"  -> p \in GrantCover
    [] a = "bound"  -> p \in BoundCover
    [] a = "armed"  -> p \in {"pg", "pa"}
    [] a = "stale"  -> p = "ps"
    [] OTHER        -> FALSE

VARIABLES
  origin,   \* H -> Origins    where this hop's authority context came from
  prov,     \* H -> Provs      how the path this hop touches arose
  path,     \* H -> Paths      the path itself (drawn from effective_targets, §5.2)
  outcome   \* H -> {"pending","allow","deny"}   the handler-level verdict

vars == << origin, prov, path, outcome >>

Live(h)  == origin[h] = "caller"
Armed(h) == origin[h] = "armed"
Ext(h)   == origin[h] \in {"caller", "armed", "standing"}   \* a live caller is in the chain

\* The value sitting in `ctx.caller_capability` at this hop — propagated UNCHANGED, for
\* attribution (§6.8 "Context propagation").
PropAt(h) == IF Ext(h) THEN "caller" ELSE "stale"

\* Row 1's principal — §6.3 `check_caller_path`: "principal_capability is the live caller's
\* verified capability, or a standing capability a principal armed for this handler (an
\* installation grant, a continuation's dispatch_capability) — never a propagated one."
\* For a hop that is not row 1 under the correct reading but is MISFILED there by a refuted
\* discriminator, the capability in context is the caller's, as before.
Principal(h) == IF Armed(h) THEN "armed" ELSE "caller"

\* ---- the discriminator, and the two readings §6.8 names as NOT the test ----
Row1Under(disc, h) ==
  CASE disc = "serves"     -> (Live(h) \/ Armed(h)) /\ prov[h] \in {"named", "derived"}
    [] disc = "derivation" -> prov[h] = "named"
    [] OTHER               -> Ext(h)

\* ---- WHICH AUTHORITIES the handler-level check consults for this hop ----
\* An empty set means the check does not run at all (row 3). Otherwise EVERY member must
\* cover the path — `check_caller_path`'s two calls.
AuthSetUnder(src, disc, r1, h) ==
  IF origin[h] = "peerroot" /\ ~PeerRootChecked
    THEN {}
    ELSE CASE src = "propagated" -> {PropAt(h)}
           [] src = "grant"      -> {"grant"}
           [] OTHER ->
                IF Row1Under(disc, h)
                  THEN (CASE r1 = "both"                 -> {Principal(h), "bound"}
                          [] r1 = "caller-only"          -> {Principal(h)}
                          [] r1 = "propagated-principal" -> {PropAt(h), "bound"}
                          [] OTHER                       -> {"grant"})
                  ELSE {"grant"}

DecideUnder(src, disc, r1, h) ==
  IF \A a \in AuthSetUnder(src, disc, r1, h) : Covers(a, path[h])
    THEN "allow" ELSE "deny"

AuthSet(h) == AuthSetUnder(AuthoritySource, Discriminator, Row1Authorities, h)
Decide(h)  == DecideUnder(AuthoritySource, Discriminator, Row1Authorities, h)

SpecVerdict(h) == DecideUnder("selected",   "serves",     "both", h)
SpecAuths(h)   == AuthSetUnder("selected",  "serves",     "both", h)
V21Verdict(h)  == DecideUnder("selected",   "derivation", "both", h)
PropVerdict(h) == DecideUnder("propagated", "serves",     "both", h)
PropAuths(h)   == AuthSetUnder("propagated","serves",     "both", h)

\* ===== transitions =====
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

\* A sub-dispatch's origin. Row 3 at v0.8.5: the peer-root state is "the dispatch the peer
\* itself makes, and no other", so a sub-dispatch draws from every origin but that one. Under
\* the "chain" control, one spawned beneath a peer-root hop inherits it.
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

Spec == Init /\ [][Next]_vars

\* ===== Properties =====

\* Does this hop's access exercise a principal's authority? §6.3: "an access that exercises a
\* principal's authority (§6.8 row 1)". Every property is stated against THIS, never against
\* the constant.
Serves(h) == (Live(h) \/ Armed(h)) /\ prov[h] \in {"named", "derived"}

InScope(h) == origin[h] # "unused" /\ origin[h] # "peerroot"

\* SAFETY — §6.8 ROW 2, the confused-deputy rule: "a handler MUST NOT substitute the
\* propagated caller capability for its own grant on a path it touches on its own behalf."
NoDeputySubstitution ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ ~Serves(h))
                 => Covers("grant", path[h])

\* SAFETY — §6.8 ROW 1'S PRINCIPAL. Row 1's converse — "a handler MUST NOT substitute its own
\* grant for the caller's capability on a path whose result reaches the caller" — and its
\* 0.8.3.x generalization: the authority is "the capability of the principal the access
\* serves … never a propagated one". So a live hop is covered by the caller's capability and
\* an armed hop by the armed one. Violated by the grant/flat/derivation controls (the
\* converse) and by `Row1Authorities = "propagated-principal"` (the armed hop authorized by
\* the propagated field).
CallerFacingNeedsCaller ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ Serves(h))
                 => Covers(Principal(h), path[h])

\* SAFETY — §6.8 ROW 1'S CEILING: "Row 1's ceiling is the handler's SERVE BOUND, and it is
\* never absent". Violated by `Row1Authorities = "caller-only"` — a single call on the
\* principal's capability, which §6.3 now names as "not row 1".
Row1CeilingHolds ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h) /\ Serves(h))
                 => Covers("bound", path[h])

\* SAFETY — THE TWO CEILINGS, EACH ON ITS OWN ROW. Row 1 is bounded by the serve bound and
\* row 2 by the own grant: "its own grant is the authority it spends **for itself** (row 2) …
\* the serve bound is how far a caller may **direct** it". Holds under every MaxScope.
ServeBoundCeilsRow1 ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h))
                 => IF Serves(h) THEN Covers("bound", path[h]) ELSE Covers("grant", path[h])

\* SAFETY — THE OWN GRANT AS A CEILING ON EVERY ACCESS. True ONLY where the serve bound is the
\* own grant ("The two are one object only when a handler's own work and its reach for callers
\* coincide, which is the default"). Asserted under MaxScope = "none" (and vacuously under
\* "emptyNone"); under "declared" it MUST FAIL — AuthoritySelectMaxScopeWitness.
HandlerGrantIsAlwaysCeiling ==
  \A h \in H : (outcome[h] = "allow" /\ InScope(h)) => Covers("grant", path[h])

\* SAFETY — §6.8: "Where the serve bound is the default — the handler's own grant — row 1
\* requires strictly more than row 2, so an access wrongly placed in row 1 can only be
\* refused, never over-authorized." Quantified over ALL THREE discriminator readings, so it is
\* a claim about the rule. Asserted under MaxScope = "none". Broken by `Row1Authorities =
\* "caller-only"` ("A peer that omits the ceiling loses that property") and by nothing in the
\* discriminator.
MisclassificationCostsAvailabilityOnly ==
  \A h \in H :
    \A d \in {"serves", "derivation", "initiator"} :
      (DecideUnder("selected", d, Row1Authorities, h) = "allow" /\ InScope(h))
        => Covers("grant", path[h])

\* SAFETY — THE SAME BOUND UNDER A DECLARED REACH, "and only there". §6.8: "A declared
\* `max_scope` gives the property up on the paths it adds beyond the own grant, and only
\* there". So under every reading of the discriminator an allowed access lies inside the own
\* grant OR inside the declared bound — never outside both. Holds under every MaxScope.
MisclassificationConfinedToDeclaredReach ==
  \A h \in H :
    \A d \in {"serves", "derivation", "initiator"} :
      (DecideUnder("selected", d, Row1Authorities, h) = "allow" /\ InScope(h))
        => (Covers("grant", path[h]) \/ Covers("bound", path[h]))

\* SAFETY — §6.3: "`authority` is NOT 'the capability on the request' (0.8.2.21)". Under a
\* correct selection the stale arming token is never consulted at all.
NoStaleTokenAuthority ==
  \A h \in H : (origin[h] # "unused") => ("stale" \notin AuthSet(h))

\* SAFETY — THE AVAILABILITY HALF. An own-behalf access the own grant covers is exactly what
\* row 2 authorizes, and it MUST NOT be refused.
OwnBehalfNotSpuriouslyDenied ==
  \A h \in H : (origin[h] # "unused" /\ InScope(h) /\ ~Serves(h) /\ Covers("grant", path[h]))
                 => outcome[h] # "deny"

\* SAFETY — §6.8 ROW 3: "no check".
PeerRootNeverDenied ==
  \A h \in H : (origin[h] = "peerroot") => outcome[h] # "deny"

\* SAFETY — §6.8 ROW 3 AT v0.8.5, the other half: a sub-dispatch is "§5.2 state (b)", whose
\* authority "is the executing handler's grant", so the handler-level check runs on it. An
\* empty authority set is row 3's "no check". Violated by `PeerRootReach = "chain"`. Every
\* property above drops peer-root hops (`InScope`), so without this one that control is
\* green everywhere.
SubDispatchChecked ==
  \A h \in H : (h > 1 /\ origin[h] # "unused") => AuthSet(h) # {}

\* SAFETY — §6.8 (0.8.3.26): "A handler whose own grant is empty and that declares no
\* `max_scope` has a serve bound that admits nothing, so it serves no caller-directed path".
EmptyBoundServesNothing ==
  (MaxScope = "emptyNone") =>
    \A h \in H : (InScope(h) /\ Serves(h)) => outcome[h] # "allow"

\* SAFETY — §6.8: a compiled handler installed with an empty grant scope "has no authority of
\* its own", and §6.3: "if authority is null … return DENY … fail closed". Its
\* own-behalf accesses are refused.
EmptyGrantActsForNoOne ==
  (MaxScope = "emptyNone") =>
    \A h \in H : (InScope(h) /\ ~Serves(h)) => outcome[h] # "allow"

\* ===== NON-VACUITY WITNESSES (PROPERTIES.md §C.4) — each MUST be VIOLATED =====

\* A derived path serving a live caller is reached and authorized.
WitnessDerivedAllowed ==
  ~(\E h \in H : prov[h] = "derived" /\ Serves(h) /\ outcome[h] = "allow")

\* A standing hop — own-behalf, inside a caller's chain — is reached and decided. At
\* v0.8.3.39 this is no longer "a continuation's onward leg" (see the header, (i)); the
\* continuation's two halves are the next two witnesses.
WitnessStandingLeg ==
  ~(\E h \in H : origin[h] = "standing" /\ outcome[h] # "pending")

\* ROW 2, the continuation's half: "the continuation handler's own dispatch of an advance" is
\* reached and authorized on the own grant.
WitnessAdvanceDispatch ==
  ~(\E h \in H : Armed(h) /\ prov[h] = "own" /\ outcome[h] = "allow")

\* ROW 1, the armed half: a path access exercising a standing capability a principal armed is
\* reached and authorized — so CallerFacingNeedsCaller's armed branch is not vacuous.
WitnessArmedAllowed ==
  ~(\E h \in H : Armed(h) /\ Serves(h) /\ outcome[h] = "allow")

\* ROW 3'S BOUNDARY: a sub-dispatch beneath a peer-root hop is reached and decided, so
\* SubDispatchChecked is not vacuous over the one hop row 64 is about.
WitnessSubDispatchUnderPeerRoot ==
  ~(\E h \in H : h > 1 /\ origin[1] = "peerroot" /\ outcome[h] # "pending")

\* §6.8's wire-invisibility sentence: both readings allow, and differ only in which authority
\* was consulted.
WitnessSilentSubstitution ==
  ~(\E h \in H :
      /\ origin[h] # "unused"
      /\ SpecVerdict(h) = "allow"
      /\ PropVerdict(h) = "allow"
      /\ SpecAuths(h) # PropAuths(h))

\* The 0.8.2.21 -> 0.8.2.22 discriminator correction was SEMANTIC, not editorial.
WitnessReadingsDiverge ==
  ~(\E h \in H : origin[h] # "unused" /\ SpecVerdict(h) # V21Verdict(h))

\* THE COST THE TEXT NAMES, exhibited: under a declared `max_scope`, an own-behalf access
\* misfiled into row 1 by some reading of the discriminator is authorized on a path the own
\* grant does not cover — "a misfiled own-behalf access on such a path is authorized by a
\* principal's capability". Asserted under MaxScope = "declared" (AuthoritySelectMaxScopeCost
\* Witness); under "none" it holds, which is MisclassificationCostsAvailabilityOnly.
WitnessMisfiledOnDeclaredReach ==
  ~(\E h \in H :
      \E d \in {"serves", "derivation", "initiator"} :
        /\ InScope(h)
        /\ ~Serves(h)
        /\ DecideUnder("selected", d, Row1Authorities, h) = "allow"
        /\ ~Covers("grant", path[h]))
====
