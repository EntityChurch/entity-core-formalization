---- MODULE OnceApalache ----
\* Apalache (SMT) second engine on tla/Once.tla -- §4.2b item 5's quiet-period branch, P-12.
\*
\* MODELING-PIN-OVERRIDE: v0.8.3.39
\*
\* WHY THIS EXISTS. tla/Once.tla is TLC at one triple of numbers (L = 2, S = 2, E = 8) and at
\* most three restarts. Proposal post-0.8.3.39 -B (entity-core-protocol, docs/proposals/active/
\* PROPOSAL-POST-0.8.3.39-B-ONE-LIVE-HANDSHAKE-TOKEN-IS-KEYED-ON-THE-RECORD-AND-ONCE-SURVIVES-A-
\* CLOCK-THAT-STEPS-BACK.md, DRAFT 1 of 2026-11-27) asks for a CONSTANT -- "plus 2S", or a third S --
\* and a constant is a statement about every L, every S and every number of restarts. TLC cannot
\* make that statement; an inductive invariant over symbolic constants can.
\*
\* WHAT IT PROVES (ConstInitOK). With the wall clock within Dmax of true time on both sides of
\* every restart ("absolute"), a quiet period Q >= L + S + 2 * Dmax, measured on `up`, means a
\* record lost at ANY restart is never re-admitted -- for every L, S, Dmax, E >= 0 and every
\* number of restarts. With Dmax = S that is L + 3S.
\*
\* WHAT IT REFUTES (bounded, APALACHE_FINDING). B2 as worded -- L + 2S, each restart back at most
\* S ("relative") -- at two restarts; and L + 2S under the absolute reading at one.
\*
\* THE STRENGTHENING, which is the whole argument:
\*   GhostBound   a record that stands, or was lost, was admitted at a wall reading >= E - L, and
\*                that reading was at most Dmax ahead of true time: E <= tru + Dmax + L forever.
\*   LostCovered  a lost record's quiet period ends at a wall reading >= E + S. Within a run
\*                wall - up is constant, so that is: wall - up + quietUntil >= E + S.
\*   At a restart, wall' >= tru - Dmax and quietUntil' = Q, so LostCovered' follows from
\*   GhostBound exactly when Q >= L + S + 2 * Dmax. That inequality is the constant.
\*
\* D11 -- NOT IN THIS MODULE, beyond what tla/Once.tla already omits. The first branch of item 5
\* (records survive): Once.tla's OncePersistReset covers it. In-run clock steps (P-11 and "Not
\* provided", not P-12): Once.tla's OnceStepWithinRun. Time advances by any k >= 1 per Tick
\* rather than by 1; this includes TLC's unit step, so it is a generalisation, not an abstraction.
\* `up` runs at the rate of true time: a monotonic clock that drifts is not modeled here, and L is
\* one constant. tla/OnceCeilingApalache.tla lifts both.
EXTENDS Integers

CONSTANTS
  \* @type: Int;
  L,
  \* @type: Int;
  S,
  \* @type: Int;
  Dmax,
  \* @type: Int;
  E,
  \* @type: Int;
  Q,
  \* @type: Bool;
  Absolute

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
  execs,
  \* @type: Bool;
  ghost,
  \* @type: Bool;
  widened

vars == << wall, up, tru, rec, quietUntil, execs, ghost, widened >>

Expired == wall >= E + S

\* What bounds A6 at a point where the clock may be set: within Dmax of true time ("absolute"),
\* or anything not below zero ("relative", where the bound is on the step and is in Restart).
ClockOK(w, t) ==
  /\ w >= 0
  /\ Absolute => (w <= t + Dmax /\ w + Dmax >= t)

Init ==
  /\ \E t \in Int : t >= 0 /\ tru = t
  /\ \E w \in Int : ClockOK(w, tru) /\ wall = w
  /\ up = 0
  /\ rec = FALSE
  /\ quietUntil = 0
  /\ execs = 0
  /\ ghost = FALSE
  /\ widened = FALSE

