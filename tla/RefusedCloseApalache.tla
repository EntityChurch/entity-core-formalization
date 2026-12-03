---- MODULE RefusedCloseApalache ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* Apalache (SMT) second engine on tla/RefusedClose.tla -- a refused `authenticate`'s close: its
\* `CLOSE` before its drain, what ends the drain, and the deadline the pin requires of it. The TLC
\* twin's header quotes §4.2, §4.0 Close and §4.10(f) verbatim at the pin (spec-data/v0.8.4: 0.8.4
\* as released, into which PROPOSAL-POST-0.8.3.42-A folded as DRAFT 9) and at v0.8.4-prefold, and
\* says what every constant means; its transitions are carried over unchanged, every rewrite
\* commented at its site. The sentence this module exists for, verbatim from the pin's §4.2:
\*   "the responder MUST end the refused session within a finite time it declares, the refusal's
\*    write and the `CLOSE`'s included; its value, and where it is counted from, no later than
\*    the responder's decision on the `authenticate`, are the responder's (§4.10)."
\*
\* WHAT IT ADDS. TLC checks the twin at N = 2 (or 0) pipelined requests and a deadline of D = 3
\* ticks. The deadline's value is the responder's to declare, so a result at one D is the wrong
\* shape of evidence. Here N and D are SYMBOLIC integers (N >= 0, D >= 1), and under the pin's
\* choices (CLOSE first, the deadline from the decision, (f) stopped) RefusedSessionBounded and
\* HonestEndsClean are each proved INDUCTIVE (base, step, closure of IndInit) for ALL N and D,
\* both initiators. The twin's three witnesses and five controls are exhibited by bounded runs at
\* an instance the solver picks.
\*
\* D11 -- the twin's, unchanged. ADDED by this port: N >= 0 and D >= 1 as integers, no upper bound.
EXTENDS Integers

CONSTANTS
  \* @type: Str;
  Order,
  \* @type: Str;
  DeadlineFrom,
  \* @type: Bool;
  FRuns,
  \* @type: Int;
  N,
  \* @type: Int;
  D

VARIABLES
  \* @type: Int;
  rw,
  \* @type: Int;
  pend,
  \* @type: Bool;
  iclose,
  \* @type: Str;
  ini,
  \* @type: Bool;
  stopped,
  \* @type: Bool;
  blocked,
  \* @type: Bool;
  armed,
  \* @type: Int;
  dl,
  \* @type: Int;
  since,
  \* @type: Str;
  ended

vars == << rw, pend, iclose, ini, stopped, blocked, armed, dl, since, ended >>

Open == ended = "no"
DrainFrom == IF Order = "closeFirst" THEN 2 ELSE 1

CanWriteRefusal == Open /\ rw = 0 /\ ~blocked
CanWriteClose   == Open /\ rw = 1 /\ ~blocked /\ (Order = "closeFirst" \/ iclose)
CanDrain        == Open /\ pend > 0 /\ rw >= DrainFrom /\ ~stopped
CanIClose       == Open /\ ini = "honest" /\ ~iclose /\ pend = 0
                   /\ (rw = 2 \/ (N = 0 /\ rw >= 1))
CanEnd          == Open /\ rw = 2 /\ iclose

HonestStuck == ~(CanWriteRefusal \/ CanWriteClose \/ CanDrain \/ CanIClose \/ CanEnd)

Init ==
  /\ rw = 0 /\ pend = N /\ iclose = FALSE /\ stopped = FALSE
  /\ ini \in {"honest", "silent"}
  /\ blocked = FALSE
  /\ armed = (DeadlineFrom = "decision")
  /\ dl = 0 /\ since = 0 /\ ended = "no"

WriteRefusal ==
  /\ CanWriteRefusal
  /\ rw' = 1
  /\ armed' = (armed \/ DeadlineFrom = "afterRefusal")
  /\ UNCHANGED << pend, iclose, ini, stopped, blocked, dl, since, ended >>

WriteClose ==
  /\ CanWriteClose
  /\ rw' = 2
  /\ armed' = (armed \/ DeadlineFrom = "afterClose")
  /\ UNCHANGED << pend, iclose, ini, stopped, blocked, dl, since, ended >>

Drain ==
  /\ CanDrain
  /\ pend' = pend - 1
  /\ UNCHANGED << rw, iclose, ini, stopped, blocked, armed, dl, since, ended >>

IClose ==
  /\ CanIClose
  /\ iclose' = TRUE
  /\ UNCHANGED << rw, pend, ini, stopped, blocked, armed, dl, since, ended >>

EndClean ==
  /\ CanEnd
  /\ ended' = "clean"
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, blocked, armed, dl, since >>

