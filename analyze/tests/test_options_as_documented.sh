#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

################################################################################
## PV-059: the analyze engine's options do what its help says.
##
##   1. --max-group-unique takes effect; the help gives the real default (10).
##   2. --max-groups is described as what it limits (groups per summary).
##   3. Repeated --threshold flags combine with AND, as the help now says.
##   4. A threshold can name a column with round brackets: time(ms)>0.
##   5. Item numbers are the same whatever --kinds / --tags keep.
##   6. Saved profiles go to the user's config directory, never the engine's.
##   7. --column-types reads any readable file (/dev/null, a pipe).
################################################################################
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helpers.sh"

echo "=== Options as documented (PV-059) ==="

TMPD="$(mktemp -d "${TMPDIR:-/tmp}/pv059.XXXXXX")"
trap 'rm -rf "$TMPD"' EXIT

# A categorical column with 12 distinct values, and a measurement.
{
    echo "site,load"
    for s in a b c d e f g h i j k l; do echo "$s,1"; echo "$s,3"; done
} > "$TMPD/sites.csv"

########################################
## 1. --max-group-unique
########################################

test_max_group_unique_default_is_10 () {
    local out err
    out=$(run_mda "$TMPD/sites.csv" 2>"$TMPD/err")
    err=$(cat "$TMPD/err")
    assert_contains "$err" "exceeding MAX_GROUP_UNIQUE=10" "12 distinct values exceed the default of 10" || return 1
    assert_not_contains "$out" "Group summary: site" "so no group summary"
}

test_max_group_unique_takes_effect () {
    local out err
    out=$(run_mda --max-group-unique 20 "$TMPD/sites.csv" 2>"$TMPD/err")
    err=$(cat "$TMPD/err")
    assert_not_contains "$err" "exceeding MAX_GROUP_UNIQUE" "--max-group-unique 20 is not overwritten" || return 1
    assert_contains "$out" "Group summary: site" "a group summary for the 12-value column" || return 1
    out=$(run_mda --max-group-unique 5 --max-group-unique 20 "$TMPD/sites.csv" 2>/dev/null)
    assert_contains "$out" "Group summary: site" "the later flag wins" || return 1
    out=$(run_mda --categorical-unique-max 20 "$TMPD/sites.csv" 2>/dev/null)
    assert_contains "$out" "Group summary: site" "--categorical-unique-max is the same setting" || return 1
    out=$(run_mda --max-group-unique 20 --categorical-unique-max 5 "$TMPD/sites.csv" 2>/dev/null)
    assert_not_contains "$out" "Group summary: site" "...and the later of the two wins" || return 1
    out=$(CATEGORICAL_UNIQUE_MAX=20 run_mda "$TMPD/sites.csv" 2>/dev/null)
    assert_contains "$out" "Group summary: site" "CATEGORICAL_UNIQUE_MAX still sets the default" || return 1
    out=$(CATEGORICAL_UNIQUE_MAX=20 run_mda --max-group-unique 5 "$TMPD/sites.csv" 2>/dev/null)
    assert_not_contains "$out" "Group summary: site" "...and a flag beats it"
}

test_max_group_unique_rejects_non_integer () {
    local out code=0
    out=$(run_mda --max-group-unique lots "$TMPD/sites.csv" 2>&1) || code=$?
    [[ $code -ne 0 ]] || { echo "  ASSERT FAILED: a non-integer must be refused"; return 1; }
    assert_contains "$out" "requires a non-negative integer" "says what it needs"
}

test_help_gives_real_defaults () {
    local out
    out=$(run_mda --help)
    assert_contains "$out" "(default: 10; also --categorical-unique-max)" "the real --max-group-unique default" || return 1
    assert_not_contains "$out" "(default: 12)" "not the old 12" || return 1
    assert_contains "$out" "Max groups shown in each group summary" "--max-groups says what it limits" || return 1
    assert_not_contains "$out" "Max group-by columns" "not the old description"
}

########################################
## 2. --max-groups
########################################

test_max_groups_caps_groups_per_summary () {
    local out err
    out=$(run_mda --max-group-unique 20 --max-groups 3 --kinds group_summary "$TMPD/sites.csv" 2>"$TMPD/err")
    err=$(cat "$TMPD/err")
    local n
    n=$(grep -c '(n=' <<< "$out")
    [[ "$n" -eq 3 ]] || { echo "  ASSERT FAILED: --max-groups 3 should show 3 groups, got $n"; return 1; }
    assert_contains "$err" "only showing top MAX_GROUPS=3" "and says so"
}

########################################
## 3. repeated --threshold is AND
########################################