Present ==
  /\ ~Expired
  /\ E - wall <= L
  /\ up >= quietUntil
  /\ ~rec
  /\ rec' = TRUE
  /\ execs' = execs + 1
  /\ ghost' = TRUE
  /\ widened' = (widened \/ ghost)
  /\ UNCHANGED << wall, up, tru, quietUntil >>

Drop ==
  /\ rec
  /\ wall >= E + S
  /\ rec' = FALSE
  /\ ghost' = FALSE
  /\ UNCHANGED << wall, up, tru, quietUntil, execs, widened >>

Tick ==
  /\ \E k \in Int :
       /\ k >= 1
       /\ wall' = wall + k
       /\ up' = up + k
       /\ tru' = tru + k
  /\ UNCHANGED << rec, quietUntil, execs, ghost, widened >>

\* Crash and start, quiet-period branch: every record is lost and the period runs on `up`.
Restart ==
  /\ up' = 0
  /\ rec' = FALSE
  /\ quietUntil' = Q
  /\ \/ /\ Absolute
        /\ \E w \in Int : ClockOK(w, tru) /\ wall' = w
     \/ /\ ~Absolute
        /\ \E d \in Int : d >= 0 /\ d <= Dmax /\ d <= wall /\ wall' = wall - d
  /\ UNCHANGED << tru, execs, ghost, widened >>

Next == Present \/ Drop \/ Tick \/ Restart

\* ----- the property -----
NoWideningOnLoss == ~widened

\* ----- the strengthening -----
TypeOK ==
  /\ wall \in Int /\ up \in Int /\ tru \in Int /\ quietUntil \in Int /\ execs \in Int
  /\ rec \in BOOLEAN /\ ghost \in BOOLEAN /\ widened \in BOOLEAN
  /\ up >= 0 /\ quietUntil >= 0 /\ execs >= 0 /\ tru >= 0
ClockBound == ClockOK(wall, tru)
RecGhost == rec => ghost
GhostBound == ghost => E <= tru + Dmax + L
LostCovered == (ghost /\ ~rec) => wall - up + quietUntil >= E + S

IndInit ==
  /\ TypeOK /\ ClockBound /\ RecGhost /\ GhostBound /\ LostCovered /\ NoWideningOnLoss

\* ----- constant inits -----
\* SYMBOLIC: every non-negative L, S, Dmax and E, and every Q at or above the bound.
Consts == L \in Int /\ S \in Int /\ Dmax \in Int /\ E \in Int /\ Q \in Int

ConstInitOK ==
  /\ Consts
  /\ L >= 0 /\ S >= 0 /\ Dmax >= 0 /\ E >= 0
  /\ Q >= L + S + 2 * Dmax
  /\ Absolute = TRUE

\* The remedy at Dmax = S, stated as the proposal would write it: L + 3S. Corroborates that the
\* symbolic row above covers the instance arch asked about.
ConstInitThreeS ==
  /\ Consts
  /\ L >= 0 /\ S >= 0 /\ E >= 0
  /\ Dmax = S /\ Q = L + 3 * S
  /\ Absolute = TRUE

\* NEG CONTROL: one tick short of the bound. Must be violated, or the strengthening is not
\* what carries the proof.
ConstInitBugShort ==
  /\ Consts
  /\ L >= 0 /\ S >= 0 /\ Dmax >= 1 /\ E >= 0
  /\ Q = L + S + 2 * Dmax - 1
  /\ Absolute = TRUE

\* FINDING: B2 as worded -- L + 2S, each restart back by at most S. Violated at two restarts.
ConstInitB2Relative ==
  /\ Consts
  /\ L >= 0 /\ S >= 1 /\ E >= 0
  /\ Dmax = S /\ Q = L + 2 * S
  /\ Absolute = FALSE

\* FINDING: L + 2S under the absolute reading of S, at one restart.
ConstInitB2Absolute ==
  /\ Consts
  /\ L >= 0 /\ S >= 1 /\ E >= 0
  /\ Dmax = S /\ Q = L + 2 * S
  /\ Absolute = TRUE
====
