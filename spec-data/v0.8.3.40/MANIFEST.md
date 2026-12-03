# spec-data v0.8.3.40 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.3.40**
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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.3.40 | 742 399 | `cd6605ca3205bc2be3e9a7dc99206845334368e0f7a08453577dba5a6d52f3e8` |
| `ENTITY-CBOR-ENCODING.md` | 1.17 | 74 137 | `ce88fc86decf3737c26f5b6431f96fc3b3b73129612a93fe0174809eb77fd530` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.12 | 127 447 | `378d91deb8ffd9b417eb246a252a881732273d6c1c9453133097e25419c97ea9` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.1 | 8 779 | `314fea309ac1b928749898078d3cd66e02d0a1b678ee9989daf50a9a1920049b` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.2 | 7 771 | `bcf3f032cf08c733cfe83d311e4c1ba3ed9e0bee8694b5b9c0ef8d80cd67eeca` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.1 | 7 788 | `9e811df831c8d437340121c38aefe86cf2ec77a1578f1b3d86bfab468197aae3` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.3.40/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-11-28, by this repo, via `tools/vendor-spec.py vendor --track core` |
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
