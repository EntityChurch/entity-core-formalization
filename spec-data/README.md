# spec-data — the spec text the models are checked against

Each directory here is a byte-for-byte copy of a released specification, with the SHA-256 of every
file and where it came from in its `MANIFEST.md`. `make specfreeze` checks that none of them has
moved.

**One snapshot per pin, and no more.** A directory is here because a pin names it:

| snapshot | named by |
|---|---|
| `v0.8.4.18/` | `MODELING-PIN` — the core track; every core result is a statement about this text |
| `v0.8.2/` | one model, `tamarin/RevokeMech.spthy`, held there in `TRACKS.toml` (`model_pins`) |
| `ext-attestation-v1.3/` | `MODELING-PIN-ATTESTATION` |
| `ext-quorum-v1.2/` | `MODELING-PIN-QUORUM` |
| `ext-identity-v3.10/` | `MODELING-PIN-IDENTITY` |

When a pin moves, the snapshot it leaves is removed in the same change. Model comments and older
documents still name earlier versions (`v0.8.0`, `v0.8.2.25`, `v0.8.3.39`, …) as history; that text
is the Entity Core Protocol's own, at that version, and its history is where to read it.
