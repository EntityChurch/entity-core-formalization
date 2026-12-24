# PROPERTIES — what is PROVEN vs only MODELED (the honest scorecard)

**entity-core-formalization · v0.8.4**

This is the load-bearing honesty document for the release. A formal-methods repo
that overclaims is the worst kind of overclaim, so this states — per property,
exactly — the *strength* of each result and where it stops.

> **Which protocol: the `core` track, and only it.** `TRACKS.toml` declares **4 proof
> tracks** (`make trackcheck`); **all four are modeled** — `core`, `attestation`, `quorum` and
> `identity` — and every property below is a statement about **`core`**. The three extension
> tracks have their own grids in `docs/COVERAGE-MATRIX.md` §3c, §3d and §3e and are
> **deliberately not on this scorecard**: it is a PROVEN/MODELED scorecard, and **9 of 9**
> extension subjects have a second engine (every module on all three tracks, Apalache) while
> none has a third engine, none has a Spin encoding and none has a prover.
> *(This sentence said "five have a second engine … four are TLC-only" until 2026-09-09, in
> words rather than in the canonical `N of M` form. It went stale on 2026-09-08 and again on
> 2026-09-09, and neither `make enginecount` nor a grep for the number could see it — a
> paraphrase of a live claim is invisible to a search for the subject and to a search for the
> canonical words alike, which is exactly D15's fifth shape. It is a declared `enginecount`
> site now.)* Listing them here would
> put results of a different strength in the same table. Their findings are indexed in
> `docs/status/FINDINGS-INDEX.md`. **No track is `scoped` any more**, so the gate that refuses
> a model file on a scoped track has no subject in the live registry — which is worth knowing
> before anyone relies on it to keep an unpinned track off this page.
>
> *(This paragraph said "`core` is the only modeled one" and "nothing vendored" until
> 2026-09-07. Both were false when written — all three extension specs were already vendored
> — which is the ordinary way a preamble goes stale: nothing derives it and no gate reads it.
> `make trackcheck` checks the 4/3/1 inventory at four declared sites and this was not one of
> them.)*

> **Which spec version this scorecard is about.** Everything below is machine-checked
> against the SHA-pinned snapshot named by `spec-data/MODELING-PIN`, currently
> `spec-data/v0.8.5/` — the Entity Core Protocol at spec version **0.8.5**. Every live core
> model was re-validated against that text before the pin moved; the pin moved as the last
> step of that work, not the first. `make specdrift` reports the distance from the pin to the
> live spec and is the check that keeps this sentence true.
>
> **One file is not at the pin, and says so:** `tamarin/RevokeMech.spthy` still transcribes
> `spec-data/v0.8.2/` (declared in `TRACKS.toml` `[track.core.model_pins]`). It is
> non-terminating and outside the matrix by design (§C.5), and it has not been re-read since.
>
> *History, kept because it carries the lesson.* Until the 0.8.4 move this box named
> `spec-data/v0.8.2/`, and for most of that time the sentence was true of fewer files than it
> appeared to be: the core models were re-transcribed in waves — at `v0.8.2.25`, `v0.8.3.39`,
> `v0.8.3.41` and `v0.8.4` — each wave declared per file as an override of the pin, while the
> pin itself stayed put. Properties were added, renamed and retired along the way. Three
> subjects whose mechanisms left the text were **archived at the move — retired with the
> mechanism, not retracted**: `conn` (the v0.8.2 nonce-echo handshake), the replay half of
> `binding`, and `resolution-discard` (§1.8 mechanism (b) at `v0.8.2.25`). Each was true of
> the snapshot it names; `docs/archive/models/INDEX.md` is the record, and the retired results
> are listed in this document where they used to stand, in the past tense.

> **Frame, once, plainly:** this project is **design assurance, off the release
> critical path.** It machine-checks **models of the V8 design**, not the prose
> and not the code. It is **not** a claim that "the Entity Core Protocol is proven
> correct." It is a strong **demonstrator** — a complementary third leg beside
> Lean (authority logic) and validate-peer (impl conformance) — whose deepest
> assumption (spec↔model fidelity, the *5th wall*) **no tool here closes**.

## The three strengths of result, defined

| Tier | Meaning | Tools |
|---|---|---|
| **PROVEN (unbounded)** | Holds for **all** states / all N — a machine-checked **inductive proof** (`Init ⇒ Inv` and `Inv ∧ Next ⇒ Inv'`). Not "no counterexample found up to a bound" — *no counterexample can exist*. | Apalache (SMT/Z3) |
| **MODELED — bounded-exhaustive** | **Every** behaviour enumerated, but only at a **tight finite bound** (2 peers, 3–4 requests, small key sets). Sound within the bound; says nothing beyond it. | TLC, Spin |
| **MODELED — symbolic (Dolev-Yao)** | Holds against an **unbounded** active network attacker, but over **perfect symbolic crypto** (sign/verify are ideal primitives; no bit-level cryptanalysis). | Tamarin, ProVerif |

Every result below is additionally relative to the **5th wall**: it is a property
of the *model*, true only insofar as the model faithfully transcribes
`spec-data/v0.8.5/`. Each modeled element carries a V8 §-citation, each secure
result has a negative control that reproduces a *named, real* bug class, and each
module has a **non-vacuity witness** proving it reaches an interesting state at all —
that is the mitigation, not a closure. Human review against the vendored spec owns it.

---

## A. Concurrency / distributed correctness (TLA+ track)

### A1 — PROVEN unbounded (Apalache inductive): the eleven original concurrency and structural modules

These are the **safety** invariants of each module below, proven inductive — they hold in
every reachable state, for runs of any length, not just the enumerated ones (see *Unbounded
in STEPS, not in PEERS*, below). Every name in the table is a row of `tla/Makefile`'s
`APALACHE_GREEN`, with a closure row in `APALACHE_CLOSURE` wherever its strengthening is not
the invariant itself.

**Scope of this table.** It lists the modules this scorecard has carried since 0.8.2. Subjects
modeled since — `RevokeChain`, `TwoClocks`, `HashGrant` and `PreAuthBytes` (and `TokenReplace`, archived at the 0.8.4.13 pin move with the rule it modeled) —
also have inductive rows in `APALACHE_GREEN`, and several more have enumeration rows; they are
not restated here. `docs/CORROBORATION.md` is the per-subject ledger.

