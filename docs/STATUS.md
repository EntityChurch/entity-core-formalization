# entity-core-formalization — status

_Updated: 2026-12-22 · release line: 0.8.4 · modeling pin: `v0.8.5`_

> **2026-12-22 — the core pin moves to 0.8.5, the release of the 0.8.4.20 text.** Two folds lie between it and
> 0.8.4.18: `-M` (0.8.4.19), whose acceptance rule `tamarin/CarriedResponse.pv` had modeled before the fold and
> matches, and `-C` rows 57–70 (0.8.4.20). Every live core model was read against the new text, and no proven
> property, refuted control or witness changed verdict. `CarriedResponse` now quotes the released §3.3, and its
> `SessionKeyBug` control reads the superseded 0.8.4.18 text. The 0.8.4.20 rule that the peer's own act ends at
> the dispatch the peer makes exposed a gap in `tla/AuthoritySelect.tla`: a sub-dispatch could take the peer-root
> origin, which no property looks at, so a sub-dispatch run unchecked as the peer's own was a reachable state
> nothing distinguished. Nothing it proved was false; it said nothing about that hop. It now draws a
> sub-dispatch's origin from the others and asserts `SubDispatchChecked`, with a control
> (`AuthoritySelectPeerRootReachBug`) and a witness (`AuthoritySelectSubDispatchWitness`). All of
> `AuthoritySelect`'s rows were re-run on TLC and Apalache, 112 of them, every one as declared, and the
> strengthening that makes its invariants inductive is still closed. A revocation-propagation bound is now a
> commitment a peer MAY make, so `tla/RevokeUnboundedBug.cfg` is a conformant peer, relabelled, with its verdicts
> unchanged. `validate`'s descent, `put`'s result and `revoke` of `ZERO_HASH` are not modeled, and **78 of 629**
> core obligations are UNEXAMINED. Coverage is unchanged. **The matrix is now 1280 rows, and the full matrix has
> not been run at this pin.** Its last full run, 1270 of 1270, was over the 0.8.4.18 model files. Since then the
> only non-comment model change is `AuthoritySelect`'s, and those rows are the ones re-run.

> **2026-12-21 (later) — the core pin moves to 0.8.4.18, where `-N` folded.** A mint at a caller's request is
> now judged as a delegation from the presented capability (§6.2 rule 4, §5.7 `mint_caveats`), and a handshake
> mint is bounded by its policy entry's chain (§4.4). The folded rule is the one `tla/MintDepth.tla` checked
> before the fold, term for term; its header now quotes the pin, and its `landed` control reads the superseded
> 0.8.4.17 text. Every other live core model was read against .18. None carries a delegation caveat, so rule 4
> bounds nothing in it and no verdict moves. `make specdrift` reports no drift. Coverage is **48 of 96**, because
> `MintDepth` now cites §4.4 for the handshake mint's depth bound and for nothing else there. **75 of 620** core
> obligations are UNEXAMINED; §4.4's handshake obligations leave that count because the section is cited, not
> because a model reads them. The changed models were re-run and graded. The full matrix then ran at .18,
> **1270 of 1270 rows as declared**: every property, negative control and non-vacuity witness on TLC, Apalache
> and Spin, and every ProVerif and Tamarin theory and control. It ran in four serial stages on unchanged models,
> beside other repositories' containers, each under its own cap.

> **2026-12-21 — whose key a response is accepted under, on a session with the carrier.** `tamarin/CarriedResponse.pv`
> now models core `-M` M2 through its first amendment, before it folds: a caller accepts a response under the key
> whose derived `peer_id` is the request's `audience`, and the session the response arrived on selects nothing. The
> caller holds a session with any peer the attacker names, the carrier of a forwarded request included, or holds none.
> P-8 holds injectively on every branch, and the carrier's key is never accepted. A forwarded answer is accepted under
> its carried key on the carrier's own session. Two new controls each fail P-8: one selects the session's key whenever
> there is a session, as the draft's first text did, and one matches `audience` and the signer on two different
> carried entries. The pin's own §3.3, *"The session's peer, for a response on a session"*, reads like the first, and
> the amendment rewrites it. The four theories ran and were graded; the full matrix, now 1270 rows, has not been run.

> **2026-12-20 (later) — the depth a mint carries, checked before core `-N` folds.** `tla/MintDepth.tla` models
> `-N` through Amendment 3: a mint at a caller's request is judged as a child of the presented leaf and carries
> `D_j − (j + 1)`, the least over the chain. Beside the peer's chain it runs a reference chain of ordinary
> delegations, through mints, delegations, policy entries and handler grants, and the two admit exactly the same
> thing. Both off-by-one candidates fail, one in each direction; the landed text fails in the unsafe one. Every
> expected depth in the draft's rows agrees. One row cannot tell `D_j − (j + 2)` from the rule at an
> implementation whose unsigned subtraction saturates, and a variant of it can. `lean/lemmas/MintDepth.lean`
> proves the arithmetic for every chain length and depth. The 14 new rows each ran and were graded. The full
> matrix, now 1268 rows, has not been run with them.

> **2026-12-20 — the core pin moves to 0.8.4.17, and every live core model is read against it.** The text
> after four more folds: `-L` at 0.8.4.14, `-O` at .15, `-P` at .16 and `-R` at .17. `make specdrift` reports no
> drift. `-P`, the grant-entry rule, folded as `tla/GrantUnion.tla` and `tla/GrantQuery.tla` read it before the
> fold, with all four of our wording corrections taken. The core now states for every handler that a request's
> ask for a narrowing term is read at most at what its absence reads as. Its companion folded as
> EXTENSION-QUERY 1.13 and EXTENSION-COMPUTE 3.42, the readings that ran green. The five rows that were
> findings against COMPUTE 3.41, QUERY 1.12 and the companion's earlier draft are controls now. `-L` adds two
> refusal codes: a `params` whose hash is under a format the peer does not run, and an author or granter whose
> key type it does not verify. It also stops counting a multi-sig signer of such a type. Each only adds a refusal
> or lowers a count, so no model's verdict moves. `-O` removes `open_connection_only`, which no model read, and
> `-R` is wording. Core obligations at the new pin: 617, of which 79 are UNEXAMINED. The Lean seam ledger
> is re-read against keystone's catch-up to the same folds and re-pinned, and no row's verdict moved. `make leanproof`
> has not yet built that tree.

> **2026-12-14 (later) — the companion's handler readings hold, and each of its amendments is needed.** `-P`
> DRAFT 4 makes the delegation premise a requirement on every handler, and its companion rewrites EXTENSION-QUERY
> and EXTENSION-COMPUTE to meet it. COMPUTE 3.42's reading runs in `tla/GrantUnion.tla`. QUERY 1.13's runs in a new
> module, `tla/GrantQuery.tla`, with its scope, content-store types, type filter and both limit clamps. Both hold
> M1-M5. Both also hold, over every entry and query, the two things the Lean proof assumes of a handler and the
> covering premise, so the unbounded theorem applies to them. Each of the companion's two amendments has a control
> that fails without it. The premise's wording has three gaps: *refuse* where *does not admit* is needed, a limits
> sentence that names the wrong default for QUERY, and no word on values a §5.6 relaxation lets a delegate change.
> The 30 grant-model rows ran and were graded; the full matrix, now 1254 rows, has not been run.
>
> **2026-12-14 — what a grant is for, checked before core `-P` folds.** The full matrix at the 0.8.4.13 pin,
> 1224 runs, ran green. `tla/GrantUnion.tla` models `-P` DRAFT 3, which makes the authorizing entry the first
> one that admits what the request asks for, rather than the first that passes the check. It holds the five
> properties the draft names (M1-M5) over chains of three links. The landed rule fails four of them, and two
> designs the draft rejects fail as controls. `lean/lemmas/GrantUnion.lean` proves the rule for every grant
> and chain length. Delegation needs one premise: a key a delegate may add never admits more than its
> absence. **Two landed extensions break that premise today, independently of `-P`.** EXTENSION-COMPUTE
> 3.41's limits and EXTENSION-QUERY 1.12's `max_results` are wider present than absent, and QUERY admits a
> content-store query only when `type_scope` is present. In each, a delegate that adds the key exceeds its
> holder. A fix for each runs green beside its finding. The draft's companion leaves one ask decided before
> it can be known: COMPUTE's content-store allowance, needed by a lookup reached at run time. The 19 new
> rows each ran and were graded; the full matrix, now 1243 rows, has not been run.
>
> **2026-12-09 — the core pin moves to 0.8.4.13, and every live core model is read against it.**
> The text after four more folds: `-F`, `-G` and `-H` at 0.8.4.10, B-467 at .11, `-I` at .12, and
> `-J` and `-K` at .13. `make specdrift` reports no drift. The three proposals modeled before they
> folded match the folded words, and their nine finding rows are now controls. `tla/TokenReplace.tla`
> is archived with the rule it modeled: a mint now revokes nothing. `tla/RevokeChain.tla` stops
> re-reading a stored entry's root record, as §6.8 item 5 now says; it is green on TLC and Apalache.
> `tla/CaveatDeny.tla` gains §5.7's new carrier clause. No model disagrees with §5.2's or §5.5's new
> order, because none asserts a code; that order is modeled nowhere here, and two out-of-scope notes
> that said otherwise are corrected. A draft due to fold next, `-M` M2, is modeled before it folds in
> `tamarin/CarriedResponse.pv`: P-8 holds when a forwarded response carries its own key. Every
> changed row ran and was graded. The full matrix at this pin (1224 rows) is running.
>
> **2026-12-07 (night) — `-F`'s fifth amendment: a withdrawal's naming reports what it cannot
> judge.** A stored entry the naming cannot read no longer stops it: the naming names every root it
> can and reports itself incomplete. `tla/Withdrawal.tla` gains a constant, `Judge`, under which a
> stored entry's bytes can go away and come back. If the withdrawal is complete once no unreadable
> entry is stored, an entry whose bytes return after the naming carries a root that was never named,
> and it is honored. If it is complete only after a naming that reported itself complete, it holds,
> on a clock that steps back as well. The amendment's rule for which authority `register` mints
> under is the reading the authority-selection model already runs green. The 5 new rows each ran and
> were graded; the full matrix, now 1236 rows, has not been run.
>
> **2026-12-07 (later) — the three drafts that fold next are modeled before they fold.** `-F`'s third
> amendment, `-G`'s first and a new core proposal, `-H`, fold together. `-H` makes a chain verifier
> read each link's type. `tla/Withdrawal.tla` now runs `-F`'s amended naming, which names expired
> roots too. It holds, on a clock that steps back as well, and the earlier finding is retired because
> this is its fix. `tla/PathPeers.tla` now runs ordered tokens whose grants carry a constraint and an
> allowance. New `tamarin/TypedLink.pv` gives every honest key other types to sign, an abstraction
> no earlier prover theory here lifted. Each draft holds for what it was written for, and each has
> one finding with a green reading beside it. `-F` rests on a marker rule the core does not state.
> `-G`'s new rule applies the wrong grant's terms when `resource` is omitted. `-H` does not say
> that a type which extends the token type is not one. The 30 new and changed rows each ran and were
> graded; the full matrix, now 1231 rows, has not been run.
>
> **2026-12-07 — the live core is 0.8.4.9, and two of its open proposals are modeled before they
> fold.** 0.8.4.1 to 0.8.4.9 are a cleanup of the core text. Version stamps and history notes are
> removed, and restatements become references to the section that states the rule. Every model
> citing a moved section was read against it. No model's mechanism moves at 0.8.4.9, and 104 of
> the 145 quote fragments it breaks lost only a version stamp. The pin stays at `v0.8.4` until the
> proposals below fold. Two of them are modeled from their draft text (`CHANGELOG.md`
> [Unreleased]). One makes a withdrawal name every root issued to an identity, and a mint revoke
> nothing (`tla/Withdrawal.tla`); it holds, with one finding against it when the granter's clock
> steps back. The other makes the path check match `peers` (`tla/PathPeers.tla`); it holds over
> every token of up to two grants. Each reproduces the defect it fixes at the pin. The 18 new rows
> each ran and were graded. The full 1220-row matrix has not been re-run since they were added.
>
> **2026-12-02 (final) — 0.8.4 as released is signed off.** The pre-establishment amendment folded
> into 0.8.4 itself, at its ninth draft, without the version line moving: `spec-data/v0.8.4/` is now
> the release text. The text it amended is 0.8.3.42, which is not vendored here. What the sixth to
> ninth drafts added is modelled: the unit a binding reads whole (`PreAuthBytes`, whose layout already
> was one), a `CLOSE` before the `authenticate` (`RefusalOrder`: no byte, and at the earlier text two
> answers), and a refused `authenticate`'s close with the deadline the release text requires (new
> `RefusedClose`: every refused session ends in the declared time, an honest initiator's at its own
> `CLOSE`, proved for every deadline). No finding against the release text. 1202 of 1202 rows ran clean: every TLC, Apalache and Spin row in one full matrix, and the Tamarin and ProVerif rows in a re-run of that stage, after the prover crashed without a verdict on one lemma of a theory this change did not touch (the lemma verified on its own, three times).
>
> **2026-12-02 (earlier) — the amendment's fifth draft is checked on every engine that carries the
> three models.** The draft now counts §4.10 (g) through the transport message that carries the
> `authenticate`, less the later frames' bytes in it; holds no input past that message until the
> `authenticate` is decided; and leaves a refused `authenticate`'s drain to the drain deadline.
> `PreAuthBytes` models all three, and its Apalache twin proves them inductive for every size and
> either decision. Its controls catch the third and fourth drafts' count (to the end of the `authenticate`), a count that keeps the later
> frames' bytes, a read past the message, and a drain that (g) ends. `ConnCodes` (Apalache, Spin)
> and `RefusalOrder` (Apalache) now carry the overlay on their second engines too; no answer they
> model moved from the third draft. The matrix is now 1171 rows, 104 of them the overlay's; every
> row of the three subjects, and of the composed model that instantiates `ConnCodes`, ran clean in
> targeted sweeps (268 runs). The full matrix is taken on the draft that folds.
>
> **2026-12-02 (later) — 0.8.4 is not the release text: an amendment to its pre-establishment rule
> is being verified before the release is re-cut, and the models carry its draft.** `ConnCodes`,
> `RefusalOrder` and `PreAuthBytes` read the proposed text as an overlay on the pinned 0.8.4 text
> (`Text = "42A"`, 24 matrix rows; no pin moves). On TLC, every disagreement the three models
> found in 0.8.4 is absent under it, and every control is still caught; the Apalache and Spin twins
> did not carry the overlay yet. The full matrix was then 1091 rows; the 1067 below are its 0.8.4
> subset, and **all 1067 ran clean in one full matrix on 2026-12-02**, zero failures.
>
> **2026-12-02 — the core is pinned at `v0.8.4`, the live text, and `make specdrift` reports
> **no drift**.** `0.8.4` is the `0.8.3.42` fold (three drafts) under the release number. Every
> section the core models cite was read against it; two subjects changed behaviour (`conncodes`,
> `refusal-order`: before establishment a frame refused for its size or nesting depth now ends
> with no byte, "whatever the frame"), scope declarations were corrected in nine more, and quotes
> were re-transcribed and are now gated (`make quotecheck`). Three models whose mechanisms the
> text had retired are archived (`docs/archive/models/`): `conn`, the replay half of `binding`,
> `resolution-discard`. Three new finding rows carry the two places where the 0.8.4 text disagrees
> with itself (`docs/PROPERTIES.md` §D). `tamarin/RevokeMech.spthy`, outside the matrix, stays at
> `v0.8.2`. The Lean seam is still pinned at the `.41`-era keystone commit; it moves when keystone
> builds to 0.8.4. The banners below are history.
>
> **2026-11-29 — the live spec is 0.8.3.41 (B1, B3, B4 folded); `spec-data/v0.8.3.41/` is vendored, and 143 core model
> files transcribe it via `model_pins`.** The other four sit at `v0.8.2.25`, and `MODELING-PIN` stays `v0.8.2`.
> `token-replace` and `caveat-deny`, the two subjects the fold touches, hold at `.41` on both engines.
>
> **2026-11-28 — the live spec is 0.8.3.40 (the `once` fold); `spec-data/v0.8.3.39/` and `v0.8.3.40/` are vendored** (with the
> channel-binding specs) for re-validation; it does not move the pin. The drift gate then reported 7 of 8 cited
> sections moved. **Several moved sections now contradict a model**, by our reading of the text and not yet by a run: the connection mechanism `Conn`, the §4.7 half of `ConnCodes` and `BindingReplay` model was retired at 0.8.3.26, `ResolutionDiscard`'s at 0.8.3.27, and `Register`'s `NoUserAtSystem` has contradicted §6.2 since 0.8.2.13. Everything below this
> note is the state as of 2026-09-22, when the live spec was 0.8.2.32.
>
> **(History, 2026-09-22.) The models were pinned at 0.8.2.** Every model in this repo was
> written against the SHA-pinned snapshot in `spec-data/v0.8.2/`, which is the Entity Core
> Protocol at spec version **0.8.2**. At 0.8.2.32 the drift gate reported fifteen of 29 cited sections
> moved, so the results below are a statement about **0.8.2** and not about the protocol as
> it stands today. **0.8.2.24 and 0.8.2.25 are both vendored** (`spec-data/v0.8.2.24/`,
> `spec-data/v0.8.2.25/`) for the re-check work; vendoring does not move the pin and no result
> below is a statement about either. `.25` landed 2026-09-15, one day after `.24`, and is
> classified in `docs/SPEC-DRIFT-ASSESSMENT.md` §1d. ⛔ **Read one number off those snapshots
> before anything else: the pin carries 365 MUST/MUST NOT and `.25` carries 531.** The
> normative obligation surface has grown **45%** under text every result here is a statement
> about — with **one** section added and none removed, so every structural gate stayed green
> throughout. *Structural stability and normative stability are different properties.*
>
> ⚠ **AND READ THIS BEFORE ANY RESULT BELOW.** On 2026-09-14, 0.8.2.23 closed a **capability
> and identity forgery** whose enabling text was in our own pin, and **no model here could
> see it** — the address→entity indirection it exploits is in no model's domain and was
> declared nowhere. Two canonical documents published that the pinned design admits no
> *"forgery … under an active attacker, at the modeled bound."* That sentence was saved only
> by four words nobody reads. The audit is
> `docs/status/AUDIT-2026-09-14-THE-DENOMINATOR-WAS-OUR-OWN-CITATIONS.md`; the measurement it
> produced on 2026-09-14 was 266 of the 365 MUSTs at the then pin UNEXAMINED. At today's pin
> (`v0.8.5`): **78 of 629 core obligations are UNEXAMINED**, and **82 of 629 core obligations
> sit in sections no model cites**. Gated by `make obligations`.
>
> This paragraph said *"the models track the live spec … byte-for-byte across all three
> normative files"* until 2026-09-06, in this file and seven others, while all three files
> differed. It was true when written and went false without a commit in this repo — see
> §Next item 14 for why that is a different failure mode from every previous stale claim
> here, and `docs/SPEC-DRIFT-ASSESSMENT.md` for what the drift actually costs.

## Proof tracks

**4 proof tracks** — **4 modeled**, **0 scoped** — declared in `TRACKS.toml`, gated by
`make trackcheck`. **Every number below is a statement about `core` unless it says
otherwise**; the `attestation`, `quorum` and `identity` tracks are days old and are reported
separately.

| Track | Subject | Status |
|---|---|---|
| `core` | Entity Core Protocol | **modeled** — 157 model files, 973 runs, pinned at `spec-data/v0.8.5` (1 of them at `v0.8.2`) |
| `attestation` | signed-edge substrate; four mandatory indexes; supersedes chain | **modeled** — 3 modules, 68 runs, **TLC + Apalache on all three modules**, pinned at `spec-data/ext-attestation-v1.3` |
| `quorum` | K-of-N rosters; `quorum-update`/`quorum-publish`; `current_signer_set(as_of)` | **modeled** — 3 modules, 100 runs, **TLC + Apalache on all three modules**, pinned at `spec-data/ext-quorum-v1.2` |
| `identity` | cert chains; rotation by handoff and by recovery; retirement | **modeled** — 3 modules, 139 runs, **TLC + Apalache on all three modules**, pinned at `spec-data/ext-identity-v3.10` |

*The quorum and identity rows said "65 runs / TLC on all three; Apalache on §4.1 and §4.2" and
"98 runs / … §6.3 is the one module left on a single engine" until 2026-09-09, both true when
written and both false within a day.* **`make runcount` and `make enginecount` were green over
them the whole time**, because each anchors on one declared site per file — `runcount` on
README's proof-tracks table and one STATUS sentence, `enginecount` on
`docs/COVERAGE-MATRIX.md` §4 — and **a second statement of the same fact in different words in
the same file is invisible to both.** D14's sixth instance (a quantifier over a set someone else
grew) and D15's fifth medium (a stale number hiding in a paraphrase), recurring together on the
artifacts that recorded them. Allowing more than one anchor per file is §Next.

