---- MODULE Authority ----
\* TRACK PIN: v0.8.4.13 (spec-data/MODELING-PIN)
\*
\* NEW MODULE at 0.8.2 — V7 §5.2 dispatch authority and resource binding.
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md §5.2 (`check_permission`),
\* re-validated against spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (D11 (b) gains one skip).
\*
\* RE-TRANSCRIBED 2026-11-28 from spec-data/v0.8.2 to spec-data/v0.8.3.39, together with
\* tla/AuthorityApalache.tla and spin/authority.pml (one subject, one snapshot). A LIGHT pass:
\* the three normative blocks this module transcribes — "THE CONDITION IS THE FIELD, NOT THE
\* DOOR", "THE AUTHORITY IS THREE-VALUED, NOT OPTIONAL", "A sub-dispatch that names NO resource
\* has NO resource" — are byte-identical at 0.8.3.39 but for ONE phrase, and it does not move
\* what the model asserts:
\*
\*   v0.8.2    §5.2  "`register`/`unregister` derive their install path from
\*                    `EXECUTE.resource.targets[0]`"
\*   v0.8.3.39 §5.2  "`register`/`unregister` derive their install path from
\*                    `effective_targets(EXECUTE.resource, local_peer_id)[0]`"
\*
\* The model's `res` is a single abstract target, so WHICH function derives it is below the
\* model's resolution; the claim (the check receives the target this dispatch holds) stands.
\* What 0.8.3.39 added AROUND the three blocks is all grant-CONTENT machinery and is abstracted
\* (D11 items (b)-(c) below). No property, constant or control changed meaning; none retired.
\*
\* D11 — NOT IN THE MODEL, OR NOT AS THE TEXT HAS IT (0.8.3.39):
\*   (a) STEPS BEFORE check_permission. Signature verification, chain walking, attenuation and
\*       revocation are Lean's and Tamarin's; this module starts at `check_permission`.
\*   (b) GRANT CONTENT IS A TWO-POINT PREDICATE. `Covers` stands for everything §5.2 now does
\*       before a resource is matched: "if not grant_readable(grant): ... continue" (section 3.6,
\*       0.8.3.24 — "A grant the verifier cannot read grants nothing"), the FRAMES step
\*       "frame = frame_of(capability, local_peer_id, ctx) / if frame is null: return DENY"
\*       (0.8.3.32), the grant-constraints skip (section 5.6, 0.8.3.42; new at 0.8.4)
\*       "if not constraints_declared(grant, handler_pattern, target_peer, local_peer_id): ...
\*       continue", the operations / handlers / peers dimensions, and
\*       "if not is_canonical_peer_id(target_peer): continue". Each of those can DENY a
\*       dispatch that names no resource. So SELF in this model means "a caller capability
\*       whose non-resource dimensions and preconditions check_permission accepts", and
\*       EntryNotSpuriouslyDenied's antecedent is conditional on that — it is NOT a claim that
\*       every resource-less entry dispatch is allowed.
\*   (c) LOCAL SUB-DISPATCH ONLY. Every modeled sub-dispatch targets the local peer. Section 1.4's
\*       outbound arm — "The executing handler's grant is the gate, on all four dimensions
\*       [ref elided]. A credential the TARGET peer minted for this peer relaxes Dimension 4 — and
\*       only Dimension 4" — is not modeled, and neither is its consequence, §1.4 "**It does NOT
\*       displace Dimensions 1–3.**" (v0.8.4's section 9.1 restated it: "A credential is **not**
\*       a grant — with no handler grant there is nothing to supply Dimensions 1-3 and the
\*       sub-dispatch is refused"; that row left at 0.8.4.9.) It AGREES with ABSENT below for the
\*       outbound class; the model does not check that it does.
\*   (d) THE GRANTLESS HANDLER. §6.8 (0.8.3.27/0.8.3.29) now names a handler with NO grant that
\*       is nonetheless DISPATCHED: "a compiled handler ... whose `requested_scope` and
\*       `internal_scope` are each absent or empty: its absent grant admits nothing `[MUST]`".
\*       `hasGrant = FALSE` is that handler (and any other grantless parent); ABSENT's
\*       mandatory deny on its sub-dispatches is the text's "admits nothing". Whether the
\*       grantless handler is itself dispatched, and its `max_scope` serve bound, are
\*       tla/AuthoritySelect.tla's subject, not this one's.
\*   (e) "no explicit capability was supplied" (§5.2(c)) — a sub-dispatch supplying one is not
\*       modeled; every grantless sub-dispatch here supplies none.
\*   Items (b) and (c) name sections the model does NOT cover, so they carry no sigil and the
\*   cross-reference inside (c)'s first quotation is elided: a scope disclaimer that cites a
\*   section is counted as coverage of it (../docs/COVERAGE-MATRIX.md section 3b).
\*
\* WHY THIS MODULE EXISTS. 0.8.2 added three normative rules to §5.2, all of them about the
\* SHAPE of the authorization input rather than its arithmetic. They are structural claims —
\* "these two states must not share a spelling", "this check binds this dispatch", "this
\* field must not be inherited" — and a structural claim is exactly what a state-machine
\* model can falsify. Verbatim from §5.2:
\*
\*   (1) "THE AUTHORITY IS THREE-VALUED, NOT OPTIONAL (normative, 0.8.2). Modeling the
\*        dispatch authority as an optional capability collapses two states that MUST stay
\*        distinct, and either default is a defect:
\*          (a) SELF  — the peer dispatching as itself at wire entry...
\*          (b) GRANT — an in-process sub-dispatch... the executing handler's grant
\*          (c) ABSENT — a sub-dispatch whose parent holds no handler grant and for which
\*              no explicit capability was supplied. This MUST deny (403).
\*        An implementation that represents this as `Option<Capability>` has one spelling
\*        for (a) and (c). Defaulting the empty case to allow authorizes every grantless
\*        sub-dispatch; defaulting it to deny breaks entry dispatch."
\*
\*   (2) "THE CONDITION IS THE FIELD, NOT THE DOOR (normative, 0.8.2). This check binds
\*        EVERY dispatch that carries a resource target — wire entry and handler-to-handler
\*        (in-process) sub-dispatch alike. There is no wire-entry predicate and no
\*        is_sub_dispatch flag... A sub-dispatch path that skips it leaves `register`
\*        authorized by nothing."
\*
\*   (3) "A sub-dispatch that names NO resource has NO resource (normative, 0.8.2). The
\*        child MUST NOT inherit the parent's resource targets... Inheritance manufactures a
\*        target the caller never named."
\*
\* Rule (1) is the sharp one: it is a claim that NO two-valued encoding can be correct, which
\* is a statement about a pair of properties no single Option default satisfies. That is a
\* theorem, and this module checks it — the two Option negative controls each satisfy one
\* property and break the other, while the three-valued model satisfies both.
\*
\* THIS ALSO RETIRES A KNOWN THIN POSITIVE. tla/Reentry.tla abstracts the dispatch gate to
\* `Gate(p) == TRUE`, so denial is inexpressible there and NoDispatchWithoutGate cannot fail
\* (disclosed in PROPERTIES.md). Here denial is a reachable outcome and the gate is
\* load-bearing: three of the four properties below are violated by some control.
\*
\* MODEL SHAPE (D11 — what is and is not here). This is a STRUCTURAL model of the dispatch
\* tree, not a concurrency model: there is no interleaving, no time, no attacker. It builds a
\* bounded tree of dispatches (one wire entry + up to two in-process sub-dispatches) and
\* checks the authorization decision at each node. ABSTRACTED AWAY: signature verification,
\* chain walking, attenuation arithmetic and revocation — §5.2 steps 1-4 are Lean's and
\* Tamarin's, and this module starts after them, at `check_permission`. Grant coverage is an
\* abstract two-point scope (Covers below), because the rules under test are about WHICH
\* authority is consulted and WHETHER it is consulted, never about what a grant contains.
EXTENDS Naturals, FiniteSets

