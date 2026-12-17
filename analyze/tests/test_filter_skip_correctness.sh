#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

################################################################################
## Tests for: a filtered run prints the full run's items, numbers included
## (ENV-126, then PV-059).
##
## ENV-126 gated `run_correlation_analyses`, `run_cramers_v` and
## `run_group_summaries` behind a `_will_keep_kind` check, skipping them when
## `--kinds` left their items out, and these tests compared the skipped run
## with an unskipped one (EF_FILTER_SKIP=0) modulo item numbers. But items
## are numbered as they are made, so skipping renumbered every later item:
## the data quality score was item 18 in a full report and 17 under
## `--kinds quality_score`, and a note citing an item number broke. PV-059
## removed the gate: every analysis runs, the filters only choose what is
## printed. So now a filtered run's output must be, line for line and number
## for number, the full run's items of those kinds.
################################################################################
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helpers.sh"

echo "Filtered-Run Correctness Tests (ENV-126, PV-059)"
echo "================================================"

# Pick a sample with enough columns to exercise correlation, group summaries,
# and Cramer's V — biostats has mixed numeric+categorical columns.
DATASET="$SAMPLES_DIR/biostats.csv"

# EF_FILTER_SKIP, the old escape hatch, must change nothing now.
_diff_skipped_vs_unskipped () {
    local desc="$1"
    shift
    local args=("$@")
    local skipped unskipped
    skipped=$(EF_FILTER_SKIP=1 bash "$MDA_SCRIPT" "${args[@]}" "$DATASET" 2>&1) \
        || { echo "  ASSERT FAILED: run failed for: $desc"; return 1; }
    unskipped=$(EF_FILTER_SKIP=0 bash "$MDA_SCRIPT" "${args[@]}" "$DATASET" 2>&1) \
        || { echo "  ASSERT FAILED: EF_FILTER_SKIP=0 run failed for: $desc"; return 1; }
    if [[ "$skipped" != "$unskipped" ]]; then
        echo "  ASSERT FAILED: $desc — EF_FILTER_SKIP changed the output"
        diff <(echo "$skipped") <(echo "$unskipped") | head -20 | sed 's/^/    /'
        return 1
    fi
    return 0
}

