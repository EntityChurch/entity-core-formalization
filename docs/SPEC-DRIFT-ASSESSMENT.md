# Spec-drift assessment — the pin vs the live spec

> **2026-12-22 — the core is pinned at `spec-data/v0.8.5/`, the live spec, and `make specdrift`
> reports **no drift**.** 0.8.5 is the 0.8.4.20 text under its release number. It moved there from 0.8.4.18
> across two folds: `-M` (0.8.4.19: a caller accepts a response under the key whose derived `peer_id` is the
> request's `audience`; `validate` descends; `put` has a stated result) and `-C` rows 57–70 (0.8.4.20: the peer's
> own act ends at the dispatch it makes; the serve bound is never type-tested; a propagation bound is a
> commitment a peer MAY make). Thirteen cited sections moved. Nearly every model cites a moved section for a
> clause that did not move, and no proven property, refuted control or witness changed verdict.
> `tamarin/CarriedResponse.pv` had modeled the `-M` rule before it folded and matches it. `tla/AuthoritySelect.tla`
> admitted a sub-dispatch labelled as the peer's own act and checked nothing about it, which the 0.8.4.20 text
> rules out; it now excludes that state, with a property, a control and a witness. `tla/Revoke.tla`'s
> no-bound configuration is now a conformant peer, relabelled. `validate`, `put`'s result and `revoke` of
> `ZERO_HASH` are not modeled.
>
> **2026-12-21 — the core was pinned at `spec-data/v0.8.4.18/`, then the live spec.** It moved there from 0.8.4.17 across one fold, `-N`: a mint at a caller's request is
> judged as a delegation from the presented capability (§6.2, §5.7, §4.4). One cited section moved, §6.2, and
> no model's verdict moved with it: `tla/MintDepth.tla` had checked the rule before it folded, and no other
> model carries a delegation caveat.
>
> **2026-12-20 — the core was pinned at `spec-data/v0.8.4.17/`, then the live spec.** It moved there from 0.8.4.13 across four folds (0.8.4.14 to 0.8.4.17), after every
> live core model had been read against the newer text. The one before, 2026-12-09, moved it from 0.8.4 to
> 0.8.4.13 the same way. Ten cited sections moved across the four folds, and no model's verdict moved with
> them. The extension tracks' drift is unchanged, held while those specs are redesigned upstream, and
> measured in the table in §0.
>
> **2026-12-02 — the core was pinned at `spec-data/v0.8.4/`, then the live spec, with no drift
> measured.** Every live core model was read against 0.8.4 before the pin moved; the
> distance this document measured is closed for `core`, and everything below is the record of
> what it cost while open. The models that contradicted moved text are archived with their
> mechanisms (`docs/archive/models/INDEX.md`). The extension tracks' drift is unchanged and
> measured in the table in §0.
>
> **2026-11-27 — the live protocol was 0.8.3.39, and the per-section reading below is OF 0.8.2.32.**
> The models were pinned at `spec-data/v0.8.2/`, and the drift gate then reported 7 of 8 cited
> sections moved. `spec-data/v0.8.3.39/` (with `channels/`) is vendored for re-validation;
> the re-validation gives every model a verdict against that text, and that per-model verdict
> supersedes a per-section reading at this distance. **Several moved sections now contradict a
> model**, by reading and not yet by a run: the connection mechanism `Conn`, the §4.7 half of
> `ConnCodes` and `BindingReplay` model was retired at 0.8.3.26, `ResolutionDiscard`'s at
> 0.8.3.27, and `Register`'s `NoUserAtSystem` has contradicted §6.2 since 0.8.2.13 — which the
> §1 reading below missed, inside the 0.8.2.32 text it measured. The three extension specs are
> marked Draft and under redesign upstream; their drift is measured in the table below and
> their models are not being re-targeted.
>
> **Until 2026-11-27 — the pin was behind, and this document was the measurement.** The models were
> pinned at `spec-data/v0.8.2/`; the live protocol was **0.8.2.32**, and the drift gate then
> reported fifteen of 29 cited sections moved. §1 below is that measurement, taken 2026-09-06
> and re-derived **seven times since** — twice on 2026-09-09, again on 2026-09-10, on
> 2026-09-12, on **2026-09-14**, on **2026-09-15**, and again on **2026-09-17**, because the
> upstream repo committed **0.8.2.15 through 0.8.2.32** across that window — **fourteen
> separate commits, two of them while this document was being edited.**
>
> ⭐ **The 2026-09-17 re-derivation moved the VERSION and not the COUNT, and that is the whole
> finding.** `0.8.2.31` and `0.8.2.32` changed **§9.1 and nothing else** — 10 lines between them,
> the version header included — and **no model here cites §9.1**, so the cited-section count is
> **15 of 29** before and after. `make driftclaim` fired anyway, correctly, on the eight sites
> that name the live version: this repo added `check_live_version` on 2026-09-09 precisely
> because nine sites once said `0.8.2.11` while it was `0.8.2.15` with the gate green on an
> unchanged count. **The facet that moved is the one that was added after it moved silently
> once.**
>
> ⭐ **AND WHAT `0.8.2.31` PUT IN §9.1 IS THE RULE THIS REPO MODELED THE SAME DAY.** The
> conformance floor's authority-selection row had published *"selected by WHO NAMED THE PATH …
> handler-derived → the executing handler's own grant"* — the discriminator **§6.8 corrected at
> 0.8.2.22** — for eight revisions, in the MUST-implement list an implementer builds from.
> `.31` corrects it to *"whether the access serves a live caller's request"* and states row 1's
> conjunction in as many words: *"the caller's verified capability AND the executing handler's
> own grant, and BOTH MUST pass."* **That is `P-9`'s subject arriving in a fourth home**, and
> `P-9` is unaffected by it: §6.3's `check_path_permission` still takes **one** `authority`, and
> §6.3 is byte-identical. The floor gained the conjunction; the arity did not move. **`P-10`'s
> ceiling is what that conjunction IS**, so the row now published to implementers is the reading
> our finding rows measured as fail-closed.
>
> ⛔ **§6.3 and §6.8 are byte-identical between `spec-data/v0.8.2.25/` and live `0.8.2.32`** —
> checked by section span against the live text on 2026-09-17, not assumed from the count. The
> `P-9`/`P-10` packet and `tla/AuthoritySelect.tla`'s transcription both survive `.31` and `.32`
> intact. *This is the check D15's fifteenth shape exists to force: when the drift gate fires,
> re-read the ARGUMENT and not only the number the gate names.*
>
> ⚠ **§1d is the one to read if you are picking up work.** The sixteenth section is **§4.10**,
> and unlike every other row here the movement is an *invitation*: 0.8.2.25's new **§4.11**
> states the pre-admission refusal as one invariant, and its multiplexed arm is a concurrency
> claim that `entity-system-architecture` records as never having been driven by any
> instrument. ⛔ **That clause is STALE as of 2026-09-15 — `entity-core-go` drove it, 3-way,
> and their probe's own limits are now the better argument; see `docs/STATUS.md` §Next and
> `docs/LEAN-SEAM.md` O24. The conclusion (this is modelable surface we should take) survives;
> its stated reason does not.** This is the first drift row in this document that is **more modelable surface
> rather than more unmodeled surface**, and the distinction matters for sequencing.
>
> ⚠ **READ §1c FIRST.** The fifteenth section is **§5.5**, the most-cited section in this
> repo (39 model files), and it moved because 0.8.2.23 closed a **capability and identity
> forgery**. Unlike every other row in this document, that one is not *"new surface we have
> not modeled"* — the obligation it enforces was **in our pin all along**, in §3.1, and no
> model here represents the mechanism it protects. `spec-data/v0.8.2.24/` is vendored for
> the re-check; the pin has **not** moved. The audit is
> `docs/status/AUDIT-2026-09-14-THE-DENOMINATOR-WAS-OUR-OWN-CITATIONS.md`. §1a classifies the two sections
> 0.8.2.16 added; **§1b classifies the two that 0.8.2.20/21 added — §5.4 and §6.8 — and it is
> the section to read, because both had been recorded in this document as `unchanged` inside
> arguments that leaned on their being unchanged.** 0.8.2.19 added a twelfth, **§5.8**, whose entire delta is **one backtick**: it is
> the sharpest example on record of this document's own standing limit — *a section-touch count is
> not a semantic delta* — and it is left in the count rather than filtered out, because the moment
> this measurement starts deciding which movements are "real" it stops being reproducible.
> §0 is the **per-track** table, new on 2026-09-09 and the reason
> this document had been telling one quarter of the truth. §2 onward is the previous cycle's
> — 0.8.0 vs 0.8.2, since resolved — kept because the method is the reusable part and because
> a repo that deletes its last drift record has no way to show the pattern is normal rather
> than alarming.

