#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

################################################################################
## PV-058: provost stats must not draw false conclusions.
##
##   1. Identifier columns (--id-columns: provost's '#', capture and context
##      columns) are listed, never analysed; a sorted column alone is not a
##      time index -- the rows are a time series only when a column's
##      recorded type, its values or its name says time and it is in time
##      order, or the user says so (--timeseries, --time-column).
##   2. A threshold that fails, or cannot be read, is printed whatever
##      --kinds, --tags, the analysis list or --top-n keep; exit 1.
##   3. Min and max keep their full value, and thresholds compare it.
################################################################################
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helpers.sh"

echo "=== Stats conclusions (PV-058) ==="

TMPD="$(mktemp -d "${TMPDIR:-/tmp}/pv058.XXXXXX")"
trap 'rm -rf "$TMPD"' EXIT

# A provost-shaped dataset: '#' (sorted row id), capture, a context column,
# and two measurements.
printf '#\tcapture\thost\tlatency\tcount\n1\tc0001\tweb01\t12\t7\n2\tc0001\tweb01\t15\t3\n3\tc0002\tweb02\t11\t9\n4\tc0002\tweb02\t19\t4\n5\tc0003\tweb03\t13\t8\n6\tc0003\tweb03\t17\t2\n' > "$TMPD/ds.tsv"

########################################
## 1. identifiers and time series
########################################

test_id_columns_get_no_items () {
    local out
    out=$(run_mda --all --id-columns '#,capture,host' "$TMPD/ds.tsv" 2>/dev/null)
    assert_contains "$out" "#: identifier (not analysed)" "# is listed as an identifier" || return 1
    assert_contains "$out" "capture: identifier (not analysed)" "capture is listed as an identifier" || return 1
    assert_contains "$out" "host: identifier (not analysed)" "a context column is listed as an identifier" || return 1
    local titles
    titles=$(run_mda --list-items --id-columns '#,capture,host' "$TMPD/ds.tsv" 2>/dev/null)
    if grep -E ': (#|capture|host)$' <<< "$titles"; then
        echo "  ASSERT FAILED: an identifier column got an item of its own"; return 1
    fi
    assert_contains "$titles" "Summary stats: latency" "measurements are still analysed" || return 1
    # not in the correlation matrix either
    local corr
    corr=$(run_mda --kinds corr_matrix --id-columns '#,capture,host' "$TMPD/ds.tsv" 2>/dev/null)
    assert_not_contains "$corr" "#	" "# must not be in the correlation matrix" || return 1
    assert_contains "$corr" "latency" "the matrix still holds the measurements"
}

test_id_columns_without_flag_are_data () {
    # The engine on its own knows nothing of provost's columns: without
    # --id-columns, # is a number like any other (as before).
    local out
    out=$(run_mda --list-items "$TMPD/ds.tsv" 2>/dev/null)
    assert_contains "$out" "Summary stats: #" "without --id-columns # is numeric data"
}

test_sorted_id_is_not_a_time_series () {
    local out
    out=$(run_mda --id-columns '#,capture' "$TMPD/ds.tsv" 2>/dev/null)
    assert_not_contains "$out" "Time series" "a sorted # must not make a time series" || return 1
    assert_not_contains "$out" "Trend:" "no trend promoted to the default output" || return 1
    assert_not_contains "$out" "Monotonicity:" "no monotonicity promoted to the default output" || return 1
    # Nor does a sorted numeric column that is not an identifier.
    out=$(run_mda "$TMPD/ds.tsv" 2>/dev/null)
    assert_not_contains "$out" "Time series" "a sorted numeric column alone is not a time index"
}

test_id_columns_repeated_and_overridden () {
    local out
    out=$(run_mda --kinds col_types --id-columns '#' --id-columns capture "$TMPD/ds.tsv" 2>/dev/null)
    assert_contains "$out" "#: identifier" "first --id-columns kept" || return 1
    assert_contains "$out" "capture: identifier" "second --id-columns added" || return 1
    out=$(run_mda --kinds col_types --id-columns '#,capture' --numeric-columns '#' "$TMPD/ds.tsv" 2>/dev/null)
    assert_contains "$out" "#: numeric (forced via --numeric-columns)" "--numeric-columns wins over --id-columns"
}

