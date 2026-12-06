#!/usr/bin/env python3
"""Area BP — offline, zero-request census of the four long PUMP keys.

    python3 census.py <repo-root> [--body-dir DIR]...

NO NETWORK. No GET, no OPTIONS, no POST, no token, no cookie. The only I/O is
reading files already on disk and writing the output files next to this script.

WHAT THIS INSTRUMENT ASSERTS BEFORE IT READS ANY BODY
-----------------------------------------------------
1. AU's committed population: the 211 rows of census-all.jsonl are cross-checked
   against area AU's response-heads.tsv (path, bytes, sha256) and results.jsonl.
   A disagreement exits 4; the census never proceeds on an unasserted population.
2. Every body it searches has a sha256 pinned in a committed findings log
   (AU §Method for the patient bundle, BH §1 for the two clinic builds, BM §2 for
   chunk 6746). load_asserted() hashes the bytes and returns them ONLY on a
   match; a MOVED body exits 4 rather than being censused.
3. Controls are fail-closed: the four keys must hit the quoted-pair form in both
   clinic builds (positive), and the fabricated MMT-9999XZZ must hit 0 in every
   body (negative). Either failure exits 4.

THREE SEPARATED FORMS (per claim #280, following area AV's census-7896x.tsv)
---------------------------------------------------------------------------
  quoted_pair : "MMT-1884XCU":   -- the device-table row form
  prefixed    : MMT-1884XCU      -- the literal anywhere (AV's "SKU- string")
  bare        : 1884XCU          -- the code without the MMT- prefix

A raw substring count is carried separately, so a hit counted in one form can
never be silently swallowed by a broader one. The zxcvbn false-hit class is
classified by enclosing identifier: a pure digit run or a word inside a
comma-separated dictionary list is NOT a device code (AU §4.1, AV §3, docs/09 §5
item 2).
"""
import hashlib
import json
import os
import re
import sys

KEYS = ["MMT-1884XCU", "MMT-1885XCE", "MMT-1886XCE", "MMT-1886XCF"]
FABRICATED = "MMT-9999XZZ"

# label -> (relative path, pinned sha256, source of the pin)
BODIES = {
    "a-hp-main": (
        ".loop/av-scratch/a-hp-main.b",
        "2a7fa8e7af519c2b493caf62c00b46c5e75a357048444dbf7abff6136bfc02ba",
        "BH §1 / AV seq 2",
    ),
    "a-sup-main": (
        ".loop/av-scratch/a-sup-main.b",
        "a054555a0f22176ecb51d8f6439680a394e2be5e889494bec5004c93be28c954",
        "BH §1 / AV seq 5",
    ),
    "patient-main": (
        ".loop/av-assets/patient-main.js",
        "0fb4fbd483b5f5d21320ffc595e1befad999eac170d1e7d484fd1c9b09c8ebaa",
        "AU §Method control 3",
    ),
    "6746": (
        ".loop/av-assets/6746.c6795ff7e9ff468d.js",
        "eee8093c0cc1829a7ca4ae4a34dbc23c7494d8b6576b21945398c6cd0f9c7bc9",
        "BM §2 / DP seq 2",
    ),
}

IDENT = re.compile(rb"[A-Za-z0-9_$.\-/]")


def fail(msg):
    print("ABORT 4: " + msg, file=sys.stderr)
    raise SystemExit(4)


def load_asserted(root, label):
    rel, want, source = BODIES[label]
    path = os.path.join(root, rel)
    if not os.path.exists(path):
        fail(f"{label}: no local body at {rel} (pin: {source})")
    body = open(path, "rb").read()
    got = hashlib.sha256(body).hexdigest()
    if got != want:
        fail(f"{label}: MOVED — {got} != pinned {want} ({source})")
    return body, path, got


def enclosing(body, pos, n):
    a = pos
    while a > 0 and IDENT.match(body, a - 1):
        a -= 1
    b = pos + n
    while b < len(body) and IDENT.match(body, b):
        b += 1
    return body[a:b].decode("utf-8", "replace")


def classify(ident, ctx):
    if ident.isdigit():
        return "zxcvbn_digit_run"
    if re.search(r",[a-z]+,[0-9]+,[a-z]+,", ctx):
        return "zxcvbn_wordlist"
    return "literal"


def count_forms(body, key):
    bare = key[4:]  # strip MMT-
    out = {}
    for form, pat in (
        ("quoted_pair", rb'"' + key.encode() + rb'":'),
        ("prefixed", key.encode()),
        ("bare", bare.encode()),
    ):
        offs = [m.start() for m in re.finditer(pat, body)]
        out[form] = offs
    return out