---

# 0. All four tracks — the measurement that did not exist until 2026-09-09

**`make specdrift` measured `core` and only `core` for the life of the tool.** It had no
`--track` flag: `spec-data/MODELING-PIN` and `track_models(root, "core")` were hard-wired.
When three extension tracks were promoted on 2026-09-07 it silently became a **one-of-four**
gate, and by 2026-09-09 **all three extension pins had drifted from live with every gate in
this repo green.** That is the `runcount` two-group-regex failure in a second tool — a
per-track gate that does not name every track is a per-SOME-tracks gate — and it is the reason
`measured_tracks()` now *derives* the list from `TRACKS.toml` and fails on a modeled track it
does not read.

| Track | Pin | Live tree | Files | Cited § moved |
|---|---|---|---|---|
| `core` | `spec-data/v0.8.4` | `entity-core-protocol/specs` (0.8.4) | 0 differ | `make specdrift` reports **no drift** — the pin moved to the release text on 2026-12-02, after every cited section was read against it (§1 below is the record of the distance while the pin sat at 0.8.2) |
| `attestation` | `spec-data/ext-attestation-v1.3` | `entity-system-architecture/specs/extensions` | 1 differs | `make specdrift` reports **`attestation` 6 of 15 cited sections moved** — spec Draft, under redesign upstream |
| `quorum` | `spec-data/ext-quorum-v1.2` | `entity-system-architecture/specs/extensions` | 1 differs | `make specdrift` reports **`quorum` 9 of 14 cited sections moved** — spec Draft, under redesign upstream |
| `identity` | `spec-data/ext-identity-v3.10` | `entity-system-architecture/specs/extensions` | 1 differs | `make specdrift` reports **`identity` 17 of 23 cited sections moved** — spec Draft, under redesign upstream |

**As measured in September 2026: all three extension files DIFFERED and no cited section had moved, and both halves mattered.** *(Superseded 2026-11-27 by the table above.)* Each
diff is a single additive front-matter "dependency contract" block — a derived summary of the
spec's own sections, written per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3 — inserted *before*
`## 1. Overview`. **Zero lines removed, zero numbered section bodies touched**, all three at
the same declared version. So no model's transcription is affected and no routed finding
changes. The file-level `DIFFERS` is the honest report and the section-level `no drift` is the
one that answers "is any result here stale."

*Worth keeping for the next person who reads a clean number: the FIRST attempt at this
re-measurement returned "all three MISSING from live tree" on a wrong relative path, and would
have been read as "the extension specs have been deleted."* Run a term you know is present
before believing a zero (D15, ninth shape).

---

# 1. Live measurement — 0.8.2 pin vs 0.8.2.32 live

**Measured 2026-09-06; re-derived twice on 2026-09-09, again on 2026-09-10, on 2026-09-12,
on 2026-09-14, on 2026-09-15, and again on 2026-09-17.** Reproduce with `make specdrift`; the
prose sites that state the status are gated by `make driftclaim`.

| | |
|---|---|
| Modeling pin (`spec-data/MODELING-PIN`) | `spec-data/v0.8.2/` — Entity Core Protocol **0.8.2** |
| Live (`entity-core-protocol/specs`) | **0.8.2.32** · CBOR encoding 1.5 → **1.8** · type system 4.2.1 → **4.3** |
| Frozen copy of live, for the re-check | `spec-data/v0.8.2.25/` — **vendored 2026-09-15, digest-verified; the pin did NOT move.** `v0.8.2.24/` stays in place as a point-in-time pin. ⭐ **The first snapshot in this repo's history where a section was ADDED** (§4.11); 92 → 93 numbered sections, none removed, none renumbered, 31 of 31 model citations still resolve |
| **Sections the models cite that moved** | **15 of 29** |
| Sections whose movement contradicts a model | **0** — ⛔ *this row read `1 (§4.7)` until 2026-09-17, two days after §1's own §4.7 subsection was marked `✅ CLOSED 2026-09-15`. The summary table and the subsection it summarizes disagreed, in one file, with every gate green: nothing derives this row.* |
| Sections whose movement lands on the **Lean seam** rather than on a model | **2** (§5.2, §5.6 — §1a) |
| Sections that moved where **every citation of them is an abstraction disclaimer** | **1** (§5.4 — §1b) |
| Sections that moved because a defect was closed in a mechanism **no model represents** | **1** (§5.5 — **§1c**) |
| Sections that moved by **adding surface this repo's engines are the right instrument for** | **1** (§4.10/§4.11 — **§1d**) |
| Green matrix against the pin | unaffected — every result is quoted against `v0.8.2` |

*The `Sections the models cite that moved` row read **11 of 31** until 2026-09-12, while the
banner above it and eight other sites read 12 and `make driftclaim` was green over all of them.
`CLAIM_RE` matches the sentence form ``​`make specdrift` reports **N of 31 cited sections
moved**``; this row states the same fact as a **table cell in a different notation**, so the
gate has never read it — the D15 thirteenth shape (a second copy of a gated fact the parser does
not see) in the very table whose two other stale facets are the reason that shape was written
down. Fixed by deriving, and left recorded rather than quietly corrected. It is not newly
gated: a third notation would go stale the same way, and the honest note is cheaper than a
regex that pretends otherwise.*

*The line-delta row that used to sit here (`+152 added, −33 removed`) has been **removed
rather than updated**, and that is the point of this note. It was a hand-derived figure
about the live tree with no gate behind it, sitting in the same table as two gated ones —
`driftclaim` reads the section pair and the version string and has never read it. It was
correct for 0.8.2.15 and silently wrong for 0.8.2.16 within the day. Rather than re-derive a
number nothing will re-check, the table now carries only figures a gate reads or a reader can
reproduce with `make specdrift`. Third facet of this same paragraph to go stale unread; the
other two are the version and the section pair, both now gated.*

*The denominator was **30** until 2026-09-09 and the row above said so in words the drift gate
does not read — the fourth time in this repo a stale figure has hidden in a paraphrase of a
gated claim.* It moved for a real reason: `section_block` required whitespace directly after a
section number, and every top-level heading in every spec here is written `## 4. Connections`,
so a model citing **`§4`** — which `tla/Conn.tla` and `tla/Core.tla` both do, about the §4
dispatch rules — resolved to nothing and was dropped from the denominator **silently**. The
same bug hid `EXTENSION-QUORUM` §1, §2, §7 and §8, and §8 is the `tree:put` clause Q5's whole
amendment turns on. Unresolvable citations are now a **build failure** rather than a silent
subtraction, which is also how eight `COVERAGE-MATRIX` document references were found sitting
inside the citation set wearing a `§` sigil they had no right to.

