---- MODULE FrameCanon ----
\* TRACK PIN: v0.8.4.13 (spec-data/MODELING-PIN)
\*
\* §5.5a's granter-frame canonicalization on two of its four surfaces: (2) chain attenuation per
\* link, and (4) a mint at a caller's request. Resource patterns only. Every input is an initial
\* state: a three-link chain with any granters at any verifier, and every mint.
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it:
\*
\*   §5.5a  "No leading `/` (peer-relative form): the pattern is local-peer-namespace-only. A bare
\*           `*` means `/{granter_peer_id}/*`". "Leading `/` ... The first segment after `/` is the
\*           peer; ... The peer position MUST be either `{specific_peer_id}` ... or `*`".
\*   §5.5a  surface 2: "the resource subset-check on each link MUST canonicalize each side against
\*           THAT link's own granter `peer_id`. Conflating the per-link frames lets a
\*           foreign-granted bare `*` ... silently canonicalize to the verifier's `/{verifier}/*`
\*           and falsely pass attenuation."
\*   §5.5a  surface 4: "`canon(new, local_peer_id) ⊆ canon(presented, granter(presented))`,
\*           resources dimension only ... Both single-frame readings are non-conformant: reading
\*           both sides locally admits a mint outside the presented capability and refuses one
\*           inside it; reading both sides in the caller's frame admits a mint the caller's
\*           granter never wrote."
\*   §5.5a  "the two are byte-identical for same-peer capabilities, so only the foreign-granter
\*           case ... exposes it."
\*   §5.5a  footnote: "No-canon-before-wildcard-shortcircuit. The chain walk has a bare-`*`
\*           universal-wildcard short-circuit that fires BEFORE per-link canonicalization".
\*
\* WHAT IS MEASURED, AND WHAT IS ONLY RESTATED. Surface 2's green is a real check: attenuation stays
\* transitive across three links whose granters differ. Surface 4's green is definitional -- the
\* spec's subset formula IS the frame rule -- so what surface 4 measures is §5.5a's two claims
\* about the non-conformant readings, each a row that MUST be violated.
\*
\* D11 -- NOT IN THE MODEL. One grant of one pattern per link; no excludes (§5.6's per-scope
\* exclude rule is not exercised); a pattern is a peer position and one path segment (`x` or
\* `*`) over a universe of three peers and two paths. Subset is semantic: an implementation's
\* syntactic test is assumed exact for these shapes. Handlers and the `peers` default are local on
\* both sides (§5.5a surface 4) and not modeled. Multi-sig roots are not modeled.
EXTENDS Naturals, FiniteSets

CONSTANTS Reading2,   \* "granter" (§5.5a) | "local" (canon against the verifier) | "shortcircuit"
          Reading4    \* "spec" | "bothLocal" | "bothCaller"

Peers == {"A", "B", "C"}
Segs == {"x", "y"}

\* A pattern: abs = leading `/`; peer meaningful only when abs; path is "x" or "*".
Patterns == {[abs |-> TRUE, peer |-> p, path |-> s] : p \in Peers \cup {"*"}, s \in {"x", "*"}}
       \cup {[abs |-> FALSE, peer |-> "-", path |-> s] : s \in {"x", "*"}}

Canon(pat, frame) == IF pat.abs THEN pat ELSE [abs |-> TRUE, peer |-> frame, path |-> pat.path]

\* What a canonical pattern names: the ground truth every reading is measured against.
Names(c) == {<<q, s>> \in Peers \X Segs : (c.peer = "*" \/ c.peer = q) /\ (c.path = "*" \/ c.path = s)}

\* A pattern's authority is what it names in its own granter's frame.
Auth(pat, granter) == Names(Canon(pat, granter))

IsBareStar(pat) == ~pat.abs /\ pat.path = "*"

\* ---------------- surface 2: the per-link attenuation test, under each reading ----------------
LinkOK(child, cg, parent, pg, verifier) ==
  CASE Reading2 = "granter" -> Auth(child, cg) \subseteq Auth(parent, pg)
    [] Reading2 = "local"   -> Names(Canon(child, verifier)) \subseteq Names(Canon(parent, verifier))
    [] Reading2 = "shortcircuit" ->
         IF IsBareStar(parent) THEN TRUE
         ELSE Auth(child, cg) \subseteq Auth(parent, pg)

\* ---------------- surface 4: the mint test, under each reading ----------------
MintOK(new, minter, presented, pg, caller) ==
  CASE Reading4 = "spec"       -> Names(Canon(new, minter)) \subseteq Auth(presented, pg)
    [] Reading4 = "bothLocal"  -> Names(Canon(new, minter)) \subseteq Names(Canon(presented, minter))
    [] Reading4 = "bothCaller" -> Names(Canon(new, caller)) \subseteq Names(Canon(presented, caller))

SpecMintOK(new, minter, presented, pg) == Names(Canon(new, minter)) \subseteq Auth(presented, pg)

Chains == [kind : {"chain"}, p0 : Patterns, g0 : Peers, p1 : Patterns, g1 : Peers,
           p2 : Patterns, g2 : Peers, verifier : Peers]
Mints == [kind : {"mint"}, new : Patterns, minter : Peers, presented : Patterns, pg : Peers,
          caller : Peers]

VARIABLE inp
Init == inp \in Chains \cup Mints
Next == UNCHANGED inp
Spec == Init /\ [][Next]_inp

ChainOK(i) == LinkOK(i.p1, i.g1, i.p0, i.g0, i.verifier) /\ LinkOK(i.p2, i.g2, i.p1, i.g1, i.verifier)

TypeOK == inp \in Chains \cup Mints

\* ---------------- surface 2 properties ----------------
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

\* ---------------- non-vacuity ----------------
WitnessForeignBareStarChain ==
  ~(inp.kind = "chain" /\ ChainOK(inp) /\ IsBareStar(inp.p1) /\ inp.g1 # inp.verifier)
WitnessCrossPeerMint ==
  ~(inp.kind = "mint" /\ MintOK(inp.new, inp.minter, inp.presented, inp.pg, inp.caller)
      /\ inp.minter # inp.pg)
====
