#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

## Name: kv-report
## Description: Multi-section key/value reports — `key: value` lines, bare `Label:` lists, titled sections, wrapped values — as one lossless key/value table (the engine's coverage RESCUE parser)
## Version: 1.3
## Priority: 98
## Confidence-Max: 83
## Sample: samples/kv-report/basic.txt

# Environment and diagnostic dumps mix scalar `key: value` lines with LIST
# SECTIONS — a bare `Label:` over indented or bulleted items — and titled
# blocks, in one report:
#
#   Name: idna                         RubyGems-style:  Env:
#   Version: 3.6                                          - VERSION: 3.3.5
#   Files:                                                - PATHS:
#     idna/__init__.py                                       - /var/lib/gems
#     idna/codec.py                                          - /root/.gem
#
# A parser that recognises one part (the scalar lines, a banner, the first
# block) claims the whole input and drops the rest without a trace. This one
# keeps EVERY line, as one long key/value table — one row per scalar, one row
# per list item (the label repeated as its key), the enclosing title / label
# path in a `section` column, a `block` index when blank-separated blocks
# repeat their keys (one record per block):
#
#   section   key      value
#             Name     idna
#             Files    idna/__init__.py
#   Env       PATHS    /var/lib/gems
#
# Line grammar (indent = leading whitespace, a tab to the next multiple of 8,
# tree glyphs `│ ├ └ ─` counting as blanks; a leading `- ` / `* ` / `+ ` /
# `• ` bullet is stripped and remembered):
#   KV      `key: value` (the first colon followed by a blank) or `key = value`
#           (spaces around `=`); a key is 1-60 chars, holds a letter, at most
#           8 words, balanced brackets, no `://`, no clock time (a log line is
#           not a label) and no inner run of 2+ blanks (a table row is not);
#   HEADER  a KV with an empty value: `Label:`;
#   TITLE   a decorated line (`**** GPU usage ****`, `=== Foo ===`) or a line
#           underlined by a rule (`installed toolchains` / `-----`): it names
#           the section of everything below, up to the next title;
#   rules, blank lines and `#` / `;` comment lines carry no data (the
#           coverage measure skips them too); anything else is TEXT.
# Structure:
#   - a HEADER opens a list: deeper (or bulleted at its own indent) TEXT lines
#     are its items, `key = header`; deeper KV lines are fields of a section
#     named by it. A header whose very next line is unbulleted TEXT at its own
#     indent keeps a FLAT list (apt-style) until a blank line or the next KV.
#     A header with nothing under it is a key with an empty value;
#   - a KV is a section for the deeper KV lines right below it (docker's
#     `Containers: 12` over `Running: 6`) — not across a blank line, and not
#     in a RIGHT-ALIGNED listing (most keys sharing one colon column at
#     different indents: `   Raid Level : raid5` / `  Raid Devices : 4` are
#     siblings). Deeper TEXT lines right below a KV CONTINUE its value: they
#     are rows of their own (the key repeated) when they are short items — a
#     path, URL or name list — and are folded into the value with a space when
#     a piece ends in `,` (a wrapped comma list), a line is over 60 bytes
#     (wrapped prose) or the value is a block-scalar `|` / `>`; TEXT at the
#     KV's own indent folds only when it carries on a comma list;
#   - other TEXT is a section TITLE when it could name one (60 bytes or less,
#     no column gaps) and the next line is deeper, or when it opens a block
#     (short, no colon) over lines at its own indent — up to the next blank;
#     else it is a row with the line as its value (and no key).
# Output: a report that is ONE record (every row keyed, no key repeated) is
# one wide row — a column per key, named `section.key` — like the other
# single-record kv parsers; anything else is the long table above.
#
# RESCUE ONLY — except a report holding a SIGN GRID, and a document sectioned
# by `== NAME ==` banners (below). A KV report is
# too common a shape to compete in the ordinary ranking, where it would take
# inputs from more specific parsers. The engine
# runs this strategy only as the COVERAGE RESCUE (lib/_discovery.sh, see
# "COVERAGE HOLD"): when the winning candidate's line coverage is low it is
# held, and this parse replaces it only if it covers materially more. So it
# detects only while the engine has set _FR_RESCUE=1, or when pinned with
# `--strategy kv-report` — or, in the ordinary ranking, on a report holding a
# SIGN GRID: 3+ lines of nothing but `+name` / `-name` tokens (12+), a
# feature list printed in columns (`vim --version`). Each token becomes a row
# (key = the name, value = its sign) under the grid's `…:` title line as its
# section; the banner and `key: value` lines around it are read as usual.
#
# BANNER SECTIONS (PV-065): two or more `== NAME ==` lines (exactly two
# equals each side: apptainer inspect's `== labels ==` / `== runscript ==`)
# section the document. The engine's preprocessing drops a LONE such line as
# decoration but keeps two or more (lib/_helpers.sh), and this parser reads
# the document, ranked at 83: each banner is a TITLE, so its name is the
# `section` of every row below it, up to the next banner:
#
#   section    key                         value
#   labels     org.label-schema.build-date 2026-07-01T10:00:00Z
#   runscript                              python3 /opt/train.py
#
# A section that is a TABLE keeps its columns: a run of lines under a header
# line, split at the blanks (or tabs) that divide every line alike, comes out
# a row for each line, with the header's names as columns beside `section`:
#
#   section   NODE    SLOTS  BIOS   STATUS
#   MEMORY    tern01  24            OK
#   FIRMWARE  tern01         1.9.2  OK
#
# Sections of different shapes share the one table, each leaving the others'
# columns empty. What makes a run a table is in table_at() below; it is
# strict, since a section may as well be a script or prose, and only a
# document with banners is looked at.
# (One `== NAME ==` as the first line also qualifies: that is how a --multi
# block of such a document starts.) Dropping the banners lost every section's
# name, and no other parser reads the banner as a title: they would take it
# for a data row.