CONSTANTS
  AuthorityModel,    \* "three"        = §5.2 three-valued authority (SELF / GRANT / ABSENT). CORRECT.
                     \* "option-allow" = neg control: Option<Capability> over the handler grant,
                     \*                  empty case defaults to ALLOW. §5.2: "authorizes every
                     \*                  grantless sub-dispatch".
                     \* "option-deny"  = neg control: same collapse, empty case defaults to DENY.
                     \*                  §5.2: "breaks entry dispatch".
  CheckSubDispatch,  \* TRUE  = §5.2 "the condition is the field, not the door": the resource
                     \*         check binds sub-dispatches too. CORRECT.
                     \* FALSE = neg control: a wire-entry predicate / is_sub_dispatch flag, so a
                     \*         sub-dispatch's resource target is never checked.
  InheritResource    \* FALSE = §5.2 "a sub-dispatch that names NO resource has NO resource". CORRECT.
                     \* TRUE  = neg control: the child inherits the parent's resource targets,
                     \*         "manufactur[ing] a target the caller never named".

\* Three dispatch slots: slot 1 is the wire-entry EXECUTE; slots 2 and 3 are in-process
\* sub-dispatches of an already-allowed dispatch. Bounded and small — the rules under test are
\* per-node structural properties, so depth 3 exercises entry, sub-of-entry and sub-of-sub.
D == 1..3

