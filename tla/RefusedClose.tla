---- MODULE RefusedClose ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* A refused `authenticate`'s close: the order of its `CLOSE` and drain, what ends the drain, and
\* the deadline the pin requires of it. One responder that has just refused an `authenticate`, one
\* initiator, every interleaving of their steps and of time. Transcribed from
\* spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (0.8.4 as released, into which
\* PROPOSAL-POST-0.8.3.42-A folded as DRAFT 9), not from any summary of it:
\*
\*   §4.2   "The `authenticate` the responder refuses — for any §4.7 or §4.11 cause — is answered
\*           with §4.7's coded refusal, and the responder then closes as §4.0 closes a session: it
\*           sends `CLOSE`, then drains, discarding each transport message as it reads it and
\*           assembling no frame. The drain holds nothing, so §4.10(g) does not end it, and
\*           §4.10(f) does not end it; it ends at the initiator's `CLOSE`, at the transport's end,
\*           at a message §4.0 ends a session on, at the drain deadline (§4.0), or when §4.10(e)
\*           drops the session, and at nothing else. Here the drain deadline is required: the
\*           responder MUST end the refused session within a finite time it declares, the
\*           refusal's write and the `CLOSE`'s included; its value, and where it is counted from,
\*           no later than the responder's decision on the `authenticate`, are the responder's
\*           (§4.10)."
\*   §4.0   Close (2): "When it holds no admitted, unanswered request, it sends `CLOSE`, which
\*           closes its direction only". (3): "Over a secure binding it was sent by the other end
\*           (C-2), so each of the receiver's requests outstanding on that session was **not
\*           admitted**." and, over one that is not secure, "requests outstanding at it have an
\*           **unknown** outcome". (4): "The transport ends after a peer has sent and received
\*           `CLOSE`" and "A drain MAY be cut off after a declared deadline (RECOMMENDED 30 s);
\*           after a refused `authenticate` §4.2 requires one."
\*   §4.10  "(f) time from accept to the session's first `authenticate` (§4.2; RECOMMENDED 10 s)"
\*   §4.6   the initiator "MAY pipeline EXECUTEs behind it".
\* v0.8.4-prefold read, for each: §4.2 "A refused `authenticate` — one that fails a §4.11 cause
\* included — is answered with §4.7's coded refusal, then the responder drains and closes"; §4.0
\* (4) "A drain MAY be cut off after a declared deadline (RECOMMENDED 30 s)." and no more; §4.10(f)
\* "time from accept to a verified `authenticate` (RECOMMENDED 10 s)", which a refused
\* `authenticate` never meets, so (f) was what ended a refused session there.
\*
\* WHAT IS ASKED. (1) Is every refused session ended within the declared time, whatever the
\* initiator does: reads or not, writes or not, closes or not? (2) Does an honest initiator's
\* refused session end at its `CLOSE`, every byte it wrote taken, and not at a deadline or a timer
\* (-42-A row P4-b: "The drain is not ended early: every byte the initiator writes before its
\* `CLOSE` is taken, and the transport ends after that `CLOSE`, not reset, within the responder's
\* declared drain deadline")?
\*
\* THE INITIATOR (ini, chosen at Init). "honest" follows §4.0 Close (2): it reads what it is sent,
\* writes its N pipelined requests, and sends `CLOSE` once it holds no unanswered request -- after
\* the responder's `CLOSE` (which settles each pipelined request, not admitted or unknown, by (3)),
\* or, with nothing pipelined (N = 0), once the refusal has answered the `authenticate`. "silent"
\* may stop at any point (IStop) and then neither writes, reads nor closes; and it may stop reading
\* at any point, after which the responder's writes never complete (Block: its send buffer is
\* full). So a refusal can be written and its `CLOSE` not, or neither.
\*
\* TIME. `since` counts ticks from the decision; `dl` counts the drain deadline's ticks once it is
\* armed, and at dl = D it ends the session (Expire). Under a silent initiator time passes freely.
\* Under an honest one it passes only when nothing else can happen (HonestStuck): that is P4-b's
\* premise that the exchange fits "within the responder's declared drain deadline", stated as the
\* strongest form a model without durations can give it.
\*
\* CONSTANTS (the responder's choices):
\*   Order        "closeFirst": the pin, "it sends `CLOSE`, then drains". "drainFirst": the
\*                prefold "drains and closes" read as drain, then `CLOSE`. NEGATIVE CONTROL.
\*   DeadlineFrom where the drain deadline is armed. "decision": the latest the pin allows ("no
\*                later than the responder's decision"). "afterRefusal": after the refusal's write
\*                (rust's shape, -42-A §8). "afterClose": after the `CLOSE`'s write (py's shape).
\*                "none": no deadline (DRAFT 8, where §4.0's MAY was the only word). The last
\*                three are NEGATIVE CONTROLS.
\*   FRuns        FALSE: the pin, "§4.10(f) does not end it". TRUE: a (f) timer still running into
\*                the drain, as prefold's "to a verified `authenticate`" kept it. NEGATIVE CONTROL.
\*   N            requests the initiator pipelined behind the `authenticate`.
\*   D            the declared drain deadline, in ticks (D >= 1).
\*
\* D11 -- NOT IN THE MODEL. Why the `authenticate` was refused and its code (RefusalOrder); the
\* bytes, (g) and the holding bound (PreAuthBytes); every step before the decision. The drain's
\* other ends: a message §4.0 ends a session on (a malformed or unprotected message) and §4.10(e)
\* dropping the session are each a bound the responder already has and only end a session sooner,
\* so neither can falsify RefusedSessionBounded and neither is open to an honest initiator. A
\* deadline armed before the decision is the same as one armed at it with a smaller D. A binding's
\* own close signals (TLS alerts, §4.0's "what a binding sends of its own as its transport ends")
\* carry no answer and are not modelled. Whether a transport closed with input unread destroys the
\* refusal already sent (-42-A §1) is not modelled; HonestEndsClean forbids every such end for an
\* honest initiator instead. Pipelined requests are counted, not typed: what is discarded is
\* ConnCodes' and RefusalOrder's (`behind`). An initiator that keeps writing without bound is
\* bounded here by N; the deadline, not the drain, is what ends it, as for a silent one.
EXTENDS Naturals

CONSTANTS Order, DeadlineFrom, FRuns, N, D

VARIABLES
  rw,       \* the responder's writes done: 0 none, 1 the refusal, 2 the refusal and `CLOSE`
  pend,     \* pipelined requests the initiator has not yet delivered
  iclose,   \* the initiator's `CLOSE` has arrived
  ini,      \* "honest" or "silent"
  stopped,  \* a silent initiator has stopped
  blocked,  \* the responder's writes cannot complete (the initiator does not read)
  armed,    \* the drain deadline is running
  dl,       \* its ticks
  since,    \* ticks since the decision
  ended     \* "no", or how the session ended: "clean", "deadline", "f"

vars == << rw, pend, iclose, ini, stopped, blocked, armed, dl, since, ended >>

Open == ended = "no"

\* The drain begins after the `CLOSE` under the pin, after the refusal under "drainFirst".
DrainFrom == IF Order = "closeFirst" THEN 2 ELSE 1

CanWriteRefusal == Open /\ rw = 0 /\ ~blocked
\* Under "drainFirst" the `CLOSE` waits for the drain to end at the initiator's `CLOSE`.
CanWriteClose   == Open /\ rw = 1 /\ ~blocked /\ (Order = "closeFirst" \/ iclose)
CanDrain        == Open /\ pend > 0 /\ rw >= DrainFrom /\ ~stopped
\* §4.0 Close (2), for an honest initiator: no unanswered request left.
CanIClose       == Open /\ ini = "honest" /\ ~iclose /\ pend = 0
                   /\ (rw = 2 \/ (N = 0 /\ rw >= 1))
\* §4.0 Close (4): "The transport ends after a peer has sent and received `CLOSE`".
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

\* The drain takes one pipelined request, discarded unanswered.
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

\* A silent initiator stops reading; the responder's next write never completes.
Block ==
  /\ Open /\ ini = "silent" /\ ~blocked
  /\ blocked' = TRUE
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, armed, dl, since, ended >>

\* Time passes. At dl = D it cannot pass until the deadline has ended the session.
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

\* NEGATIVE CONTROL only: a (f) timer that the refused `authenticate` did not stop.
FExpire ==
  /\ Open /\ FRuns
  /\ ended' = "f"
  /\ UNCHANGED << rw, pend, iclose, ini, stopped, blocked, armed, dl, since >>

Next == WriteRefusal \/ WriteClose \/ Drain \/ IClose \/ EndClean \/ IStop \/ Block \/ Tick
        \/ Expire \/ FExpire

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ rw \in 0..2 /\ pend \in 0..N /\ iclose \in BOOLEAN /\ ini \in {"honest", "silent"}
  /\ stopped \in BOOLEAN /\ blocked \in BOOLEAN /\ armed \in BOOLEAN
  /\ dl \in 0..D /\ since \in 0..(D + 1) /\ ended \in {"no", "clean", "deadline", "f"}
  /\ Order \in {"closeFirst", "drainFirst"}
  /\ DeadlineFrom \in {"decision", "afterRefusal", "afterClose", "none"}
  /\ FRuns \in BOOLEAN /\ N \in Nat /\ D \in Nat \ {0}

\* §4.2: "the responder MUST end the refused session within a finite time it declares, the
\* refusal's write and the `CLOSE`'s included". Counted from the decision, whatever the initiator.
RefusedSessionBounded == Open => since <= D

\* -42-A P4-b: an honest initiator's refused session ends at its `CLOSE`, every request it wrote
\* taken -- not at the deadline and not at a timer.
HonestEndsClean == (ini = "honest" /\ ~Open) => ended = "clean"

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: a refused session ends clean; the deadline ends one; and it ends one
\* whose refusal was never written, which is the case DRAFT 9's "the refusal's write ... included"
\* exists for.
WitnessNeverClean == ended # "clean"
WitnessNeverExpires == ended # "deadline"
WitnessBlockedNeverEnded == ~(blocked /\ rw = 0 /\ ended = "deadline")
====
