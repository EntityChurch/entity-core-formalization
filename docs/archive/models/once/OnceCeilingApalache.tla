---- MODULE OnceCeilingApalache ----
\* Apalache (SMT), §4.2b item 5's quiet-period branch, P-12: the two terms DRAFT 2 of proposal
\* post-0.8.3.39 -B asked the model's authors to check, and tla/OnceApalache.tla holds fixed.
\*
\* MODELING-PIN-OVERRIDE: v0.8.3.39
\*
\* WHY THIS EXISTS. tla/OnceApalache.tla proves L + 3S under two assumptions, both stated in its
\* D11: L is ONE constant for the whole history, and `up` runs at the rate of true time. DRAFT 2
\* (entity-core-protocol, docs/proposals/active/PROPOSAL-POST-0.8.3.39-B-ONE-LIVE-HANDSHAKE-TOKEN-
\* IS-KEYED-ON-THE-RECORD-AND-ONCE-SURVIVES-A-CLOCK-THAT-STEPS-BACK.md, 2026-11-27) words both:
\*   - "the largest `once_max_ms` it has declared before the restart" (its §2 item 3), and
\*   - "measured on a clock that does not step", with drift left open (its §2 item 4, §7 item 1).
\* This module lifts both assumptions.
\*
\* WHAT IS LIFTED.
\*   lcur   the `once_max_ms` the current run declared. Every restart declares a new one, ANY
\*          non-negative value: a peer may raise or lower it across a restart.
\*   lmax   the largest value ever declared. The configuration a peer holds without the records.
\*   up     the clock that does not step. Per Tick of k true units it advances by u, with
\*          0 <= u and DEN * u <= (DEN + Fast) * k: ANY amount slow, at most Fast/DEN fast.
\*
\* THE QUIET PERIOD a restart sets, on `up`, is at least
\*   ((DEN + Comp) / DEN) * (Lref + S + 2 * Dmax) + A
\* where Lref is lmax (UseMax) or the crashed run's lcur (~UseMax), Comp is the rate the peer
\* compensates for, and A is a fixed allowance. DRAFT 2's text is Comp = 0, A = 0, UseMax, Dmax = S.
\*
\* WHAT IT PROVES, inductive, every non-negative S, Dmax, E, A, every declared sequence and every
\* number of restarts:
\*   ConstInitOK        UseMax and Comp >= Fast, at Fast = 1 per DEN (10%). Rate times period works.
\*   ConstInitSlow      DRAFT 2 exactly (Comp = 0, A = 0, Dmax = S) with Fast = 0: a clock that runs
\*                      slow by ANY amount is safe, and the ceiling may move at every restart.
\* WHAT IT REFUTES (bounded):
\*   ConstInitFast      DRAFT 2 exactly, Fast = 1 per DEN: a fast clock ends the period early.
\*   ConstInitFixed     Fast = 1 per DEN and a fixed allowance A = 1000 with no rate term. An
\*                      instance: the closed form is A >= (Fast/DEN)(L + S + 2 Dmax), which no
\*                      constant meets for every L. The term is a rate times the period.
\*   ConstInitLastRun   ~UseMax: a period set from the crashed run's own declaration re-admits a
\*                      record from the run before it, once the ceiling was lowered across a restart.
\*   ConstInitBugShort  NEG CONTROL: ConstInitOK two units of `up` short. Must be violated.
\*
\* THE STRENGTHENING:
\*   GhostBound   a record that stands, or was lost, has E <= tru + Dmax + lmax (it was admitted
\*                under some lcur <= lmax at a wall reading at most Dmax ahead of true time).
\*   LostCovered  a lost record's remaining quiet period, converted to true time at the fastest
\*                rate, reaches a true time at which every in-band wall reading is >= E + S:
\*                (DEN + Fast) * (tru - Dmax - E - S) + DEN * Remaining >= 0.
\*   At a restart this follows from GhostBound exactly when Comp >= Fast; a Tick preserves it
\*   exactly when DEN * u <= (DEN + Fast) * k.
\*
\* `tru` IS NEVER READ BY THE PEER. It is a ghost timeline, and the model needs one thing of it:
\* that the SAME timeline bounds the wall clock at admission and after every restart. Nothing
\* else about true time enters the proof.
\*
\* D11 -- NOT IN THIS MODULE. The relative reading of S (tla/OnceApalache.tla refutes it); the
\* first branch of item 5 (tla/Once.tla, OncePersistReset); in-run steps of the wall clock (P-11;
\* tla/Once.tla, OnceStepWithinRun). The wall clock advances at the rate of true time within a
\* run: its error is bounded by Dmax at the points where it may be set, as in OnceApalache.
\* Drift of the wall clock inside a run is therefore not modeled; drift of `up` is.
EXTENDS Integers