test_repeated_threshold_is_and () {
    local out code=0
    printf 'val\n5\n10\n' > "$TMPD/val.csv"
    out=$(run_mda --threshold 'val>1000' --threshold 'val>0' "$TMPD/val.csv" 2>/dev/null) || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: one failing --threshold of two must exit 1 (AND), got $code"; return 1; }
    assert_contains "$out" "1/2 checks passed, 1 failed" "each is checked on its own" || return 1
    code=0
    run_mda --threshold 'val>1' --threshold 'val<100' "$TMPD/val.csv" >/dev/null 2>&1 || code=$?
    assert_exit_zero "$code" "both passing exits 0" || return 1
    local help
    help=$(run_mda --help)
    assert_contains "$help" "every --threshold must" "the help says AND" || return 1
    assert_not_contains "$help" "combine with OR" "not OR"
}

########################################
## 4. round brackets in column names
########################################

test_threshold_bracket_column_names () {
    local out code=0
    printf 'time(ms),rate (1/s)\n12,3\n15,4\n' > "$TMPD/units.csv"
    out=$(run_mda --threshold 'time(ms)>0' "$TMPD/units.csv" 2>/dev/null) || code=$?
    assert_exit_zero "$code" "time(ms)>0 passes" || return 1
    assert_contains "$out" "Threshold: time(ms) > 0" "the whole name is the column" || return 1
    code=0
    run_mda --threshold 'rate (1/s) >= 3' "$TMPD/units.csv" >/dev/null 2>&1 || code=$?
    assert_exit_zero "$code" "a bracketed name after a space, spaces round the operator" || return 1
    code=0
    run_mda --threshold 'time(ms)>13' "$TMPD/units.csv" >/dev/null 2>&1 || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: time(ms)>13 must fail (min 12)"; return 1; }
    # trees.csv's own unit columns
    code=0
    run_mda --threshold 'Volume(ft^3)>5 AND Girth (in)>=8.3' "$SAMPLES_DIR/trees.csv" >/dev/null 2>&1 || code=$?
    assert_exit_zero "$code" "trees.csv's bracketed columns, composed with AND"
}

test_threshold_grouping_still_works () {
    local out code=0
    out=$(run_mda --all --threshold '(Index<0 OR Index>=1) AND Index<=31' "$SAMPLES_DIR/trees.csv" 2>/dev/null) || code=$?
    assert_exit_zero "$code" "a group still groups" || return 1
    assert_contains "$out" "Verdict: PASS" "and passes" || return 1
    code=0
    run_mda --threshold '(time(ms)>0 OR time(ms)<0)AND(time(ms)<100)' "$TMPD/units.csv" >/dev/null 2>&1 || code=$?
    assert_exit_zero "$code" "bracketed names inside groups, AND( with no space" || return 1
    code=0
    run_mda --threshold '(Index<0 OR Index<1) AND Index<=31' "$SAMPLES_DIR/trees.csv" >/dev/null 2>&1 || code=$?
    [[ $code -eq 1 ]] || { echo "  ASSERT FAILED: a failing group must fail"; return 1; }
}

########################################
## 5. stable item numbers
########################################

# Every item a filtered run prints is the full run's item: same number,
# same title, same body.
_same_as_full_run () {
    local file="$1"; shift
    local full filtered
    full=$(run_mda --all "$file" 2>/dev/null)
    filtered=$(run_mda "$@" "$file" 2>/dev/null)
    [[ -n "$filtered" ]] || { echo "  ASSERT FAILED: $*: printed nothing"; return 1; }
    local line
    while IFS= read -r line; do
        [[ "$line" =~ ^[0-9]+\.\  ]] || continue
        if ! grep -qxF -- "$line" <<< "$full"; then
            echo "  ASSERT FAILED: $*: '$line' is not that item in the full run"
            return 1
        fi
    done <<< "$filtered"
    # bodies too: every line the filtered run prints is in the full run
    local a b extra
    a=$(grep -v '^$' <<< "$filtered" | LC_ALL=C sort -u)
    b=$(grep -v '^$' <<< "$full" | LC_ALL=C sort -u)
    extra=$(LC_ALL=C comm -23 <(echo "$a") <(echo "$b"))
    if [[ -n "$extra" ]]; then
        echo "  ASSERT FAILED: $*: an item's body differs from the full run's"
        head -5 <<< "$extra" | sed 's/^/    /'
        return 1
    fi
}

test_item_numbers_stable_under_kinds () {
    local ds="$SAMPLES_DIR/biostats.csv" k
    for k in quality_score col_types group_summary corr_matrix cramers_v noisy "quality_score,col_types"; do
        _same_as_full_run "$ds" --kinds "$k" || return 1
    done
    _same_as_full_run "$ds" --tags ADVANCED || return 1
    _same_as_full_run "$ds" --good || return 1
    _same_as_full_run "$SAMPLES_DIR/edge.csv" --kinds drop_suggest
}

test_quality_score_number_matches_list_items () {
    local ds="$SAMPLES_DIR/biostats.csv" listed filtered
    listed=$(run_mda --list-items "$ds" 2>/dev/null | awk '$0 ~ /quality_score/ {print $1}')
    filtered=$(run_mda --kinds quality_score "$ds" 2>/dev/null | grep -oE '^[0-9]+' | head -1)
    [[ -n "$listed" && "$listed" == "$filtered" ]] || {
        echo "  ASSERT FAILED: quality score is item $listed in the menu but $filtered under --kinds"; return 1; }
}

