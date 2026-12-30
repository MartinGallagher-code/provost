#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

################################################################################
## Small faults in the extract engine (PV-065), each reproduced on 2.28.1:
##   1. equals padded its keys: an aligned `a        = 1` gave the key
##      `a_______` (every space became `_`, one stripped at each end);
##   2. `== NAME ==` section banners were dropped, and every section's name
##      with them, while coverage still said 100%: two or more are now kept
##      and kv-report reads the document, the name in a `section` column;
##   3. iperf3's `0.00-1.00` interval typed as a version (`_RE_VER`);
##   4. `explain` on an empty input ran every detector on nothing
##      (help-columns divided by its zero line count, fatal under gawk and
##      BSD awk) and exited 0; and explain's exit status was the last test's;
##   5. (an unknown --command changing the winner: test_command.sh).
## The samples and goldens: samples/equals/aligned.txt and
## samples/kv-report/banner-sections.txt (verify_strategy_outputs.sh).
################################################################################

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/helpers.sh"

echo ""
echo "========================================"
echo "Engine Fault Tests (keys, banners, types, explain)"
echo "========================================"

T="$(mktemp -d "${TMPDIR:-/tmp}/engine_faults.XXXXXX")"
CORPUS="$SCRIPT_DIR/../../tests/corpus/inputs"
ENGINE_DIR="$(dirname "$PROVOST_EXTRACT_SCRIPT")"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../../transform/melt.sh"

_winner () {
    run_extract --emit-meta -f tsv --max-strategies 1 "$@" 2>&1 >/dev/null \
        | awk -F'\t' '/^__EXTRACT_META__/ { print $2 }'
}
_meta () {
    run_extract --emit-meta -f tsv --max-strategies 1 "$@" 2>&1 >/dev/null \
        | awk -F'\t' '/^__EXTRACT_META__/ { print $2 " " $3 " " $4 }'
}
_tidy () { _core_melt_tidy "$(run_extract -f tsv --max-strategies 1 "$@" 2>/dev/null)"; }

# ---- 1. equals: keys trimmed of their padding ---------------------------------

test_equals_aligned_keys () {
    local f="$SAMPLES_DIR/equals/aligned.txt" out
    out="$(run_extract -r -s equals "$f" 2>/dev/null)"
    assert_contains "$out" "	a 1" "an aligned 'a        = 1' is the key 'a'"
    assert_contains "$out" "	kernel.pid_max 4194304" "a dotted key keeps its dots, not its padding"
    assert_contains "$out" "	Listen_Address 0.0.0.0" "inner spaces still become _"
    assert_contains "$out" "	log_level info" "tab padding is trimmed too"
    assert_not_contains "$out" "__" "no key carries padding as underscores"
    assert_eq "equals" "$(_winner "$f")" "the aligned listing is equals'"
    # the BIG (awk) path gives the same keys
    assert_eq "$out" "$(_FR_BIG_BYTES=0 run_extract -r -s equals "$f" 2>/dev/null)" "awk path: the same output"
}

test_equals_key_edges () {
    printf '%s\n' '_=/usr/bin/env' '__pycache_dir = /tmp/pyc' "$(printf 'k%-60s= padded past fifty' '')" \
        '  *   bullet   = item' > "$T/edges.txt"
    local out
    out="$(run_extract -r -s equals "$T/edges.txt" 2>/dev/null)"
    assert_contains "$out" "	_ /usr/bin/env" "a key that is a real '_' keeps it"
    assert_contains "$out" "	__pycache_dir /tmp/pyc" "real leading underscores stay"
    assert_contains "$out" "	k padded past fifty" "a short key padded past 50 columns is kept, trimmed"
    assert_contains "$out" "	bullet item" "a bulleted, padded key"
    assert_eq "$out" "$(_FR_BIG_BYTES=0 run_extract -r -s equals "$T/edges.txt" 2>/dev/null)" "awk path: the same output"
}

# ---- 2. `== NAME ==` banners: the names kept ---------------------------------

