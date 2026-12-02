#!/usr/bin/env bash
# End-to-end test of the linux-riscv64 prebuild inside a real Cartesi Machine.
#
# Requires: docker (with riscv64 emulation), cartesi-machine, node, pnpm, wget.
#
#   test/machine/run.sh            # full run
#   SKIP_PREBUILD=1 test/machine/run.sh   # reuse existing prebuilds/linux-riscv64
#   SKIP_ROOTFS=1 test/machine/run.sh     # reuse existing work/rootfs.ext2
#
# CARTESI_MACHINE overrides how the emulator is invoked, e.g. to run it from
# the cartesi/machine-emulator docker image (all paths it receives are
# relative to the repository root):
#
#   CARTESI_MACHINE="docker run --rm -u $(id -u):$(id -g) -v $PWD:/mnt -w /mnt \
#     cartesi/machine-emulator:0.23.0 cartesi-machine" test/machine/run.sh

set -euo pipefail

cd "$(dirname "$0")/../.."
CARTESI_MACHINE=${CARTESI_MACHINE:-cartesi-machine}
WORK=test/machine/work
mkdir -p "$WORK"

# the kernel and guest tools cartesi-machine 0.23 pins (its dependencies.lock)
LINUX_VERSION=6.18.56-ctsi-1
GUEST_TOOLS_VERSION=v0.18.1

# 1. Cartesi kernel for the emulator
KERNEL="$WORK/linux-${LINUX_VERSION}.bin"
if [ ! -f "$KERNEL" ]; then
    echo "==> downloading Cartesi kernel"
    wget -q -O "$KERNEL" \
        "https://github.com/cartesi/linux/releases/download/v${LINUX_VERSION}/linux-${LINUX_VERSION}.bin"
fi

# 2. cross-build the linux-riscv64 prebuild (mirrors CI)
if [ -z "${SKIP_PREBUILD:-}" ]; then
    echo "==> cross-building linux-riscv64 prebuild"
    docker build --platform linux/amd64 \
        -f test/machine/Dockerfile.prebuild \
        --target export --output type=local,dest=prebuilds .
fi
test -d prebuilds/linux-riscv64 || { echo "missing prebuilds/linux-riscv64" >&2; exit 1; }

# 3. build the TypeScript half, pack the package and stage the dapp directory
# (prebuild rides along in the tarball; --ignore-scripts skips node-gyp-build's
# host-side install)
if [ -z "${SKIP_ROOTFS:-}" ]; then
    echo "==> bundling dist"
    pnpm run build

    echo "==> staging dapp with packed tarball"
    CONTEXT="$WORK/context"
    rm -rf "$CONTEXT"
    mkdir -p "$CONTEXT/dapp"
    # pnpm, not npm, packs it: only pnpm rewrites the `catalog:` and
    # `workspace:` specifiers in package.json, which npm cannot install
    PACK="$WORK/pack"
    rm -rf "$PACK"
    mkdir -p "$PACK"
    pnpm pack --pack-destination "$PACK" > /dev/null
    npm install --prefix "$CONTEXT/dapp" --ignore-scripts --omit=dev "$PACK"/*.tgz
    cp test/machine/app.mjs "$CONTEXT/dapp/"

    # 4. build the riscv64 rootfs and convert it to ext2
    echo "==> building riscv64 rootfs"
    docker build --platform linux/riscv64 \
        --build-arg GUEST_TOOLS_VERSION="$GUEST_TOOLS_VERSION" \
        -f test/machine/Dockerfile.rootfs \
        -t cartesi-rollup-machine-rootfs "$CONTEXT"
    cid=$(docker create --platform linux/riscv64 cartesi-rollup-machine-rootfs)
    docker export "$cid" > "$WORK/rootfs.tar"
    docker rm "$cid" > /dev/null

    echo "==> creating rootfs.ext2"
    docker run --rm -v "$PWD/$WORK":/work debian:bookworm-slim bash -c '
        set -e
        apt-get update -qq >/dev/null && apt-get install -y -qq genext2fs >/dev/null
        mkdir /rootfs && tar -xpf /work/rootfs.tar -C /rootfs
        kib=$(du -sk /rootfs | cut -f1)
        blocks=$(( kib / 4 * 3 / 2 + 16384 ))   # 4KiB blocks, 50% slack + 64MiB
        genext2fs -z -B 4096 -i 4096 -b "$blocks" -d /rootfs /work/rootfs.ext2
    '
fi

# 5. encode the advance inputs and the inspect query
echo "==> encoding inputs"
node test/machine/encode-inputs.mjs "$WORK"

# 6. boot the machine, feed the inputs, run the dapp
echo "==> running cartesi-machine"
rm -f "$WORK"/input-*-output-*.bin "$WORK"/input-*-report-*.bin \
    "$WORK"/query-report-*.bin "$WORK"/input-*-outputs-merkle-root.bin
# The command line is the 0.23 one, so fail early on another version.
# --no-revert: snapshotting is only needed to
# revert rejected advances and inspects, and this test accepts everything.
# The output proof pattern is set to the empty string to disable it: this test
# verifies the output bytes, not their proofs, and otherwise they would be
# written to the package root (the cwd). The outputs merkle root itself is
# still checked against the guest's (check_outputs_merkle_root defaults to
# true).
$CARTESI_MACHINE \
    --assert-version=0.23 \
    --no-revert \
    --ram-image="$KERNEL" \
    --ram-length=512Mi \
    --flash-drive=label:root,data_filename:"$WORK/rootfs.ext2" \
    --cmio-advance-state=input:"$WORK/input-%i.bin",input_file_index_begin:0,input_file_index_end:2,output:"$WORK/input-%i-output-%o.bin",report:"$WORK/input-%i-report-%o.bin",outputs_merkle_root:"$WORK/input-%i-outputs-merkle-root.bin",output_proof: \
    --cmio-inspect-state=query:"$WORK/query.bin",report:"$WORK/query-report-%o.bin" \
    -- node /opt/dapp/app.mjs

# 7. verify the emitted outputs against expectations
echo "==> verifying outputs"
node test/machine/verify-outputs.mjs "$WORK"
