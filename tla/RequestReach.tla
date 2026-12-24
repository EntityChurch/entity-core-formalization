---- MODULE RequestReach ----
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\*
\* §1.12 P-7, how far a signed request reaches: "A request executes only at its `audience`, and,
\* unless sent on its author's own session over a secure binding, only before its author's
\* `expires_at`" -- against A2, A3, A4, by §3.2, §4.2a, §6.5.
\* Every presentation of one authored request is an initial state: at any peer, by its author
\* or by anyone holding its bytes, over a secure binding or not, at any verifier clock reading.
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it;
\* re-validated against spec-data/v0.8.4/ (D11's `once` line only) and spec-data/v0.8.4.13/ENTITY-CORE-PROTOCOL.md (stamps only),
\* and at the pin, 0.8.4.17 (D11's first line only: -L's two arms are steps the input passes):
\*
\*   §3.2   "`audience` names the peer the request is for [MUST] and is required on
\*           every EXECUTE that carries `author`. ... §6.5's address gate refuses `audience` # the
\*           local peer 400 invalid_request, and an EXECUTE that carries `author` without
\*           `audience` the same"
\*   §3.2   "`expires_at` is the author's deadline ... judged by §5.5's one validity predicate:
\*           the request is expired at or past `expires_at + S`, and is refused 403
\*           request_expired immediately after the signature step"
\*   §4.2a  "A request whose `author` is the session's peer, on a session whose binding is secure
\*           ... needs no `expires_at`." "Every other authored request is unprotected ... An
\*           unprotected request MUST carry `expires_at`, and is refused without one, 400
\*           invalid_request (§5.2's structure step)."
\*   §4.2a  "replay of any other is bounded by its `expires_at` and its `audience` (§1.12 P-7)"
\*   §5.2   the order: member types -> address gate -> structure -> signature -> the author's
\*           deadline -> the chain ...
\*
\* D11 -- NOT IN THE MODEL. Member types pass, a `params` under a format the peer runs among them, and
\* the `author`'s `key_type` is one the peer verifies (0.8.4.14: each adds only a 400 before the
\* deadline step). The signature verifies (the bytes are the author's, carried
\* unaltered); everything after the deadline step (the chain, scope, revocation) passes, so
\* "executes" means "reaches the handler". `once` is not among those steps: it left the core at
\* 0.8.3.40, and §4.2a now says "a core peer MUST NOT refuse a request because it repeats one it
\* has answered `[MUST]`, and at-most-once is `EXTENSION-ONCE`'s." A repeat inside
\* `expires_at` at the `audience` therefore executes again, which is P-7's reach, not a gap. §4.0 C-2 is assumed: on the author's own session
\* over a secure binding, only the author's own presentation arrives -- that is what "protected
\* by the channel" means, and P-3 is its row, not this one. Clocks: the verifier's reading `now`
\* is within Skew of true time `tru` (A6 is NOT in P-7's column, so the green config takes
\* Skew = 0; a second config measures A6 for the record). S is the verifier's allowance.
EXTENDS Naturals

CONSTANTS S, Skew, MaxT,
          Bug   \* "none"; NEG CONTROLS "noAudience" (no address gate), "noStructure" (no §4.2a step)

Peers == {"aud", "other"}

Inputs == [at : Peers,              \* where it is presented
           ownSession : BOOLEAN,     \* on its author's own session (author = session's peer)
           secure : BOOLEAN,         \* the session's binding is secure
           hasExp : BOOLEAN,         \* the request carries `expires_at`
           exp : 0..MaxT,
           tru : 0..MaxT,
           now : 0..(MaxT + Skew)]

ClockOK(i) == i.now <= i.tru + Skew /\ i.tru <= i.now + Skew

VARIABLE inp
\* exp is meaningful only with hasExp; fixing it at 0 otherwise removes duplicate inputs.
Canon(i) == ~i.hasExp => i.exp = 0
Init == inp \in {i \in Inputs : ClockOK(i) /\ Canon(i)}
Next == UNCHANGED inp
Spec == Init /\ [][Next]_inp

Protected(i) == i.ownSession /\ i.secure

\* §5.2's order, from the address gate on. The signature step passes (D11).
Verdict(i) ==
  IF i.at # "aud" /\ Bug # "noAudience" THEN "400 invalid_request"                       \* address gate, §6.5
  ELSE IF ~Protected(i) /\ ~i.hasExp /\ Bug # "noStructure" THEN "400 invalid_request" \* structure, §4.2a
  ELSE IF i.hasExp /\ i.now >= i.exp + S THEN "403 request_expired"
  ELSE "executes"

Executes(i) == Verdict(i) = "executes"

TypeOK == inp \in Inputs /\ ClockOK(inp) /\ Canon(inp)

\* ---------------- P-7, as its row words it ----------------
OnlyAtAudience == Executes(inp) => inp.at = "aud"
\* "only before its author's `expires_at`", in true time.
OnlyBeforeExpiresAt ==
  (Executes(inp) /\ ~Protected(inp)) => (inp.hasExp /\ inp.tru < inp.exp)

\* ---------------- what §3.2's predicate delivers ----------------
OnlyBeforeExpiresAtPlusS ==
  (Executes(inp) /\ ~Protected(inp)) => (inp.hasExp /\ inp.tru < inp.exp + S + Skew)

\* An unprotected request with no deadline never executes, anywhere.
UnprotectedNeedsDeadline == (~Protected(inp) /\ ~inp.hasExp) => ~Executes(inp)

\* ---------------- non-vacuity ----------------
WitnessCarriedExecutes == ~(Executes(inp) /\ ~inp.ownSession)
WitnessProtectedNoDeadline == ~(Executes(inp) /\ ~inp.hasExp)
====