\* The drift denominator. A literal, so that every product below is linear for the solver.
DEN == 10

CONSTANTS
  \* @type: Int;
  S,
  \* @type: Int;
  Dmax,
  \* @type: Int;
  E,
  \* @type: Int;
  A,
  \* @type: Int;
  Fast,
  \* @type: Int;
  Comp,
  \* @type: Bool;
  UseMax

VARIABLES
  \* @type: Int;
  wall,
  \* @type: Int;
  up,
  \* @type: Int;
  tru,
  \* @type: Bool;
  rec,
  \* @type: Int;
  quietUntil,
  \* @type: Int;
  lcur,
  \* @type: Int;
  lmax,
  \* @type: Bool;
  ghost,
  \* @type: Bool;
  widened

vars == << wall, up, tru, rec, quietUntil, lcur, lmax, ghost, widened >>

Expired == wall >= E + S

ClockOK(w, t) == w >= 0 /\ w <= t + Dmax /\ w + Dmax >= t

\* Fast and Comp range over {0, 1} so that Fast * k and Comp * x stay linear: each is a case split.
Scaled(r, x) == IF r = 0 THEN DEN * x ELSE (DEN + 1) * x

Init ==
  /\ \E t \in Int : t >= 0 /\ tru = t
  /\ \E w \in Int : ClockOK(w, tru) /\ wall = w
  /\ \E l \in Int : l >= 0 /\ lcur = l /\ lmax = l
  /\ up = 0
  /\ rec = FALSE
  /\ quietUntil = 0
  /\ ghost = FALSE
  /\ widened = FALSE

Present ==
  /\ ~Expired
  /\ E - wall <= lcur
  /\ up >= quietUntil
  /\ ~rec
  /\ rec' = TRUE
  /\ ghost' = TRUE
  /\ widened' = (widened \/ ghost)
  /\ UNCHANGED << wall, up, tru, quietUntil, lcur, lmax >>

Drop ==
  /\ rec
  /\ wall >= E + S
  /\ rec' = FALSE
  /\ ghost' = FALSE
  /\ UNCHANGED << wall, up, tru, quietUntil, lcur, lmax, widened >>

Tick ==
  /\ \E k \in Int : \E u \in Int :
       /\ k >= 1
       /\ u >= 0
       /\ DEN * u <= Scaled(Fast, k)
       /\ wall' = wall + k
       /\ up' = up + u
       /\ tru' = tru + k
  /\ UNCHANGED << rec, quietUntil, lcur, lmax, ghost, widened >>

\* Crash and start, quiet-period branch. The period is chosen from the declarations BEFORE the
\* restart; the new run then declares its own ceiling.
Restart ==
  /\ LET lref == IF UseMax THEN lmax ELSE lcur IN
       \E q \in Int :
         /\ DEN * q >= Scaled(Comp, lref + S + 2 * Dmax) + DEN * A
         /\ quietUntil' = q
  /\ up' = 0
  /\ rec' = FALSE
  /\ \E w \in Int : ClockOK(w, tru) /\ wall' = w
  /\ \E l \in Int : l >= 0 /\ lcur' = l /\ lmax' = IF l > lmax THEN l ELSE lmax
  /\ UNCHANGED << tru, ghost, widened >>

