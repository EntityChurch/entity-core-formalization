---- MODULE RequestReachApalache ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* Apalache (SMT) second engine on tla/RequestReach.tla -- §1.12 P-7, how far a signed request
\* reaches, against A2, A3, A4, by §3.2, §4.2a, §6.5. One subject, one snapshot: both files
\* transcribe spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md.
\*
\* WHAT IT ADDS. TLC checks RequestReach at ONE instance (S = 1, MaxT = 5, Skew in {0, 1}). The
\* rule it checks is stated over every clock reading, every deadline and every allowance S, so the
\* statement worth having is for all of them. Here S, Skew and MaxT are SYMBOLIC naturals,
\* constrained only by a ConstInit* operator, and every clock and deadline field is an unbounded
\* integer in [0, MaxT] / [0, MaxT + Skew]. `OnlyBeforeExpiresAtPlusS` green here is the claim
\* "expires_at + S + Skew in true time" for every natural S, Skew and every deadline.
\*
\* WHY LENGTH-0 ENUMERATION AND NOT THE INDUCTIVE SHAPE. `Next` is `UNCHANGED vars`, as in the
\* first engine: the state space IS the input space, every reachable state is an initial state,
\* and `Init` here ranges over all of them for all constants. So `--length=0` from `Init` already
\* decides each invariant over every reachable state of every instance -- the unbounded claim.
\* The base / step / closure shape would add a step obligation `IndInit /\ UNCHANGED => Inv'` that
\* is a tautology of IndInit: three rows asserting one thing. This is the APALACHE_ENUM_* tables'
\* shape (AttestLiveApalache: "`Next` is `UNCHANGED vars` ... every claim is settled at
\* --length=0").
\*
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it.
\* Quotes are verbatim except: markdown bold stripped, the spec's arrow written `->`, its em-dash
\* `--`, its not-equal sign `#`, and `...` marks an elision.
\*
\*   §1.12  P-7 "A request executes only at its `audience`, and, unless sent on its author's own
\*           session over a secure binding, only before its author's `expires_at` (0.8.3.27)"
\*           -- adversaries "A2, A3, A4", by "§3.2, §4.2a, §6.5".
\*   §1.12  "(A6) clocks that are skewed, stepped, or reset." (NOT in P-7's column.)
\*   §3.2   "`audience` names the peer the request is for `[MUST]` (0.8.3.26) and is required on
\*           every EXECUTE that carries `author`. ... §6.5's address gate refuses `audience` # the
\*           local peer `400 invalid_request`, and an EXECUTE that carries `author` without
\*           `audience` the same, because the absence is structure (0.8.3.27)."
\*   §3.2   "`expires_at` is the author's deadline ... It is judged by §5.5's one validity
\*           predicate: the request is expired at or past `expires_at + S`, and is refused
\*           `403 request_expired` immediately after the signature step (§5.2's order)."
\*   §4.2a  "A request whose `author` is the session's peer, on a session whose binding is
\*           secure (§4.0, C-2), is protected by the channel: ... so it needs no `expires_at`."
\*   §4.2a  "Every other authored request is *unprotected*: a carried request -- one whose
\*           `author` is not the session's peer -- and any authored request on a session whose
\*           binding is not secure. An unprotected request MUST carry `expires_at`, and is
\*           refused without one, `400 invalid_request` (§5.2's structure step)."
\*   §4.2a  "replay of any other is bounded by its `expires_at` and its `audience` (§1.12 P-7)"
\*   §5.2   "member types ... -> address gate (`400`, §6.5) -> structure (`400
\*           invalid_request`: an unprotected request with no `expires_at`, §4.2a; ...) ->
\*           signature (`401` ...) -> the author's deadline (`403 request_expired`, §3.2) ->
\*           the chain ..."
\*   §5.5   "`now` the verifier's clock and `S` its skew: at most 300 s (a protocol
\*           constant)". ConstInit* leave S UNBOUNDED above: a superset of the spec's range, so a
\*           green here holds a fortiori on [0, 300 s]. Time is abstract ticks, as in TLC.
\*
\* D11 -- IN THE MODEL: the address gate (§6.5), the §4.2a structure step, the author's deadline
\* (§3.2), in §5.2's order; protected vs unprotected (own session x secure binding); a verifier
\* clock `now` within Skew of true time `tru`.
\* D11 -- NOT IN THE MODEL (tla/RequestReach.tla's boundary, unchanged). Member types and the
\* receive boundary precede the address gate and are taken to pass. The signature verifies (the
\* bytes are the author's, carried unaltered); everything after the deadline step (the chain,
\* scope, revocation) passes, so "executes" means "reaches the handler". §4.0 C-2 is assumed: on
\* the author's own session over a secure binding, only the author's own presentation arrives --
\* P-3 is its row, not this one. Only the expiry side of §5.5's predicate is modelled (a request
\* has no `not_before` in §3.2; the empty-interval / not-yet-valid branches are not transcribed).
\* `once` is out (it left the core at 0.8.3.40; at .39 it is a later step and passes). A6 enters
\* only as the Skew bound; stepped / reset clocks are not modelled.
\*
\* ENCODING REWRITES (each also commented at its site):
\*   E1  TLC's record variable `inp \in Inputs` becomes seven scalar state variables named after
\*       its fields (`inp.at` -> `at`, ...). A record SET over symbolically-bounded integer ranges
\*       is a set Apalache must expand; scalars quantified with `\E x \in Int` are the shape
\*       TwoClocksApalache already runs. Every operator below is the first engine's with
\*       `inp.f` read as `f`.
\*   E2  `x \in 0..MaxT` with symbolic MaxT becomes `0 <= x /\ x <= MaxT` over an Int witness.
\*   E3  Constants are typed Int and constrained to >= 0 in ConstInit* (= Nat) rather than
\*       drawn from `Nat`, as TwoClocksApalache writes S.
\* No RECURSIVE, no CHOOSE, no SUBSET.
EXTENDS Integers

CONSTANTS
  \* @type: Int;
  S,
  \* @type: Int;
  Skew,
  \* @type: Int;
  MaxT,
  \* "none"; NEG CONTROLS "noAudience" (no address gate), "noStructure" (no §4.2a step)
  \* @type: Str;
  Bug

\* E1: the fields of TLC's `inp`, one state variable each.
VARIABLES
  \* where it is presented
  \* @type: Str;
  at,
  \* on its author's own session (author = session's peer)
  \* @type: Bool;
  ownSession,
  \* the session's binding is secure
  \* @type: Bool;
  secure,
  \* the request carries `expires_at`
  \* @type: Bool;
  hasExp,
  \* @type: Int;
  exp,
  \* @type: Int;
  tru,
  \* @type: Int;
  now

vars == << at, ownSession, secure, hasExp, exp, tru, now >>

Peers == {"aud", "other"}

\* E2: TLC's `Inputs` field ranges, as arithmetic over symbolic bounds.
InRange ==
  /\ 0 <= exp /\ exp <= MaxT
  /\ 0 <= tru /\ tru <= MaxT
  /\ 0 <= now /\ now <= MaxT + Skew

ClockOK == now <= tru + Skew /\ tru <= now + Skew
\* exp is meaningful only with hasExp; fixing it at 0 otherwise removes duplicate inputs (TLC's).
Canon == ~hasExp => exp = 0

\* E1/E2: TLC's `inp \in {i \in Inputs : ClockOK(i) /\ Canon(i)}`. Integer fields are drawn from
\* Int by `\E` (TwoClocksApalache's form) and then bounded by InRange.
Init ==
  /\ at \in Peers
  /\ ownSession \in BOOLEAN
  /\ secure \in BOOLEAN
  /\ hasExp \in BOOLEAN
  /\ \E e \in Int : exp = e
  /\ \E t \in Int : tru = t
  /\ \E n \in Int : now = n
  /\ InRange /\ ClockOK /\ Canon

Next == UNCHANGED vars

Protected == ownSession /\ secure

\* §5.2's order, from the address gate on. The signature step passes (D11). Verbatim TLC.
Verdict ==
  IF at # "aud" /\ Bug # "noAudience" THEN "400 invalid_request"                     \* address gate, §6.5
  ELSE IF ~Protected /\ ~hasExp /\ Bug # "noStructure" THEN "400 invalid_request"   \* structure, §4.2a
  ELSE IF hasExp /\ now >= exp + S THEN "403 request_expired"                        \* deadline, §3.2
  ELSE "executes"

Executes == Verdict = "executes"

TypeOK ==
  /\ at \in Peers
  /\ ownSession \in BOOLEAN /\ secure \in BOOLEAN /\ hasExp \in BOOLEAN
  /\ exp \in Int /\ tru \in Int /\ now \in Int
  /\ InRange /\ ClockOK /\ Canon

\* ---------------- P-7, as its row words it ----------------
OnlyAtAudience == Executes => at = "aud"
\* "only before its author's `expires_at`", in true time. FINDING: violated whenever S >= 1.
OnlyBeforeExpiresAt ==
  (Executes /\ ~Protected) => (hasExp /\ tru < exp)

\* ---------------- what §3.2's predicate delivers ----------------
OnlyBeforeExpiresAtPlusS ==
  (Executes /\ ~Protected) => (hasExp /\ tru < exp + S + Skew)

\* An unprotected request with no deadline never executes, anywhere.
UnprotectedNeedsDeadline == (~Protected /\ ~hasExp) => ~Executes

\* ---------------- non-vacuity ----------------
\* Each MUST be violated. They also prove `Init` satisfiable under their cinit: an empty `Init`
\* makes every green in this file hold vacuously, and Apalache would report OK.
WitnessCarriedExecutes == ~(Executes /\ ~ownSession)
WitnessProtectedNoDeadline == ~(Executes /\ ~hasExp)

\* ---------------- constant inits (E3) ----------------
\* RequestReach.cfg: P-7 at honest clocks (A6 is not in its column). S and MaxT symbolic.
ConstInitOK ==
  /\ S \in Int /\ S >= 0
  /\ Skew = 0
  /\ MaxT \in Int /\ MaxT >= 0
  /\ Bug = "none"

\* RequestReachSkewed.cfg: the same under A6, the verifier within Skew of true time. Skew symbolic.
ConstInitSkewed ==
  /\ S \in Int /\ S >= 0
  /\ Skew \in Int /\ Skew >= 0
  /\ MaxT \in Int /\ MaxT >= 0
  /\ Bug = "none"

\* NEG CONTROL (RequestReachNoAudienceBug.cfg): no address gate. OnlyAtAudience MUST be violated.
ConstInitBugNoAudience ==
  /\ S \in Int /\ S >= 0
  /\ Skew = 0
  /\ MaxT \in Int /\ MaxT >= 0
  /\ Bug = "noAudience"

\* NEG CONTROL (RequestReachNoStructureBug.cfg): no §4.2a structure step.
\* UnprotectedNeedsDeadline MUST be violated.
ConstInitBugNoStructure ==
  /\ S \in Int /\ S >= 0
  /\ Skew = 0
  /\ MaxT \in Int /\ MaxT >= 0
  /\ Bug = "noStructure"

\* FINDING (RequestReachRowAsWorded.cfg) runs on ConstInitOK unchanged -- nothing is weakened;
\* the solver picks S >= 1, where §3.2 accepts until expires_at + S.
====
