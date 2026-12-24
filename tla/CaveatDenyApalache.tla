---- MODULE CaveatDenyApalache ----
\* Apalache (SMT) second engine on tla/CaveatDeny.tla -- §5.7's delegation caveats as `-39-B` B3
\* leaves them (an unknown key denies), with §5.5's validity predicate.
\*
\* TRACK PIN: v0.8.4.13 (spec-data/MODELING-PIN)
\*
\* Same override, same reason, and the SUBJECT carries it: `caveat-deny` holds both of its files
\* at one snapshot. Transcribed from spec-data/v0.8.3.41/ENTITY-CORE-PROTOCOL.md and re-validated
\* against spec-data/v0.8.4/ and spec-data/v0.8.4.13/ENTITY-CORE-PROTOCOL.md, verbatim, the same
\* lines tla/CaveatDeny.tla quotes (verbatim at v0.8.4.13 apart from the DELETED one). This module
\* judges a DELEGATED link only; K1's carrier clause is checked by tla/CaveatDeny.tla alone:
\*
\*   §5.7   "`delegation_caveats` is restriction-bearing `[MUST]` (§2.10): an unknown key in a
\*           link's caveats denies every link delegated from it, 403 `capability_denied`. A
\*           verifier cannot tell whether an unknown key narrows delegation, and delegation is all
\*           a caveat restricts. The carrier itself is not denied for its own caveats. They are
\*           read when a link is delegated from it (`check_delegation_caveats`)." (0.8.4.13, -K K1;
\*           the carrier half is tla/CaveatDeny.tla's `leaf` input, TLC only.)
\*   §5.7   check_delegation_caveats(parent, child, depth):
\*             if caveats is not a map:
\*               return false               ; a container that is not a map denies
\*             if caveats has a key other than the three below:
\*               return false               ; unknown caveat denies (§2.10)
\*             if caveats.no_delegation is not null and is not a boolean:
\*               return false               ; a caveat not of its declared type denies
\*             if caveats.max_delegation_depth is not null and is not a primitive/uint:
\*               return false
\*             if caveats.max_delegation_ttl is not null and is not a primitive/uint:
\*               return false
\*
\*             if caveats.no_delegation == true:
\*               return false
\*             if caveats.max_delegation_depth is not null:
\*               if depth >= caveats.max_delegation_depth: return false
\*             if caveats.max_delegation_ttl is not null:
\*               if child.data.expires_at is null:
\*                 return false             ; Infinite lifetime exceeds any finite limit
\*               child_ttl = child.data.expires_at - min(child.data.created_at, now + S)
\*               if child_ttl > caveats.max_delegation_ttl: return false
\*   §5.7   "A link whose `created_at` is later than `now + S` is 403 `capability_not_yet_valid`,
\*           whatever its `not_before`, emitted at validity's step (§5.5 Validity, §5.2)"
\*   §5.5   "A time-bounded statement with interval [start, end) is valid at a verifier iff
\*           start < end and start − S ≤ now < end + S, with now the verifier's clock and S its
\*           skew: at most 300 s (a protocol constant)" ... "A capability or link: start =
\*           not_before if present else created_at; end = expires_at (absent: no end)."
\*   §5.7   (v0.8.2 through 0.8.3.40; DELETED at 0.8.3.41, B3) "Unknown fields in the
\*           `delegation_caveats` block follow standard open type rules (§2.10): preserved on
\*           forwarding, not enforced by peers that do not understand them."  -- Open = TRUE.
\*   §5.7   field table: max_delegation_depth / max_delegation_ttl are "primitive/uint", and
\*           max_delegation_ttl is "Maximum lifetime (ms) for delegated capabilities".
\*
\* WHY LENGTH-0 ENUMERATION AND NOT AN INDUCTIVE PROOF. CaveatDeny is not a transition system:
\* `Next` is `UNCHANGED vars` and the state space IS the input space (caveat set x child link x
\* depth x verifier reading). An inductive step over `UNCHANGED` is trivially true, so base /
\* step / closure rows would be three runs carrying the claim of one. The rows belong in the
\* APALACHE_ENUM_* tables, settled at --length=0.
\*
\* WHAT THE SECOND ENGINE BUYS: GENERALITY OVER THE DOMAIN. TLC enumerates times in 0..5, S = 1,
\* depths and caps in 0..2. Every one of those is a uint in the spec with no range, and §5.7's
\* TtlWindow is an arithmetic claim (the window is maxTtl + 2S wherever created_at is put), so
\* the statement worth having is for EVERY non-negative time, cap, depth and skew. Under
\* `ConstInitOK` all of them are symbolic Int >= 0 and S is any S >= 0 -- strictly wider than
\* §5.5's 300 s cap, so a green there covers every legal peer. `ConstInitTLCDomain` reproduces
\* TLC's domain exactly (S = 1, MaxT = 5, the 0..2 ranges), which is the CORROBORATION half: the
\* same claims on the same finite set, by SMT rather than by enumeration. Its greens are implied
\* by ConstInitOK's; it is kept because its witnesses show the bounded Init is satisfiable.
\*
\* WHAT IT DOES NOT BUY: independence from the transcription. Same author, same reading of §5.7
\* as the TLC module; a shared misreading survives both (the 5th wall, docs/ASSURANCE-MAP.md).
\*
\* D11 -- IN THE MODEL: four of the caveat checks of check_delegation_caveats (unknown key,
\* no_delegation, max_delegation_depth, max_delegation_ttl incl. the null-expires_at branch and
\* the min(created_at, now + S) measure); §5.5's validity of the child link with no not_before
\* (created_at <= now + S; created_at < expires_at and now < expires_at + S when expires_at is
\* present); the unknown key's issuer-intended narrowing as an unreadable bit `sat`.
\* D11 -- NOT IN THE MODEL (tla/CaveatDeny.tla's boundary). The 0.8.3.42 non-map and type
\* denials: the inputs are typed, so neither failure is expressible. Signatures, linkage,
\* attenuation and revocation pass. One caveat-bearing parent: a chain is this check applied per
\* ancestor, and depth is given, not derived. not_before is absent, so start = created_at. The
\* parent's own lifetime is long enough not to bind (the "expires_at later than its parent's"
\* rule is not modeled). The verifier's reading is true time (A6 not modeled; S is the
\* allowance). The sender-side variant for a target-minted credential (expires_at - created_at,
\* no clock) is not modeled.
\* NEW to this port, and only widening: times, caps, depth and S range over all of Int >= 0
\* rather than TLC's finite ranges.
EXTENDS Integers