Next == Present \/ Drop \/ Tick \/ Restart

\* ----- the property -----
NoWideningOnLoss == ~widened

\* ----- the strengthening -----
TypeOK ==
  /\ wall \in Int /\ up \in Int /\ tru \in Int /\ quietUntil \in Int
  /\ lcur \in Int /\ lmax \in Int
  /\ rec \in BOOLEAN /\ ghost \in BOOLEAN /\ widened \in BOOLEAN
  /\ up >= 0 /\ quietUntil >= 0 /\ tru >= 0 /\ lcur >= 0 /\ lcur <= lmax
ClockBound == ClockOK(wall, tru)
RecGhost == rec => ghost
GhostBound == ghost => E <= tru + Dmax + lmax
Remaining == IF quietUntil > up THEN quietUntil - up ELSE 0
LostCovered == (ghost /\ ~rec) => Scaled(Fast, tru - Dmax - E - S) + DEN * Remaining >= 0

IndInit ==
  /\ TypeOK /\ ClockBound /\ RecGhost /\ GhostBound /\ LostCovered /\ NoWideningOnLoss

\* ----- constant inits -----
Consts ==
  /\ S \in Int /\ Dmax \in Int /\ E \in Int /\ A \in Int /\ Fast \in Int /\ Comp \in Int
  /\ S >= 0 /\ Dmax >= 0 /\ E >= 0 /\ A >= 0

\* GREEN: a clock up to 10% fast, compensated at that rate, the period from the largest ceiling.
ConstInitOK ==
  /\ Consts
  /\ Fast = 1 /\ Comp = 1
  /\ UseMax = TRUE

\* GREEN: DRAFT 2's words exactly, against a clock that may run slow by any amount.
ConstInitSlow ==
  /\ Consts
  /\ Dmax = S /\ A = 0
  /\ Fast = 0 /\ Comp = 0
  /\ UseMax = TRUE

\* FINDING: DRAFT 2's words exactly, against a clock up to 10% fast.
ConstInitFast ==
  /\ Consts
  /\ Dmax = S /\ A = 0
  /\ Fast = 1 /\ Comp = 0
  /\ UseMax = TRUE

\* FINDING: a fixed allowance in place of a rate term, here A = 1000 (one second, in ms). A
\* bounded run shows an INSTANCE; the general claim is the closed form the strengthening gives,
\* A >= (Fast / DEN) * (L + S + 2 * Dmax), which no constant meets for every L.
ConstInitFixed ==
  /\ Consts
  /\ A = 1000
  /\ Fast = 1 /\ Comp = 0
  /\ UseMax = TRUE

\* FINDING: the period from the crashed run's own declaration, no drift at all.
ConstInitLastRun ==
  /\ Consts
  /\ Dmax = S /\ A = 0
  /\ Fast = 0 /\ Comp = 0
  /\ UseMax = FALSE

\* NEG CONTROL: ConstInitOK's period two units of `up` short, as an allowance of -2. Measured
\* 2026-11-28: at -1 the CLOSURE fails but no trace through length 6 re-admits a record. Both
\* clocks tick in whole units, and one unit of `up` at 10% fast is 10/11 of a true unit, so a
\* one-unit shortfall cannot surface. -2 is the smallest shortfall that does. The bound is
\* exact to that grain, not tighter.
ConstInitBugShort ==
  /\ S \in Int /\ Dmax \in Int /\ E \in Int /\ A \in Int /\ Fast \in Int /\ Comp \in Int
  /\ S >= 0 /\ Dmax >= 0 /\ E >= 0
  /\ A = -2
  /\ Fast = 1 /\ Comp = 1
  /\ UseMax = TRUE
====