########################################
## 6. saved profiles
########################################

test_profile_default_is_user_config () {
    local before after code=0
    before=$(ls -A "$SCRIPT_DIR/../profiles" 2>/dev/null)
    XDG_CONFIG_HOME="$TMPD/xdg" run_mda --save pv059 "$SAMPLES_DIR/trees.csv" 1,2 >/dev/null 2>"$TMPD/err" || code=$?
    assert_exit_zero "$code" "--save works" || return 1
    [[ -f "$TMPD/xdg/provost/profiles/pv059.profile" ]] || {
        echo "  ASSERT FAILED: no profile under \$XDG_CONFIG_HOME/provost/profiles"; ls -R "$TMPD/xdg" 2>&1; return 1; }
    after=$(ls -A "$SCRIPT_DIR/../profiles" 2>/dev/null)
    [[ "$before" == "$after" ]] || { echo "  ASSERT FAILED: --save wrote into the engine's own directory"; return 1; }
    assert_contains "$(cat "$TMPD/err")" "to $TMPD/xdg/provost/profiles" "says where" || return 1
    local out
    out=$(XDG_CONFIG_HOME="$TMPD/xdg" run_mda --profile pv059 "$SAMPLES_DIR/trees.csv" 2>/dev/null)
    assert_contains "$out" "2. [GOOD] Column types" "--profile loads it back from there" || return 1
    # No XDG_CONFIG_HOME: ~/.config/provost/profiles
    env -u XDG_CONFIG_HOME HOME="$TMPD/home" bash "$MDA_SCRIPT" --save pv059h "$SAMPLES_DIR/trees.csv" 1 >/dev/null 2>&1
    [[ -f "$TMPD/home/.config/provost/profiles/pv059h.profile" ]] || {
        echo "  ASSERT FAILED: no profile under ~/.config/provost/profiles"; return 1; }
    # --profile-dir still wins
    XDG_CONFIG_HOME="$TMPD/xdg" run_mda --profile-dir "$TMPD/own" --save pv059o "$SAMPLES_DIR/trees.csv" 1 >/dev/null 2>&1
    [[ -f "$TMPD/own/pv059o.profile" ]] || { echo "  ASSERT FAILED: --profile-dir ignored"; return 1; }
    local help
    help=$(run_mda --help)
    assert_contains "$help" "provost/profiles" "the help gives the default directory" || return 1
    assert_not_contains "$help" "(default: ./profiles)" "not the old ./profiles"
}

########################################
## 7. --column-types reads any readable file
########################################

test_column_types_special_files () {
    local out code=0
    out=$(run_mda --kinds col_types --column-types /dev/null "$SAMPLES_DIR/trees.csv" 2>&1) || code=$?
    assert_exit_zero "$code" "/dev/null is accepted" || return 1
    assert_contains "$out" "Column types (guessed)" "and records nothing" || return 1
    code=0
    out=$(run_mda --kinds col_types --column-types <(printf 'column\ttype\nIndex\ttext\n') "$SAMPLES_DIR/trees.csv" 2>&1) || code=$?
    assert_exit_zero "$code" "process substitution is accepted" || return 1
    assert_contains "$out" "Index: categorical (recorded at capture: text)" "and is read" || return 1
    code=0
    out=$(run_mda --column-types "$TMPD" "$SAMPLES_DIR/trees.csv" 2>&1) || code=$?
    [[ $code -ne 0 ]] || { echo "  ASSERT FAILED: a directory must be refused"; return 1; }
    code=0
    out=$(run_mda --column-types "$TMPD/nosuch" "$SAMPLES_DIR/trees.csv" 2>&1) || code=$?
    [[ $code -ne 0 ]] || { echo "  ASSERT FAILED: a missing file must be refused"; return 1; }
    assert_contains "$out" "cannot read" "says so"
}

run_test "--max-group-unique: the default is 10" test_max_group_unique_default_is_10
run_test "--max-group-unique takes effect" test_max_group_unique_takes_effect
run_test "--max-group-unique refuses a non-integer" test_max_group_unique_rejects_non_integer
run_test "the help gives the real defaults" test_help_gives_real_defaults
run_test "--max-groups caps the groups in each summary" test_max_groups_caps_groups_per_summary
run_test "repeated --threshold is AND, as the help says" test_repeated_threshold_is_and
run_test "a threshold can name a column with round brackets" test_threshold_bracket_column_names
run_test "threshold grouping still works" test_threshold_grouping_still_works
run_test "item numbers are stable under --kinds / --tags" test_item_numbers_stable_under_kinds
run_test "--kinds quality_score keeps its menu number" test_quality_score_number_matches_list_items
run_test "profiles default to the user's config directory" test_profile_default_is_user_config
run_test "--column-types reads /dev/null and a pipe" test_column_types_special_files

print_summary