CONSTANTS
  \* @type: Int;
  S,
  \* @type: Int;
  MaxT,       \* TLC's time bound; read ONLY under Bounded
  \* @type: Bool;
  Open,       \* TRUE: the sentence B3 deletes governs (unknown keys ignored)
  \* @type: Bool;
  NoTtl,      \* NEG CONTROL when TRUE: the max_delegation_ttl check is skipped
  \* @type: Bool;
  Bounded     \* TRUE: restrict every Int field to TLC's range (ConstInitTLCDomain)

\* ENCODING REWRITE: the TLC module's single record variable `inp` (drawn from the finite record
\* set `Inputs`) becomes one variable per field. `Inputs` is a record set over 0..MaxT; with the
\* Int fields unbounded it is an infinite set Apalache cannot expand, and per-field `\E v \in Int`
\* is the skolemizable form (as in TwoClocksApalache). Field names are kept, so each property
\* below reads as the TLC one with `inp.` deleted.
VARIABLES
  \* @type: Bool;
  noDel,
  \* @type: Bool;
  hasDepth,
  \* @type: Int;
  maxDepth,
  \* @type: Bool;
  hasTtl,
  \* @type: Int;
  maxTtl,
  \* @type: Bool;
  unknown,
  \* @type: Bool;
  sat,
  \* @type: Int;
  depth,
  \* @type: Bool;
  hasExp,
  \* @type: Int;
  exp,
  \* @type: Int;
  created,
  \* @type: Int;
  now

\* @type: <<Bool, Bool, Int, Bool, Int, Bool, Bool, Int, Bool, Int, Int, Int>>;
vars == << noDel, hasDepth, maxDepth, hasTtl, maxTtl, unknown, sat, depth, hasExp, exp, created, now >>

\* The domain. ENCODING REWRITE: TLC's `Inputs` ranges (0..2, 0..MaxT) become `>= 0` always,
\* plus the TLC upper bounds only under Bounded. uint per the §5.7 field table.
Dom ==
  /\ maxDepth >= 0 /\ maxTtl >= 0 /\ depth >= 0
  /\ exp >= 0 /\ created >= 0 /\ now >= 0
  /\ Bounded =>
       /\ maxDepth <= 2 /\ maxTtl <= 2 /\ depth <= 2
       /\ exp <= MaxT /\ created <= MaxT /\ now <= MaxT

\* Fields meaningful only under their flag are pinned otherwise, removing duplicates. Verbatim.
Canon ==
  /\ ~hasDepth => maxDepth = 0
  /\ ~hasTtl => maxTtl = 0
  /\ ~unknown => sat = TRUE
  /\ ~hasExp => exp = 0

\* ENCODING REWRITE: TLC's `inp \in {i \in Inputs : Canon(i)}` becomes per-field existentials
\* (Apalache assigns each variable from its `\E ... : v = x`) followed by Dom /\ Canon as plain
\* constraints. Same set of states when Bounded; a superset of it otherwise.
Init ==
  /\ \E b \in BOOLEAN : noDel = b
  /\ \E b \in BOOLEAN : hasDepth = b
  /\ \E v \in Int : maxDepth = v
  /\ \E b \in BOOLEAN : hasTtl = b
  /\ \E v \in Int : maxTtl = v
  /\ \E b \in BOOLEAN : unknown = b
  /\ \E b \in BOOLEAN : sat = b
  /\ \E v \in Int : depth = v
  /\ \E b \in BOOLEAN : hasExp = b
  /\ \E v \in Int : exp = v
  /\ \E v \in Int : created = v
  /\ \E v \in Int : now = v
  /\ Dom
  /\ Canon