test_id_columns_exact_name_first () {
    printf 'capture,Capture,v\nc1,10,1\nc2,20,2\nc3,15,3\n' > "$TMPD/cap.csv"
    local out
    out=$(run_mda --kinds col_types --id-columns capture "$TMPD/cap.csv" 2>/dev/null)
    assert_contains "$out" "capture: identifier" "the exact name is an identifier" || return 1
    assert_contains "$out" "Capture: numeric" "a column differing only in case stays data"
}

test_id_columns_unknown_name_fails () {
    local out code=0
    out=$(run_mda --id-columns nosuch "$TMPD/ds.tsv" 2>&1) || code=$?
    [[ $code -ne 0 ]] || { echo "  ASSERT FAILED: an unknown --id-columns name must fail"; return 1; }
    assert_contains "$out" "--id-columns references unknown column 'nosuch'" "names the bad column"
}

test_identifier_not_suggested_for_drop () {
    # capture and host repeat each other (one host per capture); host is
    # blank on some rows: neither may be suggested as a drop.
    printf '#,capture,host,v\n1,c1,,5\n2,c1,,9\n3,c2,web,7\n4,c2,web,1\n5,c3,,3\n' > "$TMPD/drop.csv"
    local out
    out=$(run_mda --kinds drop_suggest --id-columns '#,capture,host' "$TMPD/drop.csv" 2>/dev/null)
    assert_not_contains "$out" "host:" "an identifier is not suggested for dropping" || return 1
    assert_not_contains "$out" "capture:" "an identifier is not a duplicate column to drop"
}

test_iso_dates_in_order_make_a_time_series () {
    printf 'when,load\n2026-11-01,3\n2026-11-02,5\n2026-11-03,4\n2026-11-04,8\n2026-11-05,9\n' > "$TMPD/iso.csv"
    local out
    out=$(run_mda "$TMPD/iso.csv" 2>/dev/null)
    assert_contains "$out" "Time series: yes (when, ISO-8601 dates or times, is in time order)" "ISO dates in order make a time series" || return 1
    assert_contains "$out" "Trend: load" "and promote the trend to GOOD"
}

test_iso_dates_out_of_order_do_not () {
    printf 'when,load\n2026-11-03,3\n2026-11-01,5\n2026-11-04,4\n2026-11-02,8\n' > "$TMPD/iso2.csv"
    local out
    out=$(run_mda "$TMPD/iso2.csv" 2>/dev/null)
    assert_not_contains "$out" "Time series" "dates out of order are not a time index"
}

test_recorded_datetime_makes_a_time_series () {
    # Not ISO (slashes), so only the recorded type says time.
    printf 'day,load\n2026/11/01,3\n2026/11/02,5\n2026/11/03,4\n2026/11/04,8\n' > "$TMPD/dt.csv"
    printf 'column\ttype\nday\tdatetime\nload\tinteger\n' > "$TMPD/dt.types"
    local out
    out=$(run_mda --column-types "$TMPD/dt.types" "$TMPD/dt.csv" 2>/dev/null)
    assert_contains "$out" "Time series: yes (day, recorded as datetime, is in time order)" "a recorded datetime column in order" || return 1
    out=$(run_mda "$TMPD/dt.csv" 2>/dev/null)
    assert_not_contains "$out" "Time series" "the same values with no type recorded say nothing"
}

test_time_name_numeric_sorted () {
    printf 'timestamp,load\n1700000000,3\n1700000060,5\n1700000120,4\n1700000180,8\n1700000240,2\n' > "$TMPD/ts.csv"
    local out
    out=$(run_mda "$TMPD/ts.csv" 2>/dev/null)
    assert_contains "$out" "Time series: yes (timestamp, named as a time, is in time order)" "a sorted 'timestamp' column" || return 1
    # A duration's name does not say time: a profiler sorts by time.
    printf 'time,calls\n9.5,3\n7.25,5\n3.5,4\n1.25,8\n0.5,2\n' > "$TMPD/dur.csv"
    out=$(run_mda "$TMPD/dur.csv" 2>/dev/null)
    assert_not_contains "$out" "Time series" "a sorted 'time' (a duration) is not a time index"
}