test_banner_sections_named () {
    local f="$CORPUS/apptainer-inspect.txt" out
    assert_eq "kv-report 83 100" "$(_meta "$f")" "apptainer inspect: kv-report, every line covered"
    assert_eq "kv-report" "$(_winner --generic "$f")" "...in --generic too"
    out="$(_tidy "$f")"
    assert_eq "n	section	key	value" "$(head -1 <<< "$out")" "a section column"
    assert_contains "$out" "1	labels	org.label-schema.build-date	2026-07-01T10:00:00Z" "a labels row names its section"
    assert_contains "$out" "4	runscript		python3 /opt/train.py" "a runscript row names its section"
    out="$(_tidy "$SAMPLES_DIR/kv-report/banner-sections.txt")"
    assert_eq "4" "$(awk -F'\t' '$1 != "n" { s[$2] = 1 } END { for (k in s) n++; print n }' <<< "$out")" "four sections, four names"
    # one record: the section is in each column's name
    printf '== labels ==\na: 1\nb: 2\n== env ==\nc: 3\nd: 4\n' > "$T/two.txt"
    out="$(_tidy "$T/two.txt")"
    assert_eq "labels.a	labels.b	env.c	env.d" "$(head -1 <<< "$out")" "a one-record document: section.key columns"
    # the BIG (awk) preprocessing path keeps them too
    assert_eq "$(_tidy "$f")" "$(_FR_BIG_BYTES=0 _tidy "$f")" "awk path: the same tidy output"
}

# A banner section that is a table keeps its columns (PV-071): every row was
# one cell, `value`, at a coverage of 100%.
test_banner_table_sections () {
    local f="$SAMPLES_DIR/kv-report/banner-tables.txt" out
    assert_eq "kv-report 83 100" "$(_meta "$f")" "titled tables: kv-report, every line covered"
    out="$(_tidy "$f")"
    assert_eq "n	section	NODE	SLOTS	POPULATED	SIZE_GIB	STATUS	BIOS	BMC	NIC_FW" "$(head -1 <<< "$out")" "the tables' columns, beside the section"
    assert_contains "$out" "3	MEMORY	tern03	24	22	352	WARN" "a memory row, cell by cell"
    assert_contains "$out" "6	FIRMWARE	tern03				WARN	1.9.1	1.40	22.39.1002" "a firmware row leaves the other table's columns empty"
    assert_eq "$out" "$(_FR_BIG_BYTES=0 _tidy "$f")" "awk path: the same tidy output"
    # words one blank apart, and tabs
    tr -s ' ' < "$f" > "$T/squeezed.txt"
    assert_eq "$out" "$(_tidy "$T/squeezed.txt")" "columns one blank apart: the same"
    sed '/==/!s/  */\t/g' "$f" > "$T/tabs.txt"
    assert_eq "$out" "$(_tidy "$T/tabs.txt")" "columns divided by tabs: the same"
    # each table alone, in --multi
    assert_contains "$(run_extract --multi -f tsv --max-strategies 1 "$f" 2>/dev/null)" "entry1.SIZE_GIB" "--multi: the columns too"
}

test_banner_mixed_sections () {
    local f="$SAMPLES_DIR/kv-report/banner-mixed.txt" out
    out="$(_tidy "$f")"
    assert_eq "n	section	key	value	ID	GPU	MEM	STATE" "$(head -1 <<< "$out")" "key/value and table sections together"
    assert_contains "$out" "1	HOST	Name	tern01" "a key/value section reads as before"
    assert_contains "$out" "4	GPUS			1	NVIDIA H100		no reading" "a cell with a blank in it, and an empty one"
    assert_contains "$out" "6	STARTUP		modprobe nvidia now" "a script is not a table"
    # nor are lines that only repeat their first word, or a list of words
    printf '== a ==\nexport A 1\nexport B 2\nexport C 3\n== b ==\nred green\nblue pink\nblack white\n' > "$T/not.txt"
    assert_eq "n	section	key	value" "$(_tidy "$T/not.txt" | head -1)" "no header, no table"
}

test_lone_banner_still_dropped () {
    local f="$CORPUS/kube-bench-summary.txt" out
    out="$(_tidy "$f")"
    assert_not_contains "$out" "== Summary ==" "a lone banner is decoration: dropped"
    assert_eq "text-lines" "$(_winner "$f")" "...and the parse is as before"
    assert_not_contains "$(_tidy "$CORPUS/tinymembench.txt")" "Memory bandwidth" "a framed title banner: dropped"
    assert_eq "$out" "$(_FR_BIG_BYTES=0 _tidy "$f")" "awk path: the same tidy output"
    # in --multi, a block opened by its banner keeps the name
    printf '== labels ==\na: 1\nb: 2\n\n== env ==\nc: 3\nd: 4\n' > "$T/blocks.txt"
    out="$(run_extract --multi -f tsv --max-strategies 1 "$T/blocks.txt" 2>/dev/null)"
    assert_contains "$out" "kv-report" "--multi: the banner blocks are kv-report's"
    assert_contains "$out" "labels.a" "--multi: the section names are kept"
}

