# spec-data v0.8.3.41 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.3.41**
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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.3.41 | 742 298 | `054e124457022771a03000c8271c4e2eb918b9522f3b5e89c2d288c52e6bfbbc` |
| `ENTITY-CBOR-ENCODING.md` | 1.17 | 74 137 | `ce88fc86decf3737c26f5b6431f96fc3b3b73129612a93fe0174809eb77fd530` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.13 | 127 435 | `36e95bd3c618bf8b562e534611220a049fb3154787b08afcb80e9c83c8848223` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.1 | 8 779 | `314fea309ac1b928749898078d3cd66e02d0a1b678ee9989daf50a9a1920049b` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.3 | 7 977 | `4051eeceabc332a96f55a55bdb76a6565943b4d6e1b644c36e0c844e28b86d1d` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.1 | 7 788 | `9e811df831c8d437340121c38aefe86cf2ec77a1578f1b3d86bfab468197aae3` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.3.41/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-11-29, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | nothing — prior snapshots stay in place as point-in-time pins |

**Cited by content, not by commit.** Published history is re-authored at the release boundary,
so a source commit SHA recorded here would resolve to nothing for a reader. The SHA-256 digests
above are the durable identifier and are verifiable by anyone holding either tree.

## What moved from `v0.8.3.40`

7 changed lines in 3 files (the `0.8.3.41` fold: B1, B3, B4). The other three files are
byte-identical to `v0.8.3.40`.

| File | What moved | Modeled here? |
|---|---|---|
| `ENTITY-CORE-PROTOCOL.md` | version line; **§4.2** gains B1 (a freshly recorded handshake token revokes, in the same step, every unexpired, unrevoked one recorded for that identity); **§5.7** loses the sentence giving unknown `delegation_caveats` fields open-type treatment (B3) | **yes** — §4.2 by `TokenReplace*`, §5.7 by `CaveatDeny*`. Re-check both. |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | version 4.13; the same B3 sentence, now *"an unknown field in it denies the link"* | no model cites it |
| `channels/ENTITY-CHANNEL-PLAIN.md` | version 1.3; the threat-table row for injected `connect` operations, *harmless* → *availability only* (B4) | no model cites it |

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
