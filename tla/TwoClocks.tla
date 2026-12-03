---- MODULE TwoClocks ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* Two clocks across one seam: a sender presents, on an outbound sub-dispatch, a credential the
\* TARGET minted (§1.4, 0.8.3.37), and every check that reads a clock is the target's (0.8.3.39).
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it:
\*
\*   §1.4   "Of the chain's checks (§5.5-5.7), the sender keeps those whose answer the
\*           credential's bytes fix ... and MUST NOT refuse on a check that reads its own clock
\*           [MUST] (0.8.3.39): expires_at or not_before against now, a created_at later than
\*           now + S, or the now + S bound on child_ttl. Those are the target's, on arrival,
\*           against the clock that counts."
\*   §6.8   "its validity is the target's to judge, on arrival, and the sender MUST NOT refuse on
\*           it, nor on any chain check that reads its clock (§1.4, 0.8.3.39)."
\*   §5.5   Validity: valid iff "start < end and start - S <= now < end + S, with now the
\*           verifier's clock and S its skew"; below start - S is capability_not_yet_valid.
\*   §5.7   "A link whose created_at is later than now + S is 403 capability_not_yet_valid".
\*
\* D11 -- NOT IN THE MODEL. The byte-fixed checks (signatures, linkage, attenuation, depth, a
\* link's expires_at against its parent's, max_delegation_ttl as expires_at - created_at) are
\* one boolean, BytesOK, fixed with the credential: they read no clock, so the sender keeps
\* them and this module only needs their outcome. One credential, one link (its created_at is
\* the start when there is no not_before). Clocks are integers that only advance; their
\* skew is unbounded -- the rule is stated without a bound, so the model takes none. Delivery
\* takes any number of ticks. Which handler the target resolves (Dimension 1) is not modeled.

EXTENDS Naturals

CONSTANTS
  S,               \* the TARGET's skew allowance (§5.5: "S its skew")
  MaxT,            \* bound on both clocks (state-space bound, not protocol)
  SenderReadsClock \* FALSE: the text. TRUE: control -- the sender judges validity on its clock

VARIABLES cS, cT, start, end, bytesOK, pc, verdict, tArr   \* tArr: the target's clock at arrival

vars == <<cS, cT, start, end, bytesOK, pc, verdict, tArr>>

\* §5.5's one predicate, at a verifier whose clock reads `now`.
ValidAt(now) == start < end /\ start <= now + S /\ now < end + S

Init ==
  /\ cS \in 0..MaxT /\ cT \in 0..MaxT            \* any skew between the two
  /\ start \in 0..MaxT /\ end \in 0..MaxT
  /\ bytesOK \in BOOLEAN
  /\ pc = "held" /\ verdict = "none" /\ tArr = 0

\* The sender decides whether to send. It keeps the byte-fixed checks; the text forbids it to
\* refuse on its own clock.
SenderDecides ==
  /\ pc = "held"
  /\ IF bytesOK /\ (SenderReadsClock => ValidAt(cS))
       THEN pc' = "inflight" /\ verdict' = "none"
       ELSE pc' = "done"     /\ verdict' = "refused-by-sender"
  /\ UNCHANGED <<cS, cT, start, end, bytesOK, tArr>>

\* On arrival the target judges, on its own clock.
TargetDecides ==
  /\ pc = "inflight"
  /\ pc' = "done"
  /\ verdict' = IF bytesOK /\ ValidAt(cT) THEN "accepted" ELSE "refused-by-target"
  /\ tArr' = cT
  /\ UNCHANGED <<cS, cT, start, end, bytesOK>>

TickS == cS < MaxT /\ cS' = cS + 1 /\ UNCHANGED <<cT, start, end, bytesOK, pc, verdict, tArr>>
TickT == cT < MaxT /\ cT' = cT + 1 /\ UNCHANGED <<cS, start, end, bytesOK, pc, verdict, tArr>>

Next == SenderDecides \/ TargetDecides \/ TickS \/ TickT

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ cS \in 0..MaxT /\ cT \in 0..MaxT /\ start \in 0..MaxT /\ end \in 0..MaxT
  /\ bytesOK \in BOOLEAN /\ pc \in {"held", "inflight", "done"}
  /\ verdict \in {"none", "refused-by-sender", "accepted", "refused-by-target"}
  /\ tArr \in 0..MaxT

\* The sender refuses only on what the credential's bytes fix.
SenderRefusesOnlyOnBytes == verdict = "refused-by-sender" => ~bytesOK

\* Availability across the seam: the sender never withholds what the target would accept right
\* now, on its own clock.
NoWithheldAuthority == verdict = "refused-by-sender" => ~(bytesOK /\ ValidAt(cT))

\* Safety: the target accepts only what is valid on ITS clock at arrival, whatever the sender
\* read. (Read at tArr: the target's clock keeps running after it decides. Reading cT here
\* reported a violation that was the model's, measured 2026-11-27.)
TargetJudgesOnItsClock == verdict = "accepted" => (bytesOK /\ ValidAt(tArr))

\* Non-vacuity: a credential the sender's clock calls invalid is accepted by the target.
WitnessSkewAccepted == ~(verdict = "accepted" /\ ~ValidAt(cS))
====