Next == UNCHANGED vars

\* @type: (Int, Int) => Int;
Min(a, b) == IF a < b THEN a ELSE b

CaveatsOK ==
  /\ ~(unknown /\ ~Open)
  /\ ~noDel
  /\ (hasDepth => depth < maxDepth)
  /\ (hasTtl /\ ~NoTtl =>
        /\ hasExp
        /\ exp - Min(created, now + S) <= maxTtl)

\* §5.5 with no not_before; a link with no expires_at has no end.
Valid ==
  /\ created <= now + S
  /\ (hasExp => (created < exp /\ now < exp + S))

Accepts == CaveatsOK /\ Valid

\* ENCODING REWRITE: TLC's `inp \in Inputs /\ Canon(inp)`; `Inputs` membership is Dom here.
TypeOK ==
  /\ noDel \in BOOLEAN /\ hasDepth \in BOOLEAN /\ hasTtl \in BOOLEAN
  /\ unknown \in BOOLEAN /\ sat \in BOOLEAN /\ hasExp \in BOOLEAN
  /\ Dom
  /\ Canon

\* ---------------- properties (names and bodies as tla/CaveatDeny.tla) ----------------
\* A narrowing the verifier cannot read is never escaped.
NoEscapeByUnknownKey == (Accepts /\ unknown) => sat
\* What the [MUST] says, directly.
UnknownKeyDenies == unknown => ~Accepts
\* max_delegation_depth is a count of further hops.
DepthHolds == (Accepts /\ hasDepth) => depth < maxDepth
\* max_delegation_ttl bounds the window the child is usable in to maxTtl + 2S, wherever the
\* delegate puts created_at: usable from created - S, and not at or past created + maxTtl + S.
TtlWindow ==
  (Accepts /\ hasTtl) =>
    (created <= now + S /\ now < created + maxTtl + S)
\* The field's own description, "Maximum lifetime (ms) for delegated capabilities", read as a
\* bound on when the child is used, measured from its created_at.
TtlAsLifetime == (Accepts /\ hasTtl) => now < created + maxTtl

\* ---------------- non-vacuity (asserted in order to be violated) ----------------
WitnessTtlAccepted == ~(Accepts /\ hasTtl)
WitnessDepthAccepted == ~(Accepts /\ hasDepth /\ maxDepth = 2 /\ depth = 1)

\* ---------------- constant inits ----------------
\* §5.7 as B3 leaves it, over every non-negative time, cap, depth and skew. MaxT is unread here.
ConstInitOK ==
  /\ S \in Int /\ S >= 0 /\ MaxT = 0 /\ Bounded = FALSE
  /\ Open = FALSE /\ NoTtl = FALSE

\* tla/CaveatDeny.cfg's constants and domain exactly: S = 1, MaxT = 5, ranges 0..2.
ConstInitTLCDomain ==
  /\ S = 1 /\ MaxT = 5 /\ Bounded = TRUE
  /\ Open = FALSE /\ NoTtl = FALSE

\* NEG CONTROL (tla/CaveatDenyNoTtlBug.cfg). The max_delegation_ttl check skipped. TtlWindow MUST
\* be violated.
ConstInitBugNoTtl ==
  /\ S \in Int /\ S >= 0 /\ MaxT = 0 /\ Bounded = FALSE
  /\ Open = FALSE /\ NoTtl = TRUE

\* CONTROL (tla/CaveatDenyOpen.cfg; was the FINDING that supported B3, folded at 0.8.3.41). The
\* open-typing sentence v0.8.3.39 carried and 0.8.3.41 deleted: an unknown caveat key not enforced.
\* NoEscapeByUnknownKey MUST be violated.
ConstInitFindingOpen ==
  /\ S \in Int /\ S >= 0 /\ S <= 300000 /\ MaxT = 0 /\ Bounded = FALSE
  /\ Open = TRUE /\ NoTtl = FALSE

\* FINDING (tla/CaveatDenyTtlAsLifetime.cfg; reading). Nothing is weakened -- ConstInitOK with S
\* held to §5.5's own cap (300 s, in ms as the field table's unit), so the counterexample is one
\* a legal peer exhibits. TtlAsLifetime MUST be violated.
ConstInitFinding ==
  /\ S \in Int /\ S >= 0 /\ S <= 300000 /\ MaxT = 0 /\ Bounded = FALSE
  /\ Open = FALSE /\ NoTtl = FALSE
====
