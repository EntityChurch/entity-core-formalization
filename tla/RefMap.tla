---- MODULE RefMap ----
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ BEFORE THE 0.8.4 PIN MOVE THIS MODULE DID NOT TRANSCRIBE THE TRACK PIN (then `v0.8.2`). It maps Core onto tla/ConnCodes.tla and
\* tla/Store.tla, both statements about spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md, and moves
\* TOGETHER with tla/CoreMapFree.tla (subject `core-refinement`) and the `core` subject.
\* It was declared in `TRACKS.toml` under `[track.core.model_pins]` until the move, gated by `make trackcheck`.
\* ══════════════════════════════════════════════════════════════════════════════════════
\* T4 — THE REFINEMENT MAPPING from the composed `Core` model onto the component modules
\* it is said to compose. `docs/LEAN-SEAM.md` Class T row T4, which was the ledger's one
\* OPEN row until this module closed it — by REFUTING it:
\*
\*   Assumed:       "the composed verdict is the conjunction the component modules check
\*                   separately."
\*   Discharged by: nothing — `Core` and the per-subsystem modules are checked
\*                   independently, and no refinement proof links them.
\*
\* This module is the mapping alone: pure operators over Core's state values, no variables
\* and no properties. It exists as its own module because TWO different checks must use
\* EXACTLY the same mapping text, and a mapping transcribed twice is a mapping that can
\* disagree with itself:
\*
\*   1. `Core.tla` INSTANCEd the component modules through it, so a CARRIED component
\*      invariant's OWN definition — not a paraphrase — is asserted over Core's reachable
\*      states. At v0.8.2 that was CoreRefines.cfg (+ CoreRefinesGateBug.cfg), on Conn; at
\*      v0.8.3.39 nothing is carried, so nothing is asserted there (Core.tla §T4).
\*   2. `CoreMapFree.tla` applies it to EVERY type-correct valuation instead of the
\*      reachable ones, which is what separates a component invariant Core actually CARRIES
\*      from one the mapping MANUFACTURES. (CoreMapFree*.cfg)
\*
\* WHY (2) EXISTS, and it is the whole methodological point of this module. A refinement or
\* invariant-implication check that passes tells you nothing on its own: a mapping that sends
\* a component variable to a constant makes that component's invariant a TAUTOLOGY, and TLC
\* reports the same green for "Core enforces this" as for "the mapping asserts it". That is
\* the `StoreBounded` failure — a conjunct that could not fail, disclosed as vacuous in two
\* releases — reproduced one level up, in the very check meant to close the composition gap.
\* So every mapped invariant is classified by a RUN:
\*
\*   CARRIED      — some type-correct valuation VIOLATES it, so the mapping does not force
\*                  it and Core's own reachability is what makes it true. Real content.
\*   MANUFACTURED — it holds in every type-correct valuation, so it is a theorem about this
\*                  mapping and says nothing whatever about Core.
\*
\* The classification is the deliverable. See docs/PROPERTIES.md §C item 10 and
\* docs/LEAN-SEAM.md row T4.
EXTENDS Naturals, FiniteSets

\* ============================================================================
\* Core -> ConnCodes (subsystem A at v0.8.3.39: §4.11's pre-admission refusals)
\* ============================================================================
\* AT v0.8.2 THIS SECTION MAPPED Core ONTO tla/Conn.tla, whose connection mechanism the text
\* retired at 0.8.3.26. That half — Conn's DispatchedImpliesEstablished CARRIED, TokenBounded
\* and NoEstablishWithoutNonce MANUFACTURED — is archived with its rows in
\* docs/archive/models/t4-conn/: true of v0.8.2, retired with the mechanism, not retracted.
\*
\* WHAT REPLACES Conn, AND WHY IT IS ConnCodes. At v0.8.3.39 the connection subsystem's only
\* state-machine component is tla/ConnCodes.tla: one inbound frame per step, described by the
\* receiver's phase, the frame's kind, the causes it fails, whether it was consumed whole and
\* whether an admitted request is in flight; the responder answers per §4.11.
\*
\* Core refuses NO frame pre-admission. Its `link` process establishes in one step, its servers
\* wait for `conn = "established"` (ServeNeedsEstablished) and serve; §4.11's causes, codes and
\* closes have no counterpart in it at all. So every field below except `phase` is INVENTED,
\* and the invented values are the FAITHFUL ones — the frame Core's model exchanges is a frame
\* that fails nothing.

\* CARRIES CONTENT: Core's conn[p] is a real variable with both values reachable. "new" is a
\* session whose responder's first frame has been sent (Core has no preFirst state: its link
\* step is the whole §4.0/§4.6 exchange) and is not established; "established" is "est".
MapCCPhase(c)      == IF c = "established" THEN "est" ELSE "preEst"

