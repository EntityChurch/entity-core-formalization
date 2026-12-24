# spec-data v0.8.4.17 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.4.17**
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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.4.17 | 677 097 | `5aa55a4b040abbdd86358f27e6b573b145e028ff23009ff764b8dab350f299e3` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 68 784 | `16107fd79dd7c21f47f81e729f38cd18a9add171d2ebe83a9001983f99c05f0b` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.15 | 98 962 | `e91e96a0cc8f3f0355f935c86b7ab7424c158abb053f21308e4da8467a476acc` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.3 | 9 256 | `19fb5db2fa7f2343c8dc5c017eacdc2d69f077325c1e9d2f3f59a65d1e07a647` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.7 | 8 612 | `c60f2588e514ffe2c47286019067d5abd2fa99ad0d4879f7bae41585346d7224` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.3 | 8 148 | `3b2cf07b5215aa664338ce8249a1b71d6f2197e263244a863e4c6075286c1e7f` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.4.17/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-20, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | `v0.8.4.13/`, removed in the change that moves the core pin to this snapshot |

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

## What moved from 0.8.4.13

Four folds. This snapshot **supersedes `v0.8.4.13/`**, which is removed in the change that moves
the pin to this one. The three channel specs, CBOR 1.18 and the native type system 4.15 are
byte-identical to 0.8.4.13's.

| Fold | What moved | Modeled here? |
|---|---|---|
| 0.8.4.14 — core `-L` | §5.2 member types: a `params` whose `content_hash` is under a format the peer does not run is `400 unsupported_content_hash_format`, once every member is well-typed (also §1.8, §3.4, §4.7 step 1a, §5.2a); §4.11 and §4.7 step 1: the boundary's hash-format cause reads the root's and every `included` value's `content_hash` and every `included` key; §1.5, §5.2, §5.5: an `author` or single-sig `granter` whose `key_type` the peer does not verify is `400 unsupported_key_type`, and a multi-sig signer of such a type is not counted | **read, nothing moves:** `ConnCodes` (every model of the boundary already judges the union of the frame's hashes; a `params` hash is not a boundary cause), `RefusalOrder` (step 1a's new arm is a second code inside step 1a, and no property reads step 1a's code), `RequestReach`, `Binding`, the chain and multi-sig theories (each new arm only adds a refusal, or lowers a count) |
| 0.8.4.15 — core `-O` | §6.8's `open_connection_only` paragraph and §6.12's `no_open_connection` row deleted; §3.3's 503 row no longer names it | no model of a marked dispatch (0.8.4.12's mark was never modeled) |
| 0.8.4.16 — core `-P` | §5.2: a grant grants what each of its entries grants; the authorizing entry is the first that admits; a request's ask for a narrowing term is read at most at what its absence reads as. §3.6: delegation cannot widen a term (a present constraint, an absent allowance, a relaxed value), and an unreadable allowance reads as absent. §4.4: entry order is not significant | **yes:** `GrantUnion`, `GrantQuery` (modeled from the drafts before the fold; the folded words match their green readings). Its companion folds outside this track (EXTENSION-QUERY 1.13, EXTENSION-COMPUTE 3.42) |
| 0.8.4.17 — core `-R` (wording) | §1.2a: the floor's identity sentence is a reach guarantee; §1.4's example is one peer's view, rows marked authoritative or cached; §1.5 `KeyPair` names its `key_type`; §3.5 and §8.1 key forms | not modeled (no model reads a key's form or §1.4's example) |