IStop ==
  /\ Open /\ ini = "silent" /\ ~stopped
  /\ stopped' = TRUE
  /\ UNCHANGED << rw, pend, iclose, ini, blocked, armed, dl, since, ended >>

Block ==
  /\ Open /\ ini = "silent" /\ ~blocked
  /\ blocked' = TRUE
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, armed, dl, since, ended >>

Tick ==
  /\ Open /\ since <= D /\ ~(armed /\ dl = D)
  /\ (ini = "silent" \/ HonestStuck)
  /\ since' = since + 1
  /\ dl' = IF armed THEN dl + 1 ELSE dl
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, blocked, armed, ended >>

Expire ==
  /\ Open /\ armed /\ dl = D
  /\ ended' = "deadline"
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, blocked, armed, dl, since >>

FExpire ==
  /\ Open /\ FRuns
  /\ ended' = "f"
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, blocked, armed, dl, since >>

Next == WriteRefusal \/ WriteClose \/ Drain \/ IClose \/ EndClean \/ IStop \/ Block \/ Tick
        \/ Expire \/ FExpire

\* REWRITE: the twin's ranges over symbolic bounds, as the inequalities they mean.
TypeOK ==
  /\ rw \in Int /\ 0 <= rw /\ rw <= 2
  /\ pend \in Int /\ 0 <= pend /\ pend <= N
  /\ iclose \in BOOLEAN /\ ini \in {"honest", "silent"}
  /\ stopped \in BOOLEAN /\ blocked \in BOOLEAN /\ armed \in BOOLEAN
  /\ dl \in Int /\ 0 <= dl /\ dl <= D
  /\ since \in Int /\ 0 <= since /\ since <= D + 1
  /\ ended \in {"no", "clean", "deadline", "f"}

\* ---------------- the properties (the twin's, by name and body) ----------------
RefusedSessionBounded == Open => since <= D
HonestEndsClean == (ini = "honest" /\ ~Open) => ended = "clean"

\* ---------------- non-vacuity (the twin's, by name and body) ----------------
WitnessNeverClean == ended /= "clean"
WitnessNeverExpires == ended /= "deadline"
WitnessBlockedNeverEnded == ~(blocked /\ rw = 0 /\ ended = "deadline")

\* ---------------- the inductive strengthening (NEW; the twin needs none) ----------------
\* Armed at the decision, the deadline's clock IS the decision's clock, so it reaches D no later
\* than `since` does, and Tick cannot pass it. An honest initiator is never stuck under CLOSE
\* first: at every rw one of the five steps is enabled (rw = 0 the refusal; 1 the CLOSE; 2 a
\* pending request, the initiator's CLOSE, or the end), so time never passes for it, the deadline
\* never reaches it, and (f) is stopped.
ClockIsDecisions == armed /\ dl = since /\ since <= D
HonestNeverWaits ==
  ini = "honest" => (~blocked /\ ~stopped /\ since = 0 /\ ended \in {"no", "clean"})

IndInit ==
  /\ TypeOK /\ ClockIsDecisions /\ HonestNeverWaits
  /\ RefusedSessionBounded /\ HonestEndsClean

\* ---------------- constant inits ----------------
Sizes == N \in Int /\ D \in Int /\ N >= 0 /\ D >= 1

\* GREEN (RefusedClose.cfg and RefusedCloseNoPipe.cfg, generalised): the pin, every N and D.
ConstInitPin ==
  Sizes /\ Order = "closeFirst" /\ DeadlineFrom = "decision" /\ FRuns = FALSE

\* CONTROL (RefusedCloseDrainFirstBug, generalised): drain, then CLOSE, something pipelined.
ConstInitBugDrainFirst ==
  Sizes /\ N >= 1 /\ Order = "drainFirst" /\ DeadlineFrom = "decision" /\ FRuns = FALSE

\* CONTROL (RefusedCloseFromRefusalBug, generalised): the deadline after the refusal's write.
ConstInitBugFromRefusal ==
  Sizes /\ Order = "closeFirst" /\ DeadlineFrom = "afterRefusal" /\ FRuns = FALSE

\* CONTROL (RefusedCloseFromCloseBug, generalised): the deadline after the CLOSE's write.
ConstInitBugFromClose ==
  Sizes /\ Order = "closeFirst" /\ DeadlineFrom = "afterClose" /\ FRuns = FALSE

\* CONTROL (RefusedCloseNoDeadlineBug, generalised): no deadline.
ConstInitBugNoDeadline ==
  Sizes /\ Order = "closeFirst" /\ DeadlineFrom = "none" /\ FRuns = FALSE

\* CONTROL (RefusedCloseFRunsBug, generalised): (f) still running into the drain.
ConstInitBugFRuns ==
  Sizes /\ Order = "closeFirst" /\ DeadlineFrom = "decision" /\ FRuns = TRUE
====
