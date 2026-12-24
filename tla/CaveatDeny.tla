---- MODULE CaveatDeny ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* §5.7's delegation caveats as `-39-B` B3 leaves them, folded at 0.8.3.41 (entity-core-protocol, docs/proposals/active/
\* PROPOSAL-POST-0.8.3.39-B-..., DRAFT 2, §3): the [MUST] that an unknown key denies stands, and
\* the open-typing sentence is deleted. One caveat-bearing link and, unless it is presented
\* itself, one child delegated from it; one verifier reading; every combination is an initial state.
\* Transcribed from spec-data/v0.8.3.41/ENTITY-CORE-PROTOCOL.md; re-validated against
\* spec-data/v0.8.4/ and then spec-data/v0.8.4.13/ENTITY-CORE-PROTOCOL.md, not from any summary of
\* them. Every line quoted below is verbatim at v0.8.4.13, apart from the one marked DELETED; the
\* paraphrase of check_delegation_caveats carries its non-map and type steps:
\*
\*   §5.7   "`delegation_caveats` is restriction-bearing `[MUST]` (§2.10): an unknown key in a
\*           link's caveats denies every link delegated from it, 403 `capability_denied`. A
\*           verifier cannot tell whether an unknown key narrows delegation, and delegation is all
\*           a caveat restricts. The carrier itself is not denied for its own caveats. They are
\*           read when a link is delegated from it (`check_delegation_caveats`)."
\*           (0.8.4.13, core -K K1. At v0.8.4 the sentence read "an unknown key in it denies the
\*           link", which a reader could take as denying the CARRIER. The pseudocode never did:
\*           §5.5 calls check_delegation_caveats(parent, current, i) on the parent's caveats only,
\*           at both versions. K1 changed the prose to match it; no rule of this module moved.
\*           What K1 adds is a clause no row here asserted: the carrier presented itself is NOT
\*           denied for its own caveats. Inputs.leaf and CarrierHonored check it, and the constant
\*           CarrierDenied is the reading the old sentence admitted, as its control.)
\*   §5.7   check_delegation_caveats(parent, child, depth): a block that is not a map -> false;
\*           unknown key -> false; a defined caveat not of its declared type -> false;
\*           no_delegation -> false; depth >= max_delegation_depth -> false;
\*           under max_delegation_ttl a child with no expires_at -> false, and child_ttl =
\*           child.expires_at - min(child.created_at, now + S) > max_delegation_ttl -> false.
\*           The non-map and type steps are ABSTRACTED: Inputs is typed (a record of BOOLEAN
\*           and bounded Nat fields), so no input is a non-map block or an ill-typed caveat, and both
\*           steps are vacuously passed (D11).
\*   §5.7   "A link whose `created_at` is later than `now + S` is 403 `capability_not_yet_valid`,
\*           whatever its `not_before`, emitted at validity's step (§5.5 Validity, §5.2)"
\*   §5.5   valid iff "start < end and start - S <= now < end + S, with now the verifier's clock
\*           and S its skew"; start is created_at when there is no not_before.
\*   §5.7   (v0.8.2 through 0.8.3.40; DELETED at 0.8.3.41, B3) "Unknown fields in the `delegation_caveats` block follow standard open
\*           type rules (§2.10): preserved on forwarding, not enforced by peers that do not
\*           understand them."  -- the constant Open = TRUE is that sentence.
\*
\* THE UNKNOWN KEY. A key this verifier does not understand, which its issuer meant as a
\* narrowing the child either satisfies or violates (Sat). A verifier cannot read Sat: that is
\* §5.7's own reason. The property asks whether a child that violates it can be accepted.
\*
\* THE CARRIER (leaf = TRUE). The caveat-bearing link is presented itself and nothing is delegated
\* from it, so no caveat is read: what decides is its own validity. That a caveat restricts only
\* delegation is §5.7's definition ("delegation is all a caveat restricts"); a key meant to restrict
\* the carrier's own use would be honored here, and that is the text's choice, not this module's.
\* A mint at a caller's request presenting that carrier is a different act: §6.2 rule 4 judges it as a
\* delegation from the carrier, so the same unknown key refuses it. That is MintDepth's (its Unknown
\* caveat), not this module's; nothing here is minted.
\*
\* D11 -- NOT IN THE MODEL. A non-map `delegation_caveats` and a defined caveat not of its
\* declared type (§5.7): the inputs are typed, so neither is expressible; each would
\* only add a DENY to a delegated link. Signatures, linkage, attenuation and revocation pass. One caveat-
\* bearing parent: a chain is this check applied per ancestor, and depth is given, not derived.
\* not_before is absent, so start = created_at. The parent's own lifetime is long enough not to
\* bind. Clocks: the verifier's reading is true time (A6 is not modeled here; S is the allowance).
EXTENDS Naturals