test_time_column_flag () {
    local out code=0
    out=$(run_mda --time-column count "$TMPD/ds.tsv" 2>/dev/null)
    assert_contains "$out" "Time series: yes (--time-column count)" "the user names the time index" || return 1
    assert_contains "$out" "Trend: latency" "and trends are promoted" || return 1
    out=$(run_mda --time-column nosuch "$TMPD/ds.tsv" 2>&1) || code=$?
    [[ $code -ne 0 ]] || { echo "  ASSERT FAILED: an unknown --time-column must fail"; return 1; }
    assert_contains "$out" "--time-column references unknown column 'nosuch'" "names the bad column"
}

########################################
## 2. a failed threshold is always shown
########################################

test_failed_threshold_shown_by_default () {
    local out code=0
    out=$(run_mda --threshold "Index>50" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: exit must be 1, got $code"; return 1; }
    assert_contains "$out" "Threshold check FAILED: Index>50" "the failure is printed at the default level" || return 1
    assert_contains "$out" "Verdict: FAIL (Index: min 1 is not > 50)" "with the column, the condition and the value" || return 1
    assert_contains "$out" "0/1 checks passed, 1 failed" "and the summary"
}

test_unreadable_threshold_shown_by_default () {
    local out code=0
    out=$(run_mda --threshold "nosuch>1" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: exit must be 1, got $code"; return 1; }
    assert_contains "$out" "Threshold check FAILED: nosuch>1" "an unknown column is printed" || return 1
    assert_contains "$out" "Column 'nosuch' not found" "saying why" || return 1
    code=0
    out=$(run_mda --threshold "Index>abc" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: a non-numeric value must exit 1, got $code"; return 1; }
    assert_contains "$out" "the value 'abc' is not a number" "a non-numeric value is unreadable" || return 1
    code=0
    out=$(run_mda --threshold "Index>1)" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: a stray ')' must exit 1, got $code"; return 1; }
    assert_contains "$out" "Unexpected ')'" "a stray ')' is not silently ignored"
}

test_failed_threshold_shown_whatever_the_filter () {
    local args out code
    for args in "--kinds summary" "--tags ADVANCED" "--good" "--all" "--top-n 1" "--top-n 0"; do
        code=0
        # shellcheck disable=SC2086
        out=$(run_mda $args --threshold "Index>50" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
        [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: $args: exit must be 1, got $code"; return 1; }
        assert_contains "$out" "Threshold check FAILED: Index>50" "shown with $args" || return 1
    done
    code=0
    out=$(run_mda --threshold "Index>50" "$SAMPLES_DIR/trees.csv" 1,2 2>/dev/null) || code=$?
    assert_contains "$out" "Threshold check FAILED: Index>50" "shown with an analysis list" || return 1
    code=0
    out=$(run_mda --kinds summary --format json --threshold "nosuch>1" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: json: exit must be 1, got $code"; return 1; }
    assert_contains "$out" '"title":"Threshold check FAILED: nosuch>1"' "in JSON output too"
}

test_failed_threshold_keeps_its_place () {
    # In an in-order selection the forced items go in at their number.
    local out
    out=$(run_mda --kinds summary --threshold "Index>50" "$SAMPLES_DIR/trees.csv" 2>/dev/null)
    local ids
    ids=$(grep -oE '^[0-9]+\.' <<< "$out" | tr -d . | tr '\n' ' ')
    local sorted
    sorted=$(tr ' ' '\n' <<< "$ids" | grep . | sort -n | tr '\n' ' ')
    [[ "$ids" == "$sorted" ]] || { echo "  ASSERT FAILED: items out of order: $ids"; return 1; }
}

test_passing_threshold_not_forced () {
    local out code=0
    out=$(run_mda --kinds summary --threshold "Index>0" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    assert_exit_zero "$code" "a passing threshold exits 0" || return 1
    assert_not_contains "$out" "Threshold check" "a passing threshold is filtered like any item"
}

test_failed_threshold_not_promoted_by_mode () {
    local out code=0
    out=$(run_mda --mode monitor --summary --threshold "Index>50" "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: exit must be 1, got $code"; return 1; }
    assert_contains "$out" "[DIAGNOSTIC] Threshold check FAILED: Index>50" "monitor mode leaves a failure a failure" || return 1
    assert_contains "$out" "Thresholds: 1 of 1 check(s) FAILED" "the summary counts it as failed"
}

########################################
## 3. full precision
########################################

test_big_integer_threshold_full_value () {
    printf 'id,big\n1,1234567890000\n2,1234567890123\n' > "$TMPD/big.csv"
    local out code=0
    out=$(run_mda --threshold 'big<=1234567890999' "$TMPD/big.csv" 2>/dev/null) || code=$?
    assert_exit_zero "$code" "big<=1234567890999 passes on a max of 1234567890123" || return 1
    assert_contains "$out" "Max:  1234567890123 (PASS)" "the threshold shows the full max" || return 1
    code=0
    out=$(run_mda --threshold 'big>1234567890001' "$TMPD/big.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: big>1234567890001 must fail on a min of 1234567890000"; return 1; }
    assert_contains "$out" "min 1234567890000 is not > 1234567890001" "the failure gives the full value"
}

test_min_max_print_in_full () {
    printf 'big,small\n1234567890000,0.1\n12345678901234567890,8.3\n-5,0.25\n' > "$TMPD/full.csv"
    local out
    out=$(run_mda --kinds summary "$TMPD/full.csv" 2>/dev/null)
    assert_contains "$out" "Min: -5" "integer min as read" || return 1
    assert_contains "$out" "Max: 12345678901234567890" "a 20-digit integer prints in full" || return 1
    assert_contains "$out" "Min: 0.1" "a decimal in its shortest exact form" || return 1
    assert_contains "$out" "Max: 8.3" "8.3, not 8.3000000000000007" || return 1
    assert_not_contains "$out" "e+" "no %g exponent form"
}

test_compare_min_max_full () {
    printf 'big\n1234567890000\n1234567890123\n' > "$TMPD/a.csv"
    printf 'big\n1234567890001\n1234567890124\n' > "$TMPD/b.csv"
    local out
    out=$(run_mda --kinds compare --compare "$TMPD/a.csv" "$TMPD/b.csv" 2>/dev/null)
    assert_contains "$out" "	1234567890000	1234567890123	" "the compare table keeps the full min and max" || return 1
    assert_contains "$out" "	1234567890001	1234567890124	" "...for each dataset" || return 1
    assert_not_contains "$out" "e+12" "no %g rounding in the compare table"
}

run_test "identifier columns get no items of their own" test_id_columns_get_no_items
run_test "without --id-columns, # is data as before" test_id_columns_without_flag_are_data
run_test "a sorted # (or any sorted column) is not a time series" test_sorted_id_is_not_a_time_series
run_test "--id-columns repeats; --numeric-columns wins" test_id_columns_repeated_and_overridden
run_test "--id-columns matches the exact name first" test_id_columns_exact_name_first
run_test "--id-columns with an unknown name fails" test_id_columns_unknown_name_fails
run_test "identifiers are not suggested as drops" test_identifier_not_suggested_for_drop
run_test "ISO dates in order make a time series" test_iso_dates_in_order_make_a_time_series
run_test "ISO dates out of order do not" test_iso_dates_out_of_order_do_not
run_test "a recorded datetime column in order makes a time series" test_recorded_datetime_makes_a_time_series
run_test "a sorted 'timestamp' is a time index, a sorted 'time' is not" test_time_name_numeric_sorted
run_test "--time-column names the time index" test_time_column_flag
run_test "a failed threshold is shown at the default level, exit 1" test_failed_threshold_shown_by_default
run_test "an unreadable threshold is shown at the default level, exit 1" test_unreadable_threshold_shown_by_default
run_test "a failed threshold is shown whatever the filter" test_failed_threshold_shown_whatever_the_filter
run_test "a forced threshold item keeps its place" test_failed_threshold_keeps_its_place
run_test "a passing threshold is filtered as usual" test_passing_threshold_not_forced
run_test "--mode monitor does not promote a failed threshold" test_failed_threshold_not_promoted_by_mode
run_test "big<=1234567890999 passes on a max of 1234567890123" test_big_integer_threshold_full_value
run_test "min and max print in full" test_min_max_print_in_full
run_test "--compare keeps full min and max" test_compare_min_max_full

print_summary
