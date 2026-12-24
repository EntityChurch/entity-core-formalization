#!/usr/bin/env python3
"""quotecheck -- is every spec quote in a model still verbatim in the snapshot that model is pinned to?

A model cites the spec by quoting it in comments. When a model is re-pinned (`model_pins` in
TRACKS.toml, or the track's pin moving), a quote that WAS verbatim in the old snapshot can stop
being so in the new one, and nothing else here notices: specdrift measures sections, not
sentences, and every engine checks the model, never its comments. A model whose header quotes
superseded text is a transcription of the superseded text, whatever its pin marker says.

This was a throwaway script twice before it became a gate (handoff 2026-11-29-a, "Candidates"):
11-28-e checked an agent's quote claims by script, and the 139-file re-pin to .41 found one stale
comment in tamarin/Binding.pv. The third need, the re-pin to 0.8.4, promoted it.

Two modes:

  (gate)            For every model file, take its quoted fragments. A fragment found verbatim in
                    SOME snapshot of the model's own snapshot family but NOT in the snapshot the
                    model is pinned to is STALE, and fails the gate. A fragment found in no
                    snapshot at all is a paraphrase or a non-spec quote: this gate cannot see it
                    and says so in the counts, rather than pretending to.

  --from A --to B   Planning mode, run BEFORE a re-pin: for files pinned at A, report fragments
                    verbatim in A but not in B. Exits 0; it is a report, not a gate.

A quote ATTRIBUTED to a version is checked against that version: if a snapshot named within
300 characters before the opening quote ("v0.8.2: ...", "At v0.8.3.39 the sentence read ...",
"the pin's ..." for the track's base pin) contains it verbatim, it is history quoted on purpose,
and it passes as attributed. Most stale-looking quotes in this repo are exactly that.

What it cannot see: a paraphrase (a quote that was never verbatim), a quote under 20 characters,
and a quote that survives verbatim but now sits in a sentence whose meaning moved. The last is
the fidelity wall, and a person reads the section diff for it.

Fragment rule, unchanged from the throwaway so its counts compare: strip comment leaders, take
"..." spans of 25+ characters (up to 8 lines), normalize (drop * and `, unify quotes and dashes,
collapse whitespace, lowercase), split on ... / an ellipsis, keep fragments of 20+ characters.
"""
from __future__ import annotations

import argparse
import os
import re
import sys
import tomllib

LEADER = re.compile(r"^[ \t]*(?:\\\*|\(\*|\*\)|//|/\*|\*/|\*|>)?[ \t]?", re.M)
# Every quote is paired, short ones included, THEN filtered by length: matching only long spans
# lets the closing mark of a short label (`"preFirst": the ...`) open a false span.
QUOTE = re.compile(r"[\"“]([^\"“”]*)[\"”]")
SPLIT = re.compile(r"\.\.\.|…|\[\s*\.\.\.\s*\]")


def norm(s: str) -> str:
    s = s.replace("*", "").replace("`", "")
    s = s.translate({0x2018: "'", 0x2019: "'", 0x201C: '"', 0x201D: '"',
                     0x2014: "-", 0x2013: "-", 0x2212: "-", 0xA0: " "})
    return re.sub(r"\s+", " ", s).strip().lower()


# `-prefold` was a label for a version's text before a fold under the same number; none is vendored
# now (superseded text is removed, not kept), and the pattern only keeps old comments readable.
VERSION = re.compile(r"\bv?(0\.8\.\d+(?:\.\d+)?(?:-prefold)?)\b")
PIN_WORD = re.compile(r"\b(?:the|at the|a conformant)\s+pin(?:'s)?\b", re.I)
LOOKBACK = 300


def fragments(text: str) -> list[tuple[str, set[str], bool]]:
    """(fragment, versions named just before it, whether "the pin" is named just before it)."""
    body = LEADER.sub("", text)
    out: list[tuple[str, set[str], bool]] = []
    for m in QUOTE.finditer(body):
        span = m.group(1)
        if len(span) < 25 or span.count("\n") > 8:
            continue
        before = body[max(0, m.start() - LOOKBACK):m.start()]
        named = {"v" + v for v in VERSION.findall(before)}
        pin_named = bool(PIN_WORD.search(before))
        for part in SPLIT.split(norm(span)):
            part = part.strip(" .,;:()[]'\"")
            if len(part) >= 20:
                out.append((part, named, pin_named))
    return out


def corpus(root: str, snap: str, cache: dict[str, str]) -> str:
    if snap not in cache:
        base = os.path.join(root, "spec-data", snap)
        parts = []
        for dp, dn, fns in os.walk(base):
            dn.sort()
            for fn in sorted(fns):
                if fn.endswith(".md") and fn != "MANIFEST.md":
                    with open(os.path.join(dp, fn), encoding="utf-8", errors="replace") as fh:
                        parts.append(norm(fh.read()))
        if not parts:
            raise SystemExit(f"FAIL -- spec-data/{snap}/ holds no spec text")
        cache[snap] = "\n".join(parts)
    return cache[snap]


def family(snap: str) -> str:
    """`v0.8.3.41` -> `v`; `ext-quorum-v1.2` -> `ext-quorum-v`; `v0.8.4-prefold` -> `v`.
    Snapshots compare within a family."""
    return re.sub(r"[\d.]+(?:-prefold)?$", "", snap)


