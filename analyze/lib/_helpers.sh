#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 Martin J. Gallagher

################################################################################
## Helper functions for provost-analyze
##
## String utilities, escaping, delimiter detection, and common helpers.
##
## Reads:  (varies per helper; inputs are function arguments)
## Writes: AWK_ISMISSING AWK_FULLNUM (module-level definitions)
################################################################################

err () {
    echo "provost-analyze: error: $*" >&2
    exit 1
}

warn () {
    echo "provost-analyze: warning: $*" >&2
}

################################################################################
## PV-059: there is no filter-aware computation gate any more. ENV-126 skipped
## the group-summary, Cramer's V and correlation analyses when --kinds left
## their items out, but items are numbered as they are made, so every item
## after a skipped one changed its number with --kinds (the data quality
## score was 18 in a full report and 17 under --kinds quality_score). Every
## analysis now runs, and the filters only choose which items are printed,
## so an item's number is the same whatever --kinds, --tags or --good keep.
################################################################################

normalize_list () {
    echo "$1" | tr ',' ' ' | tr -s ' ' | sed 's/^ *//;s/ *$//'
}

trim () {
    echo "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

detect_delim () {
    local file="$1"
    local header
    header=$(head -n 1 "$file")
    if [[ "$header" == *$'\t'* ]]; then
        echo $'\t'
    elif [[ "$header" == *'|'* ]]; then
        echo '|'
    elif [[ "$header" == *';'* ]] && [[ "$header" != *','* ]]; then
        echo ';'
    elif [[ "$header" == *':'* ]] && [[ "$header" != *','* ]]; then
        echo ':'
    else
        echo ','
    fi
}

# Shared AWK function for missing value detection.
# Inject into AWK blocks with: awk "$AWK_ISMISSING" '...'
AWK_ISMISSING='function ismissing(v) {
    return (v=="" || v=="NA" || v=="N/A" || v=="null" || v=="NULL" || v=="NaN" || v=="nan" || v=="None" || v=="none" || v=="-" || v=="." || v=="#N/A")
}'

# PV-058: shared AWK function giving a number's full value as text: an
# integer exactly as it was read (so 1234567890123 is not %g's 1.23457e+12,
# and an integer past 2^53 keeps every digit), anything else in the shortest
# %.15g / %.16g / %.17g form that reads back as the same double (8.3 stays
# 8.3). Min and max go through it, since thresholds compare them.
AWK_FULLNUM='
function fullnum(s,   x, r, p) {
    if (s ~ /^-?[0-9]+$/) return s
    x = s + 0
    for (p = 15; p <= 17; p++) { r = sprintf("%." p "g", x); if (r + 0 == x) return r }
    return r
}'

json_escape () {
    awk 'BEGIN{ORS=""; first=1}
        {
            gsub(/\\/, "\\\\");
            gsub(/"/, "\\\"");
            gsub(/\t/, "\\t");
            gsub(/\r/, "");
            if (!first) printf "\\n";
            printf "%s", $0;
            first=0;
        }' <<< "$1"
}

escape_csv () {
    local v="$1"
    v="${v//$'\r'/}"
    v="${v//$'\n'/\\n}"
    v="${v//\"/\"\"}"
    printf '"%s"' "$v"
}

escape_tsv () {
    local v="$1"
    v="${v//$'\r'/}"
    v="${v//$'\n'/\\n}"
    v="${v//$'\t'/ }"
    printf "%s" "$v"
}

# Case-insensitive match of a name against a comma-separated list.
# Usage: _name_in_csv_list_ci "zip_code" "zip_code,id,total"
_name_in_csv_list_ci () {
    local needle="${1,,}"
    local csv="$2"
    local old_ifs="$IFS"
    IFS=',' read -ra _items <<< "$csv"
    IFS="$old_ifs"
    local v
    for v in "${_items[@]}"; do
        # Trim whitespace
        v="${v#"${v%%[![:space:]]*}"}"
        v="${v%"${v##*[![:space:]]}"}"
        if [[ "${v,,}" == "$needle" ]]; then
            return 0
        fi
    done
    return 1
}

list_contains () {
    local needle="$1"
    shift
    local v
    for v in "$@"; do
        if [[ "$v" == "$needle" ]]; then
            return 0
        fi
    done
    return 1
}

# Float comparison.
# Usage: float_cmp "3.14" ">=" "2.0"  (operators: > >= < <= == !=)
#
# ENV-164: implementation rewritten to delegate to awk. The previous
# bash-arithmetic version scaled by 1e6 and overflowed any value above
# ~9.2e12 (signed-64-bit max / 1e6) — a column of nanosecond timestamps,
# financial cents, or large IDs would silently produce wrong comparison
# results. It also rejected scientific notation (`1e-05`) with
# "value too great for base", which awk routinely produces from
# `printf %g`. The awk delegation handles both: numbers go through
# awk's IEEE-754 double conversion (~15-17 significant digits, scientific
# notation native), and the per-call awk fork is acceptable because
# float_cmp is called O(columns) per analyze run, not in tight loops.
float_cmp () {
    local a="$1" op="$2" b="$3"
    awk -v a="$a" -v b="$b" -v op="$op" '
        BEGIN {
            af = a + 0
            bf = b + 0
            if (op == ">")  exit !(af >  bf)
            if (op == ">=") exit !(af >= bf)
            if (op == "<")  exit !(af <  bf)
            if (op == "<=") exit !(af <= bf)
            if (op == "==") exit !(af == bf)
            if (op == "!=") exit !(af != bf)
            exit 1
        }
    '
}