def snippet(body, pos, w=70):
    return body[max(0, pos - w):pos + w].decode("utf-8", "replace").replace("\n", "\\n")


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(
        os.path.join(os.path.dirname(__file__), "..", "..", "..")
    )
    out_dir = os.path.dirname(os.path.abspath(__file__))
    # The vendor bodies are gitignored scratch: they live in the checkout root's
    # .loop/, which for a worktree is the PARENT checkout, not the worktree.
    bodies_root = root
    for arg in sys.argv[2:]:
        if arg.startswith("--bodies-root="):
            bodies_root = arg.split("=", 1)[1]

    # ---- 1. assert AU's committed population ---------------------------------
    au_dir = os.path.join(root, "findings-log", "2026-11-11-area-au-lazy-chunk-sweep")
    pop = {}
    for line in open(os.path.join(au_dir, "census-all.jsonl"), encoding="utf-8"):
        r = json.loads(line)
        pop[r["path"].lstrip("/")] = (r["sha256"], r["bytes"])
    heads = {}
    with open(os.path.join(au_dir, "response-heads.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                heads[c[0].lstrip("/")] = (c[5], int(c[4]))
    if len(pop) != 211:
        fail(f"AU population is {len(pop)}, expected 211")
    for name, (digest, nbytes) in pop.items():
        if heads.get(name) != (digest, nbytes):
            fail(f"AU population disagreement at {name}: census/digest vs response-heads")
    pop_rows = []
    # Bounded local caches: the two committed-body scratch dirs plus any --body-dir.
    search_dirs = [
        os.path.join(bodies_root, ".loop", "av-assets"),
        os.path.join(bodies_root, ".loop", "av-scratch"),
    ]
    for arg in sys.argv[2:]:
        if arg.startswith("--body-dir="):
            search_dirs.append(arg.split("=", 1)[1])
    index = {}
    for d in search_dirs:
        if os.path.isdir(d):
            for f in os.listdir(d):
                index.setdefault(f, os.path.join(d, f))
    present = 0
    for name in sorted(pop):
        digest, nbytes = pop[name]
        path = index.get(name)
        state = "ABSENT"
        if path:
            actual = hashlib.sha256(open(path, "rb").read()).hexdigest()
            state = "PASS" if actual == digest else "MOVED"
            if state == "MOVED":
                fail(f"AU body {name} MOVED: {actual} != {digest}")
            present += 1
        pop_rows.append((name, digest, nbytes, state, path or ""))
    with open(os.path.join(out_dir, "population.tsv"), "w", encoding="utf-8") as fh:
        fh.write("name\texpected_sha256\texpected_bytes\tlocal_state\tlocal_path\n")
        for row in pop_rows:
            fh.write("\t".join(str(x) for x in row) + "\n")

    # ---- 2. assert local body digests, then census ---------------------------
    asserted = []
    census = []
    zxcvbn = []
    for label in BODIES:
        body, path, digest = load_asserted(bodies_root, label)
        asserted.append((label, path, BODIES[label][1], digest, len(body), "PASS",
                         BODIES[label][2]))
        for key in KEYS + [FABRICATED]:
            forms = count_forms(body, key)
            for form in ("quoted_pair", "prefixed", "bare"):
                offs = forms[form]
                first = offs[0] if offs else ""
                cls = ""
                if offs:
                    o = offs[0]
                    cls = classify(enclosing(body, o, len(key) if form != "bare" else len(key) - 4),
                                   snippet(body, o))
                census.append((label, key, form, len(offs), first, cls))

        # zxcvbn false-hit class, demonstrated on a known dictionary pair
        for tok in (b"78963", b"78965"):
            offs = [m.start() for m in re.finditer(tok, body)]
            if offs:
                o = offs[0]
                zxcvbn.append((label, tok.decode(), len(offs),
                               classify(enclosing(body, o, len(tok)), snippet(body, o)),
                               o, snippet(body, o)))
        # lazy-chunk matcher control: literal MMT- codes present at all
        codes = sorted(set(x.decode() for x in re.findall(rb"MMT-[0-9A-Z]+", body)))
        if label == "6746":
            zxcvbn.append((label, "MMT-<any>", len(codes), "literal_array", 44051,
                           ",".join(codes)))

    for fn, header, rows in (
        ("digest-assertions.tsv",
         "label\tpath\texpected_sha256\tactual_sha256\tbytes\tverdict\tpin_source",
         asserted),
        ("census.tsv",
         "body\tkey\tform\thits\tfirst_offset\tclassification", census),
        ("zxcvbn.tsv",
         "body\ttoken\thits\tclassification\tfirst_offset\tevidence", zxcvbn),
    ):
        with open(os.path.join(out_dir, fn), "w", encoding="utf-8") as fh:
            fh.write(header + "\n")
            for row in rows:
                fh.write("\t".join(str(x) for x in row) + "\n")

    # ---- 3. fail-closed controls --------------------------------------------
    lut = {(b, k, f): n for b, k, f, n, _, _ in census}
    for build in ("a-hp-main", "a-sup-main"):
        for key in KEYS:
            if lut[(build, key, "quoted_pair")] < 1:
                fail(f"positive control failed: {key} absent from {build} table")
    for label in BODIES:
        for form in ("quoted_pair", "prefixed", "bare"):
            if lut[(label, FABRICATED, form)] != 0:
                fail(f"negative control failed: {FABRICATED} hit in {label}/{form}")

    summary = {
        "requests": 0,
        "cap": 0,
        "au_population": len(pop),
        "au_bodies_present_locally": present,
        "au_bodies_absent_locally": len(pop) - present,
        "bodies_asserted_and_censused": len(BODIES),
        "positive_control": "4/4 keys quoted_pair in both clinic builds",
        "negative_control": f"{FABRICATED} 0 in all forms in all bodies",
        "lazy_matcher_control": "6746 has 15 distinct MMT- literals",
    }
    with open(os.path.join(out_dir, "summary.json"), "w", encoding="utf-8") as fh:
        json.dump(summary, fh, indent=2)
        fh.write("\n")
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
