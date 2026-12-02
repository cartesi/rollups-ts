---
"@cartesi/rollup": patch
---

Stop shipping a darwin-x64 prebuild. On an Intel Mac the addon is compiled at
install from the libcmt sources in the tarball, which needs a C/C++ toolchain
and Python (node-gyp), as on any other platform without a prebuild.
