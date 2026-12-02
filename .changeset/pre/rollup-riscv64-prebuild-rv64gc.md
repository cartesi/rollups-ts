---
"@cartesi/rollup": patch
---

Build the linux-riscv64 prebuild for rv64gc, the instruction set of the
Cartesi Machine.

The riscv64 cross toolchain of Ubuntu 26.04, now the GitHub runner image,
targets the RVA23 profile by default, so an addon built there carried vector
instructions the machine traps on with an illegal instruction. The addon is now
compiled with `-march=rv64gc`, also when built from source on riscv64, and the
release fails if the prebuild targets anything beyond rv64gc.