def pin_of(root: str, pin_file: str) -> str:
    with open(os.path.join(root, pin_file), encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if line and not line.startswith("#"):
                return line
    raise SystemExit(f"FAIL -- {pin_file} names no snapshot")


def model_pins(root: str, cfg: dict) -> dict[str, str]:
    """model file -> the snapshot it transcribes, from each track's pin and model_pins."""
    out: dict[str, str] = {}
    for name, t in cfg.get("track", {}).items():
        if not t.get("models") or not t.get("pin_file"):
            continue
        base = pin_of(root, t["pin_file"])
        over = t.get("model_pins", {})
        for f in t["models"]:
            out[f] = over.get(f, base)
    return out


# The positive control (D13): B3's sentence, deleted from §5.7 at 0.8.3.41. Quoted bare in a
# model pinned at the core pin it MUST be stale; attributed to v0.8.2, which still carries it, it
# MUST pass. A gate that cannot fail this reports clean forever, which is what a mistyped regex or
# an empty corpus would look like. The pin is read from MODELING-PIN, never written here: a literal
# went stale at every re-pin, and once its snapshot was removed the check below skipped silently.
# v0.8.2 is RevokeMech's pin, the one superseded snapshot this repository keeps.
CONTROL = ('"Unknown fields in the `delegation_caveats` block follow standard open type rules"',
           "v0.8.2")


def control(root: str, cache: dict[str, str]) -> str | None:
    quote, old = CONTROL
    pin = pin_of(root, "spec-data/MODELING-PIN")
    if not all(os.path.isdir(os.path.join(root, "spec-data", s)) for s in (pin, old)):
        return None  # a checkout without the control's snapshots cannot run it; say so, do not fail
    (bare, _, _), = fragments("\\* " + quote)
    (_, named, _), = fragments(f"\\* At {old} it read {quote}")
    if bare in corpus(root, pin, cache) or bare not in corpus(root, old, cache):
        return "the control sentence is not stale at its pin"
    if old not in named:
        return "the control's attribution was not read"
    return "ok"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=".")
    ap.add_argument("--from", dest="src")
    ap.add_argument("--to", dest="dst")
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args()
    root = args.root

    with open(os.path.join(root, "TRACKS.toml"), "rb") as fh:
        cfg = tomllib.load(fh)
    pins = model_pins(root, cfg)
    snaps = sorted(d for d in os.listdir(os.path.join(root, "spec-data"))
                   if os.path.isdir(os.path.join(root, "spec-data", d)))
    cache: dict[str, str] = {}

    if bool(args.src) != bool(args.dst):
        ap.error("--from and --to go together")

    if args.src:
        files = sorted(f for f, p in pins.items() if p == args.src)
        print(f"== quotecheck (planning): {len(files)} file(s) pinned at {args.src}, "
              f"quotes verbatim there and not in {args.dst} ==")
        old, new = corpus(root, args.src, cache), corpus(root, args.dst, cache)
        total = verb = lost = 0
        for f in files:
            with open(os.path.join(root, f), encoding="utf-8", errors="replace") as fh:
                frs = fragments(fh.read())
            for fr, _, _ in frs:
                total += 1
                if fr in old:
                    verb += 1
                    if fr not in new:
                        lost += 1
                        print(f"  MOVES   {f}: \"{fr[:150]}\"")
        print(f"\n{total} fragments, {verb} verbatim at {args.src}, {lost} not verbatim at {args.dst}.")
        return 0

    print("== quotecheck: is every verbatim quote verbatim in its model's OWN pinned snapshot? ==")
    c = control(root, cache)
    if c not in ("ok", None):
        print(f"FAIL -- positive control: {c}. The gate cannot see a stale quote; nothing it prints is evidence.")
        return 1
    print("  control: a bare B3 quote at the pin is stale and one attributed to v0.8.2 is not" if c == "ok"
          else "  control: SKIPPED, its snapshots are absent")
    total = verb = para = attributed = 0
    stale: list[str] = []
    track_pin = {}
    for name, t in cfg.get("track", {}).items():
        if t.get("pin_file"):
            track_pin[name] = pin_of(root, t["pin_file"])
    for f, pin in sorted(pins.items()):
        if not os.path.isfile(os.path.join(root, f)):
            continue  # trackcheck owns a missing file
        fam = [s for s in snaps if family(s) == family(pin)]
        mine = corpus(root, pin, cache)
        with open(os.path.join(root, f), encoding="utf-8", errors="replace") as fh:
            frs = fragments(fh.read())
        base = next((p for p in track_pin.values() if family(p) == family(pin)), None)
        for fr, named, pin_named in frs:
            total += 1
            if fr in mine:
                verb += 1
                continue
            elsewhere = [s for s in fam if s != pin and fr in corpus(root, s, cache)]
            # A quote ATTRIBUTED to a version ("v0.8.2: ...", "the pin's ...") is checked against
            # THAT version: it is history on purpose, and it is still checked, not waived.
            claimed = named | ({base} if pin_named and base else set())
            if any(s in claimed for s in elsewhere):
                attributed += 1
                if args.verbose:
                    print(f"  attrib  {f}: \"{fr[:100]}\"")
                continue
            if elsewhere:
                stale.append(f"{f} (pinned {pin}; verbatim at {', '.join(elsewhere)}): \"{fr[:150]}\"")
            else:
                para += 1
                if args.verbose:
                    print(f"  unseen  {f}: \"{fr[:100]}\"")
    for s in stale:
        print(f"  STALE   {s}")
    print(f"\n{total} quoted fragments in {len(pins)} model files: {verb} verbatim at their own pin, "
          f"{attributed} attributed to the older version that contains them, "
          f"{len(stale)} stale, {para} verbatim in no snapshot (paraphrase or non-spec; not checkable here).")
    if stale:
        print("\nFAIL -- a model quotes text its pinned snapshot does not contain. Re-transcribe the quote "
              "from the pinned snapshot, or, if the old wording is quoted ON PURPOSE (a retired reading), "
              "name the version it is quoted from just before the quote (\"v0.8.2: ...\", \"the pin's ...\").")
        return 1
    print("OK -- no model quotes text that only a snapshot other than its own contains.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
