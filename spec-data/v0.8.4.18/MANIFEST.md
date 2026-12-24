# spec-data v0.8.4.18 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.4.18**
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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.4.18 | 684 815 | `968d25c567ac1678facc657031c5e717407d0a5534a27803a2c4d727b3c96cb2` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 68 784 | `16107fd79dd7c21f47f81e729f38cd18a9add171d2ebe83a9001983f99c05f0b` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.15 | 98 962 | `e91e96a0cc8f3f0355f935c86b7ab7424c158abb053f21308e4da8467a476acc` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.3 | 9 256 | `19fb5db2fa7f2343c8dc5c017eacdc2d69f077325c1e9d2f3f59a65d1e07a647` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.7 | 8 612 | `c60f2588e514ffe2c47286019067d5abd2fa99ad0d4879f7bae41585346d7224` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.3 | 8 148 | `3b2cf07b5215aa664338ce8249a1b71d6f2197e263244a863e4c6075286c1e7f` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.4.18/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-21, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | `v0.8.4.17/`, removed in the change that moves the core pin to this snapshot |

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

## What moved from 0.8.4.17

One fold. This snapshot **supersedes `v0.8.4.17/`**, which is removed in the change that moves the
pin to this one. The three channel specs, CBOR 1.18 and the native type system 4.15 are
byte-identical to 0.8.4.17's. Every verbatim quote in a model pinned at 0.8.4.17 is verbatim here
(`tools/quotecheck.py --from v0.8.4.17 --to v0.8.4.18`: 0 of 1128).

| Fold | What moved | Modeled here? |
|---|---|---|
| 0.8.4.18 — core `-N` (with Am. 4, Am. 5) | §6.2 *Mints at a caller's request* rule 4: a mint at a caller's request is judged as a delegation from the presented leaf, refused `403 capability_denied` before rule 1 where a caveat of the chain forbids it, and carries the depth and lifetime that remain; a policy entry stands where it stands, a handler's own mint one hop below its grant; an empty mint is never refused. §5.7 `mint_caveats`. §4.4: a handshake mint is bounded by its entry's chain and, where that chain denies, carries `max_delegation_depth: 0`. §6.2 `request` step 2a and the ttl clamp, `register`'s grant bounded in delegation, §6.12's row | **yes:** `MintDepth` (modeled from the draft before the fold; the folded `mint_caveats` is its `MintCaveats` term for term, and its `landed` control becomes 0.8.4.17's superseded text). Read, nothing moves: `CaveatDeny`, `Withdrawal`, `RevokeChain`, `Register`, the `Revoke` and caveat theories (no link in them carries a caveat, and a chain with none is bounded by nothing new) |