**The pin is not being moved yet, and that is a decision rather than a backlog item.** The
sibling `entity-core-keystone` has not upgraded to 0.8.2.19; re-vendoring and re-targeting
the models before the peer that ships has moved would put this repo's assumption ledger and
the peer's Lean proofs on two different spec texts, which is the one configuration that makes
`docs/LEAN-SEAM.md` unreadable. Re-vendor is sequenced *after* the sign-off, per
`spec-data/<pin>/MANIFEST.md` §"Re-vendor discipline".

## What moved, and what each movement costs

Classified by hand, because a section-touch count is not a semantic delta — the mistake §3
below records an earlier draft of this document making.

| § | model files | what changed | impact |
|---|---|---|---|
| §5.9 | 3 | **−152B** — a removed provenance citation (the three-impl measurement note) | **none.** The normative text is byte-identical |
| §3.3 | 1 | +4.9KB — per-status default `code` values, the default-code force, satisfaction mode | **none.** `Reentry.tla` cites §3.3 for the **wire frame**, not the status table |
| §3.6 | 4 | +488B — `peers` reachability note; the id-scope consequence sentence reworded | **none.** The four `Multisig*` theories cite §3.6 for `system/capability/multi-granter` threshold structure; no model encodes id-scope matching |
| §6.2 | 12 | +4.3KB — the default self-grant shape (0.8.2.3); 404/501 scope clarifications | **none.** `requested_scope`, `internal_scope` and `grant_scope` occur in **zero** model files; `Register`/`Bootstrap` cite §6.2 for the five-write lifecycle |
| §4.2 | 6 | +1.4KB — pre-hello `authenticate` → **401 `invalid_nonce`**; connect pre-authorized in *any* state | **confirms us.** The first half is this repo's own finding, landed. The second half is new unmodeled surface |
| §5.2a | 1 | +1.4KB — connect-time row widened to "nonce absent, or `authenticate` before `hello`"; new pre-dispatch row | **confirms us**, in a second site |
| §4.6 | 6 | +784B — the step numbering is a normative order; lowest-numbered failing step wins | new modelable surface, no contradiction |
| §6.5 | 6 | +891B — step 3 is a **gate**, not an ordering preference; names a foreign-namespace privilege escalation | new modelable surface. Models cite §6.5 for the verdict gate and dispatch-after-establishment, not step 3 |
| **§5.2** | **17** | **0.8.2.16** — `matches_scope` pseudocode now **dispatches on the scope's type**; new `scope_value_matches` helper | **none for any model here** — see §1a. Lands on the Lean seam |
| **§5.6** | **14** | **0.8.2.16** — `scope_subset` likewise dispatches; new `pattern_covers` helper; a type mismatch between child and parent is now a malformed grant | **none for any model here** — see §1a. Lands on the Lean seam, and this is the half with a routed finding behind it |
| §5.8 | 4 | **0.8.2.19** — **one backtick**, removed from a cross-reference table row (`` `EXTENSION-CONTINUATION.md` `` → `EXTENSION-CONTINUATION.md`) | **none, and it is the cleanest illustration this table has of its own limit.** One character, zero semantic content; the four `ChainTopology.*` theories cite §5.8 for chain-inclusion topology, not for that row |
| **§5.4** | **9** | **0.8.2.20** — `canonicalize` is now **total**: the two `error(...)` returns become a `NEVER_MATCH = "/never-match"` sentinel, `matches_pattern` gains a first arm refusing it in either operand, and every `validate_absolute_path` call site is ruled MUST-consume | **none — and for a reason no other row here has.** All **nine** citations are **abstraction disclaimers** (*"the §5.4 path matcher stays abstract"*, *"is Lean's / abstracted here"*). See §1b |
| **§6.8** | **10** | **0.8.2.20/21** — **+3.8KB**: the caller-specified-path check goes **act-neutral** (reads as well as writes) and MUST rather than voluntary; a new "the subject is the effective set" rule; and a new MUST selecting **which authority** the handler-level check runs against | **none for the ten pin-targeting models** — the clause all ten use, *"a revoked capability never passes a check"*, is **byte-identical**. ⛔ **THIS ROW STATED THE DISCRIMINATOR IN THE 0.8.2.21 WORDING (*"by who named the path, never by who initiated the chain"*) UNTIL 2026-09-16, AND 0.8.2.22 NAMES THAT READING AS ONE OF THE THINGS THE RULE IS NOT.** The live rule selects by **whether the access serves a live caller's request**. Same defect as `docs/STATUS.md` §Next item `0******` carried, in a second document, found the same day and corrected here — D12, and the correction is now **measured** rather than read: `AuthoritySelectDerivationBug` is a negative control on the superseded reading and `WitnessReadingsDiverge` exhibits an access where the two return different verdicts, so the .21 → .22 change is **semantic, not editorial**. ⭐ **The "new surface" is no longer unmodeled**: `tla/AuthoritySelect.tla` transcribes it at `v0.8.2.25` under `model_pins`. See §1b |
| **§4.10** | **8** | **0.8.2.25** — (a)'s *emission shape* goes **SHOULD/MAY → MUST** and is handed to the new **§4.11**; **(b) and (c) are byte-identical** | **none, and the row is an invitation rather than a cost.** All eight citations are to **(b)** (the capability-chain depth limit and its Ruling-3 reason-code distinctness) or to §4.10 generically as the admission bound. See **§1d** |
| **§4.7** | **3** | **+7.0KB**, and **again at 0.8.2.25** — `invalid_request`'s scope widened to cover frames that never become an Envelope | **the one contradiction — see below.** The 0.8.2.25 widening does not add one: `ConnCodes.tla` transcribes the §4.7 *status table*, and what moved is the code's defining prose |
| **§7.3** | **26** | ⭐ **NEW — 0.8.2.26, and this is the FIFTEENTH section.** §7.3 becomes *"the single normative home for the signature message `[MUST]`"*: the message is the target entity's `content_hash` **in full** — never the bare digest, never the entity's canonical-ECF bytes — with the leading format code as the **domain separator**. The provenance note is the interesting half: the corpus carried **three readings across five homes**, and the CBOR fixture was *the only executable home*, so executing it is what surfaced the split | **none, and the reason is §5.4's reason rather than §6.8's.** All 26 citations are the **crypto wall** — `sign`/`checksign` as abstract function symbols, `h/1` one-way and injective — so *which bytes the message is* is precisely what these theories abstract away. ⚠ **One adjacency stated rather than waved past:** the new clause's own argument for the format code is a **cross-format** confusion (*"one signature validates for one entity under every hash format §1.2 allocates"*), and `tamarin/Resolution*` — the theories that DO give the adversary the address — model a **single** hash constructor, so they cannot represent two formats at all. That is a declared abstraction, not a contradiction, and it is the nearest thing in this table to a modelable consequence |

### §4.7 — ✅ CLOSED 2026-09-15: the models were retargeted, not the spec re-read

