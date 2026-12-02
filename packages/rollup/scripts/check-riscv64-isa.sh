#!/usr/bin/env bash
# Fails unless every given riscv64 ELF file (the linux-riscv64 prebuild) targets
# rv64gc, the instruction set of the Cartesi Machine. A toolchain that defaults
# to a later profile (Ubuntu's, since 26.04, defaults to RVA23 with the vector
# and bitmanip extensions) builds an addon the machine traps on with SIGILL.
#
#   scripts/check-riscv64-isa.sh prebuilds/linux-riscv64/*.node
#
# Reads the ELF's Tag_RISCV_arch attribute, which records every extension the
# linked objects were built for, so it also catches the toolchain's own runtime
# objects. READELF overrides the readelf binary (default riscv64-linux-gnu-readelf).

set -euo pipefail

READELF=${READELF:-riscv64-linux-gnu-readelf}
# rv64gc = rv64imafd + c, with zicsr and zifencei split out of i, and zmmul
# implied by m
ALLOWED='i|m|a|f|d|c|zicsr|zifencei|zmmul'

[ $# -gt 0 ] || { echo "usage: $0 <riscv64 ELF file>..." >&2; exit 2; }

status=0
for file in "$@"; do
    arch=$("$READELF" -A "$file" | sed -n 's/.*Tag_RISCV_arch: "\(.*\)"/\1/p')
    if [ -z "$arch" ]; then
        echo "$file: no Tag_RISCV_arch attribute" >&2
        status=1
        continue
    fi
    extra=$(printf '%s\n' "${arch#rv64}" | tr '_' '\n' | sed -E 's/[0-9]+p[0-9]+$//' | grep -v -x -E "$ALLOWED" | paste -sd ' ' - || true)
    if [ -n "$extra" ]; then
        echo "$file: built for $arch" >&2
        echo "$file: extensions beyond rv64gc: $extra" >&2
        status=1
    else
        echo "$file: $arch"
    fi
done
exit "$status"