# ---- 3. a range of two decimals is not a version ------------------------------

_ctype_of () {  # CELL... -> one ctype letter a line
    printf 'BEGIN { cons_init() } { print ctype($0) }\n' > "$T/ct.awk"
    printf '%s\n' "$@" | LC_ALL=C awk -f "$ENGINE_DIR/lib/_ctype.awk" -f "$T/ct.awk"
}

test_ranges_are_not_versions () {
    assert_eq "O O O" "$(_ctype_of 0.00-1.00 10.00-11.00 0.0-5.0 | tr '\n' ' ' | sed 's/ $//')" "iperf3 intervals: digits and punctuation"
    assert_eq "V V V V V V V V" "$(_ctype_of 1.2.3 2.28.1-rc1 v1.0 1.2.3-rc1 5.7-0.5 2.34-60.el9 0.5-1.25 1.0-1 | tr '\n' ' ' | sed 's/ $//')" \
        "versions stay versions (a smaller second number, mixed precision, more parts)"
    # provost's column types: the interval column is text
    # shellcheck source=/dev/null
    source "$SCRIPT_DIR/../../transform/types.sh"
    assert_eq "text version" "$(printf '%s\n' 0.00-1.00 2.28.1-rc1 | LC_ALL=C _core_types_leaf | tr '\n' ' ' | sed 's/ $//')" "kinds: text, version"
    local out
    out="$(_tidy "$CORPUS/iperf3.txt")"
    assert_eq "interval" "$(head -1 <<< "$out" | cut -f2)" "iperf3-intervals' interval column"
    local cons
    cons="$(run_extract --emit-meta -f tsv --max-strategies 1 "$CORPUS/iperf3.txt" 2>&1 >/dev/null | awk -F'\t' '/^__EXTRACT_META__/ { print $5 }')"
    assert_eq "100" "$cons" "iperf3's columns stay consistent"
}

# ---- 4. explain on an empty input --------------------------------------------

test_explain_empty_input () {
    : > "$T/empty.txt"
    printf '\n\n\n' > "$T/nl.txt"
    printf '  \t\n \n' > "$T/blank.txt"
    local f rc err
    for f in empty nl blank; do
        rc=0; err="$(run_extract explain "$T/$f.txt" 2>&1 >/dev/null)" || rc=$?
        assert_eq "1" "$rc" "explain $f: exits 1, as stdin does for no data"
        assert_contains "$err" "The input is empty" "explain $f: says it is empty"
        assert_not_contains "$err" "division by zero" "explain $f: no detector divides by zero"
    done
    rc=0; err="$(printf '\n\n' | run_extract explain 2>&1 >/dev/null)" || rc=$?
    assert_eq "1" "$rc" "explain of blank stdin: exits 1"
    assert_contains "$err" "No data received on stdin" "...with the stdin message"
    # help-columns itself: no division on an empty text (fatal under gawk)
    err="$(bash -c 'source "$1/lib/_log.sh"; source "$1/lib/_helpers.sh"; source "$1/strategies/delimited/help-columns.sh"
        strategy_detect "" || true' _ "$ENGINE_DIR" 2>&1)"
    assert_eq "" "$err" "help-columns detects on an empty text without an awk error"
}

test_explain_exit_status () {
    local f rc
    for f in iperf3 df-h netstat-anp apptainer-inspect; do
        rc=0; run_extract explain "$CORPUS/$f.txt" >/dev/null 2>&1 || rc=$?
        assert_eq "0" "$rc" "explain $f: exits 0 when it reports"
    done
}

run_test "faults: equals trims aligned keys" test_equals_aligned_keys
run_test "faults: equals key edges" test_equals_key_edges
run_test "faults: == NAME == sections keep their names" test_banner_sections_named
run_test "faults: == NAME == sections that are tables keep their columns" test_banner_table_sections
run_test "faults: == NAME == sections of several shapes" test_banner_mixed_sections
run_test "faults: a lone == banner is still dropped" test_lone_banner_still_dropped
run_test "faults: a range of two decimals is not a version" test_ranges_are_not_versions
run_test "faults: explain on an empty input" test_explain_empty_input
run_test "faults: explain's exit status" test_explain_exit_status

rm -rf "$T"
print_summary