> ⭐ **This was "the one section where the live text contradicts a model" and it is not any
> more.** `tla/ConnCodes.tla`, `tla/ConnCodesApalache.tla` and `spin/conncodes.pml` now
> transcribe **`spec-data/v0.8.2.25`**, and `make specdrift` measures them against it: **0 of
> 11 cited sections moved** *(as measured on 2026-09-15, and that is the whole point of the
> figure — ⛔ **it is NOT 0 any more.** The off-pin group is one number for every file sharing a
> snapshot, so it moves when a second subject retargets **and** when live advances past `.25`;
> both have since fired. **Derive it, and see §1's header for which reason moved it.**)* All four items below are modeled — the 409 status, the retired
> code, the unknown-operation row and the half-open rule — plus §4.11 and the 0.8.2.6 address
> table, which did not exist when this section was written.
>
> ⛔ **They are no longer statements about the core pin, and that is declared rather than
> disclaimed.** `[track.core.model_pins]` in `TRACKS.toml`, a `MODELING-PIN-OVERRIDE:` marker
> in each file, both directions gated by `make trackcheck` §E. **`make coverage` holds their
> citations out of the pin's pair, so core fell 29 → 27 of 91** — nothing verifies §4.7 or
> §5.2a as the PIN states them any more, which is the true reading and the reason the override
> is a registry fact. §3f of `docs/COVERAGE-MATRIX.md` is the off-pin grid.
>
> **The prediction below was right and under-stated it.** It said the model "gets simpler" when
> the pin moves. It did — the contested-cell constant collapsed — and the retarget also *added*
> four §4.7 rows and the whole of §4.11, so the module went from 3 modeled rows to 5 plus a
> second table. The paragraphs below are left as written, because what a pre-move assessment
> got right and wrong is the thing worth reading later.


`tla/ConnCodes.tla` and `spin/conncodes.pml` transcribe §4.7's status table. Four things
moved under them:

1. **`connection_sequence_error` moved 400 → 409.** `ConnCodes.tla`'s `NormativeStatus`
   maps it to 400 (via the `OTHER` arm, line 128). Against 0.8.2.19 that constant is wrong,
   and `StatusMatchesCode` would be transcribing a status the spec no longer fixes.
2. **`incompatible_key_type` is retired** — MUST NOT be emitted. Not modeled (the module
   declares the negotiation codes out of scope), so no impact beyond the transcription note.
3. **A new row**: unknown connect operation → `400 invalid_request`, in any state.
   Reachable in this module's phase machine, and currently unmodeled.
4. **A new half-open rule**: an unauthenticated `ping` after `hello` but before
   `authenticate` is `409 connection_sequence_error`. Also a phase-machine claim.

**The contested cell is resolved, in our favour.** `ConnCodes.tla`'s header documents
`ConnCodesSeqReadingBug.cfg` as *"not a bug we injected — it is a conformant reading of the
spec, and that is the point."* At 0.8.2.19 that reading is **no longer conformant**: row 10's
parenthetical was narrowed exactly as this repo argued (`docs/PROPERTIES.md` §D.1). So when
the pin does move, the model gets **simpler** — the contested-cell constant collapses and the
control demotes from "a conformant reading" to an ordinary injected defect. That is the whole
finding being banked, and it is worth noting the direction: **the drift here is a repo's own
argument coming back to it as spec text.**

## 1a. §5.2 and §5.6 — the two newest movements, and why the count is the wrong thing to read

These are the **two most-cited sections in the repository** — 17 and 14 model files. A reader
who stops at the count will conclude the drift just got much worse. It did not, and the
reason is worth stating precisely, because the same reasoning is what routes the finding.

**What actually changed is pseudocode, not prose.** Both sections carried a scope matcher
written as *uniform across grant dimensions*:

```
matches_scope(value, scope, local_peer_id):        ; §5.2, at the pin
  ; Uniform scope check for all grant dimensions.
    if matches_pattern(canonicalize(value, local_peer_id),
                       canonicalize(pattern, local_peer_id)):
```

At 0.8.2.16 both dispatch on the scope's declared type:

| scope type | dimensions | matcher |
|---|---|---|
| `system/capability/path-scope` | `handlers`, `resources` | canonicalize both sides, then §5.4 pattern match |
| `system/capability/id-scope` | `operations`, `peers` | **literal**; exactly two wildcard forms (`*`, trailing `/*`); **no §5.4 path transforms** |

This is **0.8.1 F40 finally reaching the pseudocode** — the upstream commit says so in its
subject (*"the id-scope pin never reached the pseudocode"*). F40 fixed the *prose* rule in
§3.6 two revisions earlier; §5.2's and §5.6's worked algorithms kept the uniform form, so the
document specified one thing in prose and a contradicting thing in the code a reader
transcribes. §5.6's new comment states the stakes in the spec's own words: *"Canonicalizing an
id dimension here widens authority **down a delegation chain**, which is where nobody
re-checks."*

**Why no model here is affected — and this is an argument, not a reassurance.** Every model in
this repo abstracts the matcher rather than transcribing it. The only dimension any engine
frames concretely is **`resources`** — the §5.5a granter-frame work in `tamarin/ChainTopology.*`,
`tamarin/DeepChain*`, whose `canon`/`covok` symbols are exactly the path-scope arm. `resources`
is path-scope at the pin **and** at 0.8.2.16, matched by canonicalization in both, so that
transcription is untouched. Checked the complement directly: the strings `matches_scope`,
`scope_subset`, `id-scope` and `id_scope` occur in **zero** model files across `tla/`, `spin/`
and `tamarin/`. No model encodes the uniform rule, so nothing here transcribed the sentence
that moved.

**Where it does land is `docs/LEAN-SEAM.md`.** The seam's Class-L rows face a Lean development
whose `matchesScope` (the §5.2 dispatch check) *is* typed by scope kind and whose `scopeSubset`
(the §5.6 attenuation check) is **not** — so the F40 fix reached one of the two sites in that
file and not the other, which is the same asymmetry the spec has just closed. Rows L1, L5 and
L6 all touch it. Routed as **K1**, machine-checked and with the cohort census, in
`docs/outbox/ROUTING-2026-09-09-KEYSTONE-SCOPE-SUBSET-TYPING.md`.

**And here the drift framing has to be corrected, in the document whose whole job is that
framing.** It is tempting — this section's first draft did it — to say *"0.8.2.16 moved and a
sibling now diverges."* **The divergence predates the movement.** §3.6's id-scope pattern
grammar is **normative in our own pin** (0.8.1, F40) and in keystone's v0.8.2.11 target;
0.8.2.16 repaired the §5.2/§5.6 *pseudocode that had been contradicting it* since 0.8.1. So the
drift measurement did not detect a new divergence — **it forced a re-read that surfaced an old
one.** Worth stating precisely, because the two are graded differently: a movement that breaks
something is a cost of being behind, and a movement that makes you look at something is a
benefit of measuring at all. This one is the second.

**The transferable piece, and it is a new shape for this document.** Every prior entry in the
table above answers *"does this movement contradict a model?"* Both of these answer **no** and
are still the most consequential movements measured here, because what they bear on is a
**sibling's proof artifact that our ledger cites** — an object `make specdrift` cannot see and
`make leanseam` reads only as a digest. *A drift measurement scoped to models under-reports
exposure in a repo whose published claims also rest on someone else's proofs.* That gap is now
named; it is not yet gated, and §5 of the ledger says why.

## 1b. §5.4 and §6.8 — the two that this document had already called `unchanged`

**Measured 2026-09-12, against live 0.8.2.21.** These are the movements 0.8.2.20 and 0.8.2.21
added, and the reason they get their own section is not their size. It is that **both were
recorded in this document as `unchanged`, in two sentences that used their stability as a
premise:**

- §1a's argument closes *"and §5.4 itself is unchanged"* — load-bearing, because §1a's whole
  claim is that the §5.2/§5.6 matcher movement costs no model, and one leg of that is the
  matcher §5.4 defines not having moved underneath it.
- §4's reading of the confused-deputy property says the door it lives behind is *"§6.8, **which
  did not move** and is cited by 8 model files … The property was modeled against stable text."*

Both sentences were **true when written**. Both are now **false in their premise**, and every
gate in this repository was green the whole time. That is the `driftclaim` class exactly — a
claim whose input lives in a sibling tree cannot be caught by anything that runs on our diffs —
but it is the first time it has landed on **a load-bearing clause of one of our own arguments**
rather than on a count or a version string. *The count going stale is an embarrassment; a
premise going stale is a different failure, and only re-reading found it.*

**Neither contradicts a model. The two reasons are different in kind, and the difference is the
part worth carrying.**

### §5.4 — the section moved in the one place nothing here models

0.8.2.20 makes `canonicalize` **total**. Its two `error(...)` returns become a sentinel,
`NEVER_MATCH = "/never-match"`; `matches_pattern` gains a **first** arm returning false for that
value in either operand; `validate_absolute_path` is named as the designed destination for the
diagnostic `canonicalize` can no longer raise, and **every one of its call sites is ruled
MUST-consume-the-return** (both call sites in that document had invoked it for effect and
discarded the result, one of them under a comment reading `; MUST — reject malformed peer_id
segment`). 0.8.2.21 then rules the **other** direction: *an unmatchable exclude excludes
everything*, because a "matches nothing" value is fail-**closed** in an include and
fail-**open** in an exclude.

**This is R11 folded** — this repository's own routed finding — and it lands in `§5.4`'s
pseudocode. So the interesting question is not whether it contradicts a model. It is that
**§5.4 is cited by 9 model files and all nine citations are ABSTRACTION DISCLAIMERS:**

| file | what the citation says |
|---|---|
| `tamarin/ChainTopology.{spthy,pv}`, `tamarin/ChainTopologyBug.{spthy,pv}` | *"the §5.4 path matcher stays abstract (the Canon/Cov fact tables)"* |
| `tamarin/DeepChain.pv`, `tamarin/DeepChainN.pv`, `tamarin/DeepChainBug.pv` | *"The §5.4 path-segment matcher is Lean's / abstracted; we model the FRAME the canonicalization uses — the §5.5a load-bearing bit"* |
| `tamarin/NoEscalation.pv`, `tamarin/NoEscalationBug.pv` | *"The §5.4 pattern-match arithmetic … is Lean's / abstracted here (verdict-interior wall); we model the order RELATION the verifier checks per link (§5.6 `is_attenuated`)"* |

Verified at the source, not from the comments: `NoEscalation.pv` gives `scope` a **two-point
abstract order** (`scopeAdmin`, `narrow(scopeAdmin)`) with `fun narrow(scope)` and no path
structure at all; `DeepChain.pv` declares `fun canon(bitstring, pkey)` with **three** rewrite
equations and an opaque `covok`, which models §5.5a's *frame* and not §5.4's *matching*. Nothing
in either could express `NEVER_MATCH`, a total `canonicalize`, or an arm order.

**So the movement is free, and the finding is what being free reveals.** §5.4 is a row of
`docs/COVERAGE-MATRIX.md` Matrix A — `| 5.4 | pattern matching | no escalation via attenuation |
| | | ● | ● |` — crediting **ProVerif and Tamarin** for a section every citing file declares out
of scope, for a property (*no escalation via attenuation*) that is **§5.6's order relation**, and
which **§5.6's own row already credits to the same two engines**. This is the §6.9 / §4.7 phantom
shape that D15 was written about, in the dimension `make coverage` says in its own output it does
**not** assert (*"the engine columns are still hand-maintained — a citation says a model is ABOUT
a section, not which engine verifies what"*). The disclaimer was accurate and the row still went
unread for the life of the grid.

**Not fixed by deleting the row**, and that is worth saying because it was the first instinct:
`make coverage` asserts the cited set equals the grid rows **in both directions**, so as long as
nine files cite §5.4 the row must exist. What is wrong is the two dots and the property label,
which are hand-maintained. Recorded here and in `docs/COVERAGE-MATRIX.md`; the numerator does
not move.

### §6.8 — 3.8 KB around a byte-identical clause

§6.8 grew by **+3.8 KB** across 0.8.2.20 and 0.8.2.21:

- the **caller-specified-path** rule goes **act-neutral** — *reads or writes* — and the check is
  promoted from voluntary to `[MUST]`. 0.8.2.20's own note says the measured harm was a `get`;
  0.8.2.21 rules the read carve-out **closed** and names the region it searched;
- a new **"the subject is the effective set"** rule: a handler MUST NOT act on a target
  `effective_targets` (§5.2) excluded, and MUST NOT widen the set;
- and the sharp one: **which authority the handler-level check runs against is selected by WHO
  NAMED THE PATH, never by who initiated the chain `[MUST]`**, with a three-row table —
  caller-named path → the caller's verified capability; handler-**derived** path → the executing
  handler's own grant; peer-root dispatch → **no check**.

**Every model citing §6.8 cites the "Capability validity" paragraph, and that paragraph is
byte-identical.** `spin/core.pml` and `tla/Core.tla` cite it as `NoServeWhenRevoked`,
`tla/Revoke.tla` and `tla/RevokeApalache.tla` as `RevokedNeverPasses`,
`tamarin/PersistentRecheck.*` quotes it verbatim (*"A revoked capability never passes a check,
even if the same capability passed a check earlier in the same operation"*). Ten files, one
clause, unmoved.

`tla/Authority.tla` is the one exception and it is the interesting one: it cites §6.8 only as the
**source** of the grant (*"does the handler executing this sub-dispatch hold a §6.8 grant?"*) —
its properties are §5.2's three rules, and §5.2's movement was already classified in §1a.

**So: no contradiction, and the largest piece of new modelable surface this document has
recorded.** It is new surface that lands *inside an abstraction this repo has already built*.
`Authority.tla`'s header states its own subject as *"the rules under test are about WHICH
authority is consulted and WHETHER it is consulted, never about what a grant contains"*, and its
`Covers` makes the SELF and GRANT authorities **deliberately disjoint** *"so that consulting the
wrong authority is observable"*. 0.8.2.21's new rule is a normative claim about exactly that:
which authority, selected by a property of the path. The machinery to falsify it exists here.

And the spec says the defect is **wire-invisible** — *"both readings produce a well-formed
response and differ only in which authority was consulted"* — which is the strongest possible
argument for a structural model over a conformance vector, and the D13/D17 shape: an obligation
no oracle can grade. Booked in `docs/STATUS.md` §Next, not modeled here; the pin is 0.8.2 and
this text is 0.8.2.21, so modeling it requires a re-vendor, which is a separate decision.

## What this measurement does not assert

- **Not that the models would pass at 0.8.2.21.** Nothing has been re-run against the new
  text and nothing can be, because the models transcribe 0.8.2. Only a re-vendor and
  re-validation can speak to the current spec, and that is the point of keeping the two
  statements apart.
- **Not that additive text is harmless.** "Additive" means it contradicts nothing modeled;
  §4.6's step-ordering rule and §6.5's step-3 gate are both new *obligations* a peer must
  meet, and neither has a model. They are backlog, not absolution.
- **Not that the 31 cited sections are the right 31.** Coverage is bounded by what the
  models chose to cite — the standing limit of this method, §3 below. **And on 2026-09-14
  that limit stopped being standing and became the finding — §1c.**

---

## 1c. §5.5 — the fifteenth section, and the first movement this document cannot classify as "new surface"

**Measured 2026-09-14, against live 0.8.2.24.** Ten of the fifteen moved sections moved again
between `0.8.2.21` and `0.8.2.24`: §3.3, §3.6, §5.2, §5.2a, §5.4, **§5.5**, §5.6, §6.8, plus
**§1.8** and **§3.1**, which no model cites and therefore appear in no count above. Nine of the
ten are the same species §1a and §1b classified — authorization surface being tightened, none
of it contradicting a transcription. **§5.5 is different in kind, and so is the reason it
moved.**

### What moved

§5.5's delta is **+738 bytes**, all of it one idea: a **resolution-integrity precondition** on
`verify_capability_chain`, plus a note that the two arms of the entity lookup *differ in trust*
— the content store is content-addressed locally so its address is verified by construction,
while `included`'s address arrives on the wire and is not. It is stated on this function and
not only on `verify_request` because §7a.2a's presented-authority arm calls it **directly**.

### Why it moved: `0.8.2.23` closed a capability and identity forgery

> An attacker who knows a victim's identity hash — the **public `grantee` field of any
> capability the victim presents** — could file their own `system/peer` entity under that key.
> Their signature then verified against their own key while the peer attributed it to the
> victim. **An observer of any capability chain could mint a leaf off it, up to the parent's
> scope, without the grantee's key.**

### The classification, and it is the one row in this document that indicts the method

Every other row here says some version of *"the spec added surface we have not modeled yet."*
This one cannot, for three separate reasons, each verified rather than argued:

1. **The obligation was in our pin.** `spec-data/v0.8.2/ENTITY-CORE-PROTOCOL.md` §3.1:
   *"Entities in the `included` map carry `content_hash` per §1.1. **The content_hash MUST
   match the map key.**"* Vendored here 2026-08-27.
2. **It had no enforcing operation and no vector, in the pin.** Every `hash_mismatch`
   occurrence in the pinned text is `system/tree:put` CAS semantics. That absence is precisely
   what `docs/DISCIPLINE-CHARTER.md` **D17** was ratified to report *as a finding of the same weight as a
   contradiction* — and D17 had only ever been run on the three extension tracks.
3. **The pin's own conformance index names it.** §9.1 *MUST Implement* lists *"Content hash
   validation on receipt (§1.8, §7.2)"* and *"Envelope structure with per-entity hash
   validation (§3.1)"*. Three sections, **zero** core models citing any of them.

### What it costs a model here: nothing, and that is the problem

No model contradicts the new text, because **no model represents the mechanism**. The prover
theories take capabilities and chain links as *terms* off `In(...)`; there is no address, so
there is nothing to forge. `content_hash` appears **0 times** in all 60 files under `tamarin/`,
and in `tla/` only as an attestation tie-break key. A reader could conclude from the count
above that §5.5 moving is cheap. It is cheap **because the subject was never in scope**, and
that abstraction was declared nowhere — not in `docs/LEAN-SEAM.md`'s Class-O rows, not in
`docs/PROPERTIES.md`'s bounds, not in the prover report. It is booked now as **O23**.

### The transferable piece

§1b's lesson was *"when the drift gate fires, re-read the ARGUMENT, not just the number."*
This is the next one out: **when the drift gate fires, ask why the section moved, not only
whether it contradicts you.** A section that moves because somebody closed a *defect* is
telling you where a defect lives; a section that moves because somebody added *surface* is
telling you about backlog. This document had no column for that distinction and now has one.
The instrument that follows from it is `make obligations`, whose denominator is the pin's
normative surface instead of our citations —
`docs/status/AUDIT-2026-09-14-THE-DENOMINATOR-WAS-OUR-OWN-CITATIONS.md`.

### What §1c does NOT claim

- **Not that a model would have caught it.** Whether a Tamarin theory carrying the indirection
  actually falsifies `no_escalation` is **unmeasured**, and it is the top item of
  `docs/STATUS.md` §Next. Until that is run, the honest statement is *"outside our domain"*,
  not *"we would have found it."*
- **Not that the other nine .22–.24 movements are harmless.** §6.8's authority table became an
  **intersection** and §5.2's typed dispatch became `[MUST]` at both matchers; both are new
  obligations with no model, exactly as §1b said of their earlier halves.

---

## 1d. §4.10 — the sixteenth section, and the first movement that hands this repo work rather than debt

**Measured 2026-09-15, against live 0.8.2.25**, one day after `spec-data/v0.8.2.24/` was
vendored. 0.8.2.25 touched §3.3, §4.7, §5.2, §6.3 and §6.4 — all already in the moved set —
and added **§4.11**, a new section no model cites. The section that newly entered the count is
**§4.10**, cited by **8** model files.

### What moved, and what it costs: nothing

§4.10(a)'s *emission shape* clause changed from

> "the peer **SHOULD** emit a `413` EXECUTE_RESPONSE correlated by `request_id` when the id is
> available, and otherwise **MAY** close the connection after a best-effort coded frame"

to a `[MUST]` that defers to §4.11. **§4.10(b) and (c) are byte-identical.** Every one of the
eight citing models cites **(b)** — the capability-chain depth limit, and specifically Ruling
3's *"two mechanisms, two reason codes"* which `tla/Bounds.tla` and `tla/BoundsApalache.tla`
check as `ReasonCodesDistinct` — or cites §4.10 generically for the admission bound
(`tla/Store.tla`'s `MaxPending`). **This is §1b's §6.8 shape exactly: movement around a clause
we consume, with the consumed clause untouched.** Verified by reading all eight citations, not
by the byte count.

### Why it is nonetheless the row to read

**§4.11 states as ONE invariant what four sections had each stated locally, at four different
strengths** — and the spec says so in its own voice: *"three of them gave the same reason in
nearly the same words while reaching three different strengths … A fifth member — the framing
arm — was specified nowhere, and three independent implementations produced three different
caller-observable answers to one input."*

That is **D17's own subject arriving upstream**, written by the specification about itself:
an obligation stated in several places with no single home, and a cohort diverging in exactly
the gap. It is also the shape this repo has twice argued from the other side (§QUORUM:4.2.1's
triggers; §IDENT:6.3's handler table).

The rule:

> **A peer that refuses a frame pre-admission MUST put a coded EXECUTE_RESPONSE on the wire**
> — correlated by `request_id` where available, otherwise a best-effort coded frame.
> **Whether it closes afterwards is its own choice.** Dropping the frame and closing with no
> coded frame are **two distinct non-conformances**, not one.

### ⭐ Arm (f) is a concurrency claim, and no instrument in the ecosystem drives it

§4.11 closes with a conformance note naming the one arm that **cannot be inferred from the
others**:

> "a pre-admission refusal arriving while an admitted request is in flight on the same
> connection MUST NOT cost that request its response."

`entity-system-architecture` carries this as **`KC-2`** and records that it *"has never been
driven anywhere"*. Read what kind of claim it is: it quantifies over **interleavings** of a
refusal path and an in-flight request on a **shared connection**, and its failure is a *lost
response* rather than a wrong one. A wire suite observes one exchange at a time and cannot
distinguish "the response was lost to the refusal" from "the response was slow"; that is not a
gap in anyone's suite, it is the shape of the property.

**It is `tla/Reentry.tla`'s exact subject.** That module already carries a multiplexed
connection, two peers, pooled connections, in-flight correlation and a frame-write lock, and
already proves the §6.11(a)/(a′) pair jointly satisfiable. What it does **not** have is a
refusal path at all — `Gate(p) == TRUE`, disclosed in `docs/PROPERTIES.md` — so **arm (f) is a
D18 domain question before it is a modelling task**: *what legal state can this model not
represent?* A pre-admission refusal is one, and the ledger row naming that is the honest first
step, not the model.

**Nothing here is claimed as done, and the first step is taken rather than described.**
`docs/LEAN-SEAM.md` **O24** is booked — *the model cannot represent a frame that is REFUSED,
which is the precondition of the entire claim* — and it was written **before** any modelling,
because D18's question is *what legal state can this model not represent* and answering it
afterwards is how O22 came to be mis-priced. `spec-data/v0.8.2.25/` is vendored and
digest-verified, so the work is blocked on nothing but the work. **The pin still has not
moved**, and does not until the models are re-validated — step 5, and not a formality.

### The classification column this row adds

§1c asked *did this section move because surface was added, or because a defect was closed?*
This row needs a third answer, and it is the useful one for planning: **the surface added is
inside an engine's reach.** Fifteen rows of this document say *"new obligations, no model"* in
a tone of disclosure. This one says *"new obligation, and we are the instrument"* — and the
difference between those two sentences is whether a drift row is a liability or a work-list.
**Ask it of every future row**, because the answer changes what the drift measurement is *for*.

---

# 2. Previous cycle — 0.8.0 pin vs 0.8.2 live (RESOLVED)

> **Historical record.** This measured the drift that existed while the models were pinned at
> 0.8.0 and the protocol had advanced to 0.8.2. That gap was closed: the models were
> re-validated against `spec-data/v0.8.2/`, the normative surface 0.8.1/0.8.2 added was
> modeled, and `MODELING-PIN` moved to `v0.8.2` as the last step. Kept because it is what
> scoped that re-target, and because the method — derive the dependency set from the
> `§`-citations the models carry, not from a prose summary — is the reusable part.

**Measured 2026-08-27.** Reproduce with `make specdrift`.

Every result in this repository is a statement about the SHA-pinned snapshot in
`spec-data/`, not about the protocol as it stands today. That is the 5th wall
(`ASSURANCE-MAP.md`) restated as a practical matter: fidelity is to a *pinned text*, and
a pin ages. This document measures how far it has aged, by what method, and what that
does and does not mean.

It exists because the alternative — a reader assuming a formal-methods repository speaks
about the current protocol — is the exact overclaim this project was built not to make.

## Summary

| | |
|---|---|
| Modeling pin (`spec-data/MODELING-PIN`) | `spec-data/v0.8.2/` — Entity Core Protocol **0.8.2** *(moved 2026-08-28; this assessment records the drift that existed before the move)* |
| Vendored, not yet modeled | `spec-data/v0.8.2/` — hash-verified 2026-08-27 |
| Live (published `master`) | **0.8.2** |
| Core spec delta | 197 changed lines; 25 of 85 numbered sections |
| **Sections the models cite that moved** | **13 of 26** |
| Green matrix against the pin | still fully green (re-run 2026-08-27) |

Nothing previously published is falsified. The results remain reproducible statements
about the 0.8.0 design. What changed is that they are no longer *current*, and this
document is what makes the difference visible instead of implicit.

## Method

Deliberately dumb, because a subtle method is one we could be subtly wrong about.

A section counts as **unchanged** if and only if its pinned text — from its heading up to
the next heading of any level — occurs **verbatim** in the live file. No diff heuristics,
no fuzzy matching, no section-parsing applied to the live side at all. A section that
moved position but kept its bytes reads as unchanged, which is correct: models cite
content, not line numbers.

**The denominator is the models, not prose.** An early pass of this analysis took its
section list from `spec-data/v0.8.0/MANIFEST.md`, which names the sections the spikes
"care about." That list is a human summary and it undercounted: it gave 8 of 14 where the
models' own citations give 13 of 26. Every model in this repository is required to carry
the `§` it transcribes, so those citations are the dependency set the models *declare*.
That is the honest denominator, and it is the one used below.

### Negative controls

A drift detector that always reports drift is worthless, so the tool is controlled the
same way every model in this repo is:

| control | expected | observed |
|---|---|---|
| pin compared against itself | no drift, exit 0 | no drift, exit 0 |
| pin against itself, one 12-character edit injected inside §6.11 | exactly §6.11 flagged | exactly §6.11 flagged, 1 of 26, no false positives on the other 25 |

### What this method does not do

- It does not judge **significance**. A section flagged as moved may have changed by one
  word or been rewritten; the tool cannot tell you which. That is why the magnitude and
  classification below are done by hand — a section count on its own overstates the change,
  which is a mistake an earlier draft of this document made.
- It does not detect a change that is **semantically** relevant but lands in a section no
  model cites. Coverage is bounded by what the models chose to cite.
- It does not cover the extension protocols. Three of them (`attestation`, `quorum`,
  `identity`) **are** vendored as of 2026-09-07 and `attestation` is pinned and modeled, but
  `make specdrift` measures the `core` track's pin against the live core spec and nothing
  else. **The attestation pin has no drift measurement at all** — its upstream lives in
  `entity-system-architecture`, so the claim "our snapshot matches live" is one a sibling
  repo's commit can falsify with our tree untouched. That is the `make driftclaim` failure
  mode exactly, one spec body over, and it is open.

## What moved

Of the 26 core-protocol sections cited by the models:

| § | model files citing it | |
|---|---|---|
| §5.1 verification | 11 | **moved** |
| §5.5a granter-frame canonicalization | 10 | **moved** |
| §5.6 attenuation | 10 | **moved** |
| §6.2 system handlers | 10 | **moved** |
| §4.8 store-safety | 7 | **moved** |
| §5.2 verification algorithm | 7 | **moved** |
| §5.10 verdict determinism | 6 | **moved** |
| §3.6 capability types | 4 | **moved** |
| §4.2 pre-authorization rules | 4 | **moved** |
| §4.6 authenticate signature | 3 | **moved** |
| §4.10 resource bounds | 3 | **moved** |
| §6.1 registration | 3 | **moved** |
| §6.11 transport reentry | 3 | **moved** |
| §5.5 chain verification | **33** | unchanged |
| §7.3 signatures | **22** | unchanged |
| §5.7 | 9 | unchanged |
| §6.8 handler-grant gate | 8 | unchanged |
| §4.9 resilience | 6 | unchanged |
| §5.4 pattern matching | 5 | unchanged |
| §4.1 · §6.5 · §6.10 · §1.7 · §6.6 · §6.9 · §4.7 | 1–4 each | unchanged |

### Exposure by track

| track | model files | cited § | moved | files touching a moved § |
|---|---|---|---|---|
| TLA+ / Apalache | 13 | 21 | 11 (52%) | 11 / 13 |
| Spin | 7 | 17 | 10 (59%) | 5 / 7 |
| Tamarin / ProVerif | 52 | 13 | 7 (54%) | 35 / 52 |

**The drift is even across all three tracks.** An earlier draft of this assessment said it
"concentrates in the TLA+ track." That was wrong — 52%, 59% and 54% are the same number
for practical purposes — and it is corrected here rather than quietly dropped.

The real asymmetry is **depth, not breadth**: the two most-depended-on sections in the
repository, §5.5 chain verification (33 files) and §7.3 signatures (22 files), are both
unchanged, as are §5.4 pattern matching and §6.8. So the deepest and most widely shared
foundations are stable. What "moved" means in practice — and it is much less than the
count suggests — is measured in the next section.

> **Dated scope note, 2026-09-12 — accurate history, no longer a live claim.** This paragraph
> is about the **0.8.0 → 0.8.2** comparison and is left as written. In the *current* cycle
> (0.8.2 → 0.8.2.21) **§5.4 and §6.8 have both moved**, so the sentence *"the deepest and most
> widely shared foundations are stable"* must not be quoted forward — it is a measurement of a
> resolved cycle, not a property of this repository's dependencies. §1b has the live reading.
> Recorded here because a summary sentence that quantifies over a set someone else grows is
> D14's sixth instance, and this is the second document it has happened in.

## How much actually changed — magnitude, not just section count

**A section-touch count is not a semantic delta, and reporting it as one is misleading.**
An earlier draft of this document led with "roughly half the cited surface has moved,"
which is true of the section count and gives entirely the wrong impression of the change.
The measurement below is what that count is actually made of.

Across all 13 moved sections that the models cite:

| | lines |
|---|---|
| pre-existing text **removed or altered** | **16** |
| new text **added** | **105** |

Per section, the share of pre-existing text that changed is between 0% and 10%, and for
most sections it is 1–4%. §5.2, §5.10 and §6.11 — three of the sections that sound most
alarming — changed **0%** of their existing text; they are pure additions.

**The spec did not get different. It got more precise.** 0.8.1 and 0.8.2 are largely the
absorption of conformance findings — the `F32`, `F40`, `F48`, `CAP-1`…`CAP-7`, `RT-6`…`RT-14`
and `W7` tags running through the new text are implementation bugs and ambiguities being
written down as normative clarification. That is what a spec should look like two patch
revisions after a release.

### The 16 altered lines, classified

- **Status-code discrimination (§4.2, §5.1).** A blanket `403` became a discriminated
  `401` for authentication failure versus `403` for authorization failure. Before and
  after, **the request is rejected either way**. The models model accept/reject, not
  status codes.
- **Appended clarification (§4.6, §4.8, §4.10, §5.5a, §5.6, §6.2).** The original sentence
  is retained and extended — an added list item, an added ordering constraint, an added
  ceiling. Additive hardening, not reversal.
- **Two genuine semantic changes**, and both were checked against the models:

  | change | what it alters | do the models depend on it? |
  |---|---|---|
  | §3.6 `F40` — `id-scope` (`operations`, `peers`) is matched as a **literal string**, no longer via the §5.4 path `matches_pattern` | a real ALLOW bug class | **No.** The four models citing §3.6 (`Multisig*`) cite it for `system/capability/multi-granter` threshold structure. No model encodes id-scope matching at all, and §5.4 itself is unchanged. **⚠ 2026-09-12 — the last clause is now FALSE and is left standing as the record: §5.4 moved at 0.8.2.20 (`canonicalize` made total, `NEVER_MATCH`), which is this row's own premise going stale in a sibling tree with every gate here green. The row's verdict is unaffected — all nine §5.4 citations are abstraction disclaimers — but the argument now rests on §1b rather than on this clause.** |
  | §6.1 `CAP-1` — a handler grant must be "present and **§6.8-valid**" rather than "present and **non-empty**" | empty `grants` is now a legitimate handler class | **No.** The models citing §6.1 (`Register*`, `register.pml`) cite it as the tree/index source of truth for handler facets. No model encodes grant emptiness. |

**No property this repository proved has been contradicted by 0.8.0 → 0.8.2.** Not one of
the 16 altered lines weakens a modeled invariant — not revocation-never-passes, not
no-escalation, not deadlock-freedom, not unforgeability.

### So what is the actual finding?

Not "the proofs are stale and possibly wrong." It is narrower and it is still worth acting
on:

1. **New normative surface exists that no model covers** — §6.11 frame-write atomicity,
   §4.8 the unsynchronized-refcount use-after-free, §5.6 malformed temporal-field ingest.
   These are new territory to model, not contradictions of old results.
2. **The pin is two revisions behind**, so nothing here can *speak* to the current spec
   regardless of whether anything broke — and that distinction was previously implicit.
3. **The `§`-citations should be re-validated** against the new text, which is cheap now
   that the moved list is known.

## Reading the changes that matter

Section-level flags are not severity. These are the ones worth a human's attention first,
with the reasoning stated so it can be argued with.

**§6.11 transport reentry** — the spike-A modeling target. 0.8.2 adds a new MUST: frame
writes on a shared/pooled connection must be atomic with respect to each other. The
existing models do not encode frame-level write atomicity at all; they model the mutex
discipline around send+recv. This is new modelable surface, not a contradiction.

**§4.8 store-safety** — 0.8.2 names an unsynchronized reference-count decrement under
concurrent dispatch as a use-after-free and therefore a §4.9 no-crash violation. The store
model abstracts refcounts away. Again new surface, and squarely in the class this track exists for.

**§5.6 attenuation** — the `MIN_DEFINED` portability rules and, more sharply, a named
fail-open: a capability whose temporal field is unrepresentable is *malformed*, and a
verifier must not read it as absent, because absent means no expiry. `Expiry.pv` /
`Expiry.spthy` model expiry validity but not malformed-field ingest.

**§5.2 verification algorithm — and an honest correction.** 0.8.2 adds two normative
rules absent from the pin (verified: the strings `THREE-VALUED`, `is_sub_dispatch` and
`THE CONDITION IS THE FIELD` occur zero times in the pin and are present at 0.8.2). The
first requires the dispatch authority to be three-valued — SELF, GRANT, and an ABSENT case
that must deny — and states that collapsing it to a two-valued optional has no correct
default.

An earlier draft of this assessment claimed that `tla/Reentry.tla`'s `Gate(p) == TRUE` is
"the spelling the spec now names as the defect." **That overstated it and is withdrawn.**
Three things temper it:

1. §5.2's rule is addressed to *implementations* representing an authority value. A
   declared modeling abstraction is a different kind of object; `Reentry.tla` says
   plainly that the verdict is Lean's and is not modeled.
2. The underlying security property — gate on the handler's own grant, never on the
   propagated caller capability, which is the confused-deputy door — lives in **§6.8,
   which did not move** and is cited by 8 model files. 0.8.2's new §5.2 text explicitly
   defers to §6.8 for it. The property was modeled against stable text.
   **⚠ 2026-09-12 — "which did not move" is now FALSE, and this is the clause §1b was written
   about.** §6.8 grew +3.8 KB at 0.8.2.20/21 and is cited by **10** model files, not 8. The
   conclusion survives and the reason has to be restated rather than recalled: the clause those
   models actually consume — *"a revoked capability never passes a check"* — **is** byte-identical,
   so the property really was modeled against stable text. But *"the section did not move"* and
   *"the sentence we model did not move"* are different claims, and only the second one was ever
   true of the future. The new text also adds the MUST that decides **which** authority a
   handler-level check consults; see §1b.
3. `tla/Core.tla` does model gate denials (`GateEstablished`, `GateRevocation` are
   controls that can be false), so the track is not uniformly blind to a denying gate.

What survives, and is worth acting on: `Reentry.tla`'s gate is a **constant**, so
`NoDispatchWithoutGate` cannot fail there and the denial case is inexpressible in that
module. That was already a known backlog item ("model gate denials so the dispatch gate is
load-bearing"). 0.8.2 does not create the gap; it raises its value, because the denial
case now carries an explicit normative rule with a named ALLOW-bug lineage behind it.

## What this does not change

The green matrix was re-run against the pin during this assessment and is unchanged:

| engine | result |
|---|---|
| TLC | 7 modules, "No error has been found" ×7, zero violations |
| Apalache | 8 invariants × {base, step} = 16 runs, checker-clean |
| Spin | 6 modules × {safety, liveness} = 12 runs, `errors: 0` |
| Tamarin | 12 theories, 26 lemma verdicts, all `verified`, 0 falsified |
| ProVerif | 13 secure theories; security lemmas true with non-vacuity reachable |

That the matrix is green says the models still hold **against the pin**. It says nothing
about 0.8.2, and no re-run of the current models can, because they transcribe 0.8.0 text.
Only a re-vendor and a re-transcription can speak to the current spec. Keeping those two
statements apart is the whole point of this document.

## What happens next

**The snapshot is vendored.** `spec-data/v0.8.2/` is in the tree, copied byte-for-byte from
`entity-core-protocol`'s published `master` and hash-verified per file. An earlier version
of this section said the re-vendor was owned by that repo and this one could not do it;
that was wrong, and it traced to an `AGENTS.md` rule naming "the architecture repo" —
`entity-core-architecture`, which no longer exists. The rule is corrected. The source is
public, the copy is mechanical, and every byte is checkable by digest.

**The pin has not moved, and that is the point.** `spec-data/MODELING-PIN` still reads
`v0.8.0` because that is the text the models transcribe. Vendoring changes no result. If
the pin advanced on a file copy it would silently convert *"we vendored the new spec"* into
*"we verified the new spec"* — two claims separated by roughly the entire cost of this
project. `make specdrift` reads that file, so it keeps reporting the full distance and
notes that a newer snapshot exists but is unmodeled.

**The citation structure re-validated cleanly** against the new snapshot: no section added,
removed or renumbered, all inline sub-labels intact, and **0 of 35 model `§`-citations
broken**. The one structural addition is §6.11 (a′). So the new text is a clean target —
the work is modeling, not repair.

What remains is enumerated in `spec-data/v0.8.2/MANIFEST.md` §"What DOES need modeling
work" and sequenced in `STATUS.md` §Next: model the three genuinely new normative
requirements (§6.11 (a′) frame-write atomicity, §4.8 refcount use-after-free, §5.6
malformed temporal ingest), re-read the 13 moved sections against their transcriptions,
promote the gate-denial backlog item — and only then move the pin.
