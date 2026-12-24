---- MODULE TwoClocksApalache ----
\* Apalache (SMT) second engine on tla/TwoClocks.tla -- §1.4 / §6.8 (0.8.3.39): a sender never
\* refuses a target-minted credential on its own clock; the target judges on arrival.
\*
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\*
\* WHAT IT ADDS. TLC checks TwoClocks with both clocks and the credential's interval in 0..4.
\* The rule is stated with NO skew bound and no clock range, so the statement worth having is
\* for every integer clock, every interval and every S >= 0. Here all of those are symbolic, and
\* the properties are proved INDUCTIVE (base, step, closure of the strengthening).
\*
\* Transcription and D11: tla/TwoClocks.tla's, unchanged. Time advances by any k >= 1 per tick
\* rather than by 1 -- a generalisation that includes TLC's unit step.
EXTENDS Integers

CONSTANTS
  \* @type: Int;
  S,
  \* @type: Bool;
  SenderReadsClock

VARIABLES
  \* @type: Int;
  cS,
  \* @type: Int;
  cT,
  \* @type: Int;
  start,
  \* @type: Int;
  end,
  \* @type: Bool;
  bytesOK,
  \* @type: Str;
  pc,
  \* @type: Str;
  verdict,
  \* @type: Int;
  tArr

vars == << cS, cT, start, end, bytesOK, pc, verdict, tArr >>

ValidAt(now) == start < end /\ start <= now + S /\ now < end + S

Init ==
  /\ \E a \in Int : cS = a
  /\ \E b \in Int : cT = b
  /\ \E c \in Int : start = c
  /\ \E d \in Int : end = d
  /\ \E e \in BOOLEAN : bytesOK = e
  /\ pc = "held" /\ verdict = "none" /\ tArr = 0

SenderDecides ==
  /\ pc = "held"
  /\ \/ /\ bytesOK /\ (SenderReadsClock => ValidAt(cS))
        /\ pc' = "inflight" /\ verdict' = "none"
     \/ /\ ~(bytesOK /\ (SenderReadsClock => ValidAt(cS)))
        /\ pc' = "done" /\ verdict' = "refused-by-sender"
  /\ UNCHANGED << cS, cT, start, end, bytesOK, tArr >>

TargetDecides ==
  /\ pc = "inflight"
  /\ pc' = "done"
  /\ \/ /\ bytesOK /\ ValidAt(cT) /\ verdict' = "accepted"
     \/ /\ ~(bytesOK /\ ValidAt(cT)) /\ verdict' = "refused-by-target"
  /\ tArr' = cT
  /\ UNCHANGED << cS, cT, start, end, bytesOK >>

TickS == \E k \in Int : k >= 1 /\ cS' = cS + k /\ UNCHANGED << cT, start, end, bytesOK, pc, verdict, tArr >>
TickT == \E k \in Int : k >= 1 /\ cT' = cT + k /\ UNCHANGED << cS, start, end, bytesOK, pc, verdict, tArr >>

Next == SenderDecides \/ TargetDecides \/ TickS \/ TickT

SenderRefusesOnlyOnBytes == verdict = "refused-by-sender" => ~bytesOK
NoWithheldAuthority      == verdict = "refused-by-sender" => ~(bytesOK /\ ValidAt(cT))
TargetJudgesOnItsClock   == verdict = "accepted" => (bytesOK /\ ValidAt(tArr))

\* The strengthening: which verdicts each pc admits.
PcVerdict ==
  /\ pc \in {"held", "inflight", "done"}
  /\ verdict \in {"none", "refused-by-sender", "accepted", "refused-by-target"}
  /\ (pc # "done" => verdict = "none")
  /\ (pc = "done" => verdict # "none")
TypeOK ==
  /\ cS \in Int /\ cT \in Int /\ start \in Int /\ end \in Int /\ tArr \in Int
  /\ bytesOK \in BOOLEAN /\ PcVerdict

Inv == SenderRefusesOnlyOnBytes /\ NoWithheldAuthority /\ TargetJudgesOnItsClock
IndInit == TypeOK /\ Inv
\* The control's own strengthening: under SenderReadsClock the other two properties are FALSE, so
\* the safety half must be proved from states that assume only it. (Proved from IndInit it was
\* checked only from states the buggy sender cannot fully reach -- caught 2026-11-27.)
IndInitSafe == TypeOK /\ TargetJudgesOnItsClock

\* ----- constant inits -----
ConstInitOK == S \in Int /\ S >= 0 /\ SenderReadsClock = FALSE

\* NEG CONTROL: the sender judges validity on its own clock. Must be violated.
ConstInitBugSenderClock == S \in Int /\ S >= 0 /\ SenderReadsClock = TRUE

\* The same sender is still SAFE: the target judges on its own clock.
ConstInitSenderClockSafe == S \in Int /\ S >= 0 /\ SenderReadsClock = TRUE
====