CONSTANTS S, MaxT,
          Open,       \* TRUE: the sentence B3 deletes governs (unknown keys ignored)
          NoTtl,      \* NEG CONTROL when TRUE: the max_delegation_ttl check is skipped
          CarrierDenied \* CONTROL when TRUE: the carrier is denied for its own unknown key (the
                        \* reading v0.8.4's "denies the link" admitted; K1 rules it out)

Inputs == [leaf : BOOLEAN,
           noDel : BOOLEAN,
           hasDepth : BOOLEAN, maxDepth : 0..2,
           hasTtl : BOOLEAN, maxTtl : 0..2,
           unknown : BOOLEAN, sat : BOOLEAN,
           depth : 0..2,
           hasExp : BOOLEAN, exp : 0..MaxT,
           created : 0..MaxT,
           now : 0..MaxT]

\* Fields meaningful only under their flag are pinned to 0 otherwise, removing duplicates.
Canon(i) ==
  /\ ~i.hasDepth => i.maxDepth = 0
  /\ ~i.hasTtl => i.maxTtl = 0
  /\ ~i.unknown => i.sat = TRUE
  /\ ~i.hasExp => i.exp = 0
  /\ i.leaf => i.depth = 0

VARIABLE inp
Init == inp \in {i \in Inputs : Canon(i)}
Next == UNCHANGED inp
Spec == Init /\ [][Next]_inp

Min(a, b) == IF a < b THEN a ELSE b

CaveatsOK(i) ==
  /\ ~(i.unknown /\ ~Open)
  /\ ~i.noDel
  /\ (i.hasDepth => i.depth < i.maxDepth)
  /\ (i.hasTtl /\ ~NoTtl =>
        /\ i.hasExp
        /\ i.exp - Min(i.created, i.now + S) <= i.maxTtl)

\* §5.5 with no not_before; a link with no expires_at has no end.
Valid(i) ==
  /\ i.created <= i.now + S
  /\ (i.hasExp => (i.created < i.exp /\ i.now < i.exp + S))

\* A delegated link (leaf = FALSE) is judged by its parent's caveats and its own validity. The
\* carrier presented itself (leaf = TRUE) is judged by its validity alone (§5.7, K1).
Accepts(i) ==
  IF i.leaf THEN Valid(i) /\ ~(CarrierDenied /\ i.unknown)
            ELSE CaveatsOK(i) /\ Valid(i)

TypeOK == inp \in Inputs /\ Canon(inp)

\* ---------------- properties ----------------
\* A narrowing the verifier cannot read is never escaped.
\* (Of a delegated link: the narrowing is on delegation, and the carrier delegates nothing.)
NoEscapeByUnknownKey == (Accepts(inp) /\ inp.unknown /\ ~inp.leaf) => inp.sat
\* What the [MUST] says, directly: every link delegated from it is denied.
UnknownKeyDenies == (inp.unknown /\ ~inp.leaf) => ~Accepts(inp)
\* And what K1 adds: "The carrier itself is not denied for its own caveats."
CarrierHonored == (inp.leaf /\ Valid(inp)) => Accepts(inp)
\* max_delegation_depth is a count of further hops.
DepthHolds == (Accepts(inp) /\ inp.hasDepth /\ ~inp.leaf) => inp.depth < inp.maxDepth
\* max_delegation_ttl bounds the window the child is usable in to maxTtl + 2S, wherever the
\* delegate puts created_at: usable from created - S, and not at or past created + maxTtl + S.
TtlWindow ==
  (Accepts(inp) /\ inp.hasTtl /\ ~inp.leaf) =>
    (inp.created <= inp.now + S /\ inp.now < inp.created + inp.maxTtl + S)
\* The field's own description, "Maximum lifetime (ms) for delegated capabilities", read as a
\* bound on when the child is used, measured from its created_at.
TtlAsLifetime == (Accepts(inp) /\ inp.hasTtl /\ ~inp.leaf) => inp.now < inp.created + inp.maxTtl

\* ---------------- non-vacuity ----------------
WitnessTtlAccepted == ~(Accepts(inp) /\ inp.hasTtl /\ ~inp.leaf)
WitnessDepthAccepted == ~(Accepts(inp) /\ inp.hasDepth /\ inp.maxDepth = 2 /\ inp.depth = 1 /\ ~inp.leaf)
\* A carrier with an unknown key in its own caveats is accepted.
WitnessCarrierUnknownAccepted == ~(Accepts(inp) /\ inp.leaf /\ inp.unknown)
====
