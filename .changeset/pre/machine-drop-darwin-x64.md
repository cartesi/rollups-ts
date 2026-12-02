---
"@cartesi/machine": major
---

Stop publishing the `@cartesi/machine-darwin-x64` platform package.

Homebrew no longer builds bottles for Intel macOS, so installing the emulator
on that release runner compiled its whole toolchain from source, llvm included.
On an Intel Mac the install script now compiles the addon from source, which
needs a C++ compiler and an installed cartesi-machine emulator distribution;
without one, loading the addon fails as on any other platform without a
prebuilt package. `1.0.0-alpha.4` stays the last version of
`@cartesi/machine-darwin-x64`.
