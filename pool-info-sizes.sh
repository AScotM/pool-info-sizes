#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pool-rank.sh
# Rank libvirt storage volumes by allocated size.

set -euo pipefail

export LC_ALL=C

POOL="${1:-default}"

# Verify that the storage pool exists.
if ! virsh pool-info "$POOL" >/dev/null; then
    echo "Error: Cannot access pool '$POOL'." >&2
    exit 1
fi

# Collect volume names and allocated sizes.
DATA=$(virsh vol-list "$POOL" --details |
    awk 'NR > 2 && NF >= 5 {
        print $(NF-1), $NF, $1
    }')

echo
echo "======================================================"
echo "  LIBVIRT STORAGE POOL // $POOL"
echo "  Ranked by allocated storage"
echo "======================================================"

printf "%-6s %-30s %15s\n" "RANK" "VOLUME" "ALLOCATION"
printf '%s\n' "------------------------------------------------------"

printf '%s\n' "$DATA" |
    sort -hr |
    awk 'NF >= 3 {
        printf "%-6d %-30s %10s %-4s\n",
            NR, $3, $1, $2
    }'

printf '%s\n' "------------------------------------------------------"

printf '%s\n' "$DATA" |
    awk '
    NF >= 3 {
        value = $1

        if ($2 == "KiB") value *= 1024
        if ($2 == "MiB") value *= 1024^2
        if ($2 == "GiB") value *= 1024^3
        if ($2 == "TiB") value *= 1024^4

        total += value
        count++
    }
    END {
        printf "Total volumes    : %d\n", count
        printf "Total allocation : %.2f GiB\n", total / 1024^3
    }'

echo "======================================================"