| Module | Invariant (operator) | Spec basis (v0.8.5) | What it proves |
|---|---|---|---|
| Revoke | `InvDet` (`VerdictFnOfLayer1`) | §5.10 | verdict is a function of Layer-1 only — no cross-peer/time leak |
| Revoke | `InvRev` (`RevokedNeverPasses`) | §5.1 | a revoked capability never produces a pass |
| Revoke | `InvEmpty` (`EmptyIntervalNeverPasses`) | §5.5 | an empty validity interval passes no verdict, at any time and any declared skew |
| Store | `InvRace` (`StoreRaceFree`) | §4.8 | concurrent admits cannot race the store past its gate |
| Store | `InvBound` (`ResourceBounded`) | §4.9(b) | the store stays within its admission bound |
| **Store** | **`InvUAF` (`NoUseAfterFree`)** | **§4.8 (0.8.1 RT-13a)** | **the content-store lifetime refcount never frees an entity under a live referrer** |
| Emit | `InvIff` (`EventIffRealWork`) | §6.10 | an event fires **iff** real work happened (no phantom/no-op events) |
| Emit | `InvType` (`EventTypeCorrect`) | v7.74 B2 | the emitted event type matches the work done |
| Register | `InvAuthz` (`NoUnauthorizedInstall`) | §6.2 | nothing is installed at a path the registrar's capability does not cover — at a `system/*` path exactly as anywhere else |
| Register | `InvAoN` (`RegisterAllOrNothing`) | §6.2 / §6.6 | a handler is dispatch-visible only once all five writes exist |
| **Reentry** | **`InvFrame` (`FramesNotInterleaved`)** | **§6.11(a′)** | **two frames' bytes never interleave on a pooled connection** |
| **Authority** | **`InvGrantless` / `InvEntry` / `InvResource` / `InvTarget`** | **§5.2** | **all four dispatch-authority rules** |
| **AuthoritySelect** | **`NoDeputySubstitution` / `CallerFacingNeedsCaller` / `Row1CeilingHolds` / `ServeBoundCeilsRow1` / `HandlerGrantIsAlwaysCeiling` / `MisclassificationCostsAvailabilityOnly` / `MisclassificationConfinedToDeclaredReach` / `NoStaleTokenAuthority` / `OwnBehalfNotSpuriouslyDenied` / `PeerRootNeverDenied` / `SubDispatchChecked`**, and under the empty-bound constants **`EmptyBoundServesNothing` / `EmptyGrantActsForNoOne`** | **§6.8** | **WHICH authority the handler-level check consults: all three rows, the discriminator and both readings §6.8 names as NOT the test, row 1's serve-bound ceiling, a declared `max_scope` giving the property up only on the paths it adds, an empty grant acting for no one, and (since 0.8.5) every sub-dispatch checked, the peer-root state ending at the dispatch the peer makes** |
| **Bounds** | **`InvBrake` / `InvCount` / `InvCodes`** | **§5.9 / §4.10(b)** | **depth brake before TTL; single decrement; distinct reason strings — over SYMBOLIC constants** |
| **Core** | **`InvComposed`** | **all of the above, together** | **the composed whole-protocol safety conjunction** |
| **ConnCodes** | **`PreAdmissionRefusalIsCoded` / `NoSilentDrop` / `NoBareCloseOnly` / `OutOfScopeIsNoByte` / `ResponseRootIsDiscarded` / `RefusalCodeMatchesCause` / `CauseMajorOrder` / `FramingIsNotEcf` / `RequestCarriage` / `NoCloseWithAdmittedInFlight`** | **§4.11** | **an in-scope pre-admission refusal is a coded frame, never a silent drop or a bare close; out of scope (before the responder's first frame; a frame that is neither an `authenticate` nor pipelined behind one before establishment; and, since 0.8.4, any frame failing size, nesting depth or framing before establishment) no coded frame is written; a response-rooted frame is discarded, not answered; one frame, one code, chosen cause-major; a receive-boundary refusal carries no `request`, a later one names the envelope; no close with an admitted request in flight** |
| **Bootstrap** | **`InvAllOrNothing` / `InvRegGate` / `InvConnect`** | **§6.9** | **nothing dispatch-visible before all its facets exist; registration only after all three bootstrap handlers do; connect pre-authorized** |

**Retired from this table — true of the snapshot named, and no longer a statement about the pin:**

| Module | Invariant | True of | Why it left |
|---|---|---|---|
| Conn | `Inv` (`HelloImpliesNonce ∧ NoEstablishWithoutNonce`) — no connection established without the issued-nonce handshake | `v0.8.2` | the nonce-echo mechanism left the text at 0.8.3.26; the model was archived at the 0.8.4 move (`docs/archive/models/conn/`) |
| Register | `Inv` (`SafeSys ∧ NoUserAtSystem`) — no user-installed handler at a `system/*` path | `v0.8.2` | §6.2 withdrew the `system/*` guard at 0.8.2.13 and now places *"no additional constraint on the `system/*` prefix"*; replaced by `NoUnauthorizedInstall`, the check the text says was underneath it |
| ConnCodes | `ReasonCodesDistinct` / `StatusMatchesCode` — §4.7's connect-handshake codes, over both readings of the contested pre-hello cell | `v0.8.2` (contested cell); `v0.8.2.25` (ruled) | `invalid_nonce` and `connection_sequence_error` were retired at 0.8.3.26 (*"Implementations MUST NOT emit either"*); the module was re-transcribed to §4.11 at `v0.8.3.39`. §D.1 is the finding this half produced |

These deserve a note:

- **`ConnCodes` and `Bootstrap` exist because the coverage grid was wrong about them.**
  §4.7 was listed as an Apalache-only result and §6.9 as a TLC-only one; in fact **neither was
  modeled at all** — §4.7's sole mention in the repo was the far end of a section range in one
  comment, and both of §6.9's were disclaimers saying bootstrap is not modeled
  (`docs/COVERAGE-MATRIX.md` §3a). Both went onto all three engines, and modeling §4.7
  surfaced the spec contradiction in §D.1. `ConnCodes`'s subject has since moved: its §4.7 half
  left with the codes it modeled, and it now transcribes §4.11's pre-admission refusals.
- **`ConnCodes` once proved its invariants over a SYMBOLIC `PreHelloAuthRow`** (at `v0.8.2`),
  ranging over both readings the spec's two clauses then permitted rather than one chosen
  reading, with the §4.6-step-1 property deliberately *not* in the inductive invariant because
  it was false under one of the two assignments — which was the finding. The contested cell is
  gone from the text and the constant from the model. **What the module carries as a reading
  now is `PipeAnswered`** — a frame pipelined behind an accepted `authenticate` — and the two
  readings are graded against each other as finding rows, not proven: §D.4.
- **`Core`'s `InvComposed` was the last deferred item in the repo.** It had been carried
  since Phase 1 as "consciously deferred, lowest value" on the reasoning that each invariant
  is proven separately and Spin corroborates the deadlock. That does not survive scrutiny:
  proving the conjuncts in separate modules is exactly what a *composition* invariant is
  not, and the deadlock in question is liveness, which Apalache cannot prove either way.
  **Nothing is deferred now.**
- **`Bounds` is proved over SYMBOLIC constants**, constrained only by §5.9's ratio condition
  rather than fixed at one triple. Since §5.9 makes the numbers explicitly non-normative and
  states the requirement as a property, this is the result shape the clause actually asks
  for: it holds for every conforming deployment, not for our chosen 16/4/2.
- The strengthening for the three `Store` invariants is `RefcountSound` — the counter equals
  the live-referrer set and a key is in the store exactly while it has one. `NoUseAfterFree`
  is an immediate corollary, which is precisely why the synchronized discipline is safe and
  the split read-modify-write is not.

**Unbounded in STEPS, not in PEERS.** Every Apalache result here fixes the peer/request set
and proves the invariant for runs of any length over it. "Unbounded" invites the wrong
reading and is worth stating plainly.

*This paragraph read "fixes the peer/request set (`Peers = {A,B}`)" until 2026-09-06, which
had been false since 2026-08-30.* `Reentry` and `Core` take `CONSTANT N` and dispatch on a
directed ring; `ReentryApalache` and `CoreApalache` prove `FramesNotInterleaved` and
`InvComposed` **inductive at N = 3** as well as N = 2 (`tla/CoreApalache.tla`), and Spin
re-encodes both at 3 via `-DNPEERS`. The remaining nine modules in the table above do fix their sets. The
correction understates nothing and overstates nothing now, but it is worth noticing which
direction it was wrong in: **the stale claim made this repo look weaker than it was**, which
is the direction nobody re-reads a document to catch.

Reproduce: `make -C tla apalache-green` (each: base case length 0 + inductive step length 1).

### A2 — MODELED, bounded-exhaustive (TLC + Spin): everything, incl. ALL liveness

At the tight bound (2 peers — the faithful worst case; the Class-G reentry deadlock
is deterministic at N=2), TLC enumerates every interleaving over the **11 modules of A1**,
and Spin **independently re-encodes 10 of them** — every one but `AuthoritySelect`, which is
on TLC and Apalache only — from the spec (a different formalism — explicit-state Promela —
agreeing corroborates the transcription). At v0.8.0 Spin covered 6 of them and the composed
`Core` model had no independent encoding at all; the 0.8.2 audit closed that. The second gate
audit added `ConnCodes` (then §4.7, now §4.11) and `Bootstrap` (§6.9), both on all three
engines from the day they landed. Until the 0.8.4 move a twelfth module, `Conn` (the v0.8.2
handshake), was on all three as well; it is archived with its mechanism (see the pin box).

- **Safety** at the bound: all of A1 **plus** the composed 2-peer `Core` model
  (deadlock-free establish→request→revoke), plus the two modules added at 0.8.2:
  - **`Authority`** (§5.2) — the three-valued dispatch authority, the resource-check
    binding, and the no-resource-inheritance rule.
  - **`AuthoritySelect`** (§6.8) — which authority the
    *handler-level* check runs against. ⛔ **Read it beside `Authority` and not as more of it:**
    `Authority` is the DISPATCH-level check (§5.2 `check_permission`) and asks *is this dispatch
    authorized*; this one is §6.3 `check_path_permission` and asks *whose authority is being
    spent on this path*. Two questions, two modules, deliberately — and two `docs/CORROBORATION.md`
    subjects. *(Until the 0.8.4 move this module sat off the pin, at `v0.8.2.25` and later
    `v0.8.3.41`, because the rule it models does not exist at `spec-data/v0.8.2`; that was also
    a reason the two subjects were kept apart. Both are at the pin now; the two questions are
    still two.)* ⭐ Its sharpest claim is not a transcription: `MisclassificationCostsAvailabilityOnly`
    quantifies over all three readings of §6.8's discriminator and says the ceiling is what makes
    every wrong answer fail closed — which is why `P-10` argues the ceiling is load-bearing rather
    than hygiene. **What it does NOT cover:** the `handler_pattern` frame (that is `P-6`/`D28`,
    open), the §5.4 matcher (Lean's), and any claim that a chain's origins are consistent along it
    (`docs/LEAN-SEAM.md` **O25**, OPEN).
  - **`Bounds`** (§5.9/§4.10) — TTL versus continuation `chain_depth` as distinct
    magnitudes, single-decrement TTL accounting, and distinct reason strings.
- **Liveness — bounded only, by nature** (Apalache does safety/induction by
  construction, so liveness stays TLC+Spin at the bound): deadlock-freedom,
  stall-freedom, eventual settling, revocation convergence, emit progress. *These
  are MODELED, not PROVEN-unbounded.*
- **Negative controls with teeth:** TLC, Apalache and Spin defect variants (`TLC_NEG`,
  `APALACHE_NEG`, `SPIN_NEG`), each of which **must** be caught, for its declared reason —
  Class-G deadlock, **frame interleaving**, serve-before-establishment, store race,
  **refcount use-after-free**, admission-bound breach, §5.1 revocation-ignored, **unbounded
  revocation propagation**, §5.10 determinism-leak, an empty validity interval accepted, emit
  mis-fire, marker-type, registration partial-residue, an **unauthorized install**, a signature
  removed by `unregister`, **both Option-collapse defaults for the dispatch authority**,
  **sub-dispatch gate skip**, **resource inheritance**, the handler-level deputy substitutions
  §6.8 names, **equal TTL/depth magnitudes**, **TTL double-count**, **shared reason string**,
  §4.11's dropped, bare-closed, mis-ordered and over-answered refusals, and the liveness
  controls. Their per-table sizes are counted in `docs/STATUS.md`'s slice table, which `make
  runcount` checks; they are not restated here. *(Retired with their models: the v0.8.2
  handshake-ordering controls, archived with `Conn`, and the `system/*`-guard-removal control,
  which became conformant behaviour when §6.2 withdrew the guard.)*
- **Non-vacuity witnesses (new at 0.8.2, nine then, one per module): every module in
  `TLC_GREEN` now carries at least one** (`TLC_WITNESS`). Each is an invariant asserted *in
  order to be violated*; the violation exhibits the interesting state. See §C.4 — this closes
  a gap that stood open from Phase 1.

Reproduce: `make -C tla tlc-green`, `make -C spin green`; full gate `make matrix`.

---

## B. Active-attacker protocol security (Tamarin / ProVerif track)

### B1 — MODELED, symbolic Dolev-Yao (unbounded sessions, perfect crypto): the capability-layer theories

Two independent provers in lockstep: every theory in the table below is in both `PV_GREEN` and
`TM_GREEN` (`tamarin/Makefile`), graded per query and per lemma against the declared verdict
tables `PV_EXPECT` / `TM_EXPECT`. Unbounded in sessions/attacker behaviour; crypto is ideal.

**Scope of this table.** It lists the capability-layer theories this scorecard has carried
since 0.8.2. The provers' green tables also carry theories added since — `ExpiryNoSkew` (the
S = 0 companion of `Expiry`), the session theories `EcsSession`, `EcsSessionDialedPeer`,
`PlainSession`, `PlainSessionDialedPeer` and `CrossBinding`, and `CarriedRequest` — some on
ProVerif only (`EcsSessionDialedPeer`, `CrossBinding`). They are not restated here;
`docs/CORROBORATION.md` is the per-subject ledger.

> **Retired at the 0.8.4 move: no-replay.** Until then both provers proved it — Tamarin inside
> `Binding.spthy` as the `no_replay` lemma, under a `NoReplay` restriction (a verifier seen-set
> over every request's nonce); ProVerif, which cannot use that idiom because its `get/else
> insert` tables are not atomic under replication, in a separate theory, `BindingReplay.pv`, as
> an **injective correspondence** over a challenge-response handshake. That was the whole of the
> once-quoted "one more ProVerif theory than Tamarin" difference: packaging, not coverage.
> At-most-once left the core with `once` at 0.8.3.40, and `spec-data/v0.8.4` §4.2a says a core
> peer *"MUST NOT refuse a request because it repeats one it has answered"*, so a seen-set
> verifier is a model of a mechanism the core does not have. The restriction, the lemma,
> `BindingReplay.pv` and their controls are archived (`docs/archive/models/binding-replay/`):
> **retired with the mechanism, not retracted** — `no_replay` was true of the model it was proved
> in, at `v0.8.2`. `binding` is now proved **without** the restriction, and a run without it
> had already shown that `binding` never rested on it.
>
> *History worth keeping from that subject:* the second gate audit found that
> `BindingReplayBug.spthy` — the negative control for Tamarin's `no_replay` — was **on disk but
> in no gate list**, so `no_replay` was a green lemma the reports quoted with **no control
> running anywhere in the matrix**. The control was fine when run, and went into `TM_NEG`.
>
> The one *genuine* tool asymmetry in this repo is `RevokeMech` (§C.5).

| Theory | Property | § cited by the theory |
|---|---|---|
| Unforge | capability unforgeability | §5.5 · §7.3 |
| NoEscalation | no privilege escalation via attenuation | §5.5 · §5.6 |
| Binding | grantee binding: a request is accepted only under its author's signature and a capability granted to that author | §5.2 |
| Caveats | caveat enforcement under an attacker | §5.7 · §2.10 |
| DepthBound / DeepChain / DeepChainN | delegation-depth bound; deep cross-peer frame integrity | §5.5 · §5.5a · §5.7 |
| Expiry | expiry honored against an attacker | §5.5 · §5.6 · §5.7 · §5.10 |
| **Malformed** | **an unrepresentable temporal field is refused, never read as absent** | **§5.6 (0.8.1 CAP-6a) · §5.2 · §5.10** |
| **ChainTopology** | **cross-peer provenance holds at a NON-ISSUING third-party verifier** | **§5.8 · §5.5a · §5.2** |
| Multisig / MultisigKN | K-of-N threshold cannot be bypassed | §3.6 · §5.5 |
| Revoke | revocation under an active attacker, at every link of the chain | §5.1 · §5.2 · §6.2 |
| PersistentRecheck | no "trusted-forever" fail-open; re-check persists | §6.8 · §5.1 · §5.2 |
| ⭐ **Resolution** | **RESOLUTION INTEGRITY — no chain link is accepted without its granter's key, when the adversary controls the `included` map's ADDRESSES as well as its terms, under §1.8 item 1's one mechanism: bind every key at the receive boundary** | **§1.8 item 1 · §3.1 · §5.2 · §5.5** |

*The section column is the set each theory's own header cites at `v0.8.4`. Until the 0.8.4
move it was a hand-written "V8 basis" and had drifted from the theories in several rows
(`Binding` was listed at §5.6, `Caveats` at §5.5, `Multisig` at §5.7); it is now read off the
files rather than recalled.*

**Retired from this table — true of the snapshot named:** `BindingReplay` (no replay, §5.6, at
`v0.8.2`; above), and `ResolutionDiscard` (§1.8 item 1 mechanism (b), *discard the wire key and
address by a validated `content_hash`*, at `v0.8.2.25`; below).

⭐ **On `Resolution` and what it says about every row above it.** Every other theory in this
table takes capabilities, signatures and identities as **terms** off `In(...)`: the verifier
destructures what it received, so *"resolve entity by address"* has no representation and there
is no address to forge. That abstraction was **undeclared** until 2026-09-14, when
`entity-core-protocol` `0.8.2.23` closed a capability and identity forgery that exploited
exactly it — **enabled by text that was in our pin** (§3.1's map-key MUST, with no enforcing
operation and no vector). It is `docs/LEAN-SEAM.md` **O23**, and it is why §D.1's retraction
**R13** exists.

`Resolution.{pv,spthy}` is the theory here that gives the adversary the ADDRESS. Read two
things in this order. **(1)** The forgery is *exhibited*: `ResolutionBug` removes ONE of five key
bindings — at `included[leaf.data.granter]` — and the adversary mints a leaf off an observed
chain with every address-level check in §5.5 passing, because every address in the envelope is
the honest one and only the *entity the map answers with* is substituted. The honest granter's
key is never used. **(2)** §1.8 item 1's mechanism — at `v0.8.4` the one mechanism, *bind every
key at the receive boundary*, referenced or not — closes it, on both provers.

*History, at `v0.8.2.25`.* §1.8 then named **two** conformant mechanisms, (a) bind the key and
(b) discard it and address by a validated `content_hash`, and this subject carried one theory
per mechanism: `ResolutionDiscard.{pv,spthy}` proved that (b) closes the forgery too, and
`ResolutionDiscardBug` — the control §1.8 asked for in words and nobody had run — showed (b)
with item 1 skipped at **one of five** ingresses falsified by the same attack, one level down,
and **wire-indistinguishable** from its green twin: the two mechanisms were not equally robust
to partial adoption. That was routed upstream (`docs/outbox/ROUTING-2026-09-16-a-*`), and
0.8.3.27 made binding every key THE mechanism and called discarding *"not conformant"*. The
(b) theories were archived at the 0.8.4 move (`docs/archive/models/resolution-discard/`) —
**retired with the mechanism, not retracted**; they were true of `v0.8.2.25`.

⛔ **What this does NOT extend to the other rows of the table. One row carries the
indirection; every other row still abstracts it**, so O23 stays OPEN and every other active-attacker
result in this document remains conditional on it. Nor does it reach §5.5's **multi-sig** arms,
whose per-constituent `included[candidate]` lookups are in the same defect's class and are
modeled nowhere.

**On `ChainTopology` and what it says about `DeepChain`.** `DeepChain`/`DeepChainN`
prove the §5.5a granter-frame property with the verifier seated as the **root issuer**.
Those results are sound for the property they claim, but in that topology the root frame
and the verifier frame are the same peer, so a defect that canonicalizes against the root
is indistinguishable from correct behaviour — the local identity-collapse §5.8 names.
`ChainTopology` separates root / granter / grantee / verifier into four distinct peers and
adds the lemma `DeepChain` structurally cannot state. Its negative control confirms the
asymmetry: canonicalizing against the root frame leaves the verifier-namespace lemma
**still true** while falsifying the root-namespace one. `DeepChain` is not retracted; it is
**not sufficient on its own**, and that is now recorded rather than assumed.

Reproduce: `make -C tamarin green`; `make -C tamarin neg` runs every bug control in `PV_NEG` /
`TM_NEG`, each graded against its declared verdicts (`PV_NEG_EXPECT` / `TM_NEG_EXPECT`).

---

## C. What is NOT proven here (the walls — stated, not hidden)

1. **Spec↔model fidelity — the 5th wall (deepest).** Every result above is a
   property of a *model*. No tool closes this; the two-paradigm agreement (Spin
   independent encoding + Apalache unbounded, both matching TLC; ProVerif+Tamarin
   lockstep) **narrows** it substantially but they could share a misreading of the spec.
   **Human review against `spec-data/v0.8.5/` owns this.**
   *This is not hypothetical:* during the 0.8.2 work the ProVerif/Tamarin lockstep caught
   a real defect in a hand-written Tamarin lemma (a `pkW` variable never bound to the
   verifier, so the lemma said far less than it appeared to). The cross-check earned its
   keep on the modeller, which is the failure mode it exists for.
2. **Verdict interior + crypto.** §5.4 attenuation arithmetic is **Lean's** (abstract
   predicate / function symbol here); sign/verify are perfect symbolic primitives.
   Same trust boundaries Lean takes as axioms — not re-proven here.
3. **Liveness is bounded-only** (see A2). Safety is lifted to unbounded by Apalache;
   liveness is not.
3a. **The subjects that rest on one engine or none are named rather than inferred.** *(This
   heading said "Nine subjects" from 2026-09-09; the number below is the gate's.)*
   `docs/CORROBORATION.md` is the ledger and `make enginecount` is its gate (D16, added
   2026-09-09): per subject, which engines have a **green** on it, derived from the gate tables
   rather than from which files exist. **47 of 54** subjects carry two or more; the seven that do
   not are on `core`: `revokemech` (zero — genuinely non-terminating, excluded from the matrix by
   design), `withdrawal` and `path-peers` (TLC only) and `typed-link` (ProVerif only) — models of
   three core proposals written before they folded at 0.8.4.10, each with its second engine next —
   `carried-response` (ProVerif only), a model of the `-M` draft written before it folded at 0.8.4.19, and `grant-union` (TLC only, with an unbounded Lean theorem outside the matrix), a model of the `-P` draft written before it folded at 0.8.4.16, and `mint-depth` (TLC only, with an unbounded Lean theorem outside the matrix), a model of the `-N` draft written before it folded at 0.8.4.18. Eight gained their second engine on 2026-11-28, all against `spec-data/v0.8.3.39/`:
   Apalache for `revoke-chain`, `pre-auth-bytes` (both inductive), `request-reach`,
   `caveat-deny`, `frame-canon`, `refusal-order` and `core-refinement` (T4's classifier), and
   Tamarin for `plain-session` — what each adds is in `docs/CORROBORATION.md`. `token-replace`, added 2026-11-27 on TLC alone, gained its Apalache port
   the same day; it left at 0.8.4.13 with §4.2's replace-revoke rule (0.8.4.10: "A mint revokes nothing"), as `once` left earlier, which is no longer a subject either: §4.2b was removed from the core at
   0.8.3.40 and its models archived, their results **retired with the mechanism, not retracted**;
   `two-clocks` and `hash-grant` gained theirs on 2026-11-28, and `carried-request` its Tamarin
   theory.
   **No extension subject is single-engine as of 2026-09-09.**
   **`identityprocess` was the fourth until 2026-09-09**, when the port that closed it produced
   two findings (N3, N4) by lifting its single-arrival domain rather than by re-checking its
   invariants — the fourth consecutive time that has happened (`docs/LEAN-SEAM.md` O22).
   **`identityrecovery` was the fifth until 2026-09-09**, and it was ranked first to fix because
   the §9.4 compromise-recovery result is a *negative-reachability* claim — the shape with the
   highest vacuity risk this repo publishes. `tla/IdentityRecoveryApalache.tla` now carries it,
   inductively; `identityprocess` is next and `docs/LEAN-SEAM.md` O22 says where to point it.
   Read any one-engine result as a hypothesis with a machine behind it.
   *And read the counterpart from wall 1 above:* a second engine narrows the search, not the
   transcription. Two model checkers over one `.tla` file share its reading of the spec.
4. **Vacuity — all three thin positives now retired, and the gap instrumented.**
   - *Retired at 0.8.2:* `Store`'s store-cardinality conjunct was **vacuous** — the model
     held a single key while asserting a bound of 2, so `Cardinality(store) ≤ MaxStore`
     could not fail, and the Apalache port made it explicit as `store ⊆ {"k"}`. The store
     is now multi-key (3 keys against a bound of 2) and the bound is discharged by
     refcount correctness, so it is a real obligation with a control that breaks it.
   - *Retired after 0.8.2:* `Reentry`'s and `Core`'s `StoreBounded` were inherited **vacuous
     conjuncts** — one literal key written once against a bound ≥ 1, so no behaviour of
     either model could violate them — and `Core`'s was carried into the composed
     `CoreApalache.ComposedSafety`, making that conjunction look one term stronger than it
     was. The Spin counterpart was worse: `core.pml` wrote the store through a **saturating**
     increment that clamped at `MAXKEYS` and then asserted `store[q] <= MAXKEYS`, so the
     assertion was enforced by the statement three lines above it. They are **removed**, not
     given teeth: the bound only has content under repeated dispatch or multi-key writes,
     which these models structurally do not do, so making it falsifiable would mean importing
     `Store`'s machinery and duplicating an owner. `Store`'s `ResourceBounded` is the real
     §4.8/§4.9(b) obligation. Declared as a structural exclusion in each model's header —
     this had been disclosed as vacuous twice without being fixed.
   - *~~Still standing:~~ **RETIRED 2026-09-06**, and the retirement is a run rather than a
     rewrite.* `Register`'s correct-model atomicity was **near-tautological**: the five §6.2
     writes landed in one assignment, so `tree[h] \in {{}, FACETS}` restated the assignment and
     could not fail. All the teeth were on the control side.

     The four non-committing facets now land **one per transition, in any order**, with the
     fifth write and the §6.6 index publish as a single atomic **commit point** — and the
     teardown mirrors it. So `RegisterAllOrNothing` and `IndexMatchesTree` hold because of a
     *discipline*, not because no other state exists.

     **`RegisterSeqWitness` is the proof that this is real, and it is the sharpest form the
     evidence could take: it asserts the PRE-0.8.3 invariant, and requires it to be VIOLATED.**
     The old positive is now false — the tree does reach `{"manifest"}` — while the properties
     that matter still hold. A "sequenced" model whose sequence is never reached would be the
     same vacuity in new source code, and only a violated reachability assertion rules that out.

     Two consequences worth stating rather than absorbing:
     - **`NoPartialResidue` is now scoped to *settled* handlers.** A partial tree in flight is
       the model working; a partial tree at rest is the defect. §6.2's claim is about what a
       handler comes to rest in.
     - **`RegisterAtomicBug` now fails on `RegisterAllOrNothing`, not `NoPartialResidue`** — in
       TLC *and* in Spin, which is the cross-check agreeing. That is the defect the control's
       own header names ("a half-built handler is dispatch-visible without its grant"); the old
       verdict was an incidental side effect of the collapsed-write shape. A control failing
       for its stated reason rather than a neighbouring one is D13's whole point.

     **And the property got stronger, not just honest.** `RegisterAllOrNothing` is now proven
     **inductive (unbounded in steps)** by Apalache — which was not worth doing before, because
     proving a tautology unbounded proves nothing. It carries its own negative control
     (`ConstInitBugAoN`), since an inductive invariant with no control is the same trap one
     level up. **No thin positive remains.**
   - *A trap in the tooling, recorded:* a bounded Apalache negative control that is too
     SHORT to reach its defect reports `NoError` — textually identical to "the invariant
     holds". One control was observed passing at length 4 and failing at 5. Lengths in
     `tla/Makefile` now carry margin.
   - *The gate believed a tool that said otherwise.* **Tamarin exits 0 when every lemma
     verifies even if its own wellformedness checks failed** — printing `WARNING: N
     wellformedness check failed! The analysis results might be wrong!` and returning
     success. Four green theories were shipping that warning, unread, and the negative-control
     target captured prover output and echoed only a verdict line, so a warning from a
     *control* was invisible even in scrollback. Two were real: `DeepChainN`'s `DelegateB`
     had a **free variable in its rule conclusion** (the delegatee `gC`, never bound by any
     premise — the sibling rule `DelegateA` binds its own correctly), and `Malformed` used
     `Repr` at **two arities** (an arity-0 action label colliding with the arity-1 fact
     `!Repr(x)` that carries the whole §5.6 representability encoding). Both fixed; the other
     two were `!PkA(pk(~skA))` premises binding a secret key derivable from nothing. A
     wellformedness failure is now a **build failure** in both `tamarin-green` and
     `tamarin-neg`. This is the same family as the two entries above: *a tool telling us the
     result might be wrong, reported as a green.*
   - *Negative controls now assert WHY they fail, not just that they do.* `tlc-neg` graded on
     TLC's exit status with output discarded — and TLC exits non-zero for a parse or semantic
     error exactly as it does for a caught defect, so a control broken by a typo, or one that
     had drifted onto a *different* property than the one it targets, scored `ok (failed as
     required)`. Every row of `TLC_NEG` now carries the exact verdict line it must produce
     (30 of them at the time) and a mismatch is a build failure. `spin/Makefile` likewise now requires a
     positive `errors: N` count from a control (absence of `errors: 0` is not evidence a
     defect was caught — a compile failure produces neither) and an explicit `errors: 0` from
     a green run.
   - *…and the same fix then had to be applied to the four graders that pass had not touched.*
     Fixing three of five graders left **62 of the 203 runs** still graded by a criterion that
     cannot distinguish the outcome it claims to check. Found by asking of each target, not
     just `tlc-neg`, *"what exactly does this assert, and what else satisfies it?"*:
     - **`proverif-green` asserted nothing** (15 runs). It graded on ProVerif's exit status —
       and **ProVerif exits 0 with a false query**, a fact written in the comment on the
       target directly below it and never applied here. Confirmed: `UnforgeBug.pv` reports
       `RESULT … is false.` and exits `0`. An attack found against any of the 15 secure
       theories would have reported green.
     - **`proverif-neg`'s criterion was met by the secure theory** (15 runs). It required "at
       least one `RESULT … is false`". But ProVerif reports a **reachable** event as a
       *falsified* `not event(…)` query — which is how a non-vacuity witness passes — and 13
       of the 15 secure theories carry one. Secure `Revoke.pv` satisfies the criterion its own
       negative control was graded by, so for 13 of 15 rows "ok (query falsified)" said
       nothing about the security query.
     - **`apalache-neg` and `tlc-witness` graded on exit status with output discarded** (15 +
       9 runs) — verbatim the `tlc-neg` defect, in the two targets the earlier pass did not
       open. Apalache exits `255` on a configuration error and `12` on a counterexample; TLC
       exits `151` on an undefined invariant. Both were scored as "the control caught its
       defect". Confirmed by pointing one of each at a nonexistent operator: both passed.
       That `tlc-witness` was among them is the sharpest form of the problem — the witnesses
       exist *to rule out vacuity*, and were themselves graded by a criterion a broken config
       satisfies.

     Both provers are now graded against **declared verdict tables** (`PV_EXPECT`,
     `PV_NEG_EXPECT`, `TM_EXPECT`, `TM_NEG_EXPECT`): every query and every lemma of every
     theory states the verdict it must produce, and the run must produce **exactly that set —
     no more, no less**, so a query silently added or dropped fails the build. The
     green-versus-control distinction now lives entirely in the declared verdicts, which is
     what makes "a control that failed for the wrong reason" detectable at all.
     `apalache-neg` must see `EXITCODE: ERROR (12)`, not merely a non-zero exit;
     `tlc-witness` must see its own witness invariant named in the violation.
     **None of the underlying verdicts moved** — all 203 were re-derived by hand and match
     what these reports claim. What was wrong was the gate's ability to notice if they ever
     stopped matching.

     *The full grader inventory, so the class is closed rather than sampled* (docs/DISCIPLINE-CHARTER.md D14 —
     the finding is what made that discipline necessary). Seventeen targets decide the 1280 runs.

     **This table carries no run counts, deliberately — corrected 2026-09-07.** It used to,
     and they were stale: `tlc-neg` sat at 40 against a real 45, `tlc-green` at 15 against 24,
     through several matrix growths. The header even claimed they were "re-derived from the
     gate tables, not carried forward", which is how a duplicated number reads right up until
     someone checks it. The per-target counts have exactly one canonical home — the slice
     table in `docs/STATUS.md`, which **`make runcount` checks row by row** against the gate
     tables. A second copy here could only ever be a hand-maintained shadow of a gated number,
     which is the failure this very item is about. What this table owns is the last column.

     | Target | Grades on |
     |---|---|
     | `tlc-green` | TLC's **completion line** *and* a cfg that declares at least one `INVARIANT`/`PROPERTY` — exit status alone is satisfied by a cfg that checks nothing, which TLC reports with the same success text |
     | `tlc-neg` | declared verdict line per row |
     | `tlc-witness` | declared violation line per row |
     | `tlc-finding` | declared violation line per row, on a model with **nothing weakened** — added 2026-09-07. Grades identically to `tlc-neg` and means the opposite: a green is not a toothless control but a spec defect fixed upstream, and the row must then be *retired* rather than repaired. The target says so in its own failure message |
     | `apalache-green` | Apalache exit status (every row × base + inductive step) — fail-safe: a green slice wants success, so a tool error correctly fails the build |
     | `apalache-neg` | `EXITCODE: ERROR (12)`, not merely non-zero |
     | `spin green` | explicit `errors: 0` |
     | `spin neg` | the declared pan failure signature, matched against the `pan:N:` error line — a positive `errors: N` alone cannot tell a caught assertion from a deadlock |
     | `proverif-green` | `PV_EXPECT`, per query |
     | `proverif-neg` | `PV_NEG_EXPECT`, per query |
     | `tamarin-green` / `-neg` | `TM_EXPECT` / `TM_NEG_EXPECT`, per lemma, + wellformedness |

     Several further targets grade a **number or a claim** rather than a run, and are counted
     in no matrix total because they verify no model: `make coverage` (the coverage claim
     against the models' own `§`-citations, and since 2026-09-07 the coverage pair at every
     declared prose site); **`make runcount`** (this table's own totals, derived from the gate
     tables, failing when a declared site disagrees); `make ledgercount`; `make trackcheck`;
     `make specfreeze`; and `make leanseam`. `make driftclaim` is deliberately in neither
     `check` nor `matrix` — its input is a sibling repo's tree, so a gate that runs on our
     diffs cannot see it go stale.

     *A twelfth through fifteenth target, in a tier of their own* — `make lean`, **12 runs**,
     excluded from `make matrix`'s total because they need an `entity-core-keystone` checkout
     that a bare clone does not have (`docs/LEAN-SEAM.md` §7). *(This said "excluded from the
     277" until 2026-09-16 — a live figure stated in a paraphrase `make runcount` does not
     match, stale through every increment to 641. The subject is named here and the value is
     the gate's.)*

     | Target | Runs | Grades on |
     |---|---|---|
     | `leanproof` | 1 | the **axiom set** of EVERY `#print axioms` gate against `lean/proof-gate.expect`, in both directions, + every ledger-pinned theorem present + no undeclared warning + the image's Lean == keystone's `lean-toolchain` pin |
     | `leanproof-neg` | 5 | the declared reason codes per control **and the declarations each names** — `SORRY_AX`, `UNTRUSTED_AXIOM`, `MISSING_GATE` (declaration-level and file-level), `BUILD_ERROR` pinned to its error kind. Graded on counts alone in its first draft; that is below the standard `TM_NEG_EXPECT` set, and the session audit corrected it |
     | `leanlemma` | 1 | **our own** Lean results about the peer's definitions (`lean/lemmas/`, the A-31 star-free theorem and the K2 differential): the axiom set of every gate under our namespace, the `#eval` output **one-to-one** against `lean/lemma-gate.expect`, and every declared prose site still stating a figure the sweep produces |
     | `leanlemma-neg` | 5 | `sorry`, broken proof, deleted gate line, a **narrowed differential input set** (`neg-eval`, which reports a perfectly clean sweep about a smaller question), and `neg-site`, which perturbs the declared prose sites in memory three ways |

     **Why `leanlemma` is a separate target from `leanproof` and not extra rows in it.** They are
     two different claims about two different trees. `leanproof`'s subject is *keystone's* proofs;
     folding ours in would mean a typo of ours turns red the one gate whose whole job is reporting
     movement in a tree we do not control. The number above (**12**) is **not derived by
     `make runcount`** — the lean tier is outside its `DERIVATION` by construction, because its
     input is a sibling checkout — so it is a hand-maintained figure in a repo that has been wrong
     about hand-maintained figures four times. Stated here rather than left implicit.

     Why not `lake build`'s exit status, which is what keystone's own documentation calls the
     proof check: **it exits 0 with a `sorry` in the proof** (a `sorry` is a warning in Lean,
     and lake still prints `Build completed successfully`), and exits 0 with a hand-written
     `axiom` substituted for a proof, with no warning at all. Only a proof that fails to
     type-check exits non-zero. All three were built and observed.

     The two "fail-safe" rows are the ones where grading on exit status is *sound*: a green
     slice wants the run to succeed, so any failure — verification or tool — correctly fails
     the build. The direction matters. Exit-status grading is unsound only where a **failure**
     is the expected outcome, which is precisely where all four defects were. `spin -a`'s
     `>/dev/null` in `spin neg` was checked and is in the sound direction too (exit 1 on a
     parse error, no `pan.c` emitted, `|| exit 1` catches it).
   - *Three negative controls break the honest path as well as the property — now declared.*
     Pinning Tamarin's verdicts per lemma surfaced something `grep -q falsified` had been
     absorbing: `ChainTopologyBug`, `DeepChainBug` and `DeepChainNBug` each report
     `falsified - no trace found` on their own `exists-trace` reachability lemma. The
     security lemma is genuinely falsified in all three, so they do have teeth — but in a
     variant where the legitimate protocol run no longer exists. For `ChainTopologyBug` that
     is the *expected* consequence of the injected defect (canonicalizing against the root
     frame moves which namespace is authorized, so the grantee's own namespace stops being
     reachable — the same flip its ProVerif twin shows, and the asymmetry §B1 describes). For
     `DeepChainBug`/`DeepChainNBug` the honest chain dies at **2 steps**, which makes those
     two the weakest controls in the prover matrix: a defect that breaks the model is a
     weaker demonstration than a defect that breaks only the property. Declared in
     `TM_NEG_EXPECT` so it is a stated property of those controls rather than something the
     gate silently absorbs. Narrowing them is on the work-list; it is not done.
   - *Two ProVerif theories had no non-vacuity query at all* — `Unforge.pv` and `Binding.pv`,
     whose Tamarin twins both carry an `accepted_reachable` `exists-trace` lemma. Both are
     pure correspondence lemmas ("accepted ⇒ issued"), which a model that can never accept
     satisfies **vacuously**. The flagship unforgeability result was the un-witnessed one.
     Queries added; both fire (`is false` = the honest path is reachable), so the lockstep is
     now symmetric on non-vacuity as well as on the security property.
   - *The general gap, now closed:* the TLA+ track had **no non-vacuity assertions at
     all**, unlike ProVerif's reachability queries — a trivially-inert model would have
     reported the same green as a working one. Every TLC module now carries a **witness
     config** asserting an invariant that MUST be violated; `make -C tla tlc-witness`
     fails loudly if any witnessed state becomes unreachable.
5. **One irreducible tool asymmetry:** mechanistic linear-token revocation
   (`RevokeMech`) does **not terminate** in Tamarin — it stays ProVerif's lane; Tamarin
   uses the terminating trace-restriction idiom. Documented tool-capability finding,
   not a modeling gap. (`RevokeMech` is excluded from `make check`; run by hand with a
   kill switch.) It is also the **one core model file not at the pin**: it still transcribes
   `spec-data/v0.8.2/` (a `model_pins` row in `TRACKS.toml`), because it has not been re-read
   since, and nothing in the matrix depends on it.
6. **Code, not modeled.** Hostile-byte rejection (malformed/oversized CBOR, protocol
   confusion) is the **fuzzing + adversarial-authz follow-on**, not this project.
   validate-peer (keystone) owns "impl conforms." Note the boundary carefully for
   §5.6 CAP-6a: `Malformed` proves the *verifier's disposition* of an unrepresentable
   temporal field; the CBOR decode that produces it is not modeled.
7. **The async extension protocols are not modeled.** `EXTENSION-CONTINUATION/
   -SUBSCRIPTION/-COMPUTE` are not vendored; only the core properties governing them are
   modeled (§6.8 re-check, and now §5.8's conformance topology and §5.9's continuation
   depth brake). Those three are **Phase 3, gated on vendoring**. Not a claim about
   extensions generally: `attestation`, `quorum` and `identity` are all modeled tracks of
   their own since 2026-09-07.
8. **§6.11(a′) is proved per-connection *and* composed — the receiver's decode is the
   wall.** Frame-write atomicity is modeled in `Reentry` (TLC + Apalache) and `reentry.pml`
   (Spin), **and** in the composed `Core` model, where it is checked against interleavings
   involving §5.1 revocation and the §4.2 connection lifecycle that `Reentry` structurally
   lacks. The composed result is a **corroboration** — same verdict, no new violation path,
   and the `CoreFrameBug` counterexample is the same client-vs-own-server frame race — but
   that is a measured outcome, not a predicted one. *An earlier revision of this entry said
   `Core` deliberately did not carry (a′) because doing so "would duplicate `Reentry`
   without producing an interleaving `Reentry` cannot already exhibit." That was a claim
   about what a model would do, asserted without running it; it is retracted.* What remains
   genuinely outside every (a′) result is **the receiver's decode**: the models prove the
   writes do not interleave, not the decoder that would fail if they did.
9. **Peers are fixed — at 2 *and* 3 for `Reentry` and `Core`, and at one fixed set (or none)
   in every other module.** *(This heading said "at 2 for nine modules" when A1's table was the
   whole TLA+ track; it no longer is, and a count here would be one more figure no gate reads.)*
   The Apalache results are unbounded in *steps*, never in *peers*. `Reentry` and `Core`
   take `CONSTANT N` on a directed ring and are checked at both bounds on all three engines,
   which is what reaches the 3-cycle deadlock class two peers cannot form; the ring is still
   **one topology**, so a peer with several counterparties or several concurrent outbound
   requests is not modeled anywhere. A defect that first appears at 4 peers, or at 3 on a
   non-ring graph, is outside every result in this document.
   *(This item said "Every model — TLC, Spin and Apalache alike — fixes the peer set at 2"
   until 2026-09-06. It had been false since the N=3 work landed on 2026-08-30 — a stale
   claim in the load-bearing honesty document, found while adding item 10 rather than by any
   gate. `make coverage` and `make runcount` check the section set and the run total; **no
   gate reads a prose sentence about a bound**, and this is what that hole looks like.)*

10. **The composition is checked, and it carries no component property.** `Core` is the
    composed whole-protocol model; its components are the subsystem modules. Until 2026-09-06
    nothing related them and the ledger recorded that as row T4. They are related by an explicit
    mapping (`tla/RefMap.tla`), and the measured answer is narrow: **`Core` is not a refinement
    of any component** — it performs the whole §4.1/§4.6 establishment in one step, and it has
    no counterpart for the store's refcount, referrer set, write critical section or admission
    state. Re-measured at `v0.8.3.39` (2026-11-28) against §4.11's model, **none of the fourteen
    component invariants checked under the mapping is carried; every one is manufactured by
    the mapping itself** (`tla/CoreMapFree.tla` and its Apalache port, one graded run per
    verdict). At `v0.8.2` one was carried — the client-side dispatch wait of the since-retired
    `Conn` model, which is not a rule of `v0.8.3.39` — and that result is retired with the
    mechanism, not retracted.

    So: "the composed model is checked and the components are checked" does **not** mean the
    composition is verified, and this is the wall that says by how much. `Core`'s own
    invariants are unaffected — they hold, with controls and a witness, exactly as before, and
    the one it carries about establishment, `ServeNeedsEstablished`, is its own.
    Full statement and the per-invariant table: `docs/LEAN-SEAM.md` row T4.

---

## D. Findings routed upstream (`entity-core-protocol`, `entity-system-architecture`)

Per repo discipline any defect is a proposal/review-note in the repo that owns the text —
`entity-core-protocol` for the core spec, with `entity-system-architecture` carrying the folds —
**never a spec edit here.**

1. ✅ **CLOSED AND BANKED 2026-09-15 — the ruling landed and the models now transcribe it.**
   `0.8.2.1` (FM-1) narrowed row 10's parenthetical exactly as argued below — at `.25` the row
   reads *"**Not** a pre-hello `authenticate` (see below)"* and a following paragraph pins the
   input to 401 by §4.2, §4.6 step 1 and row 6. `tla/ConnCodes.tla`, `tla/ConnCodesApalache.tla`
   and `spin/conncodes.pml` are retargeted to `spec-data/v0.8.2.25`, so the contested-cell
   constant is gone and `ConnCodesSeqReadingBug` is an ordinary injected defect.

   *Since then, at `v0.8.3.39`:* the codes this finding was about left the text —
   §4.7 now reads *"Retired (0.8.3.26): `invalid_nonce` and `connection_sequence_error`"* and
   *"Implementations MUST NOT emit either"* — and the §4.7 half of `ConnCodes` left with them; the
   module now transcribes §4.11 (§A1). The constants and controls the original finding names
   below (`PreHelloAuthRow` / `PREHELLO_ROW`, `ConnCodesSeqReadingBug`, `ConstInitSeqReading`,
   `-DSEQREADING`) were removed with that half. They ran at `v0.8.2` and `v0.8.2.25`; the
   reproduce line below is a record of that, not a command that works at the pin.

   ⭐ **A FINDING ROW RETIRES BY BEING OVERTAKEN, AND THIS ONE EXPOSED A FILING ERROR ON THE WAY
   OUT.** `tla/Makefile`'s `TLC_FINDING` table exists because a finding row and a negative
   control grade identically and mean opposite things on a green — a green on a control means
   *the property has no teeth*, a green on a finding means *the defect was fixed upstream, retire
   the row*. That table was created 2026-09-07 for the attestation track. **This row, which is
   the shape the table was written for and predates it, was never moved into it** — it sat in
   `TLC_NEG` under a header whose sentence was false of it, for eight days. D14's own rule
   (*enumerate the class, do not fix the instance*) missed by the session that wrote it. It is
   correctly filed now without being moved, because the spec moved instead: at `.25` it really is
   an ordinary control. **A row that was misfiled and is now correctly filed by an upstream fix
   is the hardest kind to notice — nothing was ever red.**

   ⚠ **The census and the ruling's own two corrections stand unchanged** — our source census was
   upheld exactly; our *remedy* and our *impact argument* were not, and that is still the record
   this repo cites when it argues that a finding is three separable things. The original finding
   follows, unedited.

   **§4.7's error-code table contradicts itself — and §4.6 step 1 — on the same input.**
   *This is the first finding here that is a genuine defect in the spec text rather than a
   boundary worth stating, and it is the only one machine-exhibited by all three TLA+-track
   engines.* An `authenticate` frame arriving before any hello nonce has been issued is named
   explicitly by **eight** normative sites across two published documents, which disagree on
   the code **and** the status class. The four we found and modeled:

   | Site | Says | Code | Status |
   |---|---|---|---|
   | §4.6 step 1 (Nonce-echo, normative) | "A mismatch — **or an `authenticate` received before any hello nonce was issued** — MUST be rejected with status 401 `invalid_nonce`." | `invalid_nonce` | **401** |
   | §4.7 table **row 6** | "Nonce mismatch / absent / **pre-hello** (§4.6 step 1)" | `invalid_nonce` | **401** |
   | §4.7 table **row 10** | "Out-of-order operation (**e.g., authenticate before hello**)" | `connection_sequence_error` | **400** |
   | §5.2a verdict-to-status enumeration | "Connect-time (§4.6) \| Nonce mismatch" — **drops "absent / pre-hello" entirely** | `invalid_nonce` | **401** |

   **Review in the sibling repo found four more, and one of them changes the remedy.** §6.12
   names §4.7 as the code-namespace home for connection errors — it delegates to the site that
   answers twice. §9.1 lists §4.2's ordering enforcement and §4.7's code contract as separate
   conformance MUSTs without reconciling them. `ENTITY-CORE-MACHINE-SPEC` §6.4 carries a second,
   **stale** copy of the §4.7 table with no `invalid_nonce` row at all — published, and
   contradicting row 6 by omission. And **§4.2** says *"the connection handler MUST enforce
   ordering: `hello` before `authenticate`"* — a normative MUST naming this exact input, with
   no status and no code.

   The two conflicting rows are **in the same table**, so "follow §4.7" is not a well-defined
   position: an implementer reading it top-to-bottom hits row 6, then row 10 four rows later.
   *(This entry previously framed the defect as §4.6 vs §4.7 row 10. That is true but weaker,
   and it points at the wrong fix — row 6 already defers to §4.6 by citation and the
   contradiction survives anyway. The defect is row 10's parenthetical in isolation, which
   makes the remedy four words rather than a two-section reconciliation.)*

   All are MUSTs. §4.7's preamble then forbids the divergence it creates: the table is "a
   normative MUST-emit contract ... an impl that collapses several of these to one code, **or
   returns a different status**, is non-conformant". So whichever row an implementation
   follows, the other one calls it non-conformant — and the disagreement lands on
   `result.data.code`, the exact field §4.7 says "clients key error handling off". 401 and
   400 are also different *classes*: one is the authentication boundary (§4.6), the other is
   a client-correctable structural error. A client that retries on 400 and re-authenticates
   on 401 behaves differently against two conformant peers.

   **This is not hypothetical — the divergence is shipped, and it is wider than we first
   reported.** Our contribution was a **source read** of the 46-peer keystone cohort plus the
   three ground-up implementations (2026-08-30), which found four distinct behaviours. Both
   siblings then went further, and the current count is **six**:

   | Behaviour | Where | n | Source |
   |---|---|---|---|
   | `401 invalid_nonce` — row 6 / §4.6, conformant under the ruling | keystone cohort | **38** | measured |
   | `400 connection_sequence_error` — row 10 | keystone cohort | **6** | measured |
   | `401 authentication_failed` | keystone cohort (`prolog`) | 1 | measured |
   | `409 connection_sequence_error` — a status in no clause | `entity-core-go` | 1 | source read |
   | `400 handshake_failed` — a code absent from the whole corpus | `entity-core-rust` | 1 | source read |
   | `400 bad_request` — a code in no §4.7 row | `entity-core-py` | 1 | source read, **corrected** |

   Two corrections to what this document previously published, both from the sibling repos and
   both recorded rather than silently absorbed:

   - **`entity-core-py` is not conformant.** We reported it emitting `401 invalid_nonce` by
     fall-through. There *is* a pre-hello branch — `handle_connect_authenticate` raises before
     any nonce comparison — and that raise carries no `code`, so `ConnectError`'s own
     `"bad_request"` default reaches the wire. A fifth behaviour, found in review of our draft.
   - **The cohort split is measured now, not read.** `entity-core-keystone` built the probe our
     packet said did not exist and ran it against 45 of 46 peers (`csharp` is unbuildable
     offline). Our source read was **upheld** — zero disagreements across the 34 peers we
     committed to — and all 11 we could not resolve from source are now resolved, which is
     where the 29 becomes 38 and where `prolog`'s sixth behaviour appears.

   **And the measurement produced a finding a source read could not, which weakens an argument
   we made.** Every peer was also asked the same `authenticate` *after* a valid hello. Only the
   6 in the 400 column answer differently. The other 39 give the same answer either way: they
   never model the pre-hello case at all, they reach the nonce check and find nothing to match.
   So the 38–6 split is **not 38 implementations endorsing row 6** — it is 6 that decided
   something and 38 that got row 6's answer for free because it is the cheaper path. Cohort
   weight is much weaker than it looks, and this repo cited that census as impact. *(The general
   form is worth carrying: when a census counts implementations agreeing, check whether the
   agreeing ones **decided**. An answer reached by fall-through is not a vote.)*

   Nothing caught any of it because `validate-peer` has **no probe that sends `authenticate`
   before `hello`**, and cites §4.7 nowhere in `connectivity`: §4.7 declares ten MUST-emit rows
   and roughly one is gated. Per-peer attribution and the hand-off checklist are carried in an
   internal routing packet; the finding, the evidence and the disposition are stated in full here.

   Two conformant readings, so the models check **both** rather than picking one: the row
   assignment for a pre-hello `authenticate` is a constant (`PreHelloAuthRow` /
   `PREHELLO_ROW`), and the §4.7 reading violates §4.6 step 1 transcribed as an invariant.
   Reproduce — the only control in this repo whose "defect" is a conformant reading of the
   spec rather than something injected:
   `tla/ConnCodesSeqReadingBug.cfg` (TLC) · `ConstInitSeqReading` (Apalache) ·
   `make verify MODEL=conncodes DEFS=-DSEQREADING` (Spin).

   **Disposition: adopted and ruled — the direction we proposed, by a larger edit than we
   proposed.** The finding is now a live proposal in `entity-core-protocol`
   (`PROPOSAL-CONNECT-ERROR-CODE-RECONCILIATION`), which adopts our draft and **rules 401
   `invalid_nonce`**: §4.6 step 1 is the more specific and more recently hardened clause, §4.7
   row 6 already cites it, and the 401 classification matches the other two step-failures
   (`authentication_failed`, `identity_mismatch`).

   **Our suggested remedy — "narrow row 10's parenthetical alone, four words" — was right about
   row 10 and incomplete about the spec, and the reason is §4.2**, one of the four sites we did
   not carry. An implementer reads §4.2's *"MUST enforce ordering: `hello` before
   `authenticate`"*, goes to §4.7 for a code, and finds row 10's *"out-of-order operation"* — a
   near-verbatim lexical match for the words §4.2 just used. That is a clean derivation from two
   normative sentences, and it lands on 400. **The six peers in the 400 column did not skip row
   6; they followed §4.2 into row 10.** So narrowing row 10 alone breaks the chain without
   repairing it: §4.2's ordering MUST would then point at no §4.7 row at all, leaving a
   normative MUST with no wire consequence a peer can emit. The adopted proposal therefore
   carries five items, two of them required and new, and also repairs the stale MACHINE-SPEC
   §6.4 copy. §5.2a's half-copy and the §3.3/§4.7/§5.2a precedence question, which we flagged
   rather than proposed, are carried there too.

   *This is the useful shape of the outcome, and it is worth keeping: the models exhibited a
   real contradiction and got the direction right; the sibling that owns the text found the
   mechanism, and the sibling that owns the cohort measured what we had only read. Neither
   correction was available from inside this repo.*

2. **§5.9 recommended TTL/`chain_depth` ratio has zero margin at worst-case fan-out.**
   §5.9 requires the ratio be "chosen so the deterministic depth brake engages before the
   TTL backstop **under the peer's worst-case sub-dispatch fan-out**", and recommends 8×
   (seed 512 at ceiling 64). `Bounds` shows the property needs
   `ceiling × worst_case_fanout` **strictly less than** the seed: at exact equality the
   final causal level spends the last of the TTL and the backstop fires on the step the
   brake would have. A deployment that takes the recommended 8× seed *and* has a
   worst-case fan-out of 8 therefore has no margin. This is **not** a claim the default
   is wrong — §5.9 explicitly puts the choice on the deployment — but the boundary is
   worth stating where operators will read it. Reproduce: `BoundsRatioBug.cfg`.
3. **§5.8's topology rule is load-bearing for this repo's own prior results.** See §B1:
   the pre-0.8.2 `DeepChain` models sit in exactly the same-peer topology §5.8 says cannot
   witness a cross-peer seam. Recorded as a note on modeling practice for anyone building
   cross-peer chain-construction tests, not as a spec defect.

4. **OPEN (new at 0.8.4) — §4.11 disagrees with itself on a frame pipelined behind an
   ACCEPTED `authenticate`.** Two consecutive sentences of `spec-data/v0.8.4` §4.11:

   | Sentence | Says | For a refused EXECUTE pipelined behind an accepted `authenticate`, before establishment |
   |---|---|---|
   | the scope sentence | *"This section's coded-frame obligation applies on an established session, and to `authenticate` and what is pipelined behind it."* | answered with a coded refusal |
   | the next sentence | *"… every frame before establishment other than an `authenticate` within those bounds ends the session with no byte (§4.2; 0.8.3.42)."* | no byte — it is not an `authenticate` |

   The 0.8.3.42 fold (released as 0.8.4) added the second sentence to carve size and
   nesting-depth refusals out of §4.11 before establishment; as worded it also reaches every
   pipelined frame, which the first sentence still covers. `tla/ConnCodes.tla` carries the
   reading as the constant `PipeAnswered` (TRUE in the green configuration — the transcription
   since 0.8.3.26) and asserts each sentence as written, as its own invariant:
   `PipelinedPreEstAnswered` (the scope sentence) and `PreEstNonAuthNoByte` (the next). **Each
   reading violates the other sentence**, so no responder satisfies both:

   - `ConnCodesPipeAnswered` — reading the scope sentence (`PipeAnswered = TRUE`) violates
     `PreEstNonAuthNoByte`;
   - `ConnCodesPipeNoByte` — reading the next sentence (`PipeAnswered = FALSE`) violates
     `PipelinedPreEstAnswered`.

   Both are rows of `tla/Makefile`'s `TLC_FINDING` table, graded by `make matrix` on the declared
   violation; a green on either means the text was reconciled, and the row is then retired.
   Not a claim about which reading is right: the remedy is the text owner's. **Disposition:
   OPEN** — addressed to `entity-system-architecture` and `entity-core-protocol`.

5. **OPEN (new at 0.8.4) — §4.7's emission sentence answers a frame §4.2 ends with no byte.**

   | Site | Says |
   |---|---|
   | §4.7, after the table | *"The responder MUST emit the coded error EXECUTE_RESPONSE before any close it chooses on any of the above"* — and the refusal order's step 1 is *"**Pre-admission** — every §4.11 cause"* |
   | §4.2 (with §4.11's carve-out) | *"A frame refused before establishment for its size (§4.10(a), (g)) or its nesting depth (§4.10(d)) ends the session with no byte, whatever the frame"* |

   An `authenticate` refused before establishment for its size or nesting depth fails a §4.11
   cause, so §4.7's sentence obliges a coded refusal for it; §4.2 says it is answered with no
   byte, *"whatever the frame"*. `tla/RefusalOrder.tla` reads the two as written: its invariant
   `PreAdmAgreesWithOrderAfterHello` — §4.7's emission sentence and §4.11 agreeing on a
   pre-admission refusal after the responder's first frame — held at `v0.8.3.41`, where the
   carve-out did not exist, and is violated at the pin. The finding row is
   `RefusalOrderBoundAnswered`, in `TLC_FINDING`, graded by `make matrix`. Its green companion,
   `PreAdmAgreesWithOrderAfterHelloInBounds` (the same invariant with the size/depth class left
   out), confines the disagreement to that class. It is the same shape as the standing finding
   row `RefusalOrderBeforeHello` — §4.7's emission sentence reaching a frame another section
   ends with no byte, there before the responder's first frame. **Disposition: OPEN** —
   addressed to `entity-system-architecture` and `entity-core-protocol`.

**At `v0.8.2`, otherwise none new**: the models re-derived the known Class-G reentry deadlock (already
fixed) and otherwise found the 0.8.2 design admits no deadlock, frame interleaving, store
race, refcount use-after-free, resource leak, registration partial-residue, emit mis-fire,
Layer-1 verdict leak, grantless-sub-dispatch authorization, or — under an active attacker —
forgery, escalation, replay, deep frame confusion, threshold bypass, temporal fail-open, or
trusted-forever fail-open, at the modeled bound.

*At the pin, `v0.8.4`:* the models assert the same list, less **replay** — at-most-once is not a
core mechanism at `v0.8.4`, and the no-replay result was retired with it (§B1) — and with
the findings above, §D.4 and §D.5, new. Whether each holds is what `make matrix` grades; this
document does not restate its outcome.

> ⛔ **AND "AT THE MODELED BOUND" IS DOING MORE WORK IN THAT SENTENCE THAN A READER CAN SEE —
> corrected 2026-09-14, and the correction is kept beside the claim rather than replacing it.**
> On 2026-09-14 `entity-core-protocol` `0.8.2.23` closed a **capability and identity forgery**
> in the pinned design: every authority lookup resolved an entity through a wire-supplied
> `envelope.included` map key that nothing verified, so an observer of any capability chain
> could mint a leaf off it, up to the parent's scope, **without the grantee's key**. The
> enabling obligation — §3.1's *"The content_hash MUST match the map key"* — is in
> `spec-data/v0.8.2`, with no enforcing operation and no vector.
>
> **The sentence above is true and it is not the sentence a reader takes from it.** The bound
> it points at never mentioned entity resolution, because **no model here represents the
> address→entity indirection at all**: the prover theories take capabilities and chain links
> as terms, so there is no address to forge (on that date `content_hash` occurred **0** times
> across the 60 files in `tamarin/`). That is not a limit that was disclosed and accepted; it was undisclosed
> until this date. It is booked as `docs/LEAN-SEAM.md` **O23**, measured that day as part of
> 266 of the then 365 UNEXAMINED (at today's `v0.8.5` pin **78 of 629 core obligations are
> UNEXAMINED**, `make obligations`), and audited in
> `docs/status/AUDIT-2026-09-14-THE-DENOMINATOR-WAS-OUR-OWN-CITATIONS.md`.
>
> **Read every "admits no X" in this document as "no model here exhibits X", and read the
> model's domain before believing the second form covers the first.**

*Section-by-section coverage, what each engine can and cannot do, and every bound:
`docs/COVERAGE-MATRIX.md` — the best starting point for a new reader.
Full narrative + the re-verification matrix: `docs/FINAL-ASSURANCE-SUMMARY.md`.
Cross-check detail: `docs/CROSSCHECK-RESULTS.md`. Per-property commands: the
`tla/` and `tamarin/` FORMALIZATION-REPORTs.*
