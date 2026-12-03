---- MODULE CaveatDeny ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* §5.7's delegation caveats as `-39-B` B3 leaves them, folded at 0.8.3.41 (entity-core-protocol, docs/proposals/active/
\* PROPOSAL-POST-0.8.3.39-B-..., DRAFT 2, §3): the [MUST] that an unknown key denies stands, and
\* the open-typing sentence is deleted. One parent link carrying caveats, one child link, one
\* verifier reading; every combination is an initial state.
\* Transcribed from spec-data/v0.8.3.41/ENTITY-CORE-PROTOCOL.md; re-validated against
\* spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md, not from any summary of either. Every line quoted
\* below is verbatim at v0.8.4, apart from the one marked DELETED; the `created_at` sentence is
\* quoted as 0.8.4 extends it (0.8.3.42), and the paraphrase of check_delegation_caveats
\* carries 0.8.4's non-map and type steps:
\*
\*   §5.7   "`delegation_caveats` is restriction-bearing [MUST] (§2.10, 0.8.3.26): an unknown key
\*           in it denies the link, 403 capability_denied; a verifier cannot tell whether an
\*           unknown key narrows."
\*   §5.7   check_delegation_caveats(parent, child, depth): a block that is not a map -> false
\*           (0.8.3.42); unknown key -> false; a defined caveat not of its declared type ->
\*           false (0.8.3.42); no_delegation -> false; depth >= max_delegation_depth -> false;
\*           under max_delegation_ttl a child with no expires_at -> false, and child_ttl =
\*           child.expires_at - min(child.created_at, now + S) > max_delegation_ttl -> false.
\*           The non-map and type steps are ABSTRACTED: Inputs is typed (a record of BOOLEAN
\*           and bounded Nat fields), so no input is a non-map block or an ill-typed caveat, and both
\*           steps are vacuously passed (D11).
\*   §5.7   "A link whose `created_at` is later than `now + S` is 403 capability_not_yet_valid,
\*           whatever its `not_before`, emitted at validity's step (§5.5 Validity, §5.2;
\*           0.8.3.42)"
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
\* D11 -- NOT IN THE MODEL. A non-map `delegation_caveats` and a defined caveat not of its
\* declared type (§5.7, 0.8.3.42): the inputs are typed, so neither is expressible; each would
\* only add a DENY. Signatures, linkage, attenuation and revocation pass. One caveat-
\* bearing parent: a chain is this check applied per ancestor, and depth is given, not derived.
\* not_before is absent, so start = created_at. The parent's own lifetime is long enough not to
\* bind. Clocks: the verifier's reading is true time (A6 is not modeled here; S is the allowance).
EXTENDS Naturals

CONSTANTS S, MaxT,
          Open,       \* TRUE: the sentence B3 deletes governs (unknown keys ignored)
          NoTtl       \* NEG CONTROL when TRUE: the max_delegation_ttl check is skipped

Inputs == [noDel : BOOLEAN,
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

Accepts(i) == CaveatsOK(i) /\ Valid(i)

TypeOK == inp \in Inputs /\ Canon(inp)

\* ---------------- properties ----------------
\* A narrowing the verifier cannot read is never escaped.
NoEscapeByUnknownKey == (Accepts(inp) /\ inp.unknown) => inp.sat
\* What the [MUST] says, directly.
UnknownKeyDenies == inp.unknown => ~Accepts(inp)
\* max_delegation_depth is a count of further hops.
DepthHolds == (Accepts(inp) /\ inp.hasDepth) => inp.depth < inp.maxDepth
\* max_delegation_ttl bounds the window the child is usable in to maxTtl + 2S, wherever the
\* delegate puts created_at: usable from created - S, and not at or past created + maxTtl + S.
TtlWindow ==
  (Accepts(inp) /\ inp.hasTtl) =>
    (inp.created <= inp.now + S /\ inp.now < inp.created + inp.maxTtl + S)
\* The field's own description, "Maximum lifetime (ms) for delegated capabilities", read as a
\* bound on when the child is used, measured from its created_at.
TtlAsLifetime == (Accepts(inp) /\ inp.hasTtl) => inp.now < inp.created + inp.maxTtl

\* ---------------- non-vacuity ----------------
WitnessTtlAccepted == ~(Accepts(inp) /\ inp.hasTtl)
WitnessDepthAccepted == ~(Accepts(inp) /\ inp.hasDepth /\ inp.maxDepth = 2 /\ inp.depth = 1)
====