# A `--kinds X` run prints exactly the full run's items of kind X: the
# same numbers, titles and bodies, in the same order.
_compare_kept_item_bodies () {
    local desc="$1"
    shift
    local args=("$@")
    local filtered full kinds k
    filtered=$(bash "$MDA_SCRIPT" "${args[@]}" "$DATASET" 2>/dev/null) \
        || { echo "  ASSERT FAILED: filtered run failed for: $desc"; return 1; }
    full=$(bash "$MDA_SCRIPT" --all --format json "$DATASET" 2>/dev/null) \
        || { echo "  ASSERT FAILED: full run failed for: $desc"; return 1; }
    # the kinds asked for (the value after --kinds)
    for ((k=0; k<${#args[@]}; k++)); do
        [[ "${args[$k]}" == "--kinds" ]] && kinds="${args[$((k+1))]}"
    done
    # the full run's ids of those kinds, from its JSON
    local want="" kind id
    while IFS=$'\t' read -r id kind; do
        case ",$kinds," in *",$kind,"*) want+="$id " ;; esac
    done < <(grep -oE '"id":[0-9]+,"tag":"[A-Z]+","kind":"[a-z_]+"' <<< "$full" \
             | sed -E 's/"id":([0-9]+),"tag":"[A-Z]+","kind":"([a-z_]+)"/\1\t\2/')
    local got
    got=$(grep -oE '^[0-9]+\.' <<< "$filtered" | tr -d . | tr '\n' ' ')
    if [[ "$got" != "$want" ]]; then
        echo "  ASSERT FAILED: $desc — printed items $got, the full run's are $want"
        return 1
    fi
    # and the same text: the filtered run is the full plain run's items
    local full_plain
    full_plain=$(bash "$MDA_SCRIPT" --all "$DATASET" 2>/dev/null)
    local extra
    extra=$(LC_ALL=C comm -23 <(grep -v '^$' <<< "$filtered" | LC_ALL=C sort -u) \
                              <(grep -v '^$' <<< "$full_plain" | LC_ALL=C sort -u))
    if [[ -n "$extra" ]]; then
        echo "  ASSERT FAILED: $desc — kept-item text differs from the full run"
        head -10 <<< "$extra" | sed 's/^/    /'
        return 1
    fi
    return 0
}

test_default_run_unchanged () {
    # No filters — both runs should do the same work.
    _diff_skipped_vs_unskipped "default run (no filters)"
}

test_good_filter_unchanged () {
    _diff_skipped_vs_unskipped "--good filter" --good
}

test_all_filter_unchanged () {
    _diff_skipped_vs_unskipped "--all filter" --all
}

test_kinds_corr_only_unchanged () {
    # Cramer's V and group_summary, made before these, used to be skipped,
    # renumbering the correlation items.
    _compare_kept_item_bodies "--kinds corr_matrix,corr_pairs" --kinds corr_matrix,corr_pairs
}

test_kinds_threshold_only_unchanged () {
    # Monitor-mode shape: narrow --kinds. Correlation used to be skipped,
    # renumbering the quality score (PV-059's example).
    _compare_kept_item_bodies "--kinds quality_score,col_types" --kinds quality_score,col_types
}

test_kinds_drop_suggest_unchanged () {
    # drop_suggest reads CORR_VALUES from run_correlation_analyses.
    _compare_kept_item_bodies "--kinds drop_suggest" --kinds drop_suggest
}

test_tags_advanced_unchanged () {
    _diff_skipped_vs_unskipped "--tags ADVANCED" --tags ADVANCED
}

test_summary_unchanged () {
    _diff_skipped_vs_unskipped "--summary" --summary
}

test_mode_monitor_unchanged () {
    _diff_skipped_vs_unskipped "--mode monitor" --mode monitor
}

test_kinds_cramers_v_unchanged () {
    _compare_kept_item_bodies "--kinds cramers_v" --kinds cramers_v
}

test_drop_suggest_finds_high_corr_column () {
    # Direct regression for the dependency found when the gate existed:
    # edge.csv has a `measure` column highly correlated with another;
    # drop_suggest reads CORR_VALUES from the correlation analyses.
    local out
    out=$(EF_FILTER_SKIP=1 bash "$MDA_SCRIPT" --kinds drop_suggest "$SAMPLES_DIR/edge.csv" 2>&1) \
        || { echo "  ASSERT FAILED: edge.csv drop_suggest run failed"; return 1; }
    assert_contains "$out" "measure" "drop_suggest must still flag the high-corr column"
}

run_test "default run: EF_FILTER_SKIP changes nothing" test_default_run_unchanged
run_test "--good: EF_FILTER_SKIP changes nothing" test_good_filter_unchanged
run_test "--all: EF_FILTER_SKIP changes nothing" test_all_filter_unchanged
run_test "--tags ADVANCED: EF_FILTER_SKIP changes nothing" test_tags_advanced_unchanged
run_test "--summary: EF_FILTER_SKIP changes nothing" test_summary_unchanged
run_test "--mode monitor: EF_FILTER_SKIP changes nothing" test_mode_monitor_unchanged
run_test "--kinds corr_matrix,corr_pairs: the full run's items and numbers" test_kinds_corr_only_unchanged
run_test "--kinds quality_score,col_types: the full run's items and numbers" test_kinds_threshold_only_unchanged
run_test "--kinds drop_suggest: the full run's items and numbers" test_kinds_drop_suggest_unchanged
run_test "--kinds cramers_v: the full run's items and numbers" test_kinds_cramers_v_unchanged
run_test "drop_suggest finds high-corr col under --kinds (edge.csv)" test_drop_suggest_finds_high_corr_column

print_summary