Added 2026-09-06, **before** any extension model exists, and that order is the point. The
coverage number is derived from a *document-blind* `§N.M` pattern, so an
`EXTENSION-ATTESTATION §5.7` citation is indistinguishable from core `§5.7` — which already
has a grid row. The first extension model would have had its citations absorbed into a **core**
coverage claim with `make coverage` reporting OK: a phantom row arriving *through* the gate
built to stop phantom rows (§3b's failure, one spec body over). The second half was quieter —
`coverage-check.py` and `spec-drift.py` globbed `tla/*.tla` **non-recursively**, so the obvious
first reorganization (models into `tla/attestation/`) would have made them invisible to both
gates, which would then stay green while asserting nothing. `trackcheck` walks recursively and
cross-checks the walk against git for exactly that reason.

`scoped` is a **gated state, not a note**: a scoped track must carry no models and no pin, so
assigning a model file to one fails the build until it is promoted *with* a spec pin — the step
where someone states which snapshot the results are about. Physical subdirectories per track
are a deliberate follow-up, and are safe to do once a file that falls out of the gate's view is
a build failure rather than a silent green.

## Where it is

The **formal design-assurance layer** of the Entity Core Protocol. It machine-checks
*models of the protocol design at the pin* on the two layers the Lean authority proof
(in the keystone peer) structurally cannot reach:

- **Distributed correctness + liveness under concurrency** — TLA+/TLC, with **Apalache**
  (SMT/Z3) lifting key safety invariants to *unbounded* inductive proofs and **Spin**
  (Promela) as an independent re-encoding cross-check.
- **Active-attacker protocol security** — **Tamarin / ProVerif** over the Dolev-Yao
  symbolic model (capability unforgeability, no escalation, no replay/reflection/
  confused-deputy).

It is additive assurance and a research **demonstrator**, deliberately **off the release
critical path**: it verifies the *design*, not any implementation, never edits the spec,
and routes any model-surfaced design finding to the sibling `entity-core-protocol` repo as
a proposal. Every model cites the § it transcribes, every secure result has a negative
control that reproduces a *named, real* bug class, and — new at 0.8.2 — every TLA+ module
carries a **non-vacuity witness** proving it reaches an interesting state at all.

A bare host with **only `make` + `podman`** runs everything — all five toolchains
(`entity-tla`, `entity-apalache`, `entity-spin`, `entity-proverif`, `entity-tamarin`) are
containerized, each under a hard memory cap so a runaway check is OOM-killed cleanly
instead of thrashing the host. `make build` → `make smoke` → `make matrix` → `make clean`.

A sixth image, `entity-lean`, serves the **Lean seam tier** (`make lean`) and is built
separately by `make lean-image`: that tier checks the sibling keystone peer's proofs, which
a bare clone does not have, so it is excluded from `make matrix` rather than skipped inside
it. See §Next item 4 and `docs/LEAN-SEAM.md` §7.

## Where we left off

**2026-09-17 (b) — THE DOC STANDARD IS ADOPTED, AND MOVING THE PACKETS CLOSED A GATE GAP THAT
HAD BEEN DECLARED UNREACHABLE FOR A WEEK.** No new modelling; a documentation and routing pass,
run against the ecosystem's 2026-09 doc/memory/routing standard. Every model file change in it
is inside a comment.

- **`AGENTS.md` 158,868 → 16,887 bytes**, by moving rather than deleting. This repo's own
  disciplines **D13–D20 are now `docs/DISCIPLINE-CHARTER.md`** — which `AGENTS-STANDARD.md`'s
  own tier table already named as a tier-1 artifact, read once at cold start rather than loaded
  every session — and ~49 KB of context moved to **eight `docs/agents/memory/` files, entered by
  SYMPTOM** through `INDEX.md`. Nothing was dropped; the gates prove it (below).
- ⭐ **The gates caught the move, which is what they are for.** `make enginecount` failed on two
  declared sites that had gone silent and `make retractcheck` on four witnesses whose phrasing
  had moved out from under them. Both were repointed rather than relaxed. **One class no gate
  could see** — ordinary prose cross-references — was fixed mechanically: ~70 `AGENTS.md D<n>`
  citations, 56 packet paths, 15 archive paths. **Dated `docs/status/` snapshots were
  deliberately NOT repointed**: a snapshot is history, and a statement in one was true where it
  stood.
- ⛔ **That mechanical sweep touched `AGENTS-STANDARD.md`**, an injected overlay that must be
  byte-identical across every repo in the ecosystem, and **nothing in this tree would have
  caught it** — the sibling conformance linter did, on byte-identity. Restored. **A tree-wide
  edit's file set is an input set, and the files this repo does not own are what must be
  excluded from it** (D14, eighth instance).
- ⭐ **`make retractcheck` reached a document its own header called structurally unreachable.**
  It excluded `docs/status/**` wholesale; the standard moves sent packets to `docs/outbox/`,
  which is not excluded, so **23 packets entered the live set in one commit** (165 → 188 tracked
  files). The header predicted *"every one would fire"*; **four of twenty-three did, all four
  quoting a retracted claim in a correction section, and none asserting one.** The distinction
  it said needed inventing — quoted-as-history vs asserted — already existed as the per-(row,
  file) `allow` field; what it lacked was a reason written at each entry. **D15's seventeenth
  shape, and the first where the input set widened rather than narrowed.**
- ⛔ **The mirror image landed on us at the same time, from outside.**
  `entity-system-conformance` measured that an **inbound** scanner keyed to
  `docs/status/ROUTING-*` prints `inbox: 0 packet(s)` the day a counterpart moves, byte-
  identically to a clean scan. **True of `docs/status/INBOUND.md` when they wrote it:**
  `entity-core-keystone` had already moved **47 packets, four addressed to us**, and two of those
  four had no tracker row — including **a decision on an open ask with a deadline attached**
  (`K-10`, below). The sweep now globs both homes, names `NO PACKET HOME` and `UNREACHABLE`
  rather than folding either into a clean count, and carries the coordination tree explicitly
  because it sits outside the sibling parent directory and was unreachable by construction.
  Watermarks added to all four trackers.
- ⛔ **NEW OPEN ASK ON US, and it is the only one:** keystone takes route (1) on `K-10` — **we
  prove `IdPatternTrans` and route it as a patch**, mathlib-free, landing in their `proofs/` as
  theirs, **deadline their next oracle re-pin**. It unblocks `docs/LEAN-SEAM.md` **L5**
  (`CLOSED-MODULO-H`). They also reproduced our `widened=1` correction on their own definitions
  and **generalised it**: 576 pairs, `widenedOther=0`, every widened pair under a universal
  parent — so the widening is safe by construction rather than per-row. And they named a
  load-bearing half of our transcription we had not stated: our `Pre` reconstruction *borrows*
  `splitSegs` and `matchesSeg` from the current tree, so it is a faithful "before" only because
  those two are byte-identical across the two commits. **They checked that; we had not.**
- **The README carried a bare universal quantifier that had been false since the first extension
  track was promoted** — *"today every model in them is on the `core` track"* — in the most-read
  published file here, through three promotions and nine extension modules, with every gate
  green. The 2026-09-07 sweep for that exact shape ran and read past it, because a quantifier
  inside a **layout description** does not scan as a claim (D14, seventh instance).
- Also: 22 aged status docs archived under `docs/archive/status/` with a breadcrumb index;
  `[[area]]` and `[[living]] internal = true` declared in `CANONICAL-DOCS.toml`; every packet
  stamped with `To:` / `From:` / `Tip:`. **`conform-audit`: 2 ERROR → 0 ERROR.** All eight claim
  gates green.

**2026-09-17 — RELEASE BOUNDARY. The drift gate fired on a facet the count could not see, a
two-day-old correction had reached two documents and stopped, and the item we had ranked
last-because-blocked is now first because the blocker was granted upstream.** No new modelling;
this was the pass that gets the tree to a clean, quotable state.

- ⛔ **`make driftclaim` was RED on arrival** — `entity-core-protocol` advanced **0.8.2.30 →
  0.8.2.32** while the previous session ran. **Classified before any prose was touched**, which is
  what D15's fifteenth shape requires: `.31` and `.32` changed **§9.1 and nothing else**, 10 lines
  between them, and **no model cites §9.1** — so the cited-section count is **15 of 29 before and
  after**. The facet that moved is the **live version**, which is gated only because nine sites
  once read `0.8.2.11` while it was `0.8.2.15` with the count unchanged and the gate green. *The
  gate that fired is the one added the last time this exact thing happened.*
- ✅ **§6.3 and §6.8 are byte-identical between `spec-data/v0.8.2.25/` and live `0.8.2.32`**,
  compared **by section span** rather than inferred from the unchanged count. `P-9`/`P-10` and
  `tla/AuthoritySelect.tla`'s transcription both survive `.31` and `.32` intact.
- ⭐ **`0.8.2.31` CORRECTED THE §9.1 CONFORMANCE FLOOR TO THE RULE WE MODELED THE SAME DAY, AND IT
  STRENGTHENS BOTH ASKS.** The floor had published *"selected by **WHO NAMED THE PATH**"* — the
  discriminator §6.8 corrected at `0.8.2.22` — for **eight revisions**, in the MUST-implement list
  an implementer builds from. It now reads *"whether the access serves a live caller's request"*
  and states row 1's conjunction outright: *"the caller's verified capability **AND** the executing
  handler's own grant, and **BOTH MUST pass**."* **`P-9` stands and gains a fourth home** — the
  floor gained the conjunction, the **arity** did not, and §6.3 is byte-identical. **`P-10`'s
  ceiling is what that conjunction IS**, so the row now published to implementers is the reading
  our finding rows measured as fail-closed, and the flattened reading `.31` removed is what
  `AuthoritySelectFlatBug` exhibits as an escalation. **Neither re-routed; both already filed.**
- ⛔ **FOUR SITES STILL SAID §4.7 CONTRADICTS A MODEL, TWO DAYS AFTER IT STOPPED BEING TRUE.**
  `README.md`, `docs/ASSURANCE-MAP.md`, `docs/FINAL-ASSURANCE-SUMMARY.md` and — worst —
  `SPEC-DRIFT-ASSESSMENT.md`'s **own summary table**, which disagreed with its own §4.7 subsection
  (`✅ CLOSED 2026-09-15`) inside one file with every gate green. The 2026-09-15 retarget's
  correction reached `AGENTS.md` and this file and stopped. **Each phrases the count in its own
  WORDS at its own VINTAGE** — *"eleven of the twelve"*, *"fifteen of the sixteen"*, a table cell —
  which is invisible to the anchor reading `N of 29 cited sections moved`.
  ⛔ **And the sweep for it under-enumerated on the first pass: three were found, the fix was
  written, and the FOURTH — `README.md`, the most-read published file here — surfaced only on a
  second grep with a different phrasing.** *A paraphrase does not age with its siblings; each
  restatement freezes at the value it was written with, so the class has to be swept by OLD
  VALUES, plural, not by the current sentence.* D15's fifth shape and D14's grep list in one
  defect; all four repaired by deleting the value and naming the subject.
- ⛔ **The off-pin group's `0 of 21` is stale, and for a reason the warning beside it did not
  cover.** That figure moves for **two** independent reasons: the **denominator** when a second
  subject retargets (which is what the existing note describes), and the **numerator** when live
  advances past the override snapshot — which fired here, because `.26`–`.32` changed §4.7 and
  §4.11 substantively. **`0 of N` is not a standing property of an override; it is a measurement
  with a shelf life**, and this one expired six revisions after `.25` was vendored.
- ⭐⭐ **THE WORKLIST INVERTED: §4.11 ARM (f) WENT FROM "WHAT NOT TO DO FIRST" TO FIRST.** It was
  blocked because the decisive distinction was *not wire-decidable as the text stands*, and the
  ask that would fix that (`A-35`/`A-36`) sat with the cohort's declared bottleneck seat. **The
  ruling landed in the SPEC instead**: `0.8.2.26` makes exactly the (a1)/(a2) split
  `entity-core-go` asked arch for, and `0.8.2.29` bounds the surviving choice — *where **any
  admitted request is in flight**, the peer **MUST NOT** close*. **Drain-then-close is now
  non-conformant**, which is the hole go's own comment named and could not test. ⭐ **The modelling
  case got STRONGER, not weaker**: a wire suite can now check *"the connection served a second
  request"*, but the new MUST is conditional on a **concurrency predicate** over a shared
  connection, which is `tla/Reentry.tla`'s subject exactly. **Fourth time an inherited blocker was
  already resolved in someone else's tree** — read the source before pressing an ask.
- ✅ **THE RELEASE GATE IS GREEN ON ONE CLEAN, SERIAL RUN.** `make matrix` — all
  **932** runs, re-run clean 2026-11-28 in one full matrix from a private copy of the tree, wave 4's light pass and fourteen new rows included (the 918 and the 794 before them had also run clean in one full matrix earlier the same day). Thirty of the 932 — the three `once` models — then left with §4.2b at 0.8.3.40, retired with the mechanism, not retracted, so the gate is now 902 — and the 902 also re-ran clean, the same day, in one full matrix after the `once` models were archived. **Then 1072**, after the second engines for eight subjects, T4 re-measured against §4.11 and the composed model re-pinned to 0.8.3.39: clean in one full matrix, the same day, with the completion line. The three toolchains ran serially and nothing else of this repo ran beside them; the host also carried other repositories' containers, each under its own cap, so this run is serial but not uncontended. **Then 1072 again at 0.8.3.41**, 2026-11-29, after the remaining core models moved from 0.8.3.39 to 0.8.3.41: clean in one full matrix from a private copy of the tree, with the completion line and no failing row. The run — every property, every negative control, every non-vacuity witness — reports its
  **positive completion line**, *"FULL matrix complete — properties held, controls caught,
  witnesses fired"*, rather than merely exiting 0, which is the only form of this claim the repo
  accepts. The eight claim gates and `make driftclaim` are green beside it, **re-run after** the
  documentation edits rather than before them. ⭐ *This discharges the previous session's open
  caveat, and the caveat was right for a reason worth keeping: its two `make check` runs were
  started concurrently against this repo's own serial-toolchain rule and both went green, so
  nothing was ever wrong — but **a green produced under a condition the rules forbid is not a
  green you can quote**, and no gate can tell the two apart.*
- 📋 **`§Next` gained a derived live worklist at its head** — 13 open rows, each naming the block
  that carries the detail. Nothing renumbered and nothing deleted: three other documents
  cross-reference those ids, and the closed blocks are kept in place because several of them
  record a written-down hypothesis that turned out **wrong**, which is the part worth keeping.
- ⚠ **Known and NOT fixed, recorded rather than quietly carried:** `spec-tool pins` reports **26
  commit-SHA citations** in three canonical docs (`LEAN-SEAM` 16, `STATUS` 8, `AGENTS` 2) that a
  reader of public `master` cannot resolve — [ADR-0012] Am. 1. This repo measured **0 unreachable
  on 2026-08-30**, so it regrew silently; the check exits 0 in reader mode and is not gated, which
  is exactly how. **Deprioritized deliberately at this boundary, not overlooked.**

**2026-09-16 (d) — §6.8's authority-selection MUST is modeled on two engines, the rule the
protocol seat said "cannot be checked by anything that exists" is checked, and the finding is that
two defects nobody linked are not independent.** The written-down next item (§Next `0**********.1`)
executed as scoped, including its own warning to transcribe from `spec-data/` and not from the
worklist — which mattered, because the worklist carried the refuted 0.8.2.21 discriminator.

- ⭐⭐ **`tla/AuthoritySelect.tla` + `tla/AuthoritySelectApalache.tla`** — a new `core` subject,
  `authority-select`, **`model_pins`-targeted at `v0.8.2.25`** because §6.8's selection rule
  **does not exist at the pin**: `v0.8.2` carries one direction of it and calls the
  caller-specified-path check one a handler performs *"voluntarily"*. 46 new runs (**641 → 687**),
  8 invariants proved **inductive** with closure, 8 controls, 2 finding rows, 4 witnesses.
- ⭐ **The ceiling is what makes a discriminator error FAIL-CLOSED — and that is new.**
  `MisclassificationCostsAvailabilityOnly` is green and quantifies over **all three** readings of
  §6.8's discriminator: with row 1's ceiling present, misfiling a row-2 access into row 1 can only
  REFUSE it. Remove the ceiling — the shape §6.3's one-`authority` signature forces — and the same
  misreading is a **confused-deputy escalation**. ⛔ **Neither half alone does it; both "holds"
  rows were RUN, not reasoned**, and the shortest counterexample is ONE hop with a live caller, no
  continuation and no stale token.
- ⭐ **It answers a gap the protocol seat wrote down.**
  `PROPOSAL-THE-REFUSAL-…` §11: *"`N5` is the only item in this round that cannot be checked by
  anything that exists."* §6.8 says its own defect is **wire-invisible** — *"both readings produce
  a well-formed response and differ only in which authority was consulted"* — so no vector can
  grade it. `WitnessSilentSubstitution` exhibits exactly that state: both readings ALLOW, different
  authorities consulted. That is `ECP-R24`'s shape and the third disposition
  `GUIDE-CONFORMANCE` §5.2a does not have.
- ⛔ **`P-9` — row 1's conjunction has no expression in the algorithm that must satisfy it.**
  `check_path_permission` takes ONE `authority`; `filter_listing` — whose own prose one paragraph
  above states the two-authority MUST — calls it ONCE; and the `EXTENSION-SUBSCRIPTION` §2.3 call
  §6.3 quotes **approvingly** passes the caller's capability with no ceiling. **The pin shows it is
  a residue**: at `v0.8.2` the listing filter said *"checked against the request's capability"*,
  singular, and the signature matched. The rule gained a conjunct and the arity did not move.
- ⛔ **The `N5` census MOVED and the seats now disagree.** That proposal recorded *"unbuilt at all
  three ground-up seats"*. **`entity-core-py` has since built it** — two `check_path_permission`
  calls, caller then `handler_grant`, citing *"0.8.2.24 N5"* by name. go and rust have not: all 16
  and both non-test call sites respectively are a single call. ⭐ **rust's listing-filter doc
  comment quotes the PIN-ERA sentence verbatim** — it is transcribing the version of §6.3 in which
  the rule was singular, which is `P-9`'s residue arriving in an implementation independently.
  Positive control run before believing any zero. Routed: `ROUTING-2026-09-16-f`.
- ⭐ **Their pin is 0.8.2.30, and §6.8 + §6.3 are BYTE-IDENTICAL to our `.25` snapshot** —
  extracted from both files and compared rather than assumed. D17's fourth item, and D15's
  fifteenth shape pre-empted rather than discovered.
- ⛔ **Three of our own gates caught three different things on the first run, which is the argument
  for them over the discipline.** `make coverage` rejected **three phantom core citations** — our
  module header wrote `EXTENSION-TREE §8.1/§8.5` and `EXTENSION-SUBSCRIPTION §2.3`, and the
  document-blind `§N.M` matcher read all three as **core** sections (the exact class `AGENTS.md`
  documents). `make obligations` refused the retarget until §6.3/§6.7/§3.11 carried written notes.
  `make enginecount` named all five stale `34 of 36` sites.
- ⛔ **And a D14 sweep the gates could NOT see.** *"Every `core` module is covered by all three
  engines of its family"* in `docs/COVERAGE-MATRIX.md` §4 went **false the moment this subject was
  declared** — a core module on TLC + Apalache with no Spin — with `make enginecount` green
  throughout, correctly, because it reads the declared per-subject sets and never reads that
  sentence. D14's sixth instance exactly: *a bare universal quantifier over our own artifacts whose
  set someone else grew.* Three sites repaired by **naming the module that fails the quantifier**
  rather than incrementing the count to twelve. `AGENTS.md`'s matrix paragraph lost two more
  hand-maintained figures the same way (see §Next).
- **`docs/LEAN-SEAM.md` O25 opened WITH the model, not after it** (D18): a hop's origin is chosen
  freely rather than inherited, so the domain is wider than any implementation — safe for every
  per-hop property here, and it means nothing in this model says a chain's origins are consistent
  along it, which is where a context-propagation bug lives.
- **Gate status:** eight claim gates green (`trackcheck`, `coverage`, `obligations`, `runcount`,
  `ledgercount`, `enginecount`, `specfreeze`, `retractcheck`). See §Next for the one thing this
  session did not finish.

**2026-09-16 (c) — arch's last two open frame questions are answered, one of them by correcting a
row of their own published table, and §5.5a's MUST turns out to live in no pseudocode in the
document.** No model was written this session and none was needed; the instrument was reading the
call path and censusing three implementations, and the packet says so in its own evidence-class
header rather than letting its confidence imply otherwise.

- ⭐⭐ **`S-8` — the only row arch's board carries for this seat — is ANSWERED in full.**
  `ROUTING-2026-09-16-d-…`. Items 2/3/4 landed 2026-09-14; **items 1 (the multi-granter root) and 5
  (identity rotation) — the two they flagged as the weakest links in their own analysis — are
  answered today.**
- **Item 5 is decided by `EXTENSION-IDENTITY`'s own text, in their favour and more strongly than
  their reading.** §9.5 says outstanding third-party caps **die** on retirement and *"consuming
  extensions stay rotation-agnostic"*; §3.2/§10.1 make namespaces per-agent by construction.
  **Residue:** §9.5's three death causes are all *retirements*, and §4.3's graceful handoff — the
  path §13.3 recommends as routine hygiene — is in none of them. The same silence our own `N1`
  found, one consumer downstream.
- ⛔ **Item 1's GAP was already theirs and the CLOSURE is wrong.**
  `PROPOSAL-THE-FRAME-IS-A-CONSTANT…` §2.2 found the gap first (we say so first in the packet, and
  reading their prior art is what stopped us filing a duplicate). Its foreclosing premise — *"the
  assembler … is the only peer that will ever evaluate it"* — **is prose enforced by nothing.**
  §5.5's multi-sig root-trust branch accepts if *some* signer is the local peer and signed, which
  is true at **every co-signer**, and go implements it literally. So the same K-of-N cap frames at
  `/B/*` under match-time and `/A/*` under mint-time: **a cell where the two readings differ**,
  which their §8 states is grounds for withdrawal. **We argue it is not** — mint-time gives the
  group one answer where match-time gives K — so what it withdraws is *"seven of seven identical"*
  and *"nothing waits on this."*
- ⭐⭐ **And the finding neither item asked for, routed as `P-6`: §5.5a's granter-frame rule —
  a MUST with three surfaces, five named conformance vectors and two separately-named defective
  architectures — appears in NO pseudocode in the document.** All eight authorization functions
  (`matches_scope`, `check_permission`, `check_resource_scope`, `is_attenuated`, `grant_subset`,
  `scope_subset`, `pattern_covers`, `check_path_permission`) take `local_peer_id` and nothing else,
  at our pin and at live **0.8.2.27**. `pattern_covers` canonicalizes **both** operands against the
  verifier, which is §5.5a's own footnote's *canon-against-wrong-frame* by name; `is_attenuated`
  receives no `included` map, so the required input is not reachable from inside the algorithm that
  must satisfy it. **All three peers thread three frames and none implements the spec's form** —
  `D28`, and it is `D24`'s twin: same call path, *which frame* rather than *which comparison*,
  ratified there and open here.
- **The strongest evidence it is unfolded rather than deliberate: the held proposal's own change
  list proposes REMOVING "the per-link frame parameter" and "the granter-frame parameter" from five
  functions that do not have one.** The document enumerating the change sites believes the
  threading landed.
- **`P-8` / `D27` — the fallback nobody ruled.** When a granter resolves but its `peer_id` does not
  (unknown `key_type`, wrong key length), **go denies; rust and py substitute the VERIFIER's
  frame** — the escalation direction. Rust's `None` arm is `PeerData::canonical_peer_id`, which is
  `D25`, the same hand-rolled table whose own caller records a shipped Ed448 regression.
  ⚠ **Reachability is unmeasured and the row says so** rather than rounding up.
- ⛔ **DELIVERY WAS MEASURED FOR THE FIRST TIME, WITH THE RECEIVER'S OWN INSTRUMENT, AND OUR
  DEFAULT WAS WRONG IN BOTH DIRECTIONS.** `spec inbound` over the cohort: arch's ledger **cites all
  six extension packets by name** and rules them deliberately unread (*received and parked*, a
  state our trackers did not have) — and our single `owed` row was **a false obligation we
  manufactured**, `PREHELLO-AUTHENTICATE`'s prose `**To:** architecture review, then …` matching
  arch's alias, so a packet `entity-core-protocol` adopted and ruled sat on arch's books. Four
  unaddressed packets retrofitted; **zero owed** now. **A delivery-state default is a claim, and
  ours had never been checked against the tool that decides it.**
- **Their pin moved twice inside the session** (0.8.2.26 → `.27`), shifting §5.6 by eleven lines
  under a draft that cited line numbers. All claims re-verified and held; **packet citations are by
  symbol now**, which is `AGENTS-STANDARD.md`'s own rule earning itself in one afternoon. *A line
  number into `spec-data/` is a pin; a line number into a sibling's live tree is a claim with a
  half-life of hours.*
- **Gate status:** all eight claim gates green. `make matrix` not re-run — nothing this session
  touches a TLA+, Spin or prover model. Coverage unchanged at **27 of 91**; obligations unchanged
  at **122 of 365**.

**2026-09-16 — the abstraction nobody noticed making is modeled, the forgery is exhibited, and
two of our own claim gates were reporting green over stale numbers they could no longer see.**

- ⭐ **`docs/LEAN-SEAM.md` O23 has its first models: `tamarin/Resolution.{pv,spthy}` and
  `tamarin/ResolutionDiscard.{pv,spthy}` with two controls, both provers, 8 new runs
  (633 → 641).** These are the first theories in this repo that give the adversary **the ADDRESS
  as well as the term.** Every other prover theory here takes capabilities and chain links as
  terms off `In(...)`, so *"resolve entity by address"* had no representation and there was
  nothing to forge — which is how a green active-attacker result coexisted with the live
  capability forgery `0.8.2.23` closed, on text that was in our pin.
- **The forgery is EXHIBITED, not argued.** `ResolutionBug` removes ONE of five key bindings, at
  `included[leaf.data.granter]`. ProVerif's trace builds a leaf whose `granter` is A's honest
  address and a signature entity whose `signer` is A's honest address, then answers the
  verifier's `included[addr_A]` lookup with the adversary's own `system/peer` entity. **Every
  address-level check in §5.5 passes because every address is honest**; §3.5's normative signer
  check passes; `skA` is never used. Both of §1.8 item 1's conformant mechanisms close it.
- ⭐ **And the new finding is about the mechanism CHOICE, which no wire probe can decide.**
  §1.8 attaches a ⚠ to mechanism (b) — *"depends on this item running at EVERY ingress"* —
  and `ResolutionDiscardBug` executes that sentence: item 1 skipped at **one of five** ingresses,
  the other four still validating, and the same forgery returns one level down with the peer
  **wire-indistinguishable** from its green twin. So the two blessed mechanisms are **not equally
  robust to partial adoption**: (a) is one check at one site and cannot be half-adopted; (b) is a
  check at N ingresses and N-1 looks exactly like N.
- ⛔ **The cohort census corrected a live ask rather than duplicating it.** `entity-core-go`
  routed `ROUTING-2026-09-15-c` asking arch to rule §1.8 as **receive-boundary** (go/rust) or
  **resolve-time** (py), off a probe using an *unreferenced mis-keyed entry*. Reading the three
  sources says py's `200` is **not a later enforcement of the same mechanism — py implements the
  OTHER one**: `included` is a **LIST** in `protocol/envelope.py`, `find_included` scans by the
  entity's own `content_hash`, and there is no wire key anywhere in the structure. A ruling
  framed as boundary-vs-resolve-time has no place to put a mechanism-(b) peer, and a check set
  asserting refusal of an unreferenced mis-keyed entry is asserting mechanism (a) while §1.8
  says (b) is conformant. Routed:
  `docs/outbox/ROUTING-2026-09-16-a-entity-system-architecture-the-1-8-enforcement-point-question-has-a-third-answer-and-it-is-mechanism-b.md`.
- ⛔ **O23 STAYS OPEN and the verdict did not move.** One of thirteen prover subjects carries the
  indirection; twelve still abstract it, and §5.5's multi-sig arms — whose per-constituent
  `included[candidate]` lookups are in the same class — are modeled nowhere. The row is RESTATED,
  the O11 way: measured, proposition survived, **scope** was wrong (*"nowhere, in any engine, on
  any track"* is now false of one subject and true of the rest).
- ⛔ **`make enginecount` WAS GREEN OVER FOUR SITES READING `33 of 35`, INCLUDING ITS OWN
  LEDGER AND `AGENTS.md`.** Its site check validated every `N of M` *whose M is one of OUR
  denominators*; adding a subject took the total to 36, so `33 of 35` had a denominator that was
  no longer ours and was skipped — and `seen` came out True anyway off the correct `9 of 9`
  pair in the same sentence. **Neither the wrong-pair branch nor the no-pair branch fired.**
  `make runcount` failed the same afternoon in the opposite direction, reporting *"the site no
  longer states the per-track split"* — a true message naming the wrong defect — because its
  README pattern was anchored on the literal `95 model files`, four words below its own comment
  forbidding exactly that.
- ⭐ **Both are now `docs/DISCIPLINE-CHARTER.md` D20, ratified on a third bite in a third shape** (the first was
  `ledgercount`'s `**40 rows**`, 2026-09-14): *a gate recognises a claim through a MATCHER, and
  the matcher must not depend on the claim's own value.* Matchers classify by an invariant noun
  now, with the value-keyed arm underneath as a fallback that states its own blind spot.
  **And the teeth-test checklist grew a third input: a wrong DENOMINATOR.** Every gate here had
  been broken on its numerator and none on its denominator.
- ⛔ **`make obligations` was crediting off-pin citations against the PIN's denominator.**
  `coverage-check.py` holds a `model_pins` file's citations out of the pin's claim;
  `obligations.py`, written two days earlier for the express purpose of not dividing by an
  artifact of ours, walked `models` entire. So §4.7's **pin** obligations counted as examined for
  a day after `make coverage` had removed §4.7 from Matrix A and said out loud that nothing
  verifies it as the pin states it. They share the partition now, the split is printed beside the
  headline, and a section cited only by a pin-overridden model must carry a note.
  **The published hole went 120 → 122 of 365**, which is the fix working.
- **Gate status:** all eight claim gates green; `make -C tamarin matrix` green (17 ProVerif and
  16 Tamarin greens, 17 + 17 controls, every verdict exactly as declared). Core coverage is
  unchanged at **27 of 91** — the five new sections are cited only off-pin, so they enter the
  §3f grid and not Matrix A.

**2026-09-10 — the answer we sent a counterpart is now a theorem, and the program behind the
numbers we sent is now in the tree, which it was not when we sent them.** Both counterparts
signed off on the design the same day; nothing in this repo blocks anyone.

- **A-31 reached arch and is ACCEPTED** — verified in their tree on 2026-09-10, in their own
  cohort open-items list, not inferred. They reproduce the measurement, drop the K2
  hold on the R11 sentinel fold, accept the text ask (*state the star-free requirement*, landing
  as a `0.8.2.20` core proposal), and carry our three stated limits rather than dropping them.
  **They read it off a tracker row, and say in the same breath that tracker rows are not on the
  inbound surface their tooling scans** — a `ROUTING-*` file is. Worth knowing before the next
  packet: it got in by accident.
- **The star-free result is a THEOREM now**, `matchesSeg_starFree` — on a star-free pattern,
  keystone's own `matchesSeg` **is** list equality, at **any** length, because on that class
  neither wildcard arm (including the interior one K2 is about) is reachable. Proved against
  their definition inside a copy of their tree, under the Lean their `lean-toolchain` pins, on
  the standard axiom set. `make leanlemma`; `ROUTING-2026-09-09-KEYSTONE-SCOPE-SUBSET-TYPING.md`
  §14. The bounded-sweep hedge comes off the half arch was holding a fold behind. **K-4a is still
  unruled and this does not touch it**, which is exactly why the fold could ship without it.
- **What is NOT proved is stated rather than rounded off.** The bridge *star-free ⇒ §5.4's three
  guards all fail* is a string fact core Lean has no reasoning for and this peer is deliberately
  mathlib-free (keystone's A-3, declined and re-tested today — the answer held). It is **checked
  by evaluation** over all 84 patterns instead, decidable per sentinel. `mp54` is still our
  transcription; still not a chain result.
- **The A-31 sweep was never in the tree.** It ran in a scratch directory, arch folded against
  it, and for a day the only artifact behind *3276 pairs, 108 disagreements* was the table
  quoting them. Now `make leanlemma`'s `eval` rows carry every figure one-to-one, five controls
  each fail for their own reason, and declared prose sites fail the build when they state a
  number the sweep no longer produces. **`docs/DISCIPLINE-CHARTER.md` D15, fourteenth shape: a number derived by a
  program that is not in the tree is a recollection with a decimal point on it.** Gating it also
  produced the complement measurement (`interior=624/108`), which bounds *"exactly the interior-`*`
  class"* from both sides where the published version bounded it from one.
- **THE K2 CHAIN QUESTION IS ANSWERED AND THE ANSWER IS "NO" — composition adds nothing.** Both
  admission relations are transitively closed, so §5.6's *"widens authority down a delegation
  chain, where nobody re-checks"* names the wrong place: **the over-grant is complete at the first
  link.** `ksSoundKS = specSoundSpec = 0` — each peer's attenuation check implies containment under
  the matcher that peer dispatches with, so **neither escalates against itself** and K2 is a
  cross-implementation ALLOW divergence rather than an internal escalation (**R12** corrects our own
  unscoped sentence). **The bound that is actionable today, without K-4a: an over-grant requires a
  PARENT grant pattern carrying an interior `*` — 147/147 and 30/30 — and never an unusual child.**
- **And a correction routed to keystone, cc arch, because it bears on the fold arch is sequencing.**
  Their F69 tells arch that their python peer *"already implements arch's proposed repair … a total
  wrapper returning a never-match sentinel."* **Executed — it does not.** `_canon` returns the input
  unchanged, the same shape as the `entity-core-go` `canon` arch quoted as the defect, and the
  fallthrough is not never-match: three of four rejected forms **match themselves**. So repair (b)
  has no implementation precedent and *"incidental in three of five"* is four of five. **The two
  claims in that bullet they executed are both correct and reproduce** — it is the one they read
  that fails, which is F69's own headline one channel further out.
  `ROUTING-2026-09-10-KEYSTONE-CANON-SENTINEL-CLAIM.md`.

**2026-09-09 — the standard this repo works to is now a discipline with a gate behind it, and
the experiment a rule asked for one track over paid out.** Three things, and the first is the
one to read.

- **D16 and D17 are ratified** (`AGENTS.md`), and **`make enginecount`** is D16's enforcement
  point. The standard: **two structurally different engines, minimum, before a result is
  published as a property of the protocol; a result carried by one says so by name.**
  `docs/CORROBORATION.md` is the per-subject ledger — subject → files → engines — and the gate
  derives the engine set from the **GREEN** gate tables, not from which files exist, then fails
  on a stale exemption, an undeclared subject, or a prose site whose pair has drifted. It is
  **47 of 54** subjects overall and **9 of 9** on the extension tracks. The figure it replaces
  ("five of the nine") was written by hand on 2026-09-08 and was stale the next morning, which
  is the fourth artifact in this repo to fail that way. *(This line said 30 and 6 when it was
  written this morning and moved by lunchtime, when `identityrecovery` gained its second engine
  — which is why **this file is now a declared `enginecount` site**. It was stating the live
  pair and nothing was checking it: a paraphrase of a live claim, invisible to a search for the
  subject and to a search for the canonical words alike.)*
  **The gate earned its keep in the hour it was written**: its first draft counted an engine as
  present when a *file* with that extension existed, and so credited Tamarin with the replay
  result on the strength of `BindingReplayBug.spthy` — **a file whose whole job is to fail**.
  A control is not corroboration. Fifth consecutive session in which a new gate's first draft
  was wrong and only running it found out.
  **D17** is the other half of the same instruction: *an unenforced obligation is a defect, and
  so is a spec that lets two implementations disagree.* Where a spec states a MUST, name the
  operation that enforces it and the vector that exercises it; where either is missing, the
  absence IS the finding. Eleven of twenty-four routed findings already have that shape — the two
  added on 2026-09-09 are both of it.
- **O20 closed by the experiment it asked for, and the answer was not the one attestation gave.**
  `tla/QuorumSignerSetApalache.tla` lifts the index order `QuorumSignerSet.tla` hard-codes into
  its `Init`. **Four of §QUORUM:4.2's five checked properties are unaffected**; one is not, and
  `CohortNeverSilentlyRevertsWhenAcyclic` — green on the same lifted cinit — says what the
  assumption really is: **acyclicity of one relation**, weaker than the index order the model
  assumed. On attestation the same experiment found a requirement *stronger* than the prose
  (F5/O10). Two tracks, one method, opposite answers, neither predictable from the other.
  The violated row is **Q8**: on a `supersedes` cycle §4.2 hands back the roster frozen at
  `:create`. Graded **B** — the input is not constructible under content addressing, and *that
  unstated argument is the finding*. It also carries a live cohort split in kind (**D15** in the
  divergence register): Rust and Python fall through, **Go recurses without bound**, its
  `visited` set rebuilt per call so it does not span the alternation — F5's mechanism in shipped
  code.
- **Second engines went 5 of 9 → 6 of 9 → 7 of 9 → 8 of 9 → 9 of 9; the matrix went 461 → 487 → 533 → 574 → 609 runs.**
  `QuorumSignerSet` was the module carrying Q1, this repo's most-quoted quorum finding, and
  Q1–Q4 are now reproduced by a second, structurally different engine.
- **`IdentityRecovery` got its second engine the same day, and it is the one that mattered most
  — `tla/IdentityRecoveryApalache.tla`, 46 runs.** It carries **I2**, the only S1 finding live
  in shipped code, as a **negative-reachability** result: §9.4's prohibition is green precisely
  because the accepting path is unreachable. That claim is now **inductive**, so it covers
  unbounded replay where `MaxDeliveries == 2` covered two, and every claim the TLC module makes
  reproduces.

  **Two new findings on a subject nine findings had already been routed from, and D18 is what
  they cost.** The restrictions that mattered were **not in `Init`**: the enumeration written
  yesterday walked all nine extension models' `Init` predicates and filed this one under "not in
  the class", which was true of `Init` and useless about the model. What restricted it was a
  **cache variable with no key**, an **action that did not exist**, and a **bounded counter**.
  §5.1 writes the §9.4 anchor under the `quorum-publish`'s `published_handle`; §9.4 reads it
  under the recovery's `old_handle`.
  **N1 — a routine privacy rotation disables compromise recovery.** Section 13.3 rotates the
  handle by dual-sig, *"the quorum doesn't sign this"*, produces no `quorum-publish`, and no
  section requires a re-key or a re-publish. So the anchor stays at the pre-rotation key, §9.4
  looks up a key nothing wrote, and §9.6's only remedy for a stolen key fail-closes. **All three
  implementations are exposed identically** — Go's handoff arm says so in a comment ("No
  additional caches to update"); the others have no branch. That is a **C2** row: nobody
  diverged, everybody implemented the sentence that exists, and the defect is in the one that
  does not.
  **N2 — `update_handle_cache_to` is named in a normative dispatch table and defined nowhere**,
  and its two readings each satisfy ONE of two properties the spec states: move breaks §6.3's
  idempotent semantic (Go), retain makes §9.4 usable once per published handle (Rust, Python —
  and Python does not implement the handler at all). Three implementations, three answers, **C3**.
  The reading that satisfies both — copy to the new key, keep the old — is a **green row plus a
  witness**, not a suggestion, because the one remedy this repo published without measuring is
  the one that came back corrected.
  Routed: `docs/outbox/ROUTING-2026-09-09-IDENTITY-HANDLE-CACHE-KEY.md`. Ledger rows **O21**
  (closed, assumption false) and **O22** (closed the same day — see below).
- **`IdentityProcess` got the last second engine on the extension tracks —
  `tla/IdentityProcessApalache.tla`, 40 runs — and O22 closed by being measured, like O10 and
  O20 before it.** `IdentityProcess.tla` has three variables and `Next == UNCHANGED vars`: it is
  **one arrival**. §6.3's arrival path is a **loop** — phase 2's handlers and phase 2a's unbind
  WRITE the tree that §3.6 steps 2 and 3 later READ — so one arrival cannot represent either half
  of it. Every ported claim reproduces; two new findings do not exist in the old domain at all.
  **N3 — a revocation deleted on arrival leaves the cert it names permanently valid.** I2 already
  said an arriving `revocation` is unbound by phase 2a. §3.6 step 3 looks revocations up *in the
  tree*, so the cert is then admitted on every later arrival — I2's data-loss claim becomes an
  authorization claim, and the step between them needs a second arrival. **Section 6.4 prices this
  exposure against a bound its own arrival path removes**: *"the window's bound is the convergence
  latency"*, and *"a peer that has not yet observed it will cascade when the revocation arrives via
  sync"*. It arrives; it does not cascade; the window never closes. Its MAY-level mitigation
  ("reject if revocation is observable") re-reads the same deleted entry. Rust and Python exposed
  (**C2**), Go not (**C3**) — and the **green under `ConstInitOK` is half the finding**, because it
  names which repair closes it.
  **N4 — an `identity-retirement` is undone by the retired cert arriving again.** Phase 2
  dispatches on `(kind, function)` and consults no state; phase 1 readmits the cert because §4.5
  says nothing about liveness and §ATTEST:4.3's liveness is supersedes plus revocation. **This one
  is violated under `ConstInitOK`, which on this track is the UNION of all three implementations'
  repairs** — no cohort workaround touches it. Rust and Python are exposed (**C2**, register D18);
  Go escapes by implementing three of the seven dispatch rows as no-ops (**C3**, D19), which is not
  a defence. Both candidate repairs are measured green.
  **And N2's class, enumerated (D14): all SEVEN handler names in §6.3's dispatch table occur
  exactly once in the whole document — in the table.** None is defined anywhere, which is why both
  of N4's repairs are statements about text that does not exist.
  Routed: `docs/outbox/ROUTING-2026-09-09-IDENTITY-ARRIVAL-PATH-STATE.md`.
- **`QuorumTrust` got the last second engine anywhere on the extension tracks —
  `tla/QuorumTrustApalache.tla`, 35 runs — and it corrected a claim rather than finding a defect.**
  §4.2.1's cache-invalidation contract has **three** invalidation triggers.
  `tla/QuorumTrust.tla` has an action for two — trigger 3, *authority-revocation arrival*, is in
  no action, no constant and no invariant — and `ROUTING-2026-09-07-QUORUM.md` published *"the
  §4.2.1 contract is **exactly sufficient**"* naming those same two. **A sufficiency claim over an
  incomplete rule set is a claim about a different contract.** The re-measurement favours the
  spec: with the revocation action added, `CacheMatchesValidated` is green *and inductive* over all
  three triggers; trigger 3 now has a negative control it never had; and the old two-trigger form
  is a required-violation row (`OnlyAcceptInvalidates`), so it cannot go quiet again.
  **The transferable piece is D13's cheaper half arriving through a domain rather than a grading
  criterion: a green whose subject is a RULE SET is only as complete as the model's ACTION SET,
  and nothing about it looks incomplete from inside** — every row passed, every control had teeth,
  and the missing trigger produced no failure to investigate.
- **Q5's remedy was the wrong closure, and the amendment survives the remedy.** Q5's fix was a
  **read-side** closure (only validated entries are readable), which is sufficient only because
  that model's tree cannot shrink. §8 permits `tree:put` to these paths and `tree:put(path, null)`
  is an unbind; with unbinds admitted the read-side closure holds **and the cache still goes
  stale**, because non-trigger 2 forbids invalidating on the write that removed the entry. What
  §4.2 needs is **write-side**: the readable set changes only through validate-accept. Routed as
  an amendment to Q5, not a new number
  (`docs/outbox/ROUTING-2026-09-09-QUORUM-CACHE-WRITE-CLOSURE.md`); **O11 restated and still
  OPEN**, which is a fourth ledger outcome — measured, proposition survived, strength wrong.
  That note's §5 **declares the cohort census for the two new directions was not taken**, because
  naming a census is not taking one.
- **And the D18 sweep had already cleared this module on the wrong question.** Its table row reads
  *"`~cached[q]` on `Walk` — not in the class"*, which is true of that guard: §4.2.1's "recompute
  on next call" IS a cache-miss guard. The sweep asked which guards looked suspicious where D18
  asks *what legal state can this model not represent*, cleared the one it examined, and stopped.
  All three real restrictions were elsewhere. **A discipline can be applied and still not asked.**
- **A ported invariant can carry the old domain in its antecedent, and only the checker found it.**
  `SeedRowReachable` ported verbatim **failed the inductive step** — on a cert that legitimately
  does not dispatch because step 3 revoked it, which is correct behaviour and not I1. The claim was
  always about the kind gate; the single-arrival domain made the missing antecedent invisible. Its
  sibling `UnbindOnlyOnRejection` needed the same widening and we predicted that one. Also caught by
  reading a trace rather than an exit code: N4's first counterexample was a retirement followed by a
  first-ever cert — nothing had been torn down, so nothing was "undone". True instance, wrong
  mechanism, and the row now requires the teardown. Sixth consecutive session for that corollary.
- **Two gates were widened by their own failure, in the hour they failed.** `make runcount`
  derived a total that was **eight runs short** because `APALACHE_FINDING` — a table added to
  `tla/Makefile` the same session and wired into `matrix` — was in no row of its `DERIVATION`
  list. It would have gone green the moment eight prose sites were edited to the wrong number.
  `tools/runcount.py` now fails on **any** gate table in an engine Makefile that no row counts,
  with a `NOT_RUNS` list carrying the reason for the four that legitimately are not runs. And
  `make enginecount`'s declared-site list, written yesterday, was already missing a site: **this
  file**, whose D16 entry states both derived pairs and moved by lunchtime. Declared now, and
  teeth-tested by breaking it. *The input set of a gate is a claim — including the input set of
  the gate that checks claims about input sets.*

*Also this pass:* the Apalache "Could not find or create directory" flake **recurred** (one row,
mid-sweep, green on retry) after the previous handoff recorded it as absent. It is
environmental, it reads exactly like a model failure, and a sweep that hits it needs the row
re-run rather than the model debugged.

**2026-09-08, second pass — the corroboration gap went from 2 of 9 to 5 of 9, and closing the
last attestation module produced a finding neither engine could have produced alone.** Three
new Apalache modules: `AttestRevokeApalache` (completing the attestation track),
`QuorumKofNApalache` (§4.1) and `IdentityCertChainApalache` (§3.6 / §9.2). Matrix 431 → 461.
Three things to carry:

- **F5 stopped being a reading and the reading was wrong.** `AttestRevoke.tla` restricts *both*
  the supersedes and revocation pointers to lower indices, so the assumption F5 was about was
  hard-coded in the only model that could have measured it. The Apalache port makes the two
  restrictions separate constants and encodes §4.3 as its defining equation. Result: **§4.3's
  liveness predicate has no unique value on a configuration where BOTH graphs are acyclic** —
  the dependency runs supersedes-reach then revoked-by, and §4.3's `visited` set guards one hop
  of a recursion that alternates. What the section needs is a **joint order over both
  relations**, which content addressing supplies and no sentence states. `LEAN-SEAM.md` **O10
  is CLOSED and its assumption was rewritten to close it.** The transferable line is in
  `AGENTS.md`: *an assumption hard-coded into a model is invisible to that model, and a second
  engine is worth most where you point it at the first one's `Init`.*
- **The port cost is in the recursion, not the model.** The obvious unrolled-ladder encoding
  OOM-killed the 2 GB cap because negated existentials become universals and Apalache expands
  those — |Nodes|^(2k) leaves at depth k. Building the ladder as a chain of **state variables**
  is linear and runs in three seconds, but it swaps a depth obligation for an
  existence-and-uniqueness one, and neither failure prints anything. `LadderIsFixedPoint*` and
  `FixedPointUnique*` are green rows for that reason. `AGENTS.md` carries it as a fourth
  encoder fact.
- **`docs/archive/status/SEVERITY-2026-09-08-FINDINGS-TRIAGE.md` is new** and grades all 21 spec
  findings: **6 structural (in 4 clusters), 6 high, 7 moderate, 2 editorial.** Its §4 is the part worth reading
  — **nine of the twenty-one share one shape**, a normative obligation stated in one place whose
  enforcement is assumed to happen somewhere that does not do it. One of the four structural
  findings is live in shipped code rather than latent in a document.

The 0.8.2 re-target is **complete**: the models were re-read against the new snapshot, the
normative surface 0.8.1/0.8.2 added was modeled, and `spec-data/MODELING-PIN` moved to
`v0.8.2` as the **last** step of that work. What is proved, at demonstrator altitude:

- **TLA+ track.** **11 modules** bounded-exhaustive in TLC — the 6 Core-Protocol concurrency
  modules (reentry, conn, store, revoke, emit, register), the composed 2-peer `Core` model,
  the two added at 0.8.2 (`Authority`, `Bounds`), and the two added by the second gate audit
  (`ConnCodes` §4.7, `Bootstrap` §6.9) — safety **and** liveness. Apalache proves **23 safety
  invariants across all 11 modules** *inductive (unbounded in steps)*; liveness stays
  bounded-exhaustive in TLC + Spin by nature.
- **Cross-check.** Spin **independently re-encodes all 11 modules** from the spec (reproducing
  the marquee Class-G reentry deadlock); both Spin and Apalache agree with TLC on every
  green result and every negative control (`docs/CROSSCHECK-RESULTS.md`).
- **Prover track.** Tamarin + ProVerif close **14 lemmas in lockstep** (unforgeability,
  no-escalation, binding/no-replay, caveats, depth-bound, deep-chain frame integrity,
  expiry, malformed-temporal ingest, third-party chain topology, K-of-N multisig,
  revocation, persistent re-check). No-replay is proved by **both**, in different theories:
  Tamarin inside `Binding.spthy` (a linear consumed-nonce fact), ProVerif in a separate
  `BindingReplay.pv` (injective correspondence over a challenge-response handshake, because
  ProVerif's tables are not atomic under replication). The 15-vs-14 count is that packaging
  difference, not a coverage gap; the one real tool asymmetry is `RevokeMech`.
- **One protocol finding**, the repo's first that is a defect in the spec text rather than a
  boundary worth stating: **§4.7's error-code table gives two contradictory normative answers**
  for an `authenticate` arriving before any hello nonce was issued — 401 `invalid_nonce` by
  its row 6 (and §4.6 step 1), 400 `connection_sequence_error` by its row 10, both MUSTs, in
  one table, on the very field §4.7 tells clients to key error handling off. Exhibited
  independently by TLC, Apalache and Spin — and **already divergent in the wild**: **six**
  distinct behaviours across the 46-peer keystone cohort and the three ground-up impls, with
  no `validate-peer` probe for the input. **Adopted and ruled 401 `invalid_nonce`** in
  `entity-core-protocol`; the census has since been *measured* by `entity-core-keystone` rather
  than read, which upheld ours and corrected two things we published. Full statement, both
  corrections, and why our four-word remedy was incomplete: `docs/PROPERTIES.md` §D.1.
- **The full matrix is 1280 runs** and `make matrix` is the gate: **green** (does every
  property hold?) + **negative controls** (could it have failed?) + **witnesses** (does the
  model do anything?). Green alone answers only the first question, which is why `make
  check` now says so out loud. `make coverage` runs first and checks the coverage *claim*
  against the models' own citations.
- **Nothing is deferred.** The composed whole-protocol Apalache conjunction — carried as
  "consciously deferred" since Phase 1 — was proved in the 0.8.2 audit, the four modules
  that had single-tool coverage now have all three, and the last two single-engine *section*
  rows turned out to be phantoms and are now real modules on all three engines.

- **The Lean seam now has a second gate, and finding out why it needed one is the result.**
  `make leanseam` checks that the Lean *text* our assumption ledger cites has not moved. It
  cannot check that the text still *proves* what the ledger says — and nothing did.
  `lake build EntityCoreProofs` is called "the proof check" in five places in the keystone
  peer — the lakefile, the proof-library root, the peer's `profile.toml` testing contract and
  two status docs — and **is invoked by no Makefile, script or workflow in that tree** (which
  has no CI directory at all); ten ledger rows rest on named Lean theorems and every one of
  them rested on a build nobody ran.
  Worse, the claim is wrong as written: **a `sorry` is a warning in Lean, so `lake build` exits 0 and prints "Build
  completed successfully"**, and so does a hand-written `axiom` standing in for a proof —
  each built and observed, not reasoned about. Exit status catches one failure mode in
  three. `make leanproof` therefore grades the **axiom sets**: EVERY declared `#print axioms`
  gate, exact set per declaration in both directions, tied to the ledger's own pin block,
  with five controls (`neg-sorry`, `neg-axiom`, `neg-ungate`, `neg-dropfile`, `neg-broken`)
  each required to fail for its own reason on the declarations it names. **6 runs, separate
  from `make matrix`'s total** *(this read "separate from the 277" until 2026-09-16 —
  a paraphrase `make runcount` cannot match, stale through every increment to 641)* — they
  need the sibling
  checkout, and every published number here is reproducible from a bare clone.
  `docs/LEAN-SEAM.md` §7.
- **The tier was then audited before it was committed, and the audit found five things.**
  Framing: *we just built a gate whose whole
  subject is gates that assert less than they claim; does this one?* Five hypotheses, five
  confirmed. The sharpest: **the green gate met D13 and its own controls did not** — each
  declared a reason-code *count*, which any three contaminated declarations satisfy, in a
  table written the same day it cited the three Tamarin controls that made exactly that
  mistake. All controls now declare **which** declarations must carry each code. Also: a
  fifth control for the file-level case, a misdiagnosed missing-image error, the "eleven
  CLOSED rows" miscount above, and `runcount`'s own first draft failing D13. **No new
  discipline** — every finding is an instance of D13/D14/D15, which is the useful part.

| slice | runs |
|---|---|
| TLC green (22 modules + Store liveness slice + `Reentry3` + `Core3` + `RevokeDeltaZero` + 15 T4 classifier rows (11 on §4.11, 4 on Store) + `RevokeChain` + `RevokeChainDrop` + `TwoClocks` + `TwoClocksSenderClockSafe` + `HashGrant` + `RefusalOrder` + `RequestReach` + `RequestReachSkewed` + `CaveatDeny` + `FrameCanon` + `FrameCanonLocalSamePeer` + `BootstrapAllGrantless` + `RegisterAuthz` + `AuthoritySelectMaxScope` + `AuthoritySelectEmptyBound` + `RevokeEmptyInterval` + `PreAuthBytes` + `PreAuthBytesToAuth` + `RefusalOrder39C` + `RefusalOrder39CClassify` + `RevokeChainC2ConfigChain` + `ConnCodesNoByteReading` + 7 rows reading 0.8.4 as released (`RefusalOrder42A`, `RefusalOrder42AClassify`, `ConnCodes42A`, `PreAuthBytes42A`, `PreAuthBytes42ARefused`, `PreAuthBytes42AOneMsg`, `PreAuthBytes42AP4c`) + `RefusedClose` + `RefusedCloseNoPipe` + `Withdrawal` + `WithdrawalTwoSess` + `WithdrawalThree` + `WithdrawalClockBackAny` + `WithdrawalMarkerUnheld` + `WithdrawalJudgeRenamed` + `WithdrawalJudgeRenamedUnheld` + `WithdrawalFoldedTwoSess` + `PathPeers` + `PathPeersPerAccess` + `GrantUnion` + `GrantUnionCeiling` + `GrantUnionWide` + `GrantUnionThree` + `GrantUnionFirstPassesM5` + `GrantUnionCompute342` + `GrantQuery` + `GrantQueryRelax` + `GrantQueryTwo` + `MintDepth` + `MintDepthLong`) | 91 |
| TLC negative controls | 163 |
| TLC non-vacuity witnesses | 101 |
| TLC findings (must be violated; `tla/Makefile:TLC_FINDING`, whose header states which rows weaken nothing, which read toward the spec, and which read toward an implementation because the spec is silent, and — new 2026-09-16 — which are COMPOSITIONS of a finding constant and a control constant) | 42 |
| Apalache inductive (133 invariant rows × base+step) | 266 |
| Apalache strengthening closure (`apalache-closure`) | 53 |
| Apalache enumeration green (extension and core tracks) | 133 |
| Apalache negative controls + witnesses | 133 |
| Apalache enumeration controls + witnesses | 66 |
| Apalache finding rows, enumeration models (must be violated) | 32 |
| Apalache finding rows, transition systems (must be violated; bounded from `Init`) | 20 |
| Spin green (6 × safety+LTL, 4 safety-only, 1 safety-only variant row, 5 × safety+LTL variant rows) | 27 |
| Spin negative controls | 55 |
| ProVerif (24 green + 33 controls) | 57 |
| Tamarin (20 green + 21 controls) | 41 |
| **total** | **1280** |

Split by proof track, derived by `make runcount` rather than stated by hand: **973 runs** on
`core`, **68** on `attestation`, **100** on `quorum` and **139** on `identity`. Attestation:
`AttestIndex` — 1 green, 3 controls, 3 witnesses; `AttestLive` — 1 green, 2 controls,
3 witnesses, 2 findings; `AttestRevoke` — 1 green, 2 controls, 3 witnesses, 2 findings; plus
the three Apalache modules' 24 rows (`AttestIndexApalache`, `AttestLiveApalache`,
`AttestRevokeApalache`). Quorum:
`QuorumSignerSet` — 1 green, 2 controls, 3 witnesses, 5 findings; `QuorumTrust` — 1 green,
3 controls, 3 witnesses, 2 findings; `QuorumKofN` — 1 green, 2 controls, 3 witnesses, 2 findings;
plus `QuorumKofNApalache`'s 11 rows.
Identity: `IdentityProcess` — 1 green, 4 controls, 3 witnesses, 3 findings; `IdentityRecovery` —
1 green, 2 controls, 3 witnesses, 5 findings; `IdentityCertChain` — 1 green, 3 controls,
3 witnesses, 4 findings; plus `IdentityCertChainApalache`'s 19 rows.
**Read the per-track engine coverage with the per-track count, not from it:** quorum's second
engine reaches **one of three modules** (§4.1) and identity's reaches **one of three** (§3.6),
so five of the nine extension modules still rest on TLC alone and none of the nine has a third
engine or a prover. `docs/COVERAGE-MATRIX.md` §3c–§3e carry the per-module grids.
The four are different protocols against different spec pins, so the total is a fact about the
gate rather than about any one subject; the per-track figures are the ones to quote. The
derivation also fails if any gate-table row names a module no track declares — a run whose
track cannot be determined is not silently counted as core.

Plus **6 runs in the Lean seam tier** (`make lean`: 1 green + 5 negative controls), counted
separately and deliberately: they require an `entity-core-keystone` checkout, so they are not
reproducible from a bare clone and must not inflate a number that is.

**Section-by-section coverage, per-engine, with every limit stated:
`docs/COVERAGE-MATRIX.md`** — the document to send a new reader to. Headline: **48 of 96
numbered sections (50%)** at the pin, most of them in §4, §5 and §6, the three surfaces this repo owns. Which
uncovered section is scope and which is backlog is that document's §5.

> ⚠ **The §4 and §5 figures DROPPED on 2026-09-15 and nothing was un-verified.** §4.7 and
> §5.2a left Matrix A when `tla/ConnCodes.tla`, its Apalache port and `spin/conncodes.pml`
> were retargeted to `spec-data/v0.8.2.25` — they are in **§3f, Matrix A-OFFPIN**, checked
> by all three engines against the newer text. What the drop says is exactly true: **no
> model now verifies those two sections AS THE PIN STATES THEM**, because the pin's §4.7
> gives `connection_sequence_error` a different status and has no §4.11 at all. ⛔ **These
> by-area percentages are NOT gated** — `make coverage` checks the pair and the section
> set, not this breakdown — so derive them from Matrix A's own rows rather than trusting
> this line, which is the caveat D15's eleventh shape says is where a stale figure lives
> longest.

### What 0.8.2 added, and where it now lives

0.8.1/0.8.2 were largely conformance findings written down as normative clarification. The
structure was completely stable — no section added, removed or renumbered, and all 35 model
`§`-citations still resolved — so the work was **new territory to model**, not contradicted
results. Five pieces of new normative surface, each with a negative control that reproduces
the named defect:

| § | requirement | now modeled in |
|---|---|---|
| **§6.11 (a′)** | frame-write atomicity (0.8.1 RT-13b) — two frames' bytes MUST NOT interleave on a pooled connection | `Reentry.tla`/`ReentryApalache.tla` + `reentry.pml`, and under composition in `Core.tla`/`CoreApalache.tla` + `core.pml` |
| **§4.8** | an unsynchronized content-store refcount decrement is a use-after-free (0.8.1 RT-13a) | `Store.tla`, `StoreApalache.tla`, `store.pml` |
| **§5.6 CAP-6a** | an unrepresentable temporal field is malformed and MUST NOT read as absent | `Malformed.pv` + `Malformed.spthy` |
| **§5.2** | the dispatch authority is three-valued (SELF/GRANT/ABSENT-must-deny); the resource check binds sub-dispatches; no resource inheritance | `Authority.tla` *(new)* |
| **§5.9 / §4.10(b)** | TTL and continuation `chain_depth` are distinct magnitudes; TTL decremented once per dispatch; distinct reason strings | `Bounds.tla` *(new)* |
| **§5.10** | a finite, declared, honored `revocation_propagation_bound` (0.8.1 W7 Knob 2) | `Revoke.tla` |
| **§5.8** | cross-peer provenance verified by a party that constructed **no link** in the chain | `ChainTopology.pv` + `.spthy` *(new)* |

Two of these are sharper than "add a property":

- **§6.11 (a′) and (a) pull in opposite directions** — (a) forbids holding the connection
  lock across send+recv, (a′) requires holding it for a frame's bytes — and the spec asserts
  they are jointly satisfiable by a lock whose hold duration is exactly one frame. The green
  config asserts **both at once**, and the two controls each break exactly one: dropping (a′)
  costs byte integrity and *not* liveness; dropping (a) costs liveness and *not* byte
  integrity. That joint satisfiability is the theorem.
- **§5.2's three-valued rule is a claim that no two-valued encoding is correct.** `Authority`
  checks it as such: `option-allow` satisfies entry dispatch and authorizes every grantless
  sub-dispatch; `option-deny` refuses the grantless sub-dispatch and breaks entry dispatch;
  each was run separately to confirm it holds the property the other breaks. Only the
  three-valued encoding satisfies both.

### The verification's own defects — where this repo actually gets bitten

Every defect the last two audits found was in the **verification**, not the protocol, and they
share one shape: **a green that means less than it appears.** They are listed here rather than
buried because the pattern is the thing worth carrying forward.

| What | Why it read as green | Now |
|---|---|---|
| Spin `-DNOESTABGATE` compiled out the establishment gate **and** its detector | `errors: 0` — indistinguishable from a pass | detector no longer variant-conditional |
| An Apalache control too **short** to reach its defect | `NoError` — textually identical to "the invariant holds" | lengths carry margin, trap documented in `tla/Makefile` |
| Four Tamarin theories failed Tamarin's own **wellformedness** checks | Tamarin exits **0** when lemmas verify, printing *"the analysis results might be wrong"* on the way out | a wellformedness failure is a **build failure** in both prover targets |
| `DeepChainN`'s `DelegateB` had a **free variable in its rule conclusion** | the delegatee was bound by no premise, so the backward search could instantiate it at will | `In(gC)` premise added, as its sibling rule already had |
| `Malformed` used `Repr` at **two arities** | an arity-0 action label colliding with the arity-1 fact carrying the whole §5.6 encoding | action renamed `ReprSeeded()` |
| `Reentry`/`Core` `StoreBounded`, and `core.pml`'s clamped store write | a conjunct that could not fail; in Spin, an assertion **enforced by the statement three lines above it** | removed as a structural exclusion; `Store` owns the real bound |
| `tlc-neg` graded on **exit status** with output discarded | TLC exits non-zero for a parse error exactly as for a caught defect | all 30 rows declare the verdict line they must produce |
| **`proverif-green` had no verdict gate at all** (15 runs) | graded on the exit status — and **ProVerif exits 0 with a FALSE query**, the fact already written on the target below it | graded against `PV_EXPECT`: every query declares its verdict |
| **`proverif-neg`'s criterion was met by the SECURE theory** (15 runs) | required "some `RESULT … is false`" — which is also how a passing *non-vacuity* query reports, and 13 of 15 secure theories carry one | graded against `PV_NEG_EXPECT`, per query |
| **`apalache-neg` + `tlc-witness` graded on exit status, output discarded** (15 + 9 runs) | the `tlc-neg` defect, in the two targets that pass never opened: Apalache `255` (config error) vs `12` (counterexample); TLC `151` (undefined invariant) | `EXITCODE: ERROR (12)` required; each witness must name its own invariant |
| Three Tamarin controls falsify their own **reachability** lemma | `grep -q falsified` matched `falsified - no trace found` — the honest path dying reads the same as the property breaking | declared per lemma in `TM_NEG_EXPECT`, then **all three narrowed**: each carries a §5.5a absolute-form leaf (frame-independent, so the defect cannot reach it), so the honest path survives and the control falsifies its target alone |
| **Spin's `neg` target graded on `errors: [1-9]`** (29 runs) | pan reports a positive error count for an assertion, a **deadlock** and a broken liveness claim alike — a control whose model merely blocks scores as one that catches its defect | every row declares its pan failure signature. Found live: `bootstrap.pml`'s two-stage guard made two new controls "fail" without reaching their assertion. All 29 pre-existing rows audited — every one was failing for its stated reason, so the gate was blind, not wrong |
| **The coverage number counted `§` mentions, not claims** (2 phantom rows) | Matrix A is *derived* from the models' own citations so it cannot be hand-chosen — but a range endpoint (`§4.1-§4.7`) and an out-of-scope disclaimer ("§6.9 … not modeled") both scan as citations. §4.7 and §6.9 were listed as covered while nothing modeled either | `make coverage` checks the cited set against the grid in both directions, plus the count, the denominator and two citation-hygiene tripwires. Both sections are now genuinely modeled on all three engines |
| `Unforge.pv` / `Binding.pv` carried **no non-vacuity query** | pure correspondence lemmas go green on a model that can never accept; their Tamarin twins both had an `exists-trace` lemma | queries added; both fire |

The pattern is the enforcement point for the rest: a control that fails for the wrong reason,
or a run that fails to run at all, is no longer distinguishable from teeth by accident. Note
what the second audit found: **fixing three of the five graders left the other two, plus both
ProVerif targets, exactly as they were** — 62 of the 203 runs. The lesson is not "check the
controls", which was already the rule; it is **apply a finding to every instance of its shape
before closing it**. No verdict moved in either pass; all 203 were re-derived by hand and match
what the reports claim.

And the third pass found the same shape again in two places the first two never looked:
**Spin's `neg` target**, which the first audit had hardened against compile failures but not
against *failing by the wrong error kind*; and **the coverage number itself**, which is a
derived metric rather than a gate and had never been asked D13's question. That is what
earned **D15**: a number computed from the artifacts is a claim, and it is only as honest as
what the computation counts. Both now have gates, and both gates were teeth-tested by
breaking them — which is how the coverage gate's first draft was caught matching
`invalid end state` against pan's *search-options header* rather than its error line.

### All three thin positives retired

- **Retired.** `Store`'s store-cardinality conjunct was **vacuous** — a single key against a
  bound of 2, so it could not fail (disclosed in `PROPERTIES.md` since Phase 1, never
  fixed). The store is now multi-key, the bound is falsifiable, and what discharges it is
  refcount correctness — the composition §4.8 actually asserts.
- **Retired.** The TLA+ track had **no non-vacuity assertions at all**, unlike ProVerif's
  reachability queries: a trivially-inert model would have reported the same green as a
  working one. Every TLC module now has a witness config that must be violated, and
  `make -C tla tlc-witness` fails loudly if a witnessed state becomes unreachable.
- **Retired.** `Reentry`'s and `Core`'s `StoreBounded` were vacuous conjuncts — one literal
  key written once against a bound ≥ 1 — and `Core`'s was carried into the composed Apalache
  conjunction. Removed as a structural exclusion rather than patched: the bound has no content
  in models whose servers serve once, so giving it teeth would mean duplicating `Store`.
  Disclosed as vacuous twice before being fixed, which is twice too many.
- **~~Still open.~~ Retired 2026-09-06.** `Register`'s correct-model atomicity was
  near-tautological; sequenced writes fixed it. The four non-committing §6.2 facets land one
  per transition, the fifth plus the §6.6 index publish are one atomic commit, and
  `RegisterSeqWitness` asserts the **pre-0.8.3** invariant and requires it to be violated —
  which is what distinguishes real sequencing from sequencing-shaped source. Apalache
  additionally proves `RegisterAllOrNothing` inductive, with its own control.
- **Still open (new).** `DeepChainBug` / `DeepChainNBug` falsify their target lemma in a
  variant where the *honest* chain no longer runs (`legit_reachable`: `falsified - no trace
  found` at 2 steps). A defect that breaks the model demonstrates less than one that breaks
  only the property. Declared in `TM_NEG_EXPECT` rather than absorbed by a `grep`; narrowing
  them is work not yet done.

## Findings routed to `entity-core-protocol`

Never spec edits here — proposals in the sibling repo.

1. **§4.7's table contradicts itself — and §4.6 step 1 — on the same input. The first genuine
   defect in the spec text this repo has found.** An `authenticate` arriving before any hello
   nonce was issued: §4.6 step 1 says it "MUST be rejected with status **401
   `invalid_nonce`**"; §4.7 **row 6** restates exactly that, "pre-hello" and the §4.6 citation
   included; §4.7 **row 10**, four rows later in the same table, puts "authenticate before
   hello" under **400 `connection_sequence_error`**. All are normative MUSTs, they disagree on
   the code *and* the status class, and §4.7's preamble makes each reading non-conformant by
   the other's lights — on `result.data.code`, the field §4.7 exists to fix across
   implementations. So "follow §4.7" is not a well-defined position. Exhibited by all three
   TLA+-track engines; reproduce with `ConnCodesSeqReadingBug.cfg`.

   **Impact.** The divergence is shipped, across **six** behaviours: 401 `invalid_nonce` (38),
   400 `connection_sequence_error` (6), 401 `authentication_failed` (1), plus one apiece from
   `entity-core-go` (409 `connection_sequence_error`, a status in no clause), `entity-core-rust`
   (400 `handshake_failed`, a code absent from the corpus) and `entity-core-py` (400
   `bad_request`, a code in no §4.7 row). It survived because `validate-peer` has **no probe
   that sends `authenticate` before `hello`** and cites §4.7 nowhere in `connectivity`: ten
   MUST-emit rows, roughly one gated. No keystone conformance number moves (nothing tests it),
   but the fix touches ~8 trees and is far cheaper **before** the v0.8.2 cohort regeneration
   than after — a sequencing ask both siblings have honoured.

   **Disposition, 2026-08-31 — closed on our side, live on theirs, and it corrected us twice.**
   `entity-core-protocol` adopted the draft and **ruled 401 `invalid_nonce`**, adding four
   normative sites we had not carried (§4.2, §6.12, §9.1, and a stale copy of the table in
   `ENTITY-CORE-MACHINE-SPEC` §6.4) and finding that our "four words" remedy was incomplete:
   §4.2's bare ordering MUST is what leads an implementer into row 10, so narrowing row 10
   alone would leave §4.2 pointing at no row at all. `entity-core-keystone` built the probe our
   packet said did not exist and **measured** 45 of 46 peers — upholding our source read with
   zero disagreements on the 34 we committed to, resolving all 11 we could not, and surfacing
   both a sixth behaviour and the fact that **39 peers answer identically pre- and post-hello**,
   which makes the cohort argument we published much weaker than it looked. Both corrections
   are absorbed in `docs/PROPERTIES.md` §D.1 rather than quietly dropped. The per-peer census
   and hand-off checklist remain internal working notes.
2. **§5.9's recommended 8× TTL/`chain_depth` ratio has zero margin at worst-case fan-out.**
   The property needs `ceiling × worst_case_fanout` **strictly less than** the TTL seed; at
   exact equality the last causal level spends the last of the TTL and the backstop fires on
   the step the deterministic brake would have. §5.9 puts the ratio choice on the deployment,
   so this is a boundary worth stating where operators read it, not a defect in the default.
   Reproduce: `BoundsRatioBug.cfg`.
3. **§5.8's conformance topology is load-bearing for this repo's own prior results.** The
   pre-0.8.2 `DeepChain`/`DeepChainN` models seat the verifier as the root issuer — exactly
   the same-peer topology §5.8 says cannot witness a cross-peer seam. They remain sound for
   the §5.5a property they claim, but the new `ChainTopology` control shows a defect that
   canonicalizes against the root frame leaves their lemma **still true** while falsifying the
   one only a third-party verifier can state. Recorded as a note on modeling practice.

## Known, documented non-issues (not bugs)

- **`RevokeMech` (Tamarin) does not terminate** — mechanistic linear-token revocation loops
  Tamarin's backward search on a regenerated `Valid` fact. It stays ProVerif's lane; Tamarin
  uses a terminating trace-restriction idiom. An irreducible tool-capability finding,
  **excluded from `make check`** — run it standalone with a kill switch.
- Run the three engines **serially** — each runs under the `caps.mk` memory ceiling and three
  concurrent sweeps contend for it. Reclaim a hung container with `podman kill` (a
  `timeout`-wrapped `podman run` only kills the client).

  *(This bullet read "concurrent toolchain runs can hit a transient SELinux `:Z` bind-mount
  relabel race (file not found)" until 2026-09-06, and it did not belong in a **non-issues**
  list: that race was a **bug in this repo**, fixed 2026-08-30. `tla/` and `tamarin/` are each
  mounted by two images, and uppercase `:Z` relabels a volume private to one container, so the
  second image's relabel invalidated the first's — Apalache died mid-sweep with a
  directory error that read like a model failure. Both dropped to lowercase `:z`; `spin/` is
  owned by one image and correctly stays `:Z`. **The fix reached the mount flags and
  `AGENTS.md` and stopped there**, leaving the retracted reason standing here, in
  `COVERAGE-MATRIX.md` §7 and in `tla/Makefile`'s own header — which contradicted its own
  `MOUNT` line. D14 applied to a retraction, the L7 shape again: what finds these is grepping
  the withdrawn **phrasing** (`:Z`, "relabel", "race"), not the subject.)*
- **Observed once, 2026-09-07, and NOT diagnosed — an Apalache directory error that looks
  exactly like the fixed `:Z` bug.** A `make matrix` run died at `apalache-green` /
  `StoreApalache` with `Configuration error: Could not find or create directory:
  /work/_apalache-out/StoreApalache.tla` (`EXITCODE: ERROR (255)`). An immediate re-run of
  `make -C tla apalache-green` succeeded, and a full `make matrix` re-run passed end to end.
  Two runs of the same matrix earlier the same day had also passed.

  What was actually measured, since the tempting move is to call it the known bug and move on:
  `tla/Makefile` and `tamarin/Makefile` correctly use lowercase `:z`, `spin/Makefile`
  correctly uses `:Z`, and a `spin` container run relabels **only** `spin/`. But **the
  repository ROOT** — `.`, `docs/`, `tools/`, `spec-data/`, `README.md` — carries
  `container_file_t:s0:c255,c930`, a *private* MCS category pair, and `tla/` inherits it.
  Only a `:Z` mount of the whole repo produces that, and **no Makefile here does one**. So
  something outside this repo's build has privately relabelled the tree, which is a standing
  trap for precisely this failure: a container holding different categories then cannot write
  into `tla/`.

  **Root cause not determined, and this is deliberately not written up as solved.** What is
  known: the flag discipline inside this repo is correct, the failure is transient, and the
  repo-root label is anomalous. What is not known: what set it. Do not relabel the tree to
  make this go away without finding the writer first — the label is the evidence.

  **Recurred 2026-09-07 during the identity track's matrix run, at `apalache-green` /
  `RegisterApalache`, same message and same `EXITCODE: ERROR (255)`. One new measurement, and
  it is the useful one: THE CATEGORY PAIR HAD CHANGED.** It was `c255,c930` when the bullet
  above was written and `c360,c625` when this run failed — the whole repo root again, uniformly,
  every file. So the relabel is **not a one-time event that predates the build**; something
  re-applies a *fresh* private pair repeatedly. That is what makes it transient rather than
  permanent, and it means a `:z` mount (which relabels to shared `s0` on each run) can be
  undone **while a run is in progress** — which is a race, in the shape the retracted
  "concurrent `:Z` relabel" explanation guessed at while being wrong about the cause. The
  writer is still outside this repo: no Makefile here mounts the root, and every mount that
  touches `tla/` is `:z`. Still not written up as solved, and still: **do not relabel the tree
  to make it go away.** The next person to see it should record the pair, because a third
  distinct pair confirms the periodicity and a repeat of `c360,c625` refutes it.
- TLC's liveness graph exhausts the 2 GB cap at `Store`'s safety bound of `NReq = 4`, so
  `Store` runs safety at 4 and liveness at 3 in two configs rather than one config that
  silently drops a property. Stated in both cfg headers.

## The deepest open assumption

The **5th wall — spec↔model fidelity**. Every result is a property of a *model*. The
two-paradigm agreement (Spin independent encoding + Apalache unbounded matching TLC;
ProVerif + Tamarin lockstep) **narrows** it but cannot close it — the engines could share a
misreading. **Human review of the models against the snapshot `spec-data/MODELING-PIN` names owns it**
(`docs/PROPERTIES.md` §C, `docs/ASSURANCE-MAP.md`).

This is not hypothetical. During the 0.8.2 work the ProVerif/Tamarin lockstep caught a real
defect in a hand-written Tamarin lemma — a variable never bound to the verifier it named, so
the lemma asserted far less than it appeared to. The two provers disagreed, and the
disagreement was the signal. The cross-check earned its keep on the modeller, which is the
failure mode it exists for.

**A second wall was named this session and is now an artifact rather than prose: the
model↔model seam.** Where one tool abstracts something because another owns it, the division
is sound only if the property assumed is the property proved. `docs/LEAN-SEAM.md` states that
per abstraction and `make leanseam` fails when the cited Lean text moves — but it is still a
human reading of two texts, and the gate detects only that one of them changed. See §Next
item 4.

## Next

### The live worklist — read this, then the detail block for whatever you pick up

*Added 2026-09-17 at the release boundary. **This table is a reading aid, not a source of
truth.*** The numbered blocks below are the record and are cross-referenced by id from three
other documents, so nothing is renumbered and nothing is deleted — but the list had grown to
roughly 1,500 lines in which the **open** items sit between the closed ones, and a next session
should not have to reconstruct the state by reading all of it. Each row names the block that
carries the detail.

⛔ **Two standing cautions before anything on it.** Every row whose input is a sibling tree is
the `driftclaim` class — **re-read the source, do not trust the row**; four items on this list
have already had their blocker resolved upstream without anyone here noticing. And
**transcribe from `spec-data/`, never from this worklist**: one item below states a §6.8 rule in
wording `0.8.2.22` superseded, left standing and marked, and a model built from it would have
gone green on a refuted reading.

| # | Open item | Where | State |
|---|---|---|---|
| 1 | ⭐ **§4.11 arm (f)** — the multiplexed pre-admission refusal, in `tla/Reentry.tla` | `0*********` (2nd) | **UNBLOCKED 2026-09-17.** The ruling landed in the spec: `.26` splits the close, `.29` forbids it while an admitted request is in flight. Needs `spec-data/v0.8.2.32/` vendored first, and a `D18` widening — `Reentry.tla` cannot *express* a refused frame (`O24`) |
| 2 | **Read down the 209** — `make obligations` publishes 78 of 629 core obligations UNEXAMINED | `0**********` (2) | Standing. Highest-MUST-count uncited sections first: §3.5 (10), §1.4 (11), §6.9a (10), §4.5 (8), §6.13 (8). The gate makes this impossible to forget and does not do it |
| 3 | **The `included`-map residue** — 12 of 13 prover subjects still take terms off `In(...)` | `0********` | First subject done 2026-09-16; **`O23` restated and still OPEN**. Cheapest real reduction is `chaintopology`; §5.5's multi-sig arms are modeled nowhere |
| 4 | **§5.5's multi-sig root-trust branch** | `0**********` (3) | A five-state question that would move `P-7` from *reading* to *machine-checked*. ⚠ **Do this only if arch pushes back** — filing a model nobody disputed is `D19`'s anti-pattern |
| 5 | **Coverage breadth** — 48 of 96 core sections | `1` | Standing. The real backlog is the remaining third of §4/§5/§6; which uncovered section is *scope* and which is *backlog* is `COVERAGE-MATRIX.md` §5 and that split must stay sharp |
| 6 | **Two single-engine subjects** — `quorumtrust`, `identityprocess` | `16` | `make enginecount` makes this a measured gap. **35 of 37** overall, **9 of 9** on extensions |
| 7 | **Six canonical docs cite `docs/status/` paths**, which never publish | `15` | Measured 2026-09-08, unfixed **on purpose** — it is a publishing-policy call with three defensible answers, not an edit. If (a) or (b) is ever chosen, the gate lands with it or it regrows |
| 8 | **`make retractcheck` cannot see routing notes** — the packets that actually leave | `0**` | Deliberately not patched: the fix needs a *quoted-as-history* vs *asserted* distinction the registry cannot yet express, and this repo's record is that a gate written in a hurry is wrong |
| 9 | **The bound nobody has attacked: `Peers = {A,B}`** | `5` | Scoped 2026-08-30 — three different questions wearing one constant |
| 10 | **Liveness is bounded everywhere** and cannot be lifted by the current toolchain | `6` | Tool limit, disclosed rather than backlogged |
| 11 | **Widen the TLA+ bounds** — 3-peer / churned-store | `8` | Standing |
| 12 | **Tie models to conformance vectors** | `11` | Only the Class-G deadlock is currently grounded. ⭐ **`entity-system-conformance` is minting stable ids (`ECP-R1..R98`) and `obligations.py` should consume them when they land** — that is what would let a coverage claim be per-obligation rather than per-section |
| 13 | **Phase 3 extension-protocol attacker models** | `12` | No extension track has a prover; `O5`, `O14`, `O19` |
| 14 | **Beyond design models: the program-verification directions** — trace validation of peers against the TLA+ models; a formal, executable core for the pure parts of the spec; a proof-first Lean peer; a Dafny spike; Rattle watched | `docs/PROGRAM-VERIFICATION-LANDSCAPE.md` §8 | **Researched 2026-12-21, none scheduled, none before the next release.** The ordering and each direction's owner and start trigger are in §8; the first two are independent, the peer depends on the formal core |

**Closed since the last release and kept in place rather than archived** — because each one's
written-down hypothesis was answered and several were answered *wrongly*, which is the record
worth keeping: the Lean-seam re-read (`0*********` 1st), the `included`-map first subject
(`0********`), KS-9c (`0*******`), the K2 chain measurement (`0*****`), the star-free lemma
(`0***`), the drift-gate widening (`0`, `0a`, `0*`), and **§6.8's authority-selection MUST
(`0**********` item 1), which is this release's headline** — `authority-select`, 46 runs, 8
inductive invariants, `P-9`/`P-10`.

---

0**********. ⭐ **THE NEXT REAL MODELLING TASK IS §6.8's AUTHORITY-SELECTION MUST, AND THE REASON
   TO PUT IT FIRST IS NOW A MEASURED SEQUENCING FACT RATHER THAN A PREFERENCE. NEW 2026-09-16 (c).**

   **Read this item before picking anything off the list below.** Three inputs landed today that
   change the ordering, and none of them is about the work's intrinsic value:

   - ⛔ **Arch is the cohort's declared bottleneck.** Their own board (`COHORT-OPEN-ITEMS.md`
     §0.0b, 2026-09-16) lists **8 items arch owes**, `A-1` alone being *"~21 questions from the
     conformance seat, rowed but never answered."* Two seats are blocked on them. **So an item of
     ours that needs an arch ruling first is an item that does not start.** `A-35`/`A-36` (§4.11
     arm (f)) were filed into that inbox this morning — correct to file, **wrong to sequence
     behind**.
   - ⛔ **The extension set is off the release path**, explicitly, on the same board. Our 26
     extension findings are *received, enumerated and deliberately parked* (§0p.4). **Nothing we
     write moves them**, and re-routing them would be adding to a blocked seat.
   - ✅ **`S-8`, the only row arch carries for this seat, is answered.** Nothing is owed outward.

   **What that leaves is the work that needs nobody**, in order:

   1. ✅ **DONE 2026-09-16 (d) — but NOT in `tla/Authority.tla`, and the reason is a rule this
      item did not anticipate.** It landed as a **separate subject**, `authority-select`
      (`tla/AuthoritySelect.tla` + its Apalache port), because `AGENTS.md`'s *retarget the whole
      SUBJECT, never one file* rule cuts the other way here: `authority`'s three engines are all
      statements about **§5.2 at the pin**, and adding a `.25` file to that subject would have
      published three engines over two texts as agreement. A new subject keeps each internally
      consistent. **Outcome, and read the third bullet — it is the one nobody predicted:**
      46 runs (641 → 687), 8 invariants proved inductive; `P-9` (row 1's conjunction has no
      expression in §6.3's one-`authority` signature, and the pin shows it is a residue); ⭐ `P-10`
      (**the ceiling is what makes a discriminator error fail-closed** — remove it and the same
      misreading is an escalation, measured, neither half alone); and the `N5` census has **moved**
      — py built it, go and rust have not. Routed `ROUTING-2026-09-16-f`. **The item's own warning
      paid**: it said *transcribe from `spec-data/`, never from this worklist*, and the worklist's
      superseded discriminator is now a negative control (`AuthoritySelectDerivationBug`) with a
      witness proving the 0.8.2.21 → .22 correction was semantic rather than editorial.
      ~~⛔ **One thing this session did not finish: `make check` was left running.**~~ ✅
      **DISCHARGED 2026-09-17.** *Original: two runs were started concurrently by mistake —
      against this repo's own* run the toolchains serially *rule — and process-killing is blocked
      by fleet policy on this box, so they were left to complete. **Re-run `make check` from clean
      before trusting a green**, and `make matrix` has not been run at all since the new rows
      landed.* **`make matrix` has now been run once, serially, from a clean tree with nothing
      else contending**, and reports its positive completion line — *"FULL matrix complete —
      properties held, controls caught, witnesses fired"* — across all **687** runs, with the
      eight claim gates and `driftclaim` green beside it. ⭐ **The caveat is worth keeping in the
      record rather than deleting**: the two concurrent runs both went green, so nothing here was
      ever wrong — what was wrong was that **a green produced under a condition the repo's own
      rules forbid is not a green you can quote**, and no gate can tell the difference. D13's
      question asked of a *run* rather than of a grader: *what does this green assert, and what
      else produces it?*

      *Original item:* ⭐⭐ **Model §6.8's authority-selection MUST in `tla/Authority.tla`.**

      ⛔ **FIRST, A CORRECTION TO ITEM `0******` BELOW, FOUND WHILE WRITING THIS ONE.** That item
      states the rule as *"selected by **who named the path**, never by who initiated the chain."*
      **That is the 0.8.2.21 wording and it was superseded at 0.8.2.22.** The rule in
      `spec-data/v0.8.2.25` reads:

      > *"WHICH authority the handler-level check runs against is selected by **WHETHER THE ACCESS
      > SERVES A LIVE CALLER'S REQUEST**, never by who initiated the chain **and never by who
      > derived the path** `[MUST]` (0.8.2.21; the discriminator corrected 0.8.2.22)."*

      **The discriminator we wrote down is now explicitly named as one of the things it is NOT.**
      A model transcribed from item `0******` would have encoded the refuted reading and gone
      green on it — `AGENTS.md` **D12**, *a model that encodes a paraphrase proves a theorem about
      the paraphrase*, one step earlier than usual because the paraphrase is **ours** and it went
      stale in someone else's tree (D15's fifteenth shape). Item `0******` is left standing and
      marked. **Transcribe from `spec-data/`, never from this worklist.**

      ⭐ **And the corrected rule is a BETTER modelling subject than the one we recorded**, which
      is the argument for re-reading rather than re-using: *"serves a live caller's request"* is a
      property of the **execution context**, not of the capability, and §6.3's parameter — named
      only `capability` — cannot tell the two apart. The spec's own measurement is a
      **four-hop** continuation standing leg where the value arriving at `system/tree:put` was the
      inbox deliver token, because `caller_capability` propagates unchanged *for attribution*.
      **That is a multi-step state question about which value reaches a check — TLA+'s subject
      exactly, and a wire suite's blind spot**, and the spec says the defect is wire-invisible
      (*"both readings produce a well-formed response and differ only in which authority was
      consulted"*), so no conformance vector can grade it. `tla/Authority.tla` already declares its
      subject as *"WHICH authority is consulted and WHETHER it is consulted"* and makes SELF and
      GRANT coverage deliberately disjoint **so that consulting the wrong authority is
      observable**. ⭐ **The falsifier is built; only the rule is new, and the blocker named in
      item `0******` — "blocked only on a re-vendor: this text is 0.8.2.21 and the pin is 0.8.2" —
      is GONE**: `[track.core.model_pins]` shipped 2026-09-15 and `spec-data/v0.8.2.25/` is
      vendored, so this is a `model_pins` retarget exactly like `conncodes` and `resolution`.
      **Retarget the whole `authority` SUBJECT, not one file** (`docs/CORROBORATION.md`), and
      **expect core coverage to move** — that is the mechanism working, not a regression.
   2. **Read down the 209.** `make obligations` publishes **78 of 629 core obligations
      UNEXAMINED**. Highest-MUST-count uncited sections first: **§3.5 (10)** — which is the
      `system/peer` type this session's `P-3` found three normative sites misreading, so the census
      is already in hand — then §1.4 (11), §6.9a (10), §4.5 (8), §6.13 (8).
   3. **`§5.5's multi-sig root-trust branch is modelable and nobody has modeled it.** Today's `P-7`
      argument — that the branch admits **every co-signer** where the design assumes one — is a
      **reading**, and this repo's own evidence classes say a reading is the weakest thing it
      publishes. It is a five-state question (`signers`, `signed`, `local`, one cap, two holders)
      and would move the claim from `reading` to `machine-checked` for about an afternoon's work.
      **Do this only if arch pushes back on `P-7`**; filing a model nobody disputed is the
      productive-track-reads-as-covered anti-pattern (`D19`).

   ⛔ ~~**What NOT to do first: §4.11 arm (f).**~~ ⭐ **INVERTED 2026-09-17: THE RULING LANDED, AND
   IT LANDED IN THE SPEC RATHER THAN IN AN ARCH ANSWER. ARM (f) IS NOW THE FIRST THING TO DO.**
   *Original text: "Its warrant is still the strongest on the board and it is still
   `tla/Reentry.tla`'s job — but the decisive distinction is not wire-decidable as the text stands,
   which is exactly why `A-35`/`A-36` had to be asked, and those sit with the bottleneck seat. Item
   `0*********` below carries the full scoping and is ready to execute the day a ruling lands."*

   **What changed, read from `../entity-core-protocol/specs` on 2026-09-17, not from a handoff.**
   §4.11 gained two clauses after our `.25` snapshot, and between them they decide the exact
   question that was blocking:

   - **`0.8.2.26` split the close** — *"The close is a CHOICE where the frame was consumed whole,
     and is FORCED where it was not `[MUST]`."* **That is `entity-core-go`'s `A-35`/`A-36` ask
     granted**: they asked arch to split arm (a) into whole-but-undecodable (survives) and
     truncated (forced close), and the section now makes that split itself, on the stream-
     desynchronization argument.
   - ⭐ **`0.8.2.29` bounded the remaining choice, and this is the one that unblocks the model** —
     *"where **any admitted request is in flight on that connection** … the peer **MUST NOT** close
     and MUST continue after emitting the coded frame … **Continuing is therefore the only
     disposition that is conformant on every connection**, and a peer that closes must first
     establish that nothing admitted is outstanding."*

   **So the thing this item called not-wire-decidable now has a stated decision procedure**, and
   go's own recorded hole — *"a bare close still drains already-dispatched work … it does NOT tell
   continue from drain-then-close"* — is closed by text rather than by their discriminator:
   drain-then-close is now **non-conformant** whenever anything admitted was in flight. Their
   second-request-on-the-same-connection probe tests a property the section **now states**, where
   on 2026-09-16 it tested one the section explicitly left to the peer.

   ⛔ **Three things to do with that, in this order, and the first is not modelling.**
   1. **Re-read `A-35`/`A-36` against §4.11 at live before pressing them.** They may be answered
      in full by `.26`, in which case pressing them adds to the cohort's declared bottleneck seat
      for nothing. **This is the fourth time an inherited blocker turned out to be resolved in
      someone else's tree** — the Lean-seam item below records the third and its lesson verbatim:
      *a blocker inherited from a handoff is a claim about someone else's tree and goes stale like
      any other.* Thirty seconds of reading decides it.
   2. ⭐ **The modelling case got STRONGER, not weaker, and the reason is worth stating precisely.**
      A wire suite can now check *"the connection served a second request"*; it still cannot
      quantify over **interleavings**, and the new MUST is conditional on a **concurrency
      predicate** — *any admitted request in flight on that connection* — which is a state
      question about a shared connection, not a frame property. `tla/Reentry.tla`'s subject
      exactly. What arrived is a crisp invariant to check where there was a judgement call:
      **`refused(f) /\ inflight(r) => eventually responded(r) /\ ~closed`.**
   3. **It is still a `D18` question before it is a model.** `Reentry.tla` has `Gate(p) == TRUE`
      and every frame in it is an admitted request, so a refused frame is **inexpressible** rather
      than merely unmodeled. `docs/LEAN-SEAM.md` **O24** is already booked, written before the
      modelling rather than after it. The retarget is a `model_pins` move like `conncodes` and
      `resolution` — ⚠ **and `.26`–`.32` are NOT vendored**, so this needs a new snapshot first
      (`spec-data/v0.8.2.32/`), which is mechanical and hash-verifiable and is *not* a pin move.

0*********. ✅ **DONE 2026-09-15 — THE KEYSTONE LEAN SEAM IS RE-READ AND RE-PINNED. `make lean`
   IS GREEN ON ALL 12 RUNS.** *(Kept in place rather than archived, because both of its written-down
   hypotheses were answered and one of its premises was wrong — see the outcome block below.)*
   *Original item:* ⛔ **RE-READ THE KEYSTONE LEAN SEAM — `make leanseam` IS RED BECAUSE OUR OWN
   PACKET WAS ADOPTED, WITHIN ONE DAY.**
   `entity-core-keystone`'s 2026-09-14 sweep landed **both** defects we routed that day:
   `scopeSubset` now calls `matchesSegNM` rather than raw `matchesSeg` (**K-6**) and takes a
   `ScopeKind` parameter dispatching `.id` for `operations` and `.path` for
   `handlers`/`resources` (**K-7**, which is **§3.6's typed grammar and therefore `K1`**). Both
   pinned digests moved.

   - **The gate's own instruction is the procedure:** *re-read the changed Lean text against
     every row citing this file, update the verdicts, THEN re-pin. Re-pinning alone defeats the
     ledger.* `L5` and `L6` both cite `scopeSubset`.
   - **Two hypotheses to MEASURE, not to assert.** `K1` is **likely closed** — the finding was
     that the function takes no scope type, and it now does. `K2` **likely survives** — its
     over-grant is interior-`*` on `resources`, which stays `.path`, and a never-match guard
     does not touch interior-`*` semantics. Neither is a result until `lean/lemmas/` is re-run
     against the new definitions, which is cheap precisely because `make leanlemma` already
     carries every published figure one-to-one.
   - **Re-derive keystone's `A-4` against the NEW function, not the old one.** Their refutation
     of `R11`'s witness turned on the *canonicalizing* reading of an id-scope dimension, and
     `.id` dispatch is exactly what removes that reading. Answering it against the superseded
     definition would be arguing about a text neither seat is on.
   - **This is the 2026-09-06 §5.5a shape repeating**, and the second payout of D13's
     both-directions half: a proof *arriving* is a diff exactly as a proof *breaking* is.

   **OUTCOME, 2026-09-15 — both hypotheses were right, and the two things that mattered were
   neither of them.**

   - ✅ **`K1` CLOSED, `K2` SURVIVES** — exactly as predicted, and **neither is a prediction any
     more**: `make leanlemma` re-ran `lean/lemmas/Chain.lean` against the new definitions and
     every published K2 figure reproduces (`ksSoundSpec=147`, `escParentInterior=147`,
     `chainEsc=0`, `admitKS=591`). `K-4a` is unaffected. *Getting a written-down hypothesis right
     is not the same as having measured it, and this item said so in advance.*
   - ⛔ **`L5` MOVED CLOSED → CLOSED-MODULO-H.** The landing left `isAttenuated_trans` (T5a)
     conditional on an undischarged `IdPatternTrans` — keystone disclosed it in the same packet.
     Path dimensions and the whole expiry half are unconditional; the two id dimensions are not.
     **The verdict got weaker and the result got better**, and the ledger's state block now says
     so, because a ledger that could not express that would be pressure to leave a verdict alone.
   - ⛔ **THE FINDING WAS IN THE DIFF, NOT IN THE PACKET OR THE GATE.** Their §3a names **one**
     new hypothesis; the capstone `allowed_chain_leaf_atten_root` carries **three**, and the
     third is a semantic side condition rather than a matcher lemma. Checked against
     `spec-data/v0.8.2.25` §5.4 and **sound** — it excludes exactly the capabilities the spec
     rules INVALID. `leanproof` went red on an entirely different declaration. **A packet's
     enumeration of what changed is an input set and can be narrower than the diff** (`K-9`).
   - ⚠ **AND THE BLOCKER THIS ITEM INHERITED WAS MEASURABLY FALSE.** The handoff held this item
     back because keystone was mid-sweep. The two files we pin last moved in that sweep; the six
     commits after it, including the `0.8.2.25` vendor, touch **nothing** under
     `protocol-generator/lean/`. **`git log -- <the exact paths you pin>` is thirty seconds.** A
     blocker inherited from a handoff is a claim about someone else's tree and goes stale like
     any other — the `driftclaim` class pointed at a *work-list*.
   - ⬜ **One row stays open and it is not ours to close: `K-10`**, how `IdPatternTrans` gets
     discharged. We stated a preference (we prove it, route it as a patch) and re-affirmed our
     `A-3` "no" to mathlib **with the new information in hand** rather than by default, which is
     the part that matters, because they were right that our answer became load-bearing after we
     gave it. `L5` stays CLOSED-MODULO-H until one of the three routes lands.
   - ~~⭐ **Keystone's `A-4` re-derivation is NOT done and is still owed**~~ ✅ **DONE 2026-09-16,
     and it DISSOLVED rather than resolving either way.** `lean/lemmas/IdScope.lean` (5 gated
     rows, positive control, must-agree control), routed as
     `ROUTING-2026-09-16-b-…-a4-dissolves-…`. R11's witness **constructed** at keystone
     keystone's 2026-09-09 state — the artifact our 2026-09-10 answer was about — and is dead
     **twice over** at their 2026-09-16 head, killed independently by the 2026-09-14 sentinel
     change's `canonSegs` `*/`→`neverMatch` arm and by the same day's sweep `.id` dispatch. ⛔ **Neither is the argument A-4 made**: §5.4 `canonicalize`'s
     rejection was not in their Lean when they argued it, arriving five days later. The
     A-upper-end grade does not move, because it never rested on the witness.
     ⛔ **The measurement produced the half nobody had — `narrowed=2 widened=1`.** `K-7` moved
     one row of three in the **permissive** direction (`/abs/op ≤ *`), conformantly, so
     *"it stops the over-granting"* is false of that row. Routed back as a courtesy correction.
     **`K-6` and `K-7` are RETIRED** in `FINDINGS-INDEX.md` §6a under §7's rule — *a finding
     retires when the MEASUREMENT is re-run, not when the amendment lands*, and the measurement
     is precisely what found `widened=1`.
   - ⛔ **A second defect fell out of it: the ledger's pin block carried the 2026-09-15 digests
     under a re-pin note dated 2026-09-14, two of whose sentences had become false.** The 09-15
     session re-read and re-pinned and left no note beside the block. `make leanseam` enforces
     "no re-declare without re-reading the theorems" and **structurally cannot check that the
     PROSE licensing the pin was rewritten.** Second note added; the first left standing and
     marked. *A re-pin is two edits and only one of them is mechanical.*

0*********. ⭐ **§4.11 ARM (f) — THE MULTIPLEXED PRE-ADMISSION REFUSAL. NEW 2026-09-15 with
   0.8.2.25, and it is the largest tractable modelable surface on the board.**
   New §4.11 states the pre-admission refusal as one invariant (*a peer refusing a frame before
   admission MUST put a coded EXECUTE_RESPONSE on the wire; the close is optional; a silent drop
   and a bare close are two distinct non-conformances*). Five of its six arms are ordinary wire
   checks. **Arm (f) is not:** *a pre-admission refusal arriving while an admitted request is in
   flight on the same connection MUST NOT cost that request its response.*

   - **It quantifies over interleavings and its failure is a LOST response**, so a wire suite
     cannot separate it from slowness. `entity-system-architecture` records (`KC-2`) that it
     **cannot be inferred from the other five and has never been driven anywhere.**

     ⛔ **CORRECTED 2026-09-16 — "never been driven anywhere" IS STALE, and the case for modelling
     it got STRONGER rather than weaker.** `entity-core-go` drove arm (f) on **2026-09-15**:
     `preadmission_multiplex_inflight_survives` (`cmd/internal/validate/preadmission_refusal.go:287`),
     whose own declaration quotes arch's *"the one arm nothing else implies and it has never been
     driven anywhere"* and then drives it, 3-way. **`KC-2` still carries the sentence; it is a claim
     about someone else's tree and it went stale in a day** — the `driftclaim` class, and this repo
     repeated it at five sites. What their probe found is the argument:

     - **Their own comment names the hole first**: *"A bare close still drains already-dispatched work
       via `serve()`'s deferred `wg.Wait`, so the in-flight 200 above passes even under a bare close —
       it does NOT tell continue from drain-then-close."* So the obvious form of arm (f) is satisfied
       by the behaviour it exists to forbid.
     - **Their discriminator is a SECOND request on the same connection after the refusal** — and
       §4.11 says in as many words *"Whether the peer closes the connection afterwards is its own
       choice."* So the discriminator tests a property the section does not state, and **go has
       already routed an ask to arch to split arm (a) into (a1) whole-but-undecodable [survives] and
       (a2) truncated [forced close]** so that it would. ~~**That ask is OPEN.**~~ ⭐ **GRANTED BY
       THE SPEC, 2026-09-17 — `0.8.2.26` makes exactly that split** (*"the close is a CHOICE where
       the frame was consumed whole, and is FORCED where it was not `[MUST]`"*), and `0.8.2.29`
       then bounds the surviving choice: **where any admitted request is in flight, the peer MUST
       NOT close.** Re-read the ask before pressing it; see the inverted block in item
       `0**********`.
     - ⭐ **Which makes arm (f) the `ECP-R24` shape**: a binding obligation whose decisive distinction
       — *the admitted request kept its response* vs *the peer drained and closed* — is **not
       wire-decidable under the text as it stands**. `entity-system-conformance`'s `GUIDE-CONFORMANCE`
       §5.2a gives such a rule two dispositions, a pinned-input vector or `declared`, and **the third
       is a machine-checked model.** That is a far more specific warrant than *"no other instrument can
       reach it"*, and it is the one to quote.
   - **`tla/Reentry.tla` is the instrument** — multiplexed connection, pooled dispatch, in-flight
     correlation, frame-write lock, §6.11(a)/(a′) already proved jointly satisfiable. What it
     lacks is a refusal path at all (`Gate(p) == TRUE`, disclosed in `docs/PROPERTIES.md`), so
     **this is a D18 question before it is a model**: *what legal state can this model not
     represent?*
   - ✅ **Both prerequisites are done as of 2026-09-15.** `docs/LEAN-SEAM.md` **O24** is booked,
     written *before* the modelling rather than after it — the gap is the model's **shape**, not
     a constant: every frame in `Reentry.tla` is an admitted request, so a refused frame is
     **inexpressible**, not merely unmodeled. And `spec-data/v0.8.2.25/` is vendored and
     digest-verified. **Blocked on nothing but the work.**
   - ✅ **Second target in the same revision — DONE 2026-09-15.** `tla/ConnCodes.tla`, its
     Apalache port and `spin/conncodes.pml` are retargeted to `spec-data/v0.8.2.25`: §4.11's
     cause → code table, its emission obligation with **drop and bare-close as two distinct
     controls** (the section says they are "distinct failures rather than one" and a single
     boolean could not say that), §4.7's `connection_sequence_error` at **409**, the new
     unknown-operation row, the half-open rule and 0.8.2.6's address-before-authentication
     ordering. 3 engines, **24 new runs** (609 → 633), the contested-cell constant gone and
     `ConnCodesSeqReadingBug` demoted to an ordinary injected defect.
     **`make specdrift` reported 0 of 11 cited sections moved for those three files on the day
     this was written, so the repo's ONE live pin-vs-spec contradiction is closed.** *(That
     figure is the whole `.25` group, not those three files, and it is 0 of 21 since the
     `resolution` subject retargeted on 2026-09-16. Left at 11 because this paragraph is that
     session's record; it is not a declared `driftclaim` site, so derive it rather than quoting
     either number.)*
   - ⛔ **And the mechanism it needed is the durable part: `[track.core.model_pins]`.** A model
     on a different snapshot than its track pin is declared in `TRACKS.toml`, marked in the file
     with `MODELING-PIN-OVERRIDE:`, and gated **both directions** by `make trackcheck` §E.
     The rejected alternative was a paragraph in each module header — D15's eleventh shape says
     a disclaimer is not a gate, and this is the first time that rule was applied *before* it
     bit rather than after.
     **The cost is that core's coverage pair fell 29 → 27 of 91**, because no pin-targeting
     model cites §4.7 or §5.2a any more. That number going down is the gate working: nothing
     here verifies those sections *as the pin states them*. Off-pin grid:
     `docs/COVERAGE-MATRIX.md` §3f.
   - ⚠ **What it did NOT do: arm (f).** §4.11's multiplexed arm is not modeled by `ConnCodes`
     and cannot be — it is a phase machine with one connection and no admitted requests. The
     §4.11 dot in §3f credits the TABLE and the EMISSION obligation only, which is written into
     the grid so nobody infers the rest from a citation. **Arm (f) is still the flagship and
     still `tla/Reentry.tla`'s job.**

0********. ⭐ **~~MODEL THE `included`-MAP INDIRECTION.~~ FIRST SUBJECT DONE 2026-09-16, O23
   RESTATED AND STILL OPEN, AND THE SECOND FINDING IS THE ONE TO CARRY.** Eight files, two
   engines, one theory per conformant mechanism of §1.8 item 1, at `spec-data/v0.8.2.25`
   (the receiver's obligation does not exist at the core pin). The forgery is exhibited; both
   mechanisms close it; and `ResolutionDiscardBug` measures §1.8's own ⚠ — mechanism (b) with
   item 1 skipped at ONE of five ingresses is falsified by the same attack and is
   **wire-indistinguishable** from a conformant peer. Routed with a source census that
   **corrects a live ask**: `entity-core-go` asked arch to rule boundary-vs-resolve-time, and
   `entity-core-py` is not enforcing later — it implements mechanism **(b)** and has no map keys
   at all (`included` is a LIST). `ROUTING-2026-09-16-a-*`.
   ⛔ **What is left on this item, named rather than implied:** twelve of thirteen prover
   subjects still take their terms off `In(...)`, so O23's sentence *"every active-attacker
   result is conditional on this row"* is still true of them; §5.5's **multi-sig** arms resolve
   `included[candidate]` per constituent and are modeled nowhere; and the cheapest real
   reduction is **`chaintopology`**, whose four distinct roles are exactly the addresses an
   attacker substitutes between and whose §5.8 non-issuing verifier resolves every identity in
   the chain from the envelope. *Original item below.*
   ⛔ **MODEL THE `included`-MAP INDIRECTION. It is the top of this list because a
   capability forgery was closed upstream in text that was in our pin, and no model here could
   see it. NEW 2026-09-14.**
   `0.8.2.23` closed a **capability and identity forgery**: every authority lookup resolved an
   entity by a wire-supplied `envelope.included` key that nothing verified, so an observer of
   any capability chain could mint a leaf off it **up to the parent's scope, without the
   grantee's key**. The enabling obligation is in `spec-data/v0.8.2` §3.1 — a `MUST` with no
   enforcing operation and no vector — and the pin's own §9.1 *MUST Implement* index names it.
   **Our prover theories take capabilities and chain links as TERMS off `In(...)`**, so there is
   no address and nothing to forge: `content_hash` occurs **0** times across the 60 files in
   `tamarin/`. Booked as `docs/LEAN-SEAM.md` **O23**.

   - **The work: give the adversary the ADDRESS as well as the term.** `tamarin/Binding.{pv,spthy}`
     and `tamarin/ChainTopology.{pv,spthy}`, plus a `*Bug` control that omits the binding check
     and MUST be caught. The terms are already there; what is missing is one indirection.
   - **Until that runs, the honest statement is "outside our domain", NOT "we would have found
     it."** Whether a theory carrying the indirection actually falsifies `no_escalation` is
     **unmeasured**, and that gap is stated in the audit rather than papered over.
   - **Then read down the 122.** *(It was 120 until 2026-09-16, when `obligations.py` stopped
     crediting off-pin citations against the pin's denominator — see §"Where we left off".)*
     `make obligations` publishes **78 of 629 core obligations are
     UNEXAMINED**. Highest-MUST-count uncited sections first: §1.4 (11), §3.5 (10), §6.9a (10),
     §4.5 (8), §6.13 (8). This is standing work the gate now makes impossible to forget.
   - Audit: `docs/status/AUDIT-2026-09-14-THE-DENOMINATOR-WAS-OUR-OWN-CITATIONS.md`.
     Inbound register: `docs/status/INBOUND.md`.

0*******. **~~KS-9c — the frame-canonicalization equivalence.~~ ANSWERED 2026-09-14, and the
   change it gates is scheduled.** `lean/lemmas/Frame.lean`, gated by `make leanlemma`.
   **Claim E holds: 2370 differential pairs, zero disagreements**, plus 90 round-trip and 120
   id-scope pairs. Arch's items 2 (per-link chain framing), 3 (the sentinel) and 4 (the exclude
   side) are all clean. **`Q0` is why**: minting produces an ABSOLUTE pattern and `canonSegs`
   passes absolutes through, so the evaluation-time frame has nothing to bind — which is why
   `Q1`/`Q2` agree even when evaluated under an unrelated third peer, a stronger statement than
   the one asked for. **`Q3` is the interesting row**: the sentinel *survives minting*, so both
   readings refuse exactly the same set and the difference is WHERE, not WHETHER.
   **Read `Q6` before believing any of it** — every substantive row reports 0, so the sweep
   carries a positive control that injects §5.5a's own `canon-against-wrong-frame` architecture
   and must report non-zero; it finds **62 at L3/L4 and 14 at L1/L2**. `Q5`, the
   alphabet-narrowing control, reports 0 **and so does everything above it, so unlike A-31's
   `neg-eval` it demonstrates nothing here** and is labelled as such rather than counted as a
   passing control. **Items 1 (multi-granter root) and 5 (identity rotation) are NOT decided**
   — neither is a matcher question — and the packet says so rather than letting them compress
   into "formalization confirmed the frame change".
   Routed: `ROUTING-2026-09-14-ARCH-FRAME-EQUIVALENCE-MEASURED.md`.

0******. **§6.8's new authority-selection MUST is the largest piece of modelable surface on the
   board, and `tla/Authority.tla` already has the machinery. NEW 2026-09-12.**
   `make driftclaim` fired on 0.8.2.20 and 0.8.2.21, taking core from 12 to **14 of 31**, and the
   two newly-moved sections are **§5.4** and **§6.8** — *both of which this repo had recorded as
   `unchanged` inside arguments that leaned on their being unchanged.* Neither contradicts a
   model; `docs/SPEC-DRIFT-ASSESSMENT.md` **§1b** is the classification and is the thing to read.
   Three pieces of work fall out, in descending value:

   - **Model §6.8's authority selection.** ⛔ **THE RULE AS STATED IN THIS BULLET IS STALE AND IS
     LEFT STANDING DELIBERATELY — see item `0**********` for the correction.** 0.8.2.22 changed
     the discriminator to *"whether the access serves a live caller's request"* and explicitly
     names *"who derived the path"* as something it is **not**. Transcribe from
     `spec-data/v0.8.2.25`, not from here. *Original text:* 0.8.2.21 adds: *which authority the
     handler-level check runs against is selected by **who named the path**, never by who initiated
     the chain* `[MUST]`, with three cases — caller-named → the caller's verified capability; handler-**derived**
     → the executing handler's own grant; peer-root → **no check**. The spec states the defect is
     **wire-invisible** (*"both readings produce a well-formed response and differ only in which
     authority was consulted"*), so no conformance vector can grade it — D13/D17's shape, and the
     strongest argument for a structural model this document has recorded. `tla/Authority.tla`
     already declares its subject as *"WHICH authority is consulted and WHETHER it is consulted"*
     and makes SELF and GRANT coverage **deliberately disjoint** *"so that consulting the wrong
     authority is observable"*. **The falsifier is built; the rule is new.** Blocked only on a
     re-vendor: this text is 0.8.2.21 and the pin is 0.8.2.
   - **~~§5.4's coverage row credited two engines for a section nothing models.~~ Fixed
     2026-09-12.** All **nine** §5.4 citations are abstraction disclaimers, and the property the
     row named (*no escalation via attenuation*) is **§5.6's** order relation, already credited to
     the same two engines by §5.6's own row — one property counted twice, half of it filed under
     the wrong section. The §4.7/§6.9 phantom shape, in the one dimension `make coverage` says it
     does **not** assert. Row kept (the gate requires one while nine files cite it), dots and label
     corrected, numerator unmoved. `docs/COVERAGE-MATRIX.md` §3a. **Found by the drift gate firing
     on a sibling's commit** — not a mechanism anyone designed to catch this.
   - **R11 is folded, and it lands on the one domain the K2 sweep excludes.** 0.8.2.20 makes
     `canonicalize` **total** — `NEVER_MATCH = "/never-match"`, a `matches_pattern` arm refusing it
     in either operand *stated first*, and every `validate_absolute_path` call site ruled
     MUST-consume. **Our K-5c design note is satisfied by the ruling**: the chosen sentinel is
     star-free, which is exactly the criterion we sent (§14's theorem that a star-free pattern
     matches only itself, so it matches nothing under *both* matchers). **A-31 and K2 are
     unaffected, verified rather than assumed:** `StarFree.lean`'s `joinAbs` prepends `/` to every
     pattern and target, so all 3276 pairs are absolute and the arm 0.8.2.20 changed — the
     `*/`-leading case — is never exercised. **That arm is precisely the relative-pattern domain
     item 0***** left open as "the one exclusion most likely to hide something."** The live spec
     moving there raises that follow-up's value; it does not change a published figure.

0*****. **~~The K2 chain measurement.~~ Done 2026-09-10, and the answer relocates K2.**
   `lean/lemmas/Chain.lean`, two domains, gated by `make leanlemma`. **Composition adds nothing** —
   both admission relations are transitively closed, so two admitted links reach exactly the pairs
   one link reaches (`chainNewKS=0`, `chainEsc=0`, and `reach2KS=591=admitKS` so the zero is not
   vacuous). §5.6's own *"widens authority down a delegation chain, where nobody re-checks"* names
   the wrong place: **the over-grant is complete at the first link**, 147 of 591 admitted pairs.
   `ksSoundKS = specSoundSpec = 0` — **neither peer escalates against itself**, so K2 is a
   cross-implementation ALLOW divergence, not an internal escalation, and `docs/LEAN-SEAM.md` L6's
   unscoped sentence is corrected (**R12**). **Actionable bound: an over-grant requires a PARENT
   pattern with an interior `*`, 147/147 and 30/30, and never an unusual child (0/147).**
   `ROUTING-2026-09-09-KEYSTONE-SCOPE-SUBSET-TYPING.md` §15.
   **And the first draft of it answered the headline question wrongly**, in the direction that
   reads as a downgrade, because its target alphabet excluded a literal `*` segment — which §1.4
   permits. D18 in our own file; the fix is the two-domain form that is now gated.
   **Left open here deliberately:** the measurement excludes **relative** patterns, which is where
   the §5.5a per-link granter frames differ, and that is the one exclusion most likely to hide
   something (L7, L1). A relative-pattern domain is the natural follow-up and is *not* done.

0****. ~~**The K2 chain measurement — the next real modelling task, and it is settleable HERE.**~~
   K2 is currently a machine-checked divergence between two functions, now bounded on both sides
   (`interior=624/108`). What it is not is a claim of this repo's usual strength: **nobody has
   shown an over-granting delegation CHAIN is constructible under §5.6's other constraints.**
   Unlike K1 this does not need routing — K2 lands on **`resources`**, a genuine path-scope
   dimension, and it is the dimension nine `tamarin/` theories already frame as `canon`/`covok`.
   `core` track. The shape of the question: is any `canon`/`covok` instance those theories admit
   an **interior-`*`** pattern, and does `NoEscalation` still hold when the matcher is widened to
   `matchesSeg`'s arm set rather than §5.4's? **`docs/LEAN-SEAM.md` L5 is what makes it matter** —
   that row discharges Tamarin's `no_escalation` condition *through* this function.
   Note the trap before starting: the answer *"no chain is constructible"* is a **negative
   reachability** claim, which is the highest-vacuity-risk shape there is (§9.4's `RecoveryAttainable`
   is the precedent). **Write the witness before the prohibition.**

0***. **~~Promote the star-free result to a Lean lemma.~~ Done 2026-09-10.** `make leanlemma` /
   `make leanlemma-neg`, `lean/lemmas/StarFree.lean`, `lean/lemma-gate.expect`. Four theorems on
   the standard axiom set, the A-31 differential re-derived and gated one-to-one, five controls.
   See §"Where we left off". The one open residue it names: the star-free⇒guards bridge is
   evaluated, not proved, and closing it generally would mean mathlib in the peer's `proofs/`,
   which keystone asked about (their A-3) and we declined twice on cost.

0**. **`make retractcheck` cannot see routing notes, and they are the packets that leave.** Found
   2026-09-10 by teeth-testing R11 and watching it pass. `EXCLUDE_PREFIXES` drops all of
   `docs/status/` — correct for a dated CHECKPOINT/HANDOFF, which is immutable history where the
   retracted words *should* survive verbatim, and **wrong for a ROUTING note**, which is an active
   outbound packet edited across a session and read by a counterpart repo. R11's withdrawn
   reachability bound sat in a routing note's own header table as a live claim and the gate was
   structurally blind to it; a re-read caught it.
   **Not patched, deliberately.** A blanket un-exclude fires on every routing note, because they
   legitimately quote their own retracted phrasings in correction sections. The fix needs a
   distinction the registry can express — *quoted as history* vs *asserted* — and this repo's
   record is that a gate's first draft written in a hurry is wrong (five consecutive sessions).
   Named in `docs/RETRACTIONS.toml` R11 and at the exclusion list in `tools/retractcheck.py`.


0*. **~~The Lean seam had a stale digest table beside its pin block.~~ Done 2026-09-09**, and the
   drift gate fired a second time in two days. `entity-core-protocol` landed **0.8.2.16** and
   **0.8.2.19** while the previous session's matrix was finishing, so `make driftclaim` went red
   across 16 site-claims with our tree untouched — the class of failure it exists for, twice in
   48 hours — and **twice more the next day** (0.8.2.19), so four fires in three days on four
   separate upstream commits, our tree untouched every time. Core was **12 of 31** at the close of
   that session *(it is **14 of 31** as of 2026-09-12 — see item 0 above; this figure is left at
   what it was because the paragraph is that session's record, and "is now" was the wrong tense to
   write it in)*; the twelfth
   is §5.8, whose entire delta is **one backtick** removed from a cross-reference row. The two
   sections that
   moved are §5.2 and §5.6, **the two most-cited in the repo**, and they contradict **no model
   here** (`docs/SPEC-DRIFT-ASSESSMENT.md` §1a is the argument, not a shrug).
   **What they bear on is the Lean development our ledger cites, and the divergence PREDATES the
   movement** — §3.6's id-scope grammar is normative at our own pin (0.8.1, F40) and at keystone's
   v0.8.2.11 target; 0.8.2.16 only repaired the pseudocode that had been contradicting it. So the
   drift measurement surfaced an old divergence rather than creating a new one. Keystone's
   `scopeSubset` takes no scope type, in all three generator backends, eleven lines from a
   correctly-typed `matchesScope`. **Machine-checked** (`#eval`, 9 pattern pairs): two disagree,
   in **opposite** directions — an over-grant and a fail-closed — and the other seven agree
   because they use ordinary operation names, which is why it survived three revisions. Routed as
   **K1** with the cohort census (all three ground-up implementations dispatch on type; keystone
   is the outlier), reachability explicitly **not** claimed and now bounded to id-scope values
   carrying path syntax:
   `docs/outbox/ROUTING-2026-09-09-KEYSTONE-SCOPE-SUBSET-TYPING.md`. Register row **D24** — the
   first C1 this repo can mark **RATIFIED**, because the spec adopted the cohort's reading on its
   own. Ledger scope notes on **L1, L5, L6**; no verdict changed. Second finding to a second seat:
   **P-2**, §3.6's own `id-scope` type definition still ends `; Both use matches_pattern (§5.4).`
   at live 0.8.2.19 — the site 0.8.2.16's sweep did not reach, in the section that forbids it.
   Also fixed on the way in: `docs/LEAN-SEAM.md`'s prose digest table had been **wrong since
   2026-09-06** with `make leanseam` green, because the gate parses the pin block and the table is
   a second copy of the same fact in a notation nothing reads — created by the very commit that
   correctly updated the pin block. `tools/lean-seam.py` step 5 now fails on any sha256 outside
   the pin block that the pin block does not declare. `docs/DISCIPLINE-CHARTER.md` D15 thirteenth shape; the
   `make lean`-green-and-K1-real coexistence is D13's tenth instance.

0. **~~`make specdrift` is a one-of-four gate.~~ Done 2026-09-09** — and it found three more
   input-set defects on the way in, all of which had been subtracting silently. `--track`, per-track
   pins and live trees derived from `TRACKS.toml`, per-track claim anchors (`docs/SPEC-DRIFT-ASSESSMENT.md`
   §0), a `check_live_version` assertion after nine sites said **0.8.2.11** while it was **0.8.2.15**
   with `driftclaim` green, the `## 4. Connections` trailing-dot bug that kept `§4` and `EXTENSION-QUORUM`
   §1/§2/§7/§8 out of the denominator, and unresolvable citations promoted from a silent drop to a
   build failure. Core's published pair is **9 of 31**. `docs/DISCIPLINE-CHARTER.md` D15 twelfth shape.

0a. **~~One anchor per file is not enough.~~ Diagnosed wrong, then fixed properly, 2026-09-09.**
   The obvious reading of the two stale engine-position sites was "each gate anchors one site per
   file" — and it is **false**: `enginecount` already collects *every* window matching its anchor
   and already validates every `N of M` pair whose denominator is ours. What defeated it is that
   `docs/COVERAGE-MATRIX.md` §3c's sentence contains **no number and no anchor phrase**. It is a
   **paraphrase**, and a gate that derives a number cannot see one. Checking the tool instead of
   assuming its shape is the only reason the fix is the right one.
   The fix is **`make retractcheck`** (`tools/retractcheck.py` + `docs/RETRACTIONS.toml`), in
   `check` and `matrix` — D14's "grep the retracted words" as a program, **ten** rows (nine at
   landing; **R11** added 2026-09-10, the K1 reachability bound we withdrew), each with a
   `witness` that must still quote the withdrawn phrasing so a mistyped pattern cannot pass
   silently. Teeth-tested five ways. **It caught one on its first run**: `tla/AttestRevoke.tla`'s
   header still asserted F5's withdrawn conclusion, in the model the correction is about.
   **What it cannot catch is stated in the registry**: a retraction whose corrected form reuses
   the withdrawn form's words (§QUORUM:4.2.1 "exactly sufficient", over two triggers vs three).
   Two gates, two complementary blind spots.

1. **Coverage breadth.** Measured by the `§`-citations the models carry — and now *checked*
   against them by `make coverage` — they reach **48 of 96 numbered sections** of the core
   spec. By area that is **§4 · §5 · §6**, the three surfaces this repo owns. Near-zero
   coverage of §2, §3, §7, §8 and §9 is deliberate scope: registries, encoding, trusted crypto
   and the conformance profiles belong to other layers of the assurance map. The remaining
   third of §4/§5/§6 is the real backlog: §4.3–4.5, §5.3, §6.3/6.4/6.7, §6.12/6.13. Which
   uncovered section is *scope* and which is *backlog* is set out in
   `docs/COVERAGE-MATRIX.md` §5 — keep that split sharp; it is the difference between an
   honest coverage number and a bad one.
2. **~~Close the two single-engine section rows.~~ Done, and they were not what they looked
   like.** §4.7 and §6.9 were listed as real single-tool results; neither was modeled at all.
   Both are now genuine modules on all three engines (`ConnCodes`/`conncodes.pml`,
   `Bootstrap`/`bootstrap.pml`), and `make coverage` makes the class of mistake that hid them
   a build failure. Modeling §4.7 produced the spec finding in `PROPERTIES.md` §D.1. §3.3
   remains single-engine and is honestly disclosed as subject-not-property.
3. **~~Narrow the two weak controls.~~ Done — three, not two.** `DeepChainBug`,
   `DeepChainNBug` **and** `ChainTopologyBug` all falsified their own reachability lemma
   alongside their target. Each now carries a §5.5a **absolute-form** leaf (`/{p}/` +
   wildcard), which is frame-independent by definition and so cannot be reached by a
   canonicalization-frame defect; the honest path survives and each control falsifies its
   target alone. The absolute-leaf rules are byte-identical in each green twin, so every
   control still differs from its green by exactly the injected defect.
4. **~~The Lean seam is asserted, not checked.~~ Written down: `docs/LEAN-SEAM.md`,
   gated by `make leanseam`.** The ledger states, per abstraction, the proposition the model
   relies on and what discharges it — 21 Lean theorems cited by `(name, file, sha256)`, one
   rejected correspondence pinned as such, plus the intra-repo (Class T) and unowned
   (Class O) rows. Two results a spot-check would not have produced:
   - **L1 — the chain verdict is not peer-independent.** `verifyChain` takes `localPeer` as an
     argument and the §5.5a granter frame threads it through the walk, so `Revoke.tla`'s
     `ChainValid == TRUE` at both peers is sound only where the two peers' frames agree — a
     restriction the model does not state. CLOSED-MODULO-H.
   - **L7 — Lean's §5.5a isolation theorem covers one of three pattern forms.**
     *(Corrected 2026-08-30. This item previously read "two engines, one shared undischarged
     assumption" and claimed ProVerif asserts `hframed` by rewrite. **Both halves were wrong**
     — the error and its shape are recorded in `docs/LEAN-SEAM.md` §4.1, which is rewritten in
     place rather than amended.)* `hframed` is not an unproved lemma, it is **false in
     general**: `canonSegs` frames only the *relative* branch, so `canonSegs "P" "/Q/*"` heads
     at `Q`. That is correct behaviour — §5.5a line 2729 makes the absolute form the required
     way to express cross-peer authority — which means `hframed` **scopes** the theorem to the
     peer-relative fragment. Our symbolic models carry all three §5.5a forms as three `canon`
     equations, one of which is the *negation* of `hframed`; the first pass quoted one of the
     three and inferred a shared assumption that does not exist. **The real residual:** the
     absolute named form (`/{q}/…` reaches exactly `q`) has no Lean theorem. CLOSED-MODULO-H,
     with H now named precisely.

     **And the correction itself reached two sites out of five** — found 2026-08-30 while
     wiring the Lean tier. `LEAN-SEAM.md` and this file were fixed; `ASSURANCE-MAP.md`,
     `FINAL-ASSURANCE-SUMMARY.md` and the `CHANGELOG` entry were still telling a reader that
     two engines rest on **one shared undischarged assumption** and that ProVerif asserts
     `hframed` by rewrite — a claim about a sibling repo's proofs, on the published surface,
     that we had already established was wrong in both halves. All three corrected. This is
     **D14 applied to a retraction rather than to a defect**: a finding is not closed until
     it reaches every instance of its shape, and a *withdrawn* claim has a shape too. What
     found them was grepping the superseded **phrasing**, not the row name.

   **~~The ledger checks the text and nothing checks the proofs.~~ Closed 2026-08-30 —
   `make leanproof`, and the reason it was needed is the finding.** `lake build
   EntityCoreProofs` is called "the proof check" in five places in keystone — the lakefile, the
   proof-library root, `profile.toml`'s `[testing]` contract and two status docs — and
   **nothing in that repo invokes it** (exhaustive search over
   every Makefile, `*.mk`, `*.sh`, `*.yml`, `*.py` and Containerfile; the only `lake build`
   anywhere is `run-s4.sh`'s `lake build host`). Ten rows above cite Lean theorems by name —
   nine of the eleven Class-L rows are CLOSED, two CLOSED-MODULO-H, and L2 is closed by
   construction with no theorem — and all ten rested on it.
   - **The claim it makes is also false.** A `sorry` is a **warning** in Lean: `lake build`
     prints `Build completed successfully` and exits **0**. So does a hand-written `axiom`
     replacing a proof, with no warning at all. Only a proof that fails to type-check exits
     non-zero. Demonstrated by building all three, per the D15 corollary.
   - **So the gate grades axiom sets, not exit status.** EVERY declared `#print axioms` gate in
     `lean/proof-gate.expect`, exact axiom set per declaration in both directions, every
     ledger-pinned theorem required to be among them, warnings failing unless declared with an
     owner, and the image's Lean version required to equal keystone's own `lean-toolchain`
     pin. Four controls, each failing for its own declared reason — including `neg-ungate`,
     which deletes a `#print axioms` line and would score green against any grader built on
     grepping the build log for `sorryAx`.
   - **One thing to route, found by running it:** the shipping peer's
     `src/EntityCore/Capability.lean` — text this ledger pins by digest — calls the
     deprecated `String.dropRight`, whose replacement returns a different type. Declared in
     `proof-gate.expect` with an owner rather than ignored, and routed to
     `entity-core-keystone`.
   - **The arrangement is unchanged and was re-examined, not assumed:** keystone owns the Lean
     artifact, this repo owns the claims about it. No fork, no vendored copy — a fork would
     make the ledger a statement about our copy, which nothing gates. What moved is only that
     the *checking* of the peer's own honesty gates now happens somewhere.

   **~~Both packets routed to keystone.~~ Answered 2026-09-06 — six of seven asks adopted,
   one declined with a measurement, and the decline corrects us.** `entity-core-keystone`,
   2026-09-05. What came back, and what it did to this repo:
   - **`hframed`'s residual is discharged.** `absolutePattern_names_one_peer` is the companion
     theorem for §5.5a's absolute named form, and keystone added **two we did not ask for** —
     `canonSegs_absolute_frame_independent` (frame-independence, which needs no `splitOn`
     reasoning at all) and `wildcardPattern_peer_agnostic` (the third pattern form). Each
     witness-checked for non-vacuity. **All three §5.5a forms now carry a theorem apiece,
     matching the three `canon` equations our symbolic theories carry one for one.** L7 is
     CLOSED; L12 and L13 are new rows. They re-derived our counterexample by evaluation rather
     than accepting it.
   - **The ask we got wrong, and they measured it.** We asked them to discharge `hframed` from
     a syntactic side-condition, on our own written claim that the relative half was *"genuinely
     mechanical"*. **Declined, correctly:** the pinned mathlib-free toolchain ships
     `String.splitOn`/`splitOnAux` and *zero theorems about either*, and `splitOnAux` is
     `@[irreducible]` over raw byte positions with `extract` under a UTF-8 validity proof. We
     criticised their comment for being wrong about `hframed`'s scope and then repeated its
     error about `hframed`'s cost — an estimate published without measuring it. The ask
     survives only as the mathlib question below.
   - **The proof-gate packet is closed** — their ask-1 target landed 2026-09-03 and the
     remaining claim sites are corrected. `String.dropRight` → `dropEnd` is fixed, so the one
     declared warning in `proof-gate.expect` is **deleted and the build is warning-clean**; our
     "the `String.Slice` return type is not a rename" caveat read as a blocker and was not one.
     They measured the replacement over 21 inputs including multi-byte prefixes rather than
     stopping at typechecking. Two further deprecations disclosed in `Host.lean`, outside our
     pinned files and deliberately unbundled so their re-measurement stayed unambiguous.
   - **Our own gate is what caught the movement**, which is the part worth keeping: the three
     new theorems arrived as `UNDECLARED_GATE` failures by name, and the grader printed its
     refusal to accept a re-declare without a re-read. A gate that counted declarations would
     have absorbed three unread theorems silently.

   **Still open, in order:**
   - **~~Answer keystone's three questions.~~ Answered same-day, 2026-09-06.** Two are "no".
     - **Set-valued code slot — the shape is right, Lean is the wrong tool.** The property is
       about a peer's *emit sites*, not the authority interior their proofs cover, and a
       theorem about the one modeled peer would have missed **five of the six** §4.7
       behaviours — they live in peers with no formal model. Their own `37/46` miscount is the
       argument: it came from grepping a literal that appears in each peer's generated
       conformance report, the oracle's vocabulary quoted back — a source-read artifact, which
       is the failure mode a wire probe does not have. Routed to `validate-peer` as a vector.
       **One narrow theorem we did say yes to:** make the code a closed sum type whose
       inhabitants are exactly the §4.7 rows, so an unregistered spelling is
       *unrepresentable*. That is about a definition, it is cheap, our tier can gate it today,
       and it would have made `handshake_failed` and `bad_request` impossible to write.
     - **Host contract: H1 in scope in shape, H3 out.** H1 is the same form as our `Register` /
       `Authority` / `Bootstrap` dispatch invariants — but **land and pin the spec before
       modeling it**, because modeling against a text being drafted couples the model to the
       spec, which is exactly what the `spec-data/` SHA-pin exists to prevent. H3 is their
       packaging boundary, which Class O declares unowned. The transferable half we did route:
       **a negative reachability claim is the highest vacuity risk there is** — "nothing may
       reach X" is trivially true in a model with no paths — so the spec should **name the
       required witness alongside the prohibition**, or a peer that does nothing conforms.
       That is `StoreBounded`, the pre-0.8.2 witness gap, and the three self-falsifying Tamarin
       controls, all in one shape.
     - **No mathlib.** The only ask it served is moot: it existed to discharge `hframed`
       syntactically, and `hframed`'s reason for mattering was that §5.5a's absolute form had
       no theorem. It has one. Nothing in the ledger now needs `hframed` universal. A
       mathlib-free proofs target is also an assurance property in its own right — our gate
       grades exact axiom sets, and that review stays hand-checkable only while the trusted
       base is small. Revisit if a row ever needs real mathematics rather than string plumbing.

     Packet: `docs/outbox/ROUTING-2026-09-06-KEYSTONE-THREE-ANSWERS.md`. It also carries three
     corrections **to us** that they earned: the declined ask was built on our own unmeasured
     "genuinely mechanical" claim, our `String.Slice` blocker note was wrong, and our L1 row
     described their code incorrectly in a published document.
   - **Keystone should run this gate too, and the packet says so.** Our gate covers our
     ledger's rows; it does not put a check in the repo where a `sorry` would be *written*.
   - **~~The ledger's own counts are ungated.~~ CLOSED 2026-09-06 — `make ledgercount`,
     built because the count could not be stated safely without it.** Closing T4 changed a
     verdict, and the correct new breakdown could not be written down without either
     hand-counting (the mechanism that had failed four times) or a tool. So the tool.

     It parses `docs/LEAN-SEAM.md` itself — Class L from its `### L<n>` sections and their
     `**Verdict:**` lines, Classes T and O from their tables — and checks the row counts,
     the verdict counts and the **row structure** (contiguous ids per class, so a silently
     deleted row fails rather than yielding a smaller number that still looks tidy) against
     every declared prose site. Correction to what this bullet used to say: **`leanseam` and
     `leanproof` do not derive these numbers.** They derive *theorem* counts and say nothing
     about rows or verdicts, which is precisely why none of the four errors was ever
     reachable by an existing gate. It is in `check` and `matrix` — unlike `driftclaim`, it
     depends on nothing outside this repo, so a change-triggered gate is sufficient in kind.

     **Its first draft anchored row counts only — and would have gone green on all four
     historical errors**, because every one of them was a *verdict* error and three had the
     row total right. Found by flipping a verdict and watching it pass, not by review.
     Teeth-tested three ways (flipped verdict, deleted verdict line, deleted row → id gap),
     each failing for its own stated reason. It asserts the counts and the structure; it does
     **not** assert that any verdict is correct.
   - **Differential trace checking** — replay Apalache `.itf.json` counterexamples through the
     Lean executable model (or a reference peer) and assert the abstract predicate's value
     matches. The ledger is a human reading of two texts and `make leanseam` only detects that
     one of them moved; this is the only item that would put a **machine** on the Lean-facing
     half of the 5th wall. The ledger was built first precisely to tell us whether this is
     worth it, and the answer has moved: **L7 is now closed by a real theorem, so the only
     Lean-facing residual left is L1** — and L1's H is not a framing question at all (it is
     the `localPeer` frame on handlers/operations plus the `peers` default; `LEAN-SEAM.md` L1).
     *Route the findings first, then reassess* has now paid out once, which is the argument
     for finishing the routing before building the machine.

     *(This bullet read **"21 of 23 rows are CLOSED and the two open ones (L1, L7) are both
     §5.5a granter-framing"** until 2026-09-06. Every number in it was wrong and so was the
     attribution. Derived now, **by `make ledgercount` rather than by hand**: the ledger is
     **43 rows** — 13 Class L, 5 Class T, 25 Class O — of which **15 CLOSED**, 3 CLOSED —
     ASSUMPTION FALSE (T4; O21 and O22, 2026-09-09), 2 CLOSED — ASSUMPTION ISOLATED (O6; O20,
     2026-09-09), 1 CLOSED — ASSUMPTION ISOLATED AND CORRECTED (O10, 2026-09-08),
     **1 CLOSED-MODULO-H (L1)**. L5 was the second from 2026-09-15, when T5a became conditional
     on an undischarged `IdPatternTrans` after keystone adopted our own `K-6`/`K-7` packet. It
     returned to CLOSED on 2026-11-29, when keystone's K-10 proved `IdPatternTrans`. Both moves
     came from a counterpart's commit, with no model touched here,
     2 N/A-device, 3 BY-DESIGN, and **16 OPEN** (O5, O7–O9 from the attestation track,
     O11–O15 from quorum, O16–O19 from identity — all added 2026-09-07 with
     those tracks' first nine modules). **O20 was added 2026-09-08 by a rule rather than by a
     model** (`docs/DISCIPLINE-CHARTER.md` D15 tenth shape) and closed the next day by the experiment it asked
     for. **O22 did the same one day later**: added 2026-09-09 by the D18 sweep, closed
     2026-09-09 by `tla/IdentityProcessApalache.tla`, the port the row itself named. **Four rows
     have now closed by being measured and THREE had to be restated to close** — O10 said
     revocation-graph acyclicity where the answer is a joint order over both relations; O20 said
     the update chain is ordered where the answer is that §QUORUM:4.2 needs only acyclicity, and
     the index order its model hard-coded was strictly stronger; O22's proposition was right and
     its PRICE was wrong, which is a third kind of restatement and the one a reader is least
     likely to catch. See the rows.
     **No extension track has a prover**, so O5, O14 and O19 — the three Dolev-Yao rows — are
     the same undischarged gap counted three times, and every green on any of them assumes
     signatures work. Adding Apalache to five of the nine modules on 2026-09-08 did not move
     any of the three: a second *model checker* answers the same question a second way. **O16 is a shape none of the others has**: it is not "no tool reaches
     this" but "this repo already measured this input and found it defective (Q1), and the
     identity models assume it works anyway" — held visible as a constant with its own negative
     control rather than as a fidelity note. *(This same sentence has now been wrong twice more than the bullet it
     corrects: it read "14 CLOSED … 2 OPEN (T4, O4)" until O4 closed two hours later, then
     "15 CLOSED … 1 OPEN (T4)" until T4 closed on 2026-09-06. Both were true when written.
     **That is four ungated ledger counts published wrong, and the fifth was only avoided
     because the gate now exists** — it was built in the same session precisely because the
     count could not be stated safely without it.)* The two rows that were genuinely **OPEN**
     were never L1 and L7 — those were CLOSED-MODULO-H, a different verdict — they were T4,
     the unproved composition, and O4, the unmodeled `δ`. **This is the third time a recalled
     ledger count has been published here**, after "eleven CLOSED rows" in five files and the
     Class-L verdicts in the audit. `leanseam` and `leanproof` derive *theorem* counts and say
     nothing about rows or verdicts, which is why they never caught any of this;
     `make ledgercount` is what now ties the prose to the derivation.)*
     **But note what the L7 correction says about this item's premise:** the ledger's open
     rows were re-read once and one of them was materially wrong. A human reading of two texts
     degrades exactly this way, which is the argument *for* the machine check, not against it.
   - **A local Lean tree here was considered and rejected.** The value of the seam is that
     Lean's theorems are about the same executable code the conformance suite runs; a fork
     would make them statements about our copy, which nothing gates. Cite, pin, and check.
5. **The bound nobody has attacked: `Peers = {A,B}`. Scoped 2026-08-30 — it is three different
   problems, and the first version of this item pointed at the wrong one.**
   Apalache's results are unbounded in *steps*,
   never in *peers*, and this is still the first question a reviewer asks of a multi-peer
   protocol. What reading the models changed:
   - **`Revoke` / `RevokeApalache` are already N-generic** — `\A p \in Peers` throughout, no
     binary idiom; one line pins them. **But widening them would assert nothing.** Both
     properties are per-peer local or N-independent *by construction*: `Observe(p)` is
     independent per-peer nondeterminism with no topology, so extra peers are extra coin
     flips. The gap there is a **missing propagation mechanism**, not a small N — separate
     work, separately justified. *(This item previously named revocation propagation as a
     place N>2 "could plausibly matter." In reality, not until the model has a network.)*
   - **Cross-peer chain topology is already at N=3** — `ChainTopology.{pv,spthy}` runs three
     distinct principals (root `P`, granter `A`, verifier `W`), built deliberately because
     `DeepChain`'s two collapsed the frames. *(Also previously named here as an N>2 target; it
     is banked.)*
   - **`Core` / `Reentry` are binary structurally, not by bound** — `Other(p) == IF p = "A"
     THEN "B" ELSE "A"`. Under it the wait-for graph has two nodes, so the only expressible
     deadlock is the mutual 2-cycle — which is the Class-G shape already re-derived. **A
     3-cycle is a deadlock class two peers cannot make**, and whether §4.8's per-connection
     invariant composes around a cycle of connections is a question the models cannot
     currently ask. **That is the real prize, and it is reachable at N=3 with no new tool.**
   **~~Revised order: restructure `Reentry` → run N=3.~~ DONE 2026-08-30.** `Reentry.tla` now
   takes `CONSTANT N`, dispatches on a directed ring (`Succ`/`Pred`), and `Other(p)` is gone.
   The regression held: at N=2 both full-exploration configs reproduce the old numbers exactly
   (green 106/62, witness 105/62); the two counterexample configs abort at first error so they
   differ only in how much was explored before it, with identical verdicts.
   - **Green holds at N=3** — 1229 states, 488 distinct, `NoDispatchWithoutGate` +
     `FramesNotInterleaved` + the `EventuallyResolved` liveness property, no error.
   - **And it is not vacuous.** `ReentryBug3` (the `Serialized` defect at N=3) reaches
     `wlock = <<"client","client","client">>` with all three clients in `CRecv` and all three
     servers blocked at `SFrame1` — **a three-node wait-for cycle**, a state the previous model
     could not represent. The state space does reach 3-cycles; the fix forbids them.
   - **`Other` was not hiding a bound, it was hiding a conflation.** The response target read
     `resp[Other(Pof(self))]` — "answer the other peer" — which silently identifies the peer
     this one *dispatches to* with the peer whose request it is *answering*. Those are the same
     peer iff N=2. The binary assumption was load-bearing in the response routing, where it
     read as an obvious truth, not in the peer set where it was visible.
   - **No new bug.** `ReentryBug3` exhibits the *same* defect as `ReentryBug`. What is new is
     the claim: §6.11's contract is deadlock-free against a 3-cycle, a shape two peers cannot
     form. Before this the honest position was "we did not look."
   - 4 new gated runs (green + 2 controls + witness), matrix 238 → 242.

   **~~Cross-check the N=3 result.~~ DONE, same day — all three engines now agree at N=3.**
   `Other(p)` is gone from every model that had it: `Reentry.tla`, `Core.tla`,
   `ReentryApalache.tla`, `CoreApalache.tla`, `spin/reentry.pml`, `spin/core.pml`. Each takes
   a peer count (`CONSTANT N` / `-DNPEERS`) and runs the same directed ring.
   - **TLC** — `Core3` green (composed model, 3 peers), `CoreBug3` deadlocks, `CoreWitness3`
     fires. At N=2, `Core` reproduces its pre-change count **exactly**: 331 distinct states,
     verified by re-running the stashed tree rather than by assuming.
   - **Apalache** — `FramesNotInterleaved` (Reentry) and the composed `InvComposed` (Core) are
     both proven **inductive at N=3**: no execution of any length interleaves two frames' bytes
     on a 3-ring, and the composed invariant holds unboundedly in steps there. Two new controls
     confirm the N=3 configurations still have teeth.
   - **Spin** — `reentry` and `core` re-encoded with `-DNPEERS`, safety **and** LTL green at 3,
     three new controls firing. `core` at N=3 runs 11 processes and pan's weak-fairness
     construction caps at `NFAIR=3` → 10, so it *aborts* rather than mis-reporting; the bound
     is carried per-row in `SPIN_GREEN_N3` instead of being rediscovered.
   - Matrix 242 → **258**.

   **Still open, and now the honest frontier:**
   - **The ring is one topology, not all of them** (`Reentry.tla` §TOPOLOGY BOUNDARY). One
     outbound request per peer, one predecessor. Arbitrary dispatch graphs — a peer with
     several counterparties, or several concurrent outbound requests — are a strictly larger
     question and are **not** modeled. This is now the *only* structural limit left on the
     multi-peer claim, and it is the one a reviewer should press.
   - **N=3, not all N.** Three is the smallest number that exhibits a cycle two peers cannot
     form; it is not a proof for arbitrary N. **Ivy** / `mypyvy` / TLAPS remain the answer for
     that, and are now better informed: N=3 found no new defect on any of the three engines,
     which is evidence about how much is left to find rather than a reason to stop.
   - **`pan`'s generated C emits gcc bounds warnings** (`writing 1 byte into a region of size
     0`) on the array-indexed models. Pre-existing and *reduced* by this work — 41 on the old
     `core.pml` at N=2, 26 on the new one — and the `spin` gate greps `errors:` and does not
     read gcc's output at all. D13 says a tool warning is a build failure; that rule was
     written about verification-tool warnings, and whether it should reach the generated-C
     compile is an open question, named here rather than quietly answered "no".
6. **Liveness is bounded everywhere and cannot be lifted by the current toolchain.** Apalache
   does safety/induction by construction. **TLAPS** machine-checks liveness proofs (fairness,
   well-founded ordering); deadlock-freedom for `Core` proved rather than model-checked would
   be the headline result this repo does not yet have.
7. **~~A refinement proof relating `Core` to its components.~~ DONE 2026-09-06 — and it is a
   REFUTATION, which is the more useful result.** Ledger row **T4**, the last OPEN row, is
   closed as **CLOSED — ASSUMPTION FALSE**.

   **`Core` does not refine `Conn` or `Store`, for a structural reason worth keeping.** Core
   collapses §4.6's handshake into one step (`conn[p] := "established"`); `Conn` runs
   new → hello_done → established as two. A refinement mapping lets the *abstract* spec
   stutter while the concrete one moves — it does not let one concrete step perform two
   abstract ones. So no mapping satisfies `Conn`'s next-state relation. For `Store` it is
   starker: `Core` has no counterpart for the refcount, referrer set, write critical section
   or admission state at all. The scoping checkpoint predicted exactly this shape for
   `Revoke` and it generalized.

   **So the weaker claim was run: invariant implication under an explicit mapping**
   (`tla/RefMap.tla`), with the component modules `INSTANCE`d so what is asserted is their
   **own invariant text** rather than a transcription. *Implication and refinement are not
   the same claim and the row does not blur them.*

   **The contribution is the classifier, not the implication.** A mapping that sends a
   component variable to a constant makes that component's invariant a tautology, and TLC
   reports the identical green for "Core enforces this" and "the mapping asserts it" — the
   `StoreBounded` vacuity reproduced *inside the fix for the composition gap*.
   `tla/CoreMapFree.tla` runs each mapped invariant over **every type-correct valuation**
   instead of the reachable ones, one graded cfg per verdict:
   **1 CARRIED (§4.2's dispatch gate), 5 MANUFACTURED.**

   Two things fell out that are worth more than the result itself:
   - **The first draft asserted all seven mapped invariants and went green.** Six could not
     have failed. Catching that needed the classifier, not review.
   - **TLC's own vacuity warning caught 2 of the 6.** It flags "constant-level formula …
     evaluates to TRUE" — but only where the formula mentions no variable. The other four
     read a `Core` variable *through the mapping* and are still unfalsifiable;
     `NoUseAfterFree` reads `store` yet cannot fail because the referrer set is constant.
     **A syntactic vacuity check catches vacuity visible in the formula, not vacuity
     manufactured by a mapping.** "The tool would have told us" was false.

   +9 runs (268 → 277). **Scope stated rather than assumed:** TLA+-only (Spin has no
   instantiation mechanism to state it with, so the composition claim is unexamined there),
   and `Reentry`/`Revoke` are deliberately not mapped — `Revoke`'s `Verdict1` is a function
   of three inputs `Core` abstracts to `~revoked`, so its invariants would be manufactured
   for the same reason `Store`'s are. *That last part is a judgement, not a measurement, and
   it is the one claim here that was not run.*

   **Still not used:** Alloy for `Register`'s index↔tree-walk coherence. CryptoVerif for
   computational-model results. §6.11(c) per-request deadlines, which are what would make
   Class-G a liveness bug rather than a crash. **TLAPS** for liveness (item 6).
8. **Widen the TLA+ bounds** — 3-peer / churned-store. *(The other half of this item,
   ~~sequenced-write `Register`~~, is done — see item 13.)*
9. **~~Nothing checks a number in prose.~~ CLOSED 2026-08-30 — `make coverage` **and**
   `make runcount`.** The remaining half named below is now gated: `tools/runcount.py` derives
   the per-target run counts from `TLC_*`/`APALACHE_*`/`SPIN_*`/`PV_*`/`TM_*` in the three
   engine Makefiles, checks the total against every declared prose site **and** against the
   per-slice table above row by row, and fails if a site stops making the claim at all. The
   derivation was cross-checked against a live `make matrix`: 258 both ways, and the
   per-engine breakdown (Apalache 73, TLC 66, Spin 60, ProVerif 30, Tamarin 29) matches
   run-for-run. Teeth-tested four ways by breaking it. **Its own first draft failed D13** —
   it matched any three-digit number near "runs", so it flagged three files whose 203/204/238
   are *true statements about the past*; a gate that makes you delete accurate history to go
   green is worse than none. The live claim is now declared per site by anchor. What it still
   does not assert: that a run exists at all if it is in no gate table — the hole that hid
   `BindingReplayBug` for a release, stated in the tool rather than left to be assumed away.

   **The history, kept because it is the argument for the gate.** `make coverage` closed the
   first half: it derives the section set and count from the models and fails on any
   disagreement with `COVERAGE-MATRIX.md`, including the denominator against the pinned spec.
   It still does **not** check the **engine columns** of Matrix A — a citation says a model is
   *about* a section, not which engine verifies what — **and that half remains open.** The run
   counts were the other half, hand-derived from the gate tables into six files. *(It moved 238 → 242 → 258
   across two commits on 2026-08-30 as the N=3 rows landed, and all four sites had to be
   hand-edited each time — which is the argument, restated as a chore, twice.)*

   **And the third time it bit, in the same session the rule was written.** Two sites were
   *missed* by those hand-edits and were found while wiring the Lean tier: `PROPERTIES.md`
   §C's grader inventory still read **"Ten targets decide the 238 runs"** with 238-era
   per-target counts, and `CANONICAL-DOCS.toml`'s blurb for the capstone still advertised a
   **203-run** matrix — a stale number on the one file that decides what a public reader
   sees. Both corrected, and the per-target counts re-derived mechanically from the gate
   tables in `tla/`, `spin/` and `tamarin/Makefile` rather than copied forward:
   14 + 39 + 13 + 50 + 23 + 22 + 38 + 15 + 15 + 14 + 15 = **258**. That the derivation is
   easy to run by hand and was not run is the whole of item 9.
10. **~~Model the §5.10 skew tolerance `δ`.~~ DONE 2026-09-06, on all three engines — and the
    reason it mattered is sharper than "an unmodeled input".** Found while writing the seam
    ledger (row **O4**, now CLOSED). §5.10's cross-clock temporal model (0.8.1, W7 Knob 3)
    makes `δ` a declared Layer-1 input *alongside* `t` and states the determinism argument in
    terms of both. `Revoke.tla` modeled `t` and not `δ` — which means its `VerdictFnOfLayer1`
    was **an accidentally-true statement about a model that could not express the case the
    invariant was guarding**. That is the same shape as a vacuous invariant, arriving through
    a missing variable rather than a missing state.

    `δ` is now a per-peer declared tolerance in `tla/Revoke.tla`, `tla/RevokeApalache.tla` and
    `spin/revoke.pml`; the temporal check is the clause's two DENY rules negated; and the
    determinism antecedent carries `delta["A"] = delta["B"]` because §5.10 puts it there.
    **Apalache proves the strengthened invariant inductive**, so the result is unbounded in
    steps, not bounded-exhaustive. +6 runs (264 total).

    Three runs, each answering a different question — and one of them was wrong first:
    - **`RevokeDeltaBlindBug`** (control, TLC + Spin `-DDELTABLIND`) — the pre-0.8.3
      antecedent, blind to `δ`. The defect it names is a verifier that *applies* a tolerance
      without *declaring* it, which is the sole condition §5.10 attaches to `δ`: "it introduces
      no concealed state."
    - **`RevokeDeltaWitness`** (non-vacuity) — `δ` decides a verdict with every other Layer-1
      input equal. **Its first draft omitted the `revObserved` conjunct**, and TLC satisfied it
      immediately with a state where the two peers differed on *observed revocation* and `δ`
      differed only incidentally. It fired, looked like success, and supported nothing. Caught
      by reading the counterexample trace rather than the exit status. **A witness that fires
      for the wrong reason is worse than a control that does, because firing is what a witness
      is supposed to do** — there is no red to investigate.
    - **`RevokeDeltaZero`** (green, TLC + Spin `-DDELTAZERO`) — the clause says *"`δ = 0`
      reproduces today's exact behavior"*, which is an equivalence about any implementation of
      it, so we run it instead of reading it. A sign error, a one-sided tolerance, or the
      tolerance on the wrong operand all pass the default green — which admits `δ = 1` and
      therefore *expects* a wider window — and fail here. **D13 asked of a green row:** "the
      invariants hold" is satisfied by a model with the wrong validity window.
11. **Tie models to conformance vectors.** Only the Class-G deadlock is currently grounded
    against a reference impl; where a sibling conformance vector exists for a modeled
    property, cite it to turn "spec says" into "spec says *and* a passing test exercises it."
    Overlaps item 4 — a conformance vector and a replayed counterexample are the same move
    from opposite ends.
12. **Phase 3 extension-protocol attacker models.** *(Header rewritten 2026-09-07: the original
    read "stay gated on vendoring `EXTENSION-*`, which is still not in `spec-data/`". All three
    are vendored, pinned and modeled now, so the gate that item named is gone and what remains is
    narrower and sharper — **there is no prover theory on any extension track**. The original
    text and its 2026-09-06 correction are kept below because the way the blocker was
    misdescribed is the reusable part.)* Structural models exist on all three tracks; the
    Dolev-Yao layer exists on none, which is `docs/LEAN-SEAM.md` O5, O14 and O19 — one
    undischarged row per track, deliberately not merged so the growth is visible.

    *Original text:* stay gated on vendoring `EXTENSION-*`,
    which is still not in `spec-data/`. Note that §5.8's registry rows and §5.9's continuation
    depth brake are now modeled at the *core* level, so the gate is narrower than it was.

    **The blocker is narrower again, and this item has been misleading — corrected
    2026-09-06.** As written it reads as though the extension specs do not exist yet. **They
    do: all 26**, including `EXTENSION-IDENTITY.md` and `EXTENSION-ATTESTATION.md`, in
    `../entity-system-architecture/specs/extensions/`. The reason nobody here had noticed is
    that `AGENTS.md` named `entity-core-protocol/specs/` as *the* re-vendor source — true for
    the three core specs, and there are no `EXTENSION-*` files there at all, so following the
    rule finds nothing and the absence reads as authorship rather than location. `AGENTS.md`
    is corrected.

    So nothing is blocked on anyone writing anything: the specs are landed, and vendoring
    each spec from the repo that owns it — core from `entity-core-protocol`, extensions from
    `entity-system-architecture` — is the ordinary operation this repo already performs.
    Nothing has been vendored yet only because **`spec-data/` is being held at `v0.8.2`
    until keystone converges**; the extension snapshot rides along with that same
    re-vendoring pass. The mechanical work is `spec-data/<pin>/MANIFEST.md`
    §"Re-vendor discipline", unchanged.

    *(An earlier draft of this item called it "a decision about whether to pin from a second
    upstream". There is no such decision — extension specs live in the architecture repo,
    which is simply where they live. Struck rather than left, because a manufactured
    architectural question is a worse artifact than the stale sentence it replaced.)*

    **Structured 2026-09-06 — `TRACKS.toml` + `make trackcheck`, and the reason it had to
    come first is the finding.** Before any extension model exists, two of this repo's own
    gates were shaped so that the first one would have been *absorbed* rather than rejected:

    - **The coverage number is derived from a document-blind pattern.** `§(\d+\.\d+)` yields
      the same token for `EXTENSION-ATTESTATION §5.7` (attestation's index invariants) and
      core `§5.7` (delegation caveats) — and core **already has a `5.7` row**. The first
      attestation citation would have been credited to core's grid and `make coverage` would
      have reported OK. That is a phantom row arriving **through** the gate whose entire
      purpose is to prevent phantom rows: §4.7/§6.9 again, one spec body over. Citations are
      extracted per track now, and a cross-track reference is written sigil-first
      (`§CORE:6.2`) and excluded from every track's coverage set.
    - **And the file globs were non-recursive.** `coverage-check.py` and `spec-drift.py` both
      globbed `tla/*.tla`, so the obvious first reorganization — models into
      `tla/attestation/` — would have made them **invisible to both gates, which would then
      stay green while asserting nothing**. Both read the registry now; `trackcheck` walks
      recursively and cross-checks the walk against git, because `make matrix` reads the
      engine Makefiles rather than git and can therefore *run* a file no claim-gate can see.

    **Two things fell out of building it, and both are the usual shape.** The cross-track
    notation's first draft was `CORE §6.2` — prefix, space, sigil — which matched **23 lines
    of ordinary prose** across 12 files (`WHAT §6.9 SAYS`, `LIVENESS §4.1`, `THE §5.8`, every
    Spin `-D` macro name) and then *excluded* each match from that line's citation set: a
    tripwire against miscrediting citations that silently **dropped** them instead. The count
    held at 28 only because every affected section is cited on some other line too. And
    `spec-drift`'s per-engine exposure line had been reporting **"15/1169 model files"** — the
    denominator was the flat glob counting hundreds of gitignored TLC `_TTrace_` artifacts as
    models. It is 15/24. Neither was found by reading the code.

    `scoped` is a **gated state**: a scoped track must carry no models and no pin, so adding a
    model file fails the build until the track is promoted *with* a pin — the step where
    someone states which snapshot the results are about. Per-track subdirectories are the
    deliberate next step, and are now safe: a file that falls out of a gate's view is a build
    failure rather than a silent green.

    **STARTED 2026-09-07 — all three extension specs vendored, and the attestation track has
    its first module.** `spec-data/ext-attestation-v1.3`, `ext-quorum-v1.2`,
    `ext-identity-v3.10`, each a frozen snapshot with a generated MANIFEST, produced and
    verified by `tools/vendor-spec.py`. **This was never blocked on keystone and the belief
    that it was is worth recording as an error of ours:** all three specs declare
    `Depends: ENTITY-CORE-PROTOCOL.md (v7.40+)`, a FLOOR, and the pin we already hold carries
    v7.62–v7.76 clause tags. The item above said the extension snapshot "rides along with that
    same re-vendoring pass" — an inference nobody checked. Core's pin stays parked on keystone;
    the extension tracks pin independently, which is what per-track `pin_file` is for.

    **`tla/AttestIndex.tla` — attestation §5.7, index invariants I1–I5.** 7 runs (1 green,
    3 controls, 3 witnesses). What makes it more than a transcription: **two of the four
    mandatory indexes are conditional** — `supersedes` only when the field is non-null, `kind`
    only when the key is present (§3.2 makes `kind` a recommendation, not a field) — so *"the
    entity is in all four indexes"* is FALSE for an ordinary kind-less attestation. Entity `a3`
    exists to be that attestation, and `AttestIndexEligWitness` is asserted-to-be-violated
    precisely so the two readings are distinguishable on this model; without it the wrong one
    passes. The `Register` vacuity trap was avoided by construction and then **demonstrated**:
    with the index publishes collapsed into one assignment the state space drops 1485 → 216,
    the sequencing witness goes silent, and `IndexAllOrNothing` goes green as a tautology.

    **Honest scope: TLC only.** *(Accurate on 2026-09-07 and superseded on 2026-09-08, when
    all three attestation modules gained Apalache; the "no Spin, no prover" half still holds.
    Left as written — this is a dated entry.)* No Apalache, no Spin, no prover model — so the
    corroboration argument this repo rests on does **not** cover these rows, and `docs/COVERAGE-MATRIX.md`
    §3c says so rather than leaving it to be inferred. Three new ledger rows, all **OPEN**: O5
    (no prover model exists on this track at all, so attestation signature validity is
    discharged by nobody), O6 (below), O7 (the model encodes a *reading* of I2, and nothing in
    this repo could check it).

    **`tla/AttestLive.tla` — §4.3 liveness and the §5.2/§5.3 chain walks. The next target was
    O6, and modelling it found something bigger, in the direction the hypothesis was wrong.**
    8 runs (1 green, 2 controls, 3 witnesses, **2 findings**). Coverage on this track is now
    **7 of 25**.

    The hypothesis written above was: `§5.2` and `§5.3` both lack a depth bound, so both rest
    on unstated acyclicity. Half of that survived contact with a model.

    - **§5.2 does rest on it, exactly** — `BackWalkBoundedWhenAcyclic` green over every graph
      on three nodes including cyclic ones, `BackWalkBoundedAlways` violated. The assumption is
      now *isolated* rather than suspected, which is what closes O6: not "it terminates" but
      "here is precisely what its termination is, and nobody here owns the discharge."
    - **§5.3 does not, and the reason is the defect.** `SpecWalkNeverExhausts` is green: the
      `while True` cannot iterate twice, because stepping to a live successor proves that
      successor has no live successor of its own. But that same fact means the walk **cannot
      traverse a chain of three at all** — the link leading to the head is never itself "live"
      under §4.3's ratified transitive semantics, so `find_live_head` started at the oldest
      link returns **null** where the head is the third link. A missing bound was the guess;
      a wrong answer was the defect. **Reading found the smell and got the mechanism
      backwards.** Only running it separated the two — which is the argument for modelling a
      suspicion rather than writing it down.

    **And the corollary is worth more than the bug: §5.1's head-resolution step is an identity
    map.** `default_find_authorizing` filters candidates to live ones and then resolves each
    through `find_live_head` — but a live attestation has no live descendant, so every
    resolution returns its own input. `HeadResolutionIsIdentity` is **green, and the green is
    the finding**. That is also *why the conformance vectors cannot catch the bug*: TV-A4 gets
    the right answer because the liveness filter already did the chain resolution, and the
    broken component is invisible from outside the composite. **T4's lesson on a different
    composition** — "the composed thing is checked and the components are checked" does not
    mean the composition is verified.

    Routed to `entity-system-architecture`:
    `docs/outbox/ROUTING-2026-09-07-ATTESTATION-CHAIN-WALKS.md`. Three findings — the §5.3
    traversal defect, a §5.2 type error against §4.0's own accessor contract (a hash passed to
    the path-keyed getter), and `EXTENSION-QUORUM` §4's normative MUST resting on an `as_of`
    parameter §5.3 does not define. **The cohort was measured before any of it was written**:
    all three implementations diverge from §5.3's pseudocode in the same direction, Go's
    comment names the exact cause, and `entity-core-rust`'s `SPEC-AMBIGUITIES.md` **ATT-1**
    raised the neighbouring half against v1.0 and asked for a ruling. v1.1 adopted **one of
    ATT-1's two interim changes**, and F1 is the residue of the half that was not adopted — the
    amendment that fixed §4.3 is what made §5.3 worse. Rust and Go disagree on `as_of`, which
    is a live interop split.

    **A new gate-table kind: `TLC_FINDING`** (`make -C tla tlc-finding`, in `matrix`). Rows
    that MUST be violated on a model where **nothing is weakened**. It grades identically to
    `TLC_NEG` and means the opposite — `TLC_NEG`'s header says "a green here means the property
    has no teeth", which is false of these rows, where a green would mean the spec defect had
    been *fixed upstream* and the row should be retired rather than repaired. Two opposite
    meanings behind one exit code is the D13 shape; `TLC_NEG` already carried one such
    exception in a paragraph, and a second is a table. Teeth-tested both ways before use (a row
    that goes green; a row naming a nonexistent operator).

    **`tla/AttestRevoke.tla` — §4.3's OTHER recursion, found by going back to close a declared
    abstraction rather than by moving on.** 8 runs (1 green, 2 controls, 3 witnesses, 2
    findings). Coverage 7 of 25 -> **9 of 25**.

    `AttestLive` abstracted self-revocation to a per-node flag and said so in a D11
    inventory-boundary note. Closing that boundary is what surfaced this: **`is_self_revoked`
    is used in §4.3's normative pseudocode and defined nowhere in the document** — one
    occurrence in the whole file, and it is the use. `not_expired` likewise. And this is a
    class the document has already fixed twice: v1.0 Amendment 1's history entry records adding
    definitions for two helpers *"referenced from §4.3 … but never specified"*. Two were found;
    two more in the same function were not.

    **It is not editorial, because the readings disagree.** The main path spells self-revocation
    out recursively (`is_attestation_live(rev, …)`); the descendant path calls the undefined
    helper. Modelled both ways side by side: `SelfRevReadingsAgree` is violated by an *expired*
    revocation (recursively it does not revoke, structurally it does — an expired revocation
    that goes on revoking), and `LiveReadingsAgree` shows it changes `is_attestation_live`'s
    answer, which is the predicate every consumer's authorization decision runs through. The
    counterexample is the documented predecessor-revival semantics being switched on and off by
    an undefined term: node 3 supersedes node 1, node 4 revokes node 3, node 4 is expired —
    recursively node 1 is dead, structurally node 1 is alive.

    **The cohort was measured and it is more interesting than "they diverge".** Python and Rust
    both pick the recursive reading; Go computes the descendant check a third way (any *fully
    live* descendant, walking past dead links, with the comment *"the rescuing-grandchild case
    the spec's literal pseudocode mishandles"*). That looked like a real interop divergence.
    **It is not, and `DescReadingsCoincide` is the green that says so** — the two predicates
    coincide on every acyclic graph. Run rather than argued, because §D.1 is the record of this
    repo reasoning its way to a cohort claim and being wrong.

    **Second finding, recorded as a reading rather than a measurement.**
    `has_live_transitive_descendant` carries a `visited` set and says it is cycle-safe; the
    revocation recursion four lines above it has **neither a visited set nor a depth bound**.
    The one place §4.3 defends against cycles defends one of its two recursions. All three
    implementations built a guard or a rationale for it — Python threads an `in_progress` set
    through the whole mutual recursion, Rust's comment says the recursion is *"fine because
    revocations don't normally form chains"*. `AttestRevoke` cannot check this: its `Init`
    restricts both relations to be acyclic by construction and every recursion in it terminates
    because of that restriction rather than because of the algorithm. The module header says so.
    Ledger O10.

    **The transferable piece: a declared abstraction is a to-do list, not an absolution.** O9
    exists because someone went back and read a D11 boundary note as work rather than as
    disclosure. That is the first time in this repo that reading one back has paid, and it is
    cheaper than finding a new section to model.

    **And modelling this section found a defect in `make coverage` — D15's mechanism in a
    fourth shape, the letter suffix.** `AttestLive`'s first draft cited `§5.6a`
    (`find_attestations_with_supersedes`). `coverage-check.py`'s citation pattern was
    `§(\d+\.\d+)`, so it produced the token `5.6` — and in this spec `§5.6`
    (`find_revocations_for`) and `§5.6a` are **sibling `###` sections**, not a section and its
    subsection. The citation would have been credited to a section the model says nothing
    about. Same miscredit as `§4.7`'s range endpoint, arriving through a different door.

    Asking the same question of the **denominator** was worse: `SPEC_HEADING` excluded lettered
    headings outright, so **six normative core sections had been missing from it all along**
    (`1.2a`, `1.5a`, `4.5a`, `5.2a`, `6.9a`, `9.5a`) plus two in attestation. `28 of 85` was a
    fraction over a section set that dropped sections for no stated reason, and the by-area
    figures published beside it (`§4 70% · §5 90% · §6 62%`) were computed the same way. It is
    **29 of 91** — `§4 64% · §5 91% · §6 57%` — and `§5.2a` is now its own Matrix A row rather
    than being folded into `§5.2`, which is a different section 320 lines away.

    **`tools/spec-drift.py` had it right the whole time** (`[a-z]?` in both its heading and
    citation patterns). *That* is why it reports **30** cited sections where `coverage` reported
    **28** — a two-tool disagreement over one artifact, both numbers published in the same
    documents, and nobody had reconciled them. Two gates, two definitions of "a section",
    neither aware of the other. The convention is spec-drift's now, in both.

    **Third piece: `make coverage` checked one prose site and there were four.** It verified the
    `Coverage: N of M` line *inside the grid it derives from* — and `README.md`'s headline,
    `docs/STATUS.md`'s pointer and `COVERAGE-MATRIX` §5's complement ("N of M sections are not
    cited by any model") all stated the old pair and were found **by grep**. `runcount`'s
    declared-prose-site discipline now applies to the coverage pair too, teeth-tested both ways
    (a stale number; a site that stops making the claim).

    **Scoped 2026-09-06: `docs/archive/status/SCOPING-2026-09-06-IDENTITY-ATTESTATION.md`.** Identity
    + attestation + quorum is the next phase, and it is a better target than core was: a
    signed graph with **mutable membership, cached trust, and a temporal query**. Four shapes
    map onto machinery this repo already has — K-of-N onto `MultisigKN`, chain-walk
    termination onto `DeepChain`/`Bounds`, the attestation index invariant **I2** onto
    `Register`'s sequenced writes (*"partial-index states are NOT permitted"* is
    `RegisterAllOrNothing` with four indexes instead of five facets), and
    `current_signer_set(as_of)` onto `Revoke`'s verdict determinism over a declared temporal
    input — **the exact shape where §5.10's `δ` turned out to be missing from the model.**

    Two explicitly stated closure assumptions are already visible in the spec text and are
    the sharpest targets: quorum's **cached trust** (a validated `quorum-update` is trusted on
    every subsequent read, with no end-to-end re-validation and none required at cold start —
    so the whole live signer set rests on *every* write path running arrival-time validation),
    and the **"previous quorum" pinning rule**, which names its own wrong answer and is
    therefore a negative control already written for us. Start at `EXTENSION-ATTESTATION`'s
    substrate, not at identity's 1,617 lines. **"Recovery cluster" is the pre-v3.3 name for an
    identity quorum** (`SYSTEM-IDENTITY-COMPOSITION.md` §7).
    **QUORUM TRACK — promoted and modeled 2026-09-07, three modules, 28 runs, SEVEN findings.**
    `spec-data/MODELING-PIN-QUORUM` -> `ext-quorum-v1.2` (byte-identical to live when checked).
    The `scoped` gate worked exactly as designed: the three model files could not be declared
    in `TRACKS.toml` until the pin file existed, so promotion happened in the intended order
    rather than being worked around. Routed:
    `docs/outbox/ROUTING-2026-09-07-QUORUM.md`; indexed with the attestation note in
    `docs/status/FINDINGS-INDEX.md`, which is the per-track index the previous checkpoint
    deferred until there was more than one note to index.

    **The two questions `TRACKS.toml` wrote down before any model existed were both answered,
    and one of them was answered wrong by the note.** That is the interesting half.

    - *"The whole live signer set rests on every write path running arrival-time validation,
      and nothing states that every path does."* — right about the assumption, **wrong that it
      is unstated.** §4.2's cold-start posture asserts it outright ("tree-bound only on
      validation success"), and two sentences in the same document falsify it: §4.2.1
      non-trigger 1 ("may sit in the tree at a structurally-valid path without being
      authoritative") and §8's permitted raw `tree:put`. `tla/QuorumTrust.tla` exhibits it in
      **two steps with §8 switched off** — a K-of-N failure is tree-bound, the next read walks
      the index and caches it as authoritative. Ledger O11.
      **And the green is the more useful result:** given the closure, §4.2.1's trigger and
      non-trigger set is *exactly sufficient* across every interleaving. The invalidation rules
      are not the problem; the closure they silently require is.
    - *"Model `not_before` and the clock explicitly from the start."* — the right call, and it
      paid immediately. With the clock in, `EXTENSION-ATTESTATION §4.3`'s undefined
      `not_expired` separates into two readings that disagree about whether a **scheduled**
      membership change destroys the current signer set. Ledger O12.

    **The finding worth reading first is Q1**, and it needs no attacker, no expiry and no
    malformed input: on a plain chain of three `quorum-update`s, §4.2 returns the roster the
    quorum was **created** with. §5.3's walk returns null from the oldest element (the routed
    F1), and §4.2's fall-through is silent — `signers` still holds `quorum.data.signers`.
    TLC's counterexample is `sup = <<0,1,2>>` with no `not_before` and no `expires_at`.

    **The cohort was measured before any impact claim, and it is unanimous three times.** None
    of `entity-core-{go,rust,py}` implements §4.2's `find_live_head(updates[0], ...)` — all
    three probe more than one candidate. All three read `not_expired` as full temporal
    validity. All three reject `threshold = 0` at `:create`, which only §6.2 requires — and
    Go's comment attributes that rule to "the §3.1 invariants", where §3.1 states no such
    invariant. Three authors deriving the same unwritten rule is the argument for writing it
    down. The one exception is Q5, where the cohort follows the text faithfully and the text is
    wrong.

    **O15, and it is the row that could not be seen from one track.** `AttestRevoke` models
    revocation with the clock collapsed to a flag; `QuorumSignerSet` models the clock with
    revocation omitted. Both disclosures are honest and neither model is wrong. But
    `DescReadingsCoincide` — AttestRevoke's cohort green — is scoped to a model in which
    `not_before` does not exist, and O12 shows the two descendant readings separate precisely
    when it does. **The green is true and its scope is narrower than it reads.** No model covers
    both dimensions; that composition is now the cheapest open item on either extension track.
    O9's lesson arriving from a direction nobody was watching.

    **Two gates were found asserting less than they claimed, both by widening, not by breaking.**
    (a) `runcount`'s per-track split captured exactly two groups, core and attestation.
    Promoting a third track did **not** fail it — the sentence still matched, both numbers were
    still right, and it went green while asserting nothing whatever about 28 quorum runs. It now
    derives the tuple from the modeled set and **errors on a modeled track it does not read**;
    teeth-tested both ways. (b) `coverage`'s prose-site table listed three sites and there was a
    fourth: §Next item 1 above said "they reach **28 of the 85** numbered sections", the
    pre-letter-suffix pair, stale since 2026-09-07. It survived the grep that fixed the other
    three **because it states the pair in different words** — "they reach", not "Coverage:".
    That is the shape worth keeping: a stale number hides best in a sentence that says it
    differently from the canonical one, since every search for the staleness searches for the
    canonical phrasing.

    **Still TLC only, and this now spans two tracks.** *(Accurate on 2026-09-07; on 2026-09-08
    `QuorumKofN` gained Apalache and the other two modules did not. The prover half is unchanged
    and is the half that matters for the next sentence.)* No Apalache, no Spin, no prover. §4.1 is
    a K-of-N *signature* validator — §2 calls it "the only mechanism that distinguishes quorum
    from a regular peer node" — and its unforgeability is discharged by nothing here (O5, O14).
    Read both extension tracks as defect reports, not as assurance.

    **IDENTITY TRACK — promoted and modeled 2026-09-07, three modules, 33 runs, NINE findings,
    and the LAST scoped track.** `spec-data/MODELING-PIN-IDENTITY` -> `ext-identity-v3.10`
    (byte-identical to live when checked). The `scoped` gate forced the pin before the model
    files could be declared, for the second time in one day — and with this promotion **no
    scoped track remains**, so that half of the gate now has no subject in the live registry.
    Routed: `docs/outbox/ROUTING-2026-09-07-IDENTITY.md`; indexed in
    `docs/status/FINDINGS-INDEX.md`, now 22 findings across three notes, 20 machine-checked.

    **The finding worth reading first is I2, and its shape is a green.** §9.4's fail-closed rule
    for compromise recovery is a NEGATIVE REACHABILITY claim, and `TRACKS.toml` plus
    `docs/archive/status/SCOPING-2026-09-06-IDENTITY-ATTESTATION.md` §3.3 both said so before a line was
    modeled: *"a peer that does nothing satisfies it ... write the witness before the
    prohibition."* Followed literally. `RecoveryFailClosed` — the prohibition — is **GREEN**.
    `RecoveryAttainable` — the witness, stated as a positive claim so a machine can check it —
    is **VIOLATED on the same constants**:

    > a compromise-recovery signed K-of-N by the identity's real quorum, delivered to a contact
    > that has already received that identity's genuine `quorum-publish`, is REJECTED.

    The cause is §6.3: phase 1 is unconditional `identity_verify_cert`, whose §3.6 step 1 admits
    four kinds, and the phase-2 dispatch table's seventh row names `quorum-publish`. So the row
    that fills §9.4's trust anchor is unreachable and the arrival is unbound on the way past.
    §9.6 names compromise-recovery as the only remedy for a stolen controller key. **A
    conformance vector that checks only the fail-closed rejection passes on a peer that can
    never recover.** The pre-model note was right and *under-specific*: the risk it named was a
    MODEL with no paths; what turned up is a SPEC with no paths.

    **The same mechanism deletes two other kinds on arrival**, neither of them a row of that
    table, so both had to be looked for: a `revocation` (§4.6 gives identity authority rules over
    it, §5.1 stores it at synced paths, §3.6 step 3 reads it back out of the tree) and a
    `quorum-update` (§5.1's path, §3.3's "identity does not define this kind"). The second
    composes with Q1: the roster cannot change because the updates do not survive to be walked.

    **THE COHORT DOES NOT AGREE WITH ITSELF, AND THAT INVERTS THE ARGUMENT THE PREVIOUS TWO
    TRACKS RESTED ON.** All three implementations added a kind branch before §6.3 phase 1 that
    the spec does not have — the unanimity is the finding — and **no two did the same thing.**
    Go no-ops every non-identity kind and caches nothing; Rust caches `quorum-publish` without
    validating it; Python validates and caches both quorum kinds; only Go admits `revocation`,
    and it needed two spec-absent additions to do so. §9.4 keys its fail-closed rule on exactly
    that cache, so **a Go contact rejects a recovery a Rust contact accepts**. "Three authors
    deriving the same unwritten rule" was the quorum track's argument for writing it down; here
    they derived three different rules and the peers do not interoperate.

    **One cross-spec finding exists only in a PAIR of documents.** `EXTENSION-ATTESTATION`'s
    TV-A8 constructs an invalid-signature attestation written by raw `tree:put` and justifies
    returning it: *"consumers layer signature validation per topology — identity's
    `identity_verify_cert` rejects A at topology-dispatch step."* §3.6 rejects every
    `kind="revocation"` at step 1, before topology dispatch, and `identity_topology_for` has no
    revocation arm. **The rejection point TV-A8 delegates to does not exist for the kind TV-A8
    is about.** Neither document is wrong read alone. On the pinned text an unsigned revocation
    naming the quorum marks any cert rooted there `authority_revoked` — denial of authority, no
    signature required.

    **§9.2's MUST and §4.2's valid-modes table cannot both be satisfied.** §4.2 gives `agent`
    "any of the four" modes; §4.2a and §5.1 put mode=public at `public/cert/`; §2.3 makes the
    signer the controller in the three-key default; §9.2 requires rejecting anything under
    `public/` carrying a live controller's signature. The four-key shape is unaffected, which
    is the tell. **No implementation enforces §9.2 at all** — that absence is the census datum.

    **O16 is a NEW SHAPE of ledger row and the transferable piece.** Identity consumes
    `§QUORUM:4.2 current_signer_set`, which this repo has already measured and refuted (Q1).
    Transcribing it would have re-derived Q1-Q7 wearing identity section numbers and routed them
    twice; assuming it silently would have made the choice invisible afterwards, which the prior
    checkpoint predicted. Neither: `SignerSetIsSound` is a model **constant**, TRUE in the green
    sweep and FALSE in a negative control whose only job is to exhibit what every identity K-of-N
    verdict rests on. **When a track consumes another track's known-defective output, make the
    assumption a constant, control it, and open the row.**

    **Still TLC only, and this now spans three tracks.** *(Accurate on 2026-09-07; on
    2026-09-08 `IdentityCertChain` gained Apalache and the other two modules did not — including
    `IdentityRecovery`, which carries this track's headline finding. The Dolev-Yao sentence
    below is unaffected: a second model checker does not touch it.)* O5, O14 and O19 are one
    undischarged Dolev-Yao gap counted once per track — deliberately not merged, so its growth is visible.
    Read all three extension tracks as defect reports, not as assurance.

    **CONSOLIDATION PASS 2026-09-08 — and it found three defects in the VALIDATION machinery
    rather than in any spec's design.** Writing a consolidated register of what
    `entity-core-{go,rust,py}` actually do (`docs/status/CONFORMANCE-DIVERGENCE-REGISTER.md`,
    D1–D15, classified C1–C5) surfaced a category that had been evidence-only:
    **an implementation divergence is a measurement of where the specification failed to
    converge three independent authors**, and every one of ours was buried inside a spec
    finding's Impact section rather than tracked in its own right. Three things fell out, routed
    together in `docs/outbox/ROUTING-2026-09-08-VALIDATION-SURFACE.md`:

    > **V1 WAS WRONG AND WAS REWRITTEN THE SAME DAY, before anything was filed.** It said the
    > matrix "has never existed." **It exists** — pre-split archive, 377 lines, **136 TV IDs**,
    > including the three vector IDs V1 called "defined nowhere" — and architecture had already
    > found and ruled on the problem on **2026-08-11**. Every search command was correct; the
    > **input set was one repository**. `docs/DISCIPLINE-CHARTER.md` **D15 ninth shape** carries the process
    > lesson and the checklist. The corrected finding is *stranded, not absent*, and is stronger.

    - **V1. A 136-vector cross-impl matrix is stranded in the pre-split archive.** Cited **20
      times across 13 documents** in `entity-system-architecture`, seven of them normative specs
      — including inside `EXTENSION-ATTESTATION` §9's **conformance clause**, which requires
      passing vectors "per" it — and the path resolves in **neither** the active corpus nor any
      implementation's checkout. This is architecture's own **`cited-but-absent`** class, third
      confirmed instance after `published-root` and `§3.3a`; their **Q4 corpus-scoped linter**,
      which is scoped to fail exactly on legacy-tree hits, is filed and **unbuilt**.
    - **V1a. `PROPOSAL-IDENTITY-V3.2-MIGRATION-FIXES.md` is archive-only and cited by no active
      document** — yet `entity-core-rust` names it as the ratification authority for its
      conformance posture, and it is the **common origin of F1, F4/Q4 and F3**. SI-2 rewrote
      §4.3 transitively and left §5.3 filtering on the new predicate (**F1**), introduced
      `not_expired` and `is_self_revoked` without defining either (**F4/Q4**), and SI-16 made
      `as_of` a normative MUST on a parameter §5.3 does not define (**F3**). **A stranded
      derivation keeps producing defects in the corpus that survived it.**
    - **V2. `EXTENSION-IDENTITY` carries ZERO inline test vectors**, against 16 in attestation
      and 15 in quorum. Its ~24 vectors **were written and did not cross the split** — and two
      land on our register by name: **`TV-IF19` is §9.2's controller-confinement vector**, which
      **D7 measures as implemented by nobody**, and **`TV-IF13` is quorum-publish caching**,
      which is **exactly where D9 splits the cohort three ways**. The correlation now has a
      mechanism; still not a controlled experiment.
    - **V3. `ATTEST` TV-A4 passes while `find_live_head` is broken.** §5.1's head-resolution
      step is an identity map, so the vector exercises the composite and the composite is right
      because the liveness filter already did the work. D13's own question asked of someone
      else's grader — *what else satisfies it?* — answers: **a broken component whose defect
      is cancelled by its caller.** A vector over a composite asserts nothing about a helper the
      spec defines as a named normative algorithm — and the **helper-level rows exist**
      (`TV-F5`, `TV-F6` call `find_live_head` directly), stranded with the rest.
      *(Corrected: the first draft said TV-A4 "shaped three divergent walk implementations" and
      stopped. `TV-A4a`–`TV-A4d` exist and pass in all three peers, Go over the wire in
      `cmd/internal/validate/behavioral_v33.go`. The cohort did the work.)*

    **Nothing has been filed upstream.** `docs/status/FINDINGS-INDEX.md` is now the single index
    over all four categories — spec defects, validation-surface defects, implementation
    divergences, and our own open work — and it is what a handoff should start from.

13. **~~Vacuity, the last of it.~~ DONE 2026-09-06 — no thin positive remains.**
    `Register`'s correct-model atomicity was near-tautological because the five §6.2 writes
    landed in **one assignment**: `tree[h] \in {{}, FACETS}` restated the assignment and could
    not fail, so every tooth was on the control side.

    The four non-committing facets now land **one per transition, in any order**, with the
    fifth write and the §6.6 index publish as a single atomic **commit point**; the teardown
    mirrors it, because the stale-*positive* hazard runs the other way. `RegisterAllOrNothing`
    and `IndexMatchesTree` now hold by a **discipline** rather than by the absence of any other
    state, and Apalache proves `RegisterAllOrNothing` **inductive** — not worth doing while it
    was a tautology — with its own negative control, since an inductive invariant with no
    control is the same trap one level up.

    **The evidence is a run, not a rewrite.** `RegisterSeqWitness` asserts the **pre-0.8.3**
    invariant and requires it to be **violated**: the old positive is now false (the tree
    reaches `{"manifest"}`) while the properties that matter still hold. That is the sharpest
    form the claim could take, and it is what rules out the failure mode that would otherwise
    replace the old one — **a "sequenced" model whose sequence is never reached is the same
    vacuity in new source code.** Adding write-loop labels does not prove the loop is entered.

    Two consequences, stated rather than absorbed:
    - `NoPartialResidue` is now scoped to **settled** handlers. A partial tree in flight is the
      model working; a partial tree at rest is the defect, and that is what §6.2 forbids.
    - `RegisterAtomicBug` now fails on `RegisterAllOrNothing` — **in TLC and in Spin, agreeing**
      — which is the defect its own header names. The old verdict was an incidental side effect
      of the collapsed-write shape, so this is a control that went from failing for a
      neighbouring reason to failing for its stated one.
14. **~~"`make specdrift` reports no drift" was published in eight canonical documents while
    all three pinned files differed from live.~~ CLOSED 2026-09-06 — `make driftclaim`. The
    finding is the mechanism, not the stale sentence.**

    The live spec had reached **0.8.2.11** with the pin at **0.8.2** and **9 of 30 cited
    sections moved**. Two sites stated it in the strongest available form — *"the pin matches
    the live spec **byte-for-byte across all three normative files**"* (`README.md`,
    `docs/STATUS.md`). Every one of the eight was true when written.

    **Three failures compounded, and the third is the one worth keeping:**
    - `make specdrift` is wired **`|| true`** — running it cannot fail, by design, because
      drift is information rather than a build break. That design is still right.
    - `make specdrift-gate`, which *does* fail on drift, is invoked by **no target** — not
      `check`, not `matrix`, nothing. It has existed unreferenced since 2026-08-28.
    - The prose was tied to **no derivation at all**. That is precisely the hole `make
      runcount` closes for the matrix total and `make coverage` closes for the section set,
      one artifact over — the third instance of D15's residue, found the same way.

    **Why this one is not like the other two, which is the transferable part.** Every previous
    stale-claim finding here went stale because *we* edited our own tree and missed a site: the
    run total across two commits, the ledger counts across seven. This claim went stale
    **when a sibling repo committed** — our tree untouched, every existing gate green, no diff
    for a change-triggered gate to fire on. **A gate that runs only on our own diffs cannot
    reach a claim whose input is outside the repo, in principle and not by oversight.** So
    `driftclaim` is deliberately *not* in `check` or `matrix` (it also needs the sibling, the
    `leanseam` constraint) and its own output says it must run at a release boundary and on a
    schedule. Making it a pre-commit gate would have been the intuitive fix and the wrong one.

    D13 asked of it: it asserts every declared site states the derived status, **and that every
    site still states one at all** — silence fails, because deleting the sentence is otherwise
    the cheapest way to green. Teeth-tested four ways by breaking it, including the direction
    that does not feel like a failure (**a document claiming drift that does not exist**, the
    `leanproof` both-directions lesson). Its first draft matched raw text and failed six of
    nine sites on **markdown line-wrapping alone** — a gate whose green depends on where an
    author's editor broke a line asserts the line breaks, not the claim; it matches a
    normalized copy now.

    What it does **not** assert, stated in the tool: that the prose *around* the anchor
    describes the drift correctly, and that no undeclared site says otherwise. Same
    acknowledged hole as `runcount`'s.

15. **Six canonical documents cite `docs/status/` paths, which are never published.**
    *Measured 2026-09-08, not fixed — the fix is a publishing-policy call rather than an edit.*
    [ADR-0031] is explicit that a published file is addressed to a reader outside this ecosystem
    and that **internal paths do not belong in a file you declare canonical**. `docs/status/` is
    never published. Yet **28 citations across 6 of the 25 declared canonical docs** point there:
    *(The measurement is as of 2026-09-08 and is left at what it measured. There are 26 declared
    docs now — `docs/CORROBORATION.md`, added 2026-09-09, which was written to resolution (a):
    it describes its internal references rather than linking them, and adds nothing to the 28.)*

    | Doc | Citations | Distinct targets |
    |---|---|---|
    | `docs/STATUS.md` | 11 | 8 |
    | `AGENTS.md` | 10 | 7 |
    | `TRACKS.toml` | 4 | 4 |
    | `README.md` | 1 | 1 |
    | `docs/PROPERTIES.md` | 1 | 1 |
    | `docs/LEAN-SEAM.md` | 1 | 1 |

    A public reader following any of them gets nothing. **Pre-existing and long-standing** — this
    is not damage from the extension work, though that work added to it.

    **Why it is tracked rather than fixed.** There is a real tension the repo has not resolved.
    `docs/STATUS.md` is simultaneously the rolling canonical log *and* this repo's working
    notebook, and its citations to routing notes are what make it usable internally. Stripping
    them makes the internal artifact worse to serve an external reader who may be better served
    by a sentence than by a link. Three defensible resolutions and none of them is obviously
    right: (a) replace each path with a description ("the routed attestation findings"), (b)
    undeclare `docs/STATUS.md` from `CANONICAL-DOCS.toml` and publish a thinner overview, (c)
    decide the citations are acceptable because a name is informative even when the file is not
    reachable, and write that decision down.

    **No gate covers this.** `spec-tool pins` is scoped to commit-SHA citations and does not look
    at paths. If (a) or (b) is chosen, a gate is a ten-line addition to `tools/` and should land
    with it — otherwise it regrows, which is the D14 shape.

16. **Corroborate the remaining single-engine subjects. `identityrecovery` is DONE (2026-09-09)
    and paid twice; `quorumtrust` and `identityprocess` are what is left.**
    *Opened 2026-09-09 with D16 and `make enginecount`, which is what makes this item a
    measured gap rather than a vague one.* `docs/CORROBORATION.md` names every subject that
    rests on fewer than two engines — **four now, five when this item was opened** — and the
    ranking was never by difficulty.

    - **~~`IdentityRecovery` — first, and not because it is easiest.~~ DONE 2026-09-09,
      `tla/IdentityRecoveryApalache.tla`, 46 runs.** It carried **I2**, the only finding here
      graded S1 and the only one live in shipped code, as a **negative-reachability** result on
      one engine — the weakest shape this repo publishes. §9.4's prohibition is now proved
      *inductive* and therefore covers unbounded replay, where `MaxDeliveries == 2` covered two;
      every claim of the TLC module reproduces.

      **And the lift found two findings on a subject nine findings had already been routed
      from.** The restrictions that mattered were **not in `Init`** — the enumeration that
      checked `Init` across all nine extension models had recorded this module as "not in the
      class", correctly and uselessly. They were a cache variable with no key, an action the
      model did not have, and a bounded counter. §5.1 writes the §9.4 anchor under the
      `quorum-publish`'s `published_handle`; §9.4 reads it under the recovery's `old_handle`.
      **N1** — a routine privacy rotation moves the second, produces no publish, and no section
      requires a re-key or a re-publish, so the preventive rotation the spec recommends removes
      the identity's only compromise-recovery path, identically on all three implementations.
      **N2** — §6.3's `update_handle_cache_to` is named in a normative dispatch table and
      defined in no section; its two readings each satisfy one of two properties the spec
      states, the cohort splits three ways across exactly that gap, and the reading that
      satisfies both is a green row rather than a suggestion. That is what promoted D15's tenth
      shape from a candidate to **D18**. Routed:
      `docs/outbox/ROUTING-2026-09-09-IDENTITY-HANDLE-CACHE-KEY.md`.
    - **`QuorumTrust`** — §4.2/§4.2.1's arrival-time trust model, carrying Q5–Q7. Also a real
      transition system with a cache; also the inductive shape.
    - **`IdentityProcess`** — §6.3's kind-dispatch table, a pure function. Should port close to
      mechanically and is the cheapest of the two — **and D18 says where to point it**:
      `docs/LEAN-SEAM.md` **O22**, three variables and no history, so the model represents
      exactly ONE arrival while §6.3 phase 2 dispatches handlers that write state. That is the
      domain in which N1 and N2 are invisible, still unlifted, on the module that carries I1.
    - **`core-refinement` and `revokemech`** stay where they are, with the reasons written in
      the ledger: porting a *classifier* would corroborate the classification rather than the
      protocol, and `RevokeMech.spthy` is genuinely non-terminating.

    **Point each port at the first model's `Init`, not at its invariants.** That is the one
    instruction the three payouts so far share (F5/O10 on attestation, O20/Q8 on quorum,
    N1/N2/O21 on identity), and each time the model's own domain restriction turned out to
    misstate the assumption it stood for — once too strong, once too weak, once false.
    **Read `Init` and then keep going**: on identity the restriction was in a variable's shape
    and in an action that did not exist, which is why the rule is now D18 rather than a note
    about `Init`. `docs/LEAN-SEAM.md` **O13** is the nearest unbooked candidate: `QuorumSignerSet`'s `WellFormedChain` guard, an invariant antecedent rather than
    an `Init` conjunct, and the same mechanism one shape over.

    **What none of this buys, and the reason it is item 16 and not item 1:** a second model
    checker answers the same question a second way. `§QUORUM:4.1` has two engines and neither can
    express unforgeability. **Item 12 — a prover on any extension track — is still the only work
    that changes what an extension track can CLAIM.**
