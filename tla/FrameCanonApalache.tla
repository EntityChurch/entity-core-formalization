---- MODULE FrameCanonApalache ----
\* Apalache (SMT) second engine on tla/FrameCanon.tla -- §5.5a's granter-frame canonicalization on
\* two of its four surfaces: (2) chain attenuation per link, and (4) a mint at a caller's request.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Same override as the TLC module, and the SUBJECT carries it: `frame-canon` is one subject in
\* `docs/CORROBORATION.md`, so both of its files transcribe one snapshot. Two engines over two
\* texts would be one reading per snapshot presented as agreement.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md §5.5a, not from any summary of it
\* and not from FrameCanon.tla's paraphrase of it. Verbatim:
\*
\*   §5.5a  "No leading `/` (peer-relative form): the pattern is local-peer-namespace-only. A bare
\*           `*` means `/{granter_peer_id}/*` — the granter's own namespace, NOT a universal
\*           cross-peer wildcard."
\*   §5.5a  "The first segment after `/` is the peer; the remainder is the path within that peer's
\*           namespace. The peer position MUST be either `{specific_peer_id}` (a named peer) or
\*           `*` (all peers)."
\*   §5.5a  surface 2: "the resource subset-check on each link MUST canonicalize each side against
\*           THAT link's own granter `peer_id`. Conflating the per-link frames lets a
\*           foreign-granted bare `*` (which should canonicalize to `/{granter}/*`, the granter's
\*           own namespace) silently canonicalize to the verifier's `/{verifier}/*` and falsely
\*           pass attenuation."
\*   §5.5a  surface 4: "`canon(new, local_peer_id) ⊆ canon(presented, granter(presented))`,
\*           resources dimension only; handlers and the `peers` default are local on both sides
\*           (§5.4, §1.4). A multi-sig root's frame is the evaluating peer's. **Both single-frame
\*           readings are non-conformant**: reading both sides locally admits a mint outside the
\*           presented capability and refuses one inside it; reading both sides in the caller's
\*           frame admits a mint the caller's granter never wrote."
\*   §5.5a  "the two are byte-identical for same-peer capabilities, so only the foreign-granter
\*           case (a cap minted by one peer and presented against another) exposes it."
\*   §5.5a  footnote: "**No-canon-before-wildcard-shortcircuit.** The chain walk has a bare-`*`
\*           universal-wildcard short-circuit that fires BEFORE per-link canonicalization, so
\*           foreign-granted `*` slips through as universal-match without ever being
\*           canonicalized."  And "**Canon-against-wrong-frame.** The chain walk canonicalizes
\*           resources per-link, but against `local_peer_id` instead of the link's granter."
\*
\* WHAT THE SECOND ENGINE BUYS. FrameCanon is an ENUMERATION model -- `Next` stutters and the
\* state space IS the input space -- so the base/step/closure shape of APALACHE_GREEN does not
\* apply and every row runs at --length=0 (the APALACHE_ENUM_* tables). On a model with no
\* transitions there is no induction to add, so the strongest claim available is not "unbounded
\* in time" but UNBOUNDED IN THE PEER UNIVERSE, and that is what this port is built to reach:
\*
\*   FrameCanon.tla's universe is three peers. A chain input names up to SEVEN peers (three
\*   granters, the verifier, three pattern peer positions) and a mint up to five, so TLC never sees
\*   a chain whose three granters and verifier are pairwise distinct. Every operator here tests
\*   peers ONLY for equality with each other and with "*", so any input over an unbounded peer set
\*   is isomorphic to one over EIGHT peers -- seven named plus one named by nobody, which is what
\*   the `*` peer position needs in order to be distinguishable from every named one in a subset
\*   test. `Wide = TRUE` is that universe, and its green rows are therefore a statement about
\*   every peer universe, not about three. The same argument puts the path universe at Segs =
\*   {"x", "y"}: the only named segment is "x", and "y" is the unnamed one. (The argument is a
\*   reading, not a check; it is stated here so a reviewer can refute it.)
\*
\*   `Wide = FALSE` is FrameCanon.cfg's universe exactly, and every TLC config has a row on it --
\*   PARITY, so this engine is caught by the same bugs on the same domain as the first.
\*
\* DOES NOT BUY: independence from the transcription. Same author, same reading of §5.5a; a
\* misreading survives both engines (5th wall, ../docs/ASSURANCE-MAP.md). And surface 4's green is
\* definitional in both engines -- the spec's subset formula IS the frame rule -- so what surface 4
\* measures is the two NEG rows on the single-frame readings, as in the first engine.
\*
\* D11 -- IN THE MODEL: surfaces 2 and 4 of §5.5a, resource patterns only; the peer-relative and
\* absolute forms; a peer position that is a named peer or `*`; per-link frames on a three-link
\* chain; the mint's two frames; both footnote bug shapes (wrong frame, short-circuit) and both
\* single-frame mint readings.
\* D11 -- NOT IN THE MODEL (unchanged from FrameCanon.tla): surfaces 1 and 3; one grant of one
\* pattern per link; no excludes (§5.6's per-scope exclude rule is not exercised); a pattern is a
\* peer position and ONE path segment (`x` or `*`), so path depth and multi-segment globs are
\* abstracted away; subset is SEMANTIC (an implementation's syntactic test is assumed exact for
\* these shapes); handlers and the `peers` default (local on both sides) are not modeled;
\* multi-sig roots, whose frame is the evaluating peer's, are not modeled; signatures and the rest
\* of `verify_capability_chain` are not modeled.
\*
\* ENCODING REWRITES (each also commented at its site):
\*   (1) `inp \in Chains \cup Mints` -> one record type carrying both field sets, `kind` tagging
\*       which half is meaningful. Apalache's records are statically typed and cannot union two
\*       record sets of different shape. Every property reads only its own half under its `kind`
\*       guard, so the free half is a don't-care and the projection is the TLC space.
\*   (2) `CASE` -> an IF-ladder, as in ConnCodesApalache. The ladder's last ELSE would swallow a
\*       mistyped reading silently where TLC's CASE errors, so `TypeOK` carries `ReadingsKnown`
\*       and has a row on every green cinit.
\*   (3) the tuple-pattern filter `{<<q, s>> \in Peers \X Segs : ...}` -> `{t \in ... : ... t[1]
\*       ... t[2]}`; same set, no tuple destructuring in a binder.
\*   (4) `Peers` is selected by the constant `Wide`; FALSE is TLC's set exactly.
\* Nothing else is rewritten: Names, Canon, Auth and the subset tests are the TLC set forms.
EXTENDS Naturals, FiniteSets

CONSTANTS
  \* @type: Str;
  Reading2,   \* "granter" (§5.5a) | "local" (canon against the verifier) | "shortcircuit"
  \* @type: Str;
  Reading4,   \* "spec" | "bothLocal" | "bothCaller"
  \* @type: Bool;
  Wide        \* FALSE: FrameCanon.cfg's three peers. TRUE: eight, the small-model width.

\* REWRITE (4): TLC's `Peers == {"A", "B", "C"}` is the FALSE arm verbatim.
\* @type: Set(Str);
Peers == IF Wide THEN {"A", "B", "C", "D", "E", "F", "G", "H"} ELSE {"A", "B", "C"}
\* @type: Set(Str);
Segs == {"x", "y"}

\* A pattern: abs = leading `/`; peer meaningful only when abs; path is "x" or "*".
\* @type: Set({ abs: Bool, peer: Str, path: Str });
Patterns == {[abs |-> TRUE, peer |-> p, path |-> s] : p \in Peers \cup {"*"}, s \in {"x", "*"}}
       \cup {[abs |-> FALSE, peer |-> "-", path |-> s] : s \in {"x", "*"}}

\* @type: ({ abs: Bool, peer: Str, path: Str }, Str) => { abs: Bool, peer: Str, path: Str };
Canon(pat, frame) == IF pat.abs THEN pat ELSE [abs |-> TRUE, peer |-> frame, path |-> pat.path]

\* What a canonical pattern names: the ground truth every reading is measured against.
\* REWRITE (3): TLC writes `{<<q, s>> \in Peers \X Segs : (c.peer = "*" \/ c.peer = q) /\ ...}`.
\* @type: ({ abs: Bool, peer: Str, path: Str }) => Set(<<Str, Str>>);
Names(c) == {t \in Peers \X Segs : (c.peer = "*" \/ c.peer = t[1]) /\ (c.path = "*" \/ c.path = t[2])}

\* A pattern's authority is what it names in its own granter's frame.
\* @type: ({ abs: Bool, peer: Str, path: Str }, Str) => Set(<<Str, Str>>);
Auth(pat, granter) == Names(Canon(pat, granter))

\* @type: ({ abs: Bool, peer: Str, path: Str }) => Bool;
IsBareStar(pat) == ~pat.abs /\ pat.path = "*"

\* ---------------- surface 2: the per-link attenuation test, under each reading ----------------
\* REWRITE (2): TLC's CASE, arm for arm, as an IF-ladder. The last arm is "shortcircuit";
\* ReadingsKnown (in TypeOK) is what stops any other string reaching it.
\* @type: ({ abs: Bool, peer: Str, path: Str }, Str, { abs: Bool, peer: Str, path: Str }, Str, Str) => Bool;
LinkOK(child, cg, parent, pg, verifier) ==
  IF Reading2 = "granter" THEN Auth(child, cg) \subseteq Auth(parent, pg)
  ELSE IF Reading2 = "local" THEN Names(Canon(child, verifier)) \subseteq Names(Canon(parent, verifier))
  ELSE \* "shortcircuit"
       IF IsBareStar(parent) THEN TRUE
       ELSE Auth(child, cg) \subseteq Auth(parent, pg)

\* ---------------- surface 4: the mint test, under each reading ----------------
\* REWRITE (2) again; last arm is "bothCaller".
\* @type: ({ abs: Bool, peer: Str, path: Str }, Str, { abs: Bool, peer: Str, path: Str }, Str, Str) => Bool;
MintOK(new, minter, presented, pg, caller) ==
  IF Reading4 = "spec" THEN Names(Canon(new, minter)) \subseteq Auth(presented, pg)
  ELSE IF Reading4 = "bothLocal" THEN Names(Canon(new, minter)) \subseteq Names(Canon(presented, minter))
  ELSE \* "bothCaller"
       Names(Canon(new, caller)) \subseteq Names(Canon(presented, caller))

\* @type: ({ abs: Bool, peer: Str, path: Str }, Str, { abs: Bool, peer: Str, path: Str }, Str) => Bool;
SpecMintOK(new, minter, presented, pg) == Names(Canon(new, minter)) \subseteq Auth(presented, pg)

\* REWRITE (1): TLC's `Chains \cup Mints`, as one record set carrying both halves. Under
\* kind = "chain" the mint fields are free and read by nothing; likewise the reverse.
Inputs == [kind : {"chain", "mint"},
           p0 : Patterns, g0 : Peers, p1 : Patterns, g1 : Peers, p2 : Patterns, g2 : Peers,
           verifier : Peers,
           new : Patterns, minter : Peers, presented : Patterns, pg : Peers, caller : Peers]

VARIABLES
  \* @type: { kind: Str, p0: { abs: Bool, peer: Str, path: Str }, g0: Str, p1: { abs: Bool, peer: Str, path: Str }, g1: Str, p2: { abs: Bool, peer: Str, path: Str }, g2: Str, verifier: Str, new: { abs: Bool, peer: Str, path: Str }, minter: Str, presented: { abs: Bool, peer: Str, path: Str }, pg: Str, caller: Str };
  inp

\* Every input is an initial state; `Next` stutters, because §5.5a's tests are pure functions.
\* Every row runs at --length=0.
Init == inp \in Inputs
Next == UNCHANGED inp

\* @type: ({ kind: Str, p0: { abs: Bool, peer: Str, path: Str }, g0: Str, p1: { abs: Bool, peer: Str, path: Str }, g1: Str, p2: { abs: Bool, peer: Str, path: Str }, g2: Str, verifier: Str, new: { abs: Bool, peer: Str, path: Str }, minter: Str, presented: { abs: Bool, peer: Str, path: Str }, pg: Str, caller: Str }) => Bool;
ChainOK(i) == LinkOK(i.p1, i.g1, i.p0, i.g0, i.verifier) /\ LinkOK(i.p2, i.g2, i.p1, i.g1, i.verifier)

\* The ladder guard from REWRITE (2): TLC's CASE fails loudly on an unknown reading; this fails it.
ReadingsKnown == Reading2 \in {"granter", "local", "shortcircuit"}
                 /\ Reading4 \in {"spec", "bothLocal", "bothCaller"}

\* TLC: `inp \in Chains \cup Mints`. REWRITE (1) and (2).
TypeOK == inp \in Inputs /\ ReadingsKnown

\* ---------------- surface 2 properties (FrameCanon.tla, same names, same bodies) ----------------
\* A chain that passes never names more at its leaf than its root granted.
ChainAttenuates == (inp.kind = "chain" /\ ChainOK(inp)) => Auth(inp.p2, inp.g2) \subseteq Auth(inp.p0, inp.g0)
\* §5.5a's latency claim: with every granter the verifier, the local reading decides as the
\* granter reading does. Checked under Reading2 = "local".
SamePeerIndistinguishable ==
  (inp.kind = "chain" /\ inp.g0 = inp.verifier /\ inp.g1 = inp.verifier /\ inp.g2 = inp.verifier)
    => (ChainOK(inp) = (Auth(inp.p1, inp.g1) \subseteq Auth(inp.p0, inp.g0)
                        /\ Auth(inp.p2, inp.g2) \subseteq Auth(inp.p1, inp.g1)))

\* ---------------- surface 4 properties ----------------
MintWithinPresented ==
  (inp.kind = "mint" /\ MintOK(inp.new, inp.minter, inp.presented, inp.pg, inp.caller))
    => Names(Canon(inp.new, inp.minter)) \subseteq Auth(inp.presented, inp.pg)
\* "and refuses one inside it": the reading never refuses a mint the spec's test admits.
MintNotSpuriouslyRefused ==
  (inp.kind = "mint" /\ SpecMintOK(inp.new, inp.minter, inp.presented, inp.pg))
    => MintOK(inp.new, inp.minter, inp.presented, inp.pg, inp.caller)

\* ---------------- non-vacuity (asserted in order to be VIOLATED) ----------------
\* Also the proof that a cinit is SATISFIABLE: an unsatisfiable cinit admits no state, and every
\* green on it then holds vacuously with Apalache reporting OK.
WitnessForeignBareStarChain ==
  ~(inp.kind = "chain" /\ ChainOK(inp) /\ IsBareStar(inp.p1) /\ inp.g1 # inp.verifier)
WitnessCrossPeerMint ==
  ~(inp.kind = "mint" /\ MintOK(inp.new, inp.minter, inp.presented, inp.pg, inp.caller)
      /\ inp.minter # inp.pg)

\* ---------------- constant inits ----------------
\* PARITY: FrameCanon.cfg, FrameCanonChainWitness.cfg, FrameCanonMintWitness.cfg.
ConstInitOK == Reading2 = "granter" /\ Reading4 = "spec" /\ Wide = FALSE
\* GENERALITY: the same constants over the eight-peer universe (header).
ConstInitWide == Reading2 = "granter" /\ Reading4 = "spec" /\ Wide = TRUE

\* PARITY: FrameCanonLocalSamePeer.cfg (HOLDS) and FrameCanonLocalBug.cfg (NEG) share these
\* constants in the first engine, and do here.
ConstInitLocal == Reading2 = "local" /\ Reading4 = "spec" /\ Wide = FALSE
ConstInitLocalWide == Reading2 = "local" /\ Reading4 = "spec" /\ Wide = TRUE

\* NEG CONTROL: surface 2 canonicalized against the verifier (§5.5a's canon-against-wrong-frame).
\* Expected: counterexample on ChainAttenuates. FrameCanonLocalBug.cfg.
ConstInitBugLocal == ConstInitLocal

\* NEG CONTROL: surface 2 with a bare-* short-circuit before canonicalization (§5.5a's footnote).
\* Expected: counterexample on ChainAttenuates. FrameCanonShortCircuitBug.cfg.
ConstInitBugShortCircuit == Reading2 = "shortcircuit" /\ Reading4 = "spec" /\ Wide = FALSE

\* NEG CONTROL: surface 4 read both sides locally -- "admits a mint outside the presented
\* capability and refuses one inside it". Expected: counterexample on MintWithinPresented AND on
\* MintNotSpuriouslyRefused. FrameCanonBothLocalOutsideBug.cfg, FrameCanonBothLocalInsideBug.cfg.
ConstInitBugBothLocal == Reading2 = "granter" /\ Reading4 = "bothLocal" /\ Wide = FALSE

\* NEG CONTROL: surface 4 read both sides in the caller's frame -- "admits a mint the caller's
\* granter never wrote". Expected: counterexample on MintWithinPresented. FrameCanonBothCallerBug.cfg.
ConstInitBugBothCaller == Reading2 = "granter" /\ Reading4 = "bothCaller" /\ Wide = FALSE
====