\* Two resource targets, plus the "names no resource" case §5.2 calls out explicitly.
Resources == {"none", "r1", "r2"}

\* Abstract grant coverage. The caller capability (SELF) covers r1; the executing handler's
\* grant (GRANT) covers r2; ABSENT covers nothing. Deliberately DISJOINT so that consulting
\* the wrong authority is observable — that disjointness is the whole point of the abstraction.
Covers(a, r) ==
  CASE a = "self"  -> r = "r1"
    [] a = "grant" -> r = "r2"
    [] OTHER       -> FALSE

VARIABLES
  kind,      \* D -> {"unused","entry","sub"}   the dispatch's origin
  parent,    \* D -> 0..3   the dispatch that spawned it (0 = none / wire entry)
  hasGrant,  \* D -> BOOLEAN   does the handler executing this sub-dispatch hold a §6.8 grant?
  res,       \* D -> Resources   the resource target this dispatch NAMES (§5.2: what its caller named)
  outcome    \* D -> {"pending","allow","deny"}   the check_permission verdict

vars == << kind, parent, hasGrant, res, outcome >>

\* ---- §5.2(1): the three-valued dispatch authority ----
\* At wire entry the authority is the caller capability on the envelope (SELF) — "supplied
\* explicitly, never inferred". For an in-process sub-dispatch it is the executing handler's
\* grant (GRANT) if it holds one, and otherwise ABSENT, which MUST deny.
AuthOf(d) ==
  CASE kind[d] = "entry" -> "self"
    [] hasGrant[d]       -> "grant"
    [] OTHER             -> "absent"

\* ---- §5.2(3): the resource target the check actually receives ----
\* Correct: exactly what this dispatch named. Negative control: a child that named nothing
\* inherits its parent's target — a target its own caller never named.
EffRes(d) ==
  IF InheritResource /\ res[d] = "none" /\ parent[d] # 0
    THEN res[parent[d]]
    ELSE res[d]

\* ---- §5.2(2): is the resource condition even consulted for this dispatch? ----
\* Correct: the condition is the FIELD (`resource is not null`), so it binds every dispatch.
\* Negative control: the condition is the DOOR (a wire-entry predicate), so sub-dispatches skip it.
Consulted(d) == CheckSubDispatch \/ kind[d] = "entry"

\* ---- the check_permission verdict under each authority encoding ----
\* THREE-VALUED: ABSENT denies outright (§5.2(c) "MUST deny (403)"); otherwise the named
\* resource, when present and consulted, must be covered by THIS dispatch's authority.
DecideThree(d) ==
  IF AuthOf(d) = "absent" THEN "deny"
  ELSE IF Consulted(d) /\ EffRes(d) # "none" /\ ~Covers(AuthOf(d), EffRes(d)) THEN "deny"
  ELSE "allow"

