# spec-data v0.8.4.13 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.4.13**
**Snapshot type:** verbatim copy of the authoritative normative spec file(s) — **byte-for-byte, no paraphrase.**
**Purpose:** the modeling ground truth for the `core` proof track (`TRACKS.toml`). Models are
written against a *pinned* snapshot so a model and its result are reproducible per spec-version.
When the spec moves, vendor a new snapshot beside this one and re-check.

> **Vendored is not pinned.** This snapshot exists; whether the `core` models transcribe it is
> a separate fact, named by that track's `pin_file` in `TRACKS.toml`. Vendoring alone changes no
> result — the pin moves only as the LAST step of validating models against this text.
>
> **This snapshot is FROZEN.** Never edit a file in it. `make specfreeze`
> (`tools/vendor-spec.py verify`) re-hashes every snapshot against the digests below on every
> `make check` and `make matrix`; a pin whose bytes can change is not a pin.

## Files

| File | Spec version | Bytes | SHA-256 |
|---|---|---|---|
| `ENTITY-CORE-PROTOCOL.md` | 0.8.4.13 | 670 509 | `edb318f8232941539b678e6c46014c4fbb0a16750b40d3b6c1b2b82e4eb17fcc` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 68 784 | `16107fd79dd7c21f47f81e729f38cd18a9add171d2ebe83a9001983f99c05f0b` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.15 | 98 962 | `e91e96a0cc8f3f0355f935c86b7ab7424c158abb053f21308e4da8467a476acc` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.3 | 9 256 | `19fb5db2fa7f2343c8dc5c017eacdc2d69f077325c1e9d2f3f59a65d1e07a647` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.7 | 8 612 | `c60f2588e514ffe2c47286019067d5abd2fa99ad0d4879f7bae41585346d7224` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.3 | 8 148 | `3b2cf07b5215aa664338ce8249a1b71d6f2197e263244a863e4c6075286c1e7f` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.4.13/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-09, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | nothing — prior snapshots stay in place as point-in-time pins |

**Cited by content, not by commit.** Published history is re-authored at the release boundary,
so a source commit SHA recorded here would resolve to nothing for a reader. The SHA-256 digests
above are the durable identifier and are verifiable by anyone holding either tree.

## Re-vendor discipline

1. Copy the file(s) byte-for-byte into a NEW `spec-data/<snapshot>/`, verifying each copy's
   SHA-256 against the source before accepting it. `tools/vendor-spec.py vendor` does this and
   refuses to write into an existing snapshot.
2. Record SHA-256, byte size and provenance here. Cite by content digest, not by commit SHA.
3. Record what changed and whether any *modeled* section moved, naming the models to re-check.
4. Keep prior snapshots in place as point-in-time pins. **Never edit a snapshot after it is
   written.**
5. The track's `pin_file` moves **last** — only once the models have been re-validated against
   the new text. Vendoring alone changes no result.

## What moved from 0.8.4

Four folds over 0.8.4.1–0.8.4.9's cleanup lanes (which collapsed restatements into their homes and
removed every inline version stamp; no modeled mechanism moved there). This snapshot **supersedes
`v0.8.4/`**, which is removed in the commit that moves the pin to this one.

| Fold | What moved | Modeled here? |
|---|---|---|
| 0.8.4.10 — core `-F`, `-G`, `-H` | §4.2 *"A mint revokes nothing `[MUST]`"* (the replace-revoke rule is gone); §6.2 *Withdrawal*: the naming reaches every unrevoked root through its record or a stored chain, reports itself incomplete where it cannot judge an entry, and a withdrawal is complete only after a naming that reports itself complete; §5.1 *"A peer does not drop a marker while anything it ends is held `[MUST]`"*; §6.8 item 5 no longer re-reads the root's issuance record; §6.3 `check_path_permission` matches `peers` against the local peer in the same grant; §5.2 *a handler applies the terms of the grant entry that authorized the access*; §5.5 *every entity a chain collects is exactly a `system/capability/token`* | **yes:** `Withdrawal`, `PathPeers`, `TypedLink` (modeled from the drafts before the fold; the folded words match their green readings); `RevokeChain` (item 5); `TokenReplace` **archived** |
| 0.8.4.11 — B-467 | §5.5 *Validity*: four tests in one order at every link, the root included; §5.2: the chain step's link tests run link by link from the leaf, first failing test decides; R4 masking; R2 `0xFE` varint; E3 the live tree is type-blind (§6.10's deletion-marker carve-out removed; §9.5); E2 one definition per type; `-38-D` `validate`'s request and result | **codes and order: no model asserts them** (every chain and validity model decides accept / deny); `Emit` (its marker control re-grounded on section 9.5) |
| 0.8.4.12 — core `-I` | §6.8 `open_connection_only`; §6.12 `no_open_connection` | no model of a marked dispatch; `Reentry`'s §6.11(c) reading agrees with *"the mark adds no resend"* |
| 0.8.4.13 — core `-J`, `-K` | §6.1 a handler runs the expression `register` recorded; §5.7 an unknown caveat key denies every link **delegated from** its carrier, and *"The carrier itself is not denied for its own caveats"*; §5.2 the chain step's four passes; §5.6 a bignum never reaches a token (refused at the receive boundary) | **yes:** `CaveatDeny` (the carrier clause, new `leaf` input, TLC); `Caveats`, `NoEscalation` (prose only: every verdict is on a delegated link); `Malformed` (verdict unchanged) |
| channels | ECS 1.3 adds a known-answer vector set; PLAIN 1.7 rewords its injected-`connect` row after *"a mint revokes nothing"* | through `PreAuthBytes`' abstract unit; nothing moves |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` 4.15 | each type has one definition; copies become references | not modeled |