_KVR_AWK='
function indent_of(s,   i, c, w, n) {
    w = 0; n = length(s)
    for (i = 1; i <= n; i++) {
        c = substr(s, i, 1)
        if (c == " ") w++
        else if (c == "\t") w = w - w % 8 + 8
        else break
    }
    return w
}
function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
function okkey(k,   w, t) {
    if (k == "" || length(k) > 60 || k !~ /[A-Za-z]/) return 0
    if (index(k, "://") || k ~ /[ \t][ \t]/) return 0
    # a clock time inside the "key" is a log line, not a label
    if (k ~ /[0-9]:[0-9]/) return 0
    # brackets must balance: `Benchmark, Version 2.1 (Language: C)` is prose
    t = k; if (gsub(/\(/, "", t) != gsub(/\)/, "", t)) return 0
    t = k; if (gsub(/\[/, "", t) != gsub(/\]/, "", t)) return 0
    t = k; w = gsub(/[ \t]+/, " ", t)
    return (w < 8)
}
# signline(s): every blank-separated token is `+name` / `++name` / `-name`
# (a name opens with a letter or `_`); SIGNW = how many
function signline(s,   w, m, k) {
    m = split(trim(s), w, /[ \t]+/); SIGNW = m
    if (m < 1) return 0
    for (k = 1; k <= m; k++) if (w[k] !~ /^(\+\+?|-)[A-Za-z_][A-Za-z0-9_()]*$/) return 0
    return 1
}
# a line that can NAME a section: short, no column gaps (a table row is not)
function titlelike(t) { return (length(t) <= 60 && t !~ /[ \t][ \t]/) }
# classify line i into K / H / O (text) / T (title) / R (rule) / C (comment)
# / B (blank); fills ind[], bul[], kk[], vv[], tx[]
function classify(i, line,   b, t, p, k, v) {
    sub(/[ \t\r]+$/, "", line)
    # tree-drawing glyphs (U+2500 U+2502 U+2514 U+251C U+252C U+253C) are
    # indentation, one column each
    if (index(line, "\342\224")) gsub(/\342\224\224|\342\224\200|\342\224\234|\342\224\202|\342\224\254|\342\224\274/, " ", line)
    if (line == "") { kind[i] = "B"; return }
    ind[i] = indent_of(line)
    b = line; sub(/^[ \t]+/, "", b)
    t = b; gsub(/[ \t|+]/, "", t)
    if (length(t) >= 3 && t ~ /^[-=_~*]+$/) { kind[i] = "R"; return }
    if (b ~ /^[*=#~-][*=#~-]+[ \t]+/ && b ~ /[ \t][*=#~-][*=#~-]+$/) {
        t = b; sub(/^[*=#~-]+[ \t]+/, "", t); sub(/[ \t]+[*=#~-]+$/, "", t)
        if (t ~ /[A-Za-z0-9]/) { kind[i] = "T"; tx[i] = trim(t); return }
    }
    if (b ~ /^[#;]/) { kind[i] = "C"; return }
    bul[i] = 0
    if (b ~ /^[-*+][ \t]+[^ \t]/) { bul[i] = 1; sub(/^[-*+][ \t]+/, "", b) }
    else if (substr(b, 1, 4) == "\342\200\242 ") { bul[i] = 1; b = substr(b, 5); sub(/^[ \t]+/, "", b) }
    tx[i] = b
    p = match(b, /:([ \t]|$)/)
    if (p > 1) {
        k = trim(substr(b, 1, p - 1)); v = trim(substr(b, p + 1))
        if (okkey(k)) { kk[i] = k; vv[i] = v; kind[i] = (v == "" ? "H" : "K"); cc[i] = length(line) - length(b) + p; return }
    }
    p = match(b, /[ \t]=[ \t]/)
    if (p > 1 && substr(b, p + 2, 1) != "=") {
        k = trim(substr(b, 1, p)); v = trim(substr(b, p + 2))
        if (okkey(k) && k ~ /^[A-Za-z_]/) { kk[i] = k; vv[i] = v; kind[i] = (v == "" ? "H" : "K"); cc[i] = length(line) - length(b) + p + 1; return }
    }
    kind[i] = "O"
}
function path(m,   s, j) {
    s = banner
    if (btitle != "") s = s (s == "" ? "" : " > ") btitle
    for (j = 1; j <= m; j++) s = s (s == "" ? "" : " > ") sname[j]
    return s
}
function emit(sec, k, v) {
    nr++; rsec[nr] = sec; rkey[nr] = k; rval[nr] = v; rblk[nr] = blk; brows++
    if (sec != "") anysec = 1
    if (k != "") {
        if (((sec, k) in keyblk) && keyblk[sec, k] != blk) rep = 1
        keyblk[sec, k] = blk
    }
    return nr
}
# end of a KV continuation run: a LIST (rows of their own, the key repeated)
# when its lines are short items, else WRAPPED text folded into the value — a
# piece ending in `,` (a wrapped comma list) or a line over 60 bytes (wrapped
# prose) means wrapped
function flushcont(   j, wrap) {
    if (!cn) return
    # (a YAML-style block scalar `key: |` / `key: >` is one value too)
    wrap = (rval[cr] ~ /,$/ || rval[cr] ~ /^[|>][-+]?[0-9]?$/)
    for (j = 1; j <= cn && !wrap; j++) if (cl[j] ~ /,$/ || length(cl[j]) > 60) wrap = 1
    if (!wrap) { for (j = 1; j <= cn; j++) emit(rsec[cr], rkey[cr], cl[j]) }
    else { for (j = 1; j <= cn; j++) rval[cr] = rval[cr] " " cl[j] }
    cn = 0
}
# TABLE SECTIONS. A cell that opens with a digit: a count, size, version, date
function numlike(s) { return s ~ /^[-+]?[0-9]/ }
# could s head a column? (a word or a few, not a number, path or option)
function headlike(s) { return (length(s) <= 40 && s ~ /^[A-Za-z%#_(]/ && s !~ /[=;"$\\{}<>|&]/ && s !~ /[,.:!?]$/) }
# are cells tw[l, 1..m], l in the lines tl[1..k] (tl[1] the header), a table?
# names distinct, no name again as a value under it (`export A` / `export B`),
# and either a column of numbers under a name or, if `aligned`, columns that
# line up
function tablecells(k, m, aligned,   c, l, h, num, hs) {
    split("", hs)
    if (m < 2 || k < 3) return 0
    for (c = 1; c <= m; c++) {
        h = tw[tl[1], c]
        if (!headlike(h) || (h in hs)) return 0
        hs[h] = 1
        num = 1
        for (l = 2; l <= k; l++) {
            if (tw[tl[l], c] == h) return 0
            if (tw[tl[l], c] != "" && !numlike(tw[tl[l], c])) num = 0
        }
        if (num) aligned = 1
    }
    return aligned
}
# the words of line l into tw[l, ], their places into ts[l, ] / te[l, ]
function words(l, s,   m, p) {
    m = 0; p = 0
    while (match(s, /[^ \t]+/)) {
        m++; tw[l, m] = substr(s, RSTART, RLENGTH)
        ts[l, m] = p + RSTART; te[l, m] = p + RSTART + RLENGTH - 1
        p += RSTART + RLENGTH - 1; s = substr(s, RSTART + RLENGTH)
    }
    return m
}
# lines a..b (TEXT and rules) hold a table headed by line a: mark its header
# X and its rows W, and keep the cells; returns 1 if so
function table_at(a, b,   i, k, m, c, l, all, ok, w, g, x, y, nc, cs, ce, ge, hd, last) {
    all = 0
    for (i = a; i <= b; i++) if (kind[i] == "O") { all++; tl[all] = i; if (bul[i]) return 0 }
    if (all < 3) return 0
    # 1. tabs, as many in every line
    m = split(raw[a], w, /\t/); ok = (m > 1)
    for (l = 1; l <= all && ok; l++) {
        if (split(raw[tl[l]], w, /\t/) != m) ok = 0
        for (c = 1; c <= m && ok; c++) tw[tl[l], c] = trim(w[c])
    }
    if (ok && tablecells(all, m, 1)) return tablemark(all, m)
    # 2. words, as many in every line
    m = words(a, raw[a]); ok = (m > 1)
    for (l = 2; l <= all && ok; l++) if (words(tl[l], raw[tl[l]]) != m) ok = 0
    if (ok) {
        g = 1
        for (c = 1; c <= m && g; c++) {
            x = y = 1
            for (l = 2; l <= all; l++) {
                if (ts[tl[l], c] != ts[a, c]) x = 0
                if (te[tl[l], c] != te[a, c]) y = 0
            }
            if (!x && !y) g = 0
        }
        if (tablecells(all, m, g)) return tablemark(all, m)
    }
    # 3. gutters: places blank in every line (a cell may hold blanks, or be
    # empty)
    last = 0; split("", ge)
    for (l = 1; l <= all; l++) {
        if (raw[tl[l]] ~ /\t/) return 0
        k = words(tl[l], raw[tl[l]])
        for (c = 1; c <= k; c++) {
            for (x = ts[tl[l], c]; x <= te[tl[l], c]; x++) ge[x] = 1
            if (te[tl[l], c] > last) last = te[tl[l], c]
        }
    }
    nc = 0
    for (x = 1; x <= last; x++) {
        if (!(x in ge)) continue
        if (x == 1 || !((x - 1) in ge)) { nc++; cs[nc] = x }
        ce[nc] = x
    }
    # a column with no name is part of the cell on the side it is nearer to
    # (`NVIDIA A100` under `GPU`, `10 GB` under a right-aligned `SIZE`)
    for (c = 1; c <= nc; c++) {
        hd = trim(substr(raw[a], cs[c], ce[c] - cs[c] + 1))
        if (hd != "") continue
        if (nc < 2) return 0
        x = (c > 1 ? cs[c] - ce[c - 1] : 9999); y = (c < nc ? cs[c + 1] - ce[c] : 9999)
        k = (x <= y ? c - 1 : c)          # join k and k + 1
        ce[k] = ce[k + 1]
        for (l = k + 1; l < nc; l++) { cs[l] = cs[l + 1]; ce[l] = ce[l + 1] }
        nc--; c = 0
    }
    if (nc < 2) return 0
    g = 1
    for (c = 2; c <= nc; c++) if (cs[c] - ce[c - 1] < 3) g = 0
    for (l = 1; l <= all; l++) {
        for (c = 1; c <= nc; c++) tw[tl[l], c] = trim(substr(raw[tl[l]], cs[c], ce[c] - cs[c] + 1))
        if (tw[tl[l], 1] == "") return 0
    }
    return (tablecells(all, nc, g) ? tablemark(all, nc) : 0)
}
function tablemark(k, m,   l, c, h) {
    ntab++; tcols[ntab] = m
    for (c = 1; c <= m; c++) {
        h = tw[tl[1], c]; gsub(/[ \t]+/, "_", h)
        if (h ~ /^(section|key|value|block)$/) h = h "_2"
        tname[ntab, c] = h
    }
    kind[tl[1]] = "X"
    for (l = 2; l <= k; l++) { kind[tl[l]] = "W"; tabof[tl[l]] = ntab }
    return 1
}
# next line index after i that carries data (skips C/R), or 0 at a blank /
# end — or, with overblank, past blank lines too
function nextdata(i, overblank,   j) {
    for (j = i + 1; j <= n; j++) {
        if (kind[j] == "C" || kind[j] == "R") continue
        if (kind[j] == "B") { if (overblank) continue; return 0 }
        return j
    }
    return 0
}
{ n++; raw[n] = $0 }
END {
    for (i = 1; i <= n; i++) classify(i, raw[i])
    # a TEXT line underlined by a rule (no blank between) is a title
    for (i = 1; i < n; i++)
        if (kind[i] == "O" && !bul[i] && kind[i + 1] == "R") kind[i] = "T"
    # SIGN GRIDS: 3+ consecutive TEXT lines made only of `+name` / `-name`
    # tokens (12+ of them, 2+ lines holding several) laid out in columns — a feature list printed as a
    # grid (the `+acl  +arabic  -tcl …` block of vim --version). Each token is a row of
    # its own: the name as key, its sign as value; a TEXT line ending in `:`
    # right above the grid (`Features included (+) or not (-):`) is its
    # section, not a row.
    ngrid = 0
    for (i = 1; i <= n; i++) {
        if (kind[i] != "O" || !signline(raw[i])) continue
        nt = 0; nw = 0
        for (j = i; j <= n && kind[j] == "O" && signline(raw[j]); j++) { nt += SIGNW; if (SIGNW >= 2) nw++ }
        if (j - i >= 3 && nt >= 12 && nw >= 2) {
            ngrid++
            gt = ""
            if (i > 1 && (kind[i - 1] == "O" || kind[i - 1] == "H") && raw[i - 1] ~ /:[ \t]*$/) {
                gt = trim(raw[i - 1]); sub(/[ \t]*:$/, "", gt); kind[i - 1] = "C"
            }
            for (k = i; k < j; k++) { kind[k] = "G"; gtitle[k] = gt }
        }
        i = j - 1
    }
    # `== NAME ==` section banners: how many, and is the first non-blank line
    # one (see BANNER SECTIONS in the header)
    nbn = 0; fbn = 0; seenl = 0
    for (i = 1; i <= n; i++) {
        if (raw[i] ~ /^[ \t]*==[ \t]+[A-Za-z0-9][^=]*[ \t]+==[ \t]*$/) { nbn++; if (!seenl) fbn = 1 }
        if (raw[i] ~ /[^ \t\r]/) seenl = 1
    }
    if (ENVIRON["_KVR_MODE"] == "detect") {
        for (i = 1; i <= n; i++) {
            if (kind[i] == "K") nk++
            else if (kind[i] == "H") nh++
            else if (kind[i] == "O") no++
        }
        tot = nk + nh + no
        # a kv report: several key lines, and they are a real share of it
        ok = (nk >= 2 && nk + nh >= 3 && (nk + nh) * 100 >= tot * 30)
        print (ok ? (ngrid ? "grid" : "yes") : "no") " " ((nbn >= 2 || fbn) ? "banners" : "-")
        exit
    }
    # its sections that are tables: each run of TEXT lines, headed by its first
    # line or, under a line of its own that says what it is, its second
    ntab = 0
    if (nbn >= 2 || fbn) for (i = 1; i <= n; i++) {
        if (kind[i] != "O") continue
        for (j = i; j < n && (kind[j + 1] == "O" || kind[j + 1] == "R"); j++) ;
        if (!(i > 1 && kind[i - 1] == "K" && ind[i] > ind[i - 1]) && !table_at(i, j) && kind[i + 1] == "O")
            table_at(i + 1, j)
        i = j
    }
    # RIGHT-ALIGNED keys (`     Raid Level : raid5` over `   Raid Devices : 4`):
    # when most key lines share one colon column at different indents, a
    # deeper key is a sibling, never a child of the key above it
    for (i = 1; i <= n; i++) if (kind[i] == "K" || kind[i] == "H") {
        nkh++; ccn[cc[i]]++; if (!((cc[i], ind[i]) in cci)) { cci[cc[i], ind[i]] = 1; cind_n[cc[i]]++ }
    }
    for (c in ccn) if (ccn[c] > best) { best = ccn[c]; bestc = c }
    ralign = (best >= 3 && best * 2 >= nkh && cind_n[bestc] >= 2)
    nsec = 0; banner = ""; blk = 1; seen = 0; cr = 0; cn = 0; flat = 0; prevb = 0
    for (i = 1; i <= n; i++) {
        kd = kind[i]
        if (kd == "B") {
            flushcont(); cr = 0; flat = 0; btitle = ""; lastk = 0
            # a KV is a section only for the lines right below it
            while (nsec > 0 && skv[nsec]) nsec--
            if (seen) prevb = 1
            continue
        }
        if (kd == "C" || kd == "R" || kd == "X") continue
        if (kd == "W") {
            flushcont(); cr = 0; flat = 0
            while (nsec > 0 && sind[nsec] >= ind[i]) nsec--
            if (prevb) { blk++; prevb = 0 }
            emit(path(nsec), "", ""); rline[nr] = i
            seen = 1
            continue
        }
        if (kd == "G") {
            flushcont(); cr = 0; flat = 0
            m = split(trim(raw[i]), gw, /[ \t]+/)
            for (k = 1; k <= m; k++) {
                sg = gw[k]; match(sg, /^[-+]+/)
                emit(gtitle[i], substr(sg, RLENGTH + 1), substr(sg, 1, RLENGTH))
            }
            seen = 1
            continue
        }
        bstart = (prevb || !seen)
        if (prevb) { blk++; prevb = 0 }
        seen = 1
        if (kd == "T") {
            flushcont(); cr = 0; flat = 0; btitle = ""
            # a title with nothing under it (a banner over the next title) is a row
            if (banner != "" && !brows) emit("", "", banner)
            banner = tx[i]; brows = 0; nsec = 0
            continue
        }
        d = ind[i]
        # continuation of the last KV: a deeper TEXT line, or one at the KV
        # indent that carries on a comma list (a value wrapped to the margin)
        if (cr && kd == "O" && (d > cind || (d == cind && !bul[i] && index(tx[i], ": ") == 0 && (tx[i] ~ /, / || (cn ? cl[cn] : rval[cr]) ~ /,$/)))) { cl[++cn] = tx[i]; continue }
        flushcont(); cr = 0
        # flat (unindented) list under a header
        if (flat && kd == "O" && d == find && !bul[i]) { emit(fpath, fkey, tx[i]); continue }
        flat = 0
        while (nsec > 0 && sind[nsec] >= d) {
            if (sind[nsec] == d && bul[i] && slist[nsec] && !sbul[nsec]) break
            nsec--
        }
        # right-aligned keys (`   shell level : 1` under `active env location : x`)
        # share a colon column with the key line just before: siblings, not
        # children
        while (nsec > 0 && (kd == "K" || kd == "H") && scc[nsec] && scc[nsec] == cc[i] && sline[nsec] == lastk) nsec--
        if (kd == "K") {
            r = emit(path(nsec), kk[i], vv[i])
            if (!ralign) { nsec++; sind[nsec] = d; sname[nsec] = kk[i]; slist[nsec] = 0; sbul[nsec] = bul[i]; scc[nsec] = cc[i]; sline[nsec] = i; skv[nsec] = 1 }
            cr = r; cind = d; cn = 0; lastk = i
            continue
        }
        if (kd == "H") {
            p0 = path(nsec)
            nsec++; sind[nsec] = d; sname[nsec] = kk[i]; slist[nsec] = 1; sbul[nsec] = bul[i]; scc[nsec] = cc[i]; sline[nsec] = i; skv[nsec] = 0
            lastk = i
            j = (i < n ? i + 1 : 0)
            if (j && kind[j] == "O" && ind[j] == d && !bul[j]) { flat = 1; find = d; fkey = kk[i]; fpath = p0; continue }
            # a header with nothing under it is a key with an empty value
            j = nextdata(i, 1)
            if (!j || !(ind[j] > d || (ind[j] == d && bul[j] && !bul[i]))) { nsec--; emit(p0, kk[i], "") }
            continue
        }
        # TEXT
        if (nsec > 0 && slist[nsec]) { emit(path(nsec - 1), sname[nsec], tx[i]); continue }
        j = nextdata(i)
        # a short line opening a block, over lines at its own indent: the
        # block title (`support` over `issues : ...`), until the next blank
        if (bstart && nsec == 0 && !bul[i] && j && ind[j] == d && length(tx[i]) <= 40 && index(tx[i], ":") == 0 && titlelike(tx[i])) {
            t = tx[i]
            if (gsub(/[ \t]+/, " ", t) < 4) { btitle = tx[i]; continue }
        }
        if (j && ind[j] > d && titlelike(tx[i])) {
            nsec++; sind[nsec] = d; sname[nsec] = tx[i]; slist[nsec] = 0; sbul[nsec] = bul[i]; scc[nsec] = 0; skv[nsec] = 0
            continue
        }
        emit(path(nsec), "", tx[i])
    }
    flushcont()
    if (banner != "" && !brows) emit("", "", banner)
    # ONE RECORD (every row keyed, no key name repeated): one wide
    # row, a column per key named `section.key` — the shape the single-record
    # kv parsers give. Otherwise the long key/value table.
    wide = (nr > 0 && !ntab)
    for (r = 1; r <= nr && wide; r++) {
        if (rkey[r] == "" || (rkey[r] in wseen)) wide = 0
        wseen[rkey[r]] = 1
    }
    if (wide) {
        for (r = 1; r <= nr; r++) {
            nm = rsec[r]; gsub(/ > /, ".", nm)
            nm = nm (nm == "" ? "" : ".") rkey[r]; gsub(/[ \t]+/, "_", nm)
            print nm " " rval[r]
        }
        exit
    }
    for (r = 1; r <= nr; r++) {
        if (anysec) print "entry" r ".section " rsec[r]
        if (r in rline) {
            i = rline[r]
            for (c = 1; c <= tcols[tabof[i]]; c++) print "entry" r "." tname[tabof[i], c] " " tw[i, c]
        } else {
            print "entry" r ".key " rkey[r]
            print "entry" r ".value " rval[r]
        }
        if (rep) print "entry" r ".block " rblk[r]
    }
    if (nr) print "total_entries " nr
}
'

strategy_detect () {
    local text="$1"
    _STRATEGY_CONFIDENCE=0
    # RESCUE ONLY (see header) — with two exceptions. A document sectioned by
    # `== NAME ==` banners is ranked (BANNER SECTIONS in the header). And a
    # report that holds a SIGN GRID (a `+feature` / `-feature` list laid out in columns, under a
    # banner and over `key: value` lines: `vim --version`) is ranked too. No
    # other parser reads that shape: a whitespace-table parser takes the grid
    # for a table (aligned-columns, 65) and glues the banner and the
    # key/value lines into its cells, at full coverage, so the coverage hold
    # never fires. The grid check is narrow (3+ lines of nothing but signed
    # names, 12+ of them), so the ordinary ranking only meets this parser on
    # that shape.
    local _rescue=0 _grid=1 _bnr=0
    [[ "${_FR_RESCUE:-0}" -eq 1 || "${_OPT_strategy:-}" == kv-report ]] && _rescue=1
    # PREFILTER (exact) for a banner document: a `== NAME ==` line holds
    # `== ` and ` ==`
    [[ "$text" == *"== "*" =="* ]] && _bnr=1
    if [[ $_rescue -eq 0 ]]; then
        # PREFILTER (exact): a sign grid needs a line opening with `+` / `-`
        # and a signed name after a blank
        [[ "$text" == *$'\n'[-+]* || "$text" == [-+]* ]] || _grid=0
        [[ "$text" == *[[:blank:]][-+][A-Za-z_]* ]] || _grid=0
        [[ $_grid -eq 1 || $_bnr -eq 1 ]] || return 1
    fi
    # (a banner document need not hold a single key line: its sections may
    # be plain text, a script, a list)
    [[ $_bnr -eq 1 || "$text" == *:* || "$text" == *" = "* ]] || return 1
    local _v _vb
    _v="$(printf '%s\n' "$text" | _KVR_MODE=detect LC_ALL=C awk "$_KVR_AWK")"
    _vb="${_v#* }"; _v="${_v%% *}"
    if [[ $_rescue -eq 0 ]]; then
        if [[ "$_vb" == banners ]]; then
            # (83: the section banners are a distinctive syntax — format-
            # specific tier — and with them in the text no other parser reads
            # the document whole: the lax shape parsers at 80 take a banner for
            # a data row, or a key/value parser drops it)
            _STRATEGY_CONFIDENCE=83
            _STRATEGY_CONFIDENCE_REASON="sections under == NAME == banners"
            return 0
        fi
        [[ "$_v" == grid ]] || return 1
        # (81: a distinctive syntax — format-specific tier — just above the
        # lax shape parsers at 80 that otherwise take it, indented-hierarchy
        # on the indented `file: "…"` lines)
        _STRATEGY_CONFIDENCE=81
        _STRATEGY_CONFIDENCE_REASON="key/value report with a +/- feature grid"
        return 0
    fi
    [[ "$_v" == yes || "$_v" == grid || "$_vb" == banners ]] || return 1
    _STRATEGY_CONFIDENCE=70
    _STRATEGY_CONFIDENCE_REASON="key/value report with list sections (coverage rescue)"
    return 0
}

strategy_extract () {
    local text="$1"
    printf '%s\n' "$text" | _KVR_MODE=extract LC_ALL=C awk "$_KVR_AWK"
}