\* INVENTED: before establishment the one frame Core's link step consumes is the
\* `authenticate`; after it, a frame on the session. Core has no pipelined frame (Core.tla's
\* header, the DispatchNeedsEstablished paragraph).
MapCCKind(c)       == IF c = "established" THEN "other" ELSE "auth"

\* INVENTED, and the one choice that decides every verdict: Core's frame fails no §4.11 cause.
MapCCFrame(c)      == [phase    |-> MapCCPhase(c),
                       kind     |-> MapCCKind(c),
                       fails    |-> {},
                       whole    |-> TRUE,
                       inFlight |-> FALSE]

\* CONSTANT — an admitted frame is answered under no cause, and Core never closes.
MapCCPick          == "none"
MapCCCloses        == FALSE
\* ConnCodes' witness counter; no property reads it.
MapCCSeen          == 0

\* ============================================================================
\* Core -> Store (subsystem C, §4.8-4.10)
\* ============================================================================
\* Read the substitutions below before reading the result, because the result is visible in
\* them: Core represents the entire store subsystem as `store[p] \subseteq {"k"}` — one
\* peer-local set, one literal key, written once. Store's invariants are about a refcount
\* (`rc`), the ground-truth referrer set (`holders`), write-critical-section occupancy
\* (`writers`), admission (`pending`), and per-request admission state (`rstate`, `payload`,
\* `depth`, `wrote`). Core has NO counterpart for any of them, so every one is mapped to a
\* constant. An invariant over constants cannot fail.
\*
\* This is not a defect in Core and it is not news to Core: the module's own header removed
\* `StoreBounded` for being vacuous and names §4.8's refcount use-after-free as a STRUCTURAL
\* exclusion — "neither property is expressible against this module's abstractions." What is
\* new is that T4's claim is measured against that, rather than being left to read as though
\* the composition covered it.

\* The one Store variable with a real Core counterpart. Core's single key becomes one of
\* Store's three; the mapping is injective, so a Core store write is a Store store write.
MapStoreSet(st)    == IF "k" \in st THEN {"k1"} ELSE {}

\* CONSTANT — Core has no write critical section. Its handler write and verdict gate are one
\* atomic step by construction (Core.tla, the note at SFrame1), so "how many writers are
\* inside the section" is not a question this model can ask.
MapWriters         == 0

\* CONSTANT — Core has no refcount and no referrer set. §4.8's use-after-free predicate
\* (`k \notin store /\ holders[k] # {}`) is therefore unstatable against Core's state.
MapRc              == [k \in {"k1", "k2", "k3"} |-> 0]
\* @type: Str -> Set(Int);   (Apalache annotation; a comment to TLC — the empty set needs a type)
MapHolders         == [k \in {"k1", "k2", "k3"} |-> {}]

\* CONSTANT — Core has no admission gate and no per-request state. Core's servers are not
\* requests in Store's sense; they serve once, unconditionally, with no §4.10 limits.
MapPending         == 0
MapRstate          == [r \in {1} |-> "new"]
MapPayload         == [r \in {1} |-> "ok"]
MapDepth           == [r \in {1} |-> "ok"]
MapWrote           == [r \in {1} |-> FALSE]
MapStorePc         == [x \in {"adm"} |-> "Done"]
====