\* OPTION<CAPABILITY>: the slot holds the executing handler's grant, so it is EMPTY both at
\* wire entry (there is no handler grant — the authority is the envelope's caller capability)
\* and at a grantless sub-dispatch. One spelling, two meanings. The implementation therefore
\* CANNOT branch on which one it is; the empty case gets one uniform default, and `dflt` is
\* that default. Encoding the collapse honestly is the point: an Option model that could tell
\* the two apart would not be collapsed.
DecideOption(d, dflt) ==
  IF AuthOf(d) = "grant"
    THEN (IF Consulted(d) /\ EffRes(d) # "none" /\ ~Covers("grant", EffRes(d)) THEN "deny" ELSE "allow")
    ELSE dflt

Decide(d) ==
  CASE AuthorityModel = "three"        -> DecideThree(d)
    [] AuthorityModel = "option-allow" -> DecideOption(d, "allow")
    [] OTHER                           -> DecideOption(d, "deny")

\* ===== transitions =====
Init ==
  /\ kind     = [d \in D |-> "unused"]
  /\ parent   = [d \in D |-> 0]
  /\ hasGrant = [d \in D |-> FALSE]
  /\ res      = [d \in D |-> "none"]
  /\ outcome  = [d \in D |-> "pending"]

\* A wire-entry EXECUTE arrives at slot 1, naming some resource target (or none). It carries
\* no handler grant: at entry the authority is the caller capability (§5.2(a)).
Arrive ==
  /\ kind[1] = "unused"
  /\ \E r \in Resources :
       /\ kind'  = [kind  EXCEPT ![1] = "entry"]
       /\ res'   = [res   EXCEPT ![1] = r]
  /\ UNCHANGED << parent, hasGrant, outcome >>

\* An allowed dispatch spawns an in-process sub-dispatch. The executing handler may or may
\* not hold a §6.8 handler grant, and the child names its own resource target (or none).
Spawn(d) ==
  /\ kind[d] = "unused"
  /\ \E p \in D :
       /\ p < d
       /\ outcome[p] = "allow"
       /\ \E g \in BOOLEAN : \E r \in Resources :
            /\ kind'     = [kind     EXCEPT ![d] = "sub"]
            /\ parent'   = [parent   EXCEPT ![d] = p]
            /\ hasGrant' = [hasGrant EXCEPT ![d] = g]
            /\ res'      = [res      EXCEPT ![d] = r]
  /\ UNCHANGED outcome

\* Run check_permission on a dispatch that has arrived but not yet been decided.
Check(d) ==
  /\ kind[d] # "unused"
  /\ outcome[d] = "pending"
  /\ outcome' = [outcome EXCEPT ![d] = Decide(d)]
  /\ UNCHANGED << kind, parent, hasGrant, res >>

Next ==
  \/ Arrive
  \/ \E d \in D : (Spawn(d) \/ Check(d))
  \/ UNCHANGED vars      \* stuttering: the tree may stop growing at any size

Spec == Init /\ [][Next]_vars

\* ===== Properties =====

\* SAFETY — §5.2(c): "a sub-dispatch whose parent holds no handler grant and for which no
\* explicit capability was supplied... MUST deny (403)." This is the SECURITY half of the
\* three-valued claim. Violated by option-allow, which "authorizes every grantless
\* sub-dispatch".
NoGrantlessAllow ==
  \A d \in D : (kind[d] = "sub" /\ ~hasGrant[d]) => outcome[d] # "allow"

\* SAFETY — §5.2(a): a wire-entry dispatch whose caller capability covers what it named must
\* not be refused. This is the AVAILABILITY half of the three-valued claim. Violated by
\* option-deny, which "breaks entry dispatch".
\*
\* Together with NoGrantlessAllow this is the theorem: the two properties are jointly
\* satisfiable ONLY by an encoding that distinguishes (a) from (c). Neither Option default
\* holds both — which is precisely what §5.2 asserts and why the third state is normative.
EntryNotSpuriouslyDenied ==
  \A d \in D : (kind[d] = "entry" /\ (res[d] = "none" \/ Covers("self", res[d])))
                 => outcome[d] # "deny"

\* SAFETY — §5.2(2) "the condition is the field, not the door": no dispatch is ever allowed
\* while carrying a resource target its own authority does not cover — sub-dispatches
\* included. Violated by CheckSubDispatch = FALSE, which is the case §5.2 describes as
\* leaving `register` "authorized by nothing".
ResourceAuthorized ==
  \A d \in D : (outcome[d] = "allow" /\ EffRes(d) # "none")
                 => Covers(AuthOf(d), EffRes(d))

\* SAFETY — §5.2(3) "a sub-dispatch that names NO resource has NO resource": the target the
\* check receives is always the target this dispatch actually named. Violated by
\* InheritResource = TRUE, which "manufactures a target the caller never named".
NoManufacturedTarget ==
  \A d \in D : EffRes(d) = res[d]

\* NON-VACUITY WITNESS (PROPERTIES.md §C.4 / AuthorityWitness.cfg). Asserted as an invariant
\* that MUST FAIL: a violation exhibits a reachable state in which a sub-dispatch was actually
\* ALLOWED, proving the properties above are not vacuously true of a model in which nothing is
\* ever authorized. Expected verdict: VIOLATION.
WitnessSubAllowed == ~(\E d \in D : kind[d] = "sub" /\ outcome[d] = "allow")
====
