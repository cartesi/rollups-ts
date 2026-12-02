---
"@cartesi/rollup": patch
---

Build libcmt from machine-guest-tools 0.18.1, the release cartesi-machine 0.23
pins.

Its input decoder now bounds-checks the payload offset of an advance. In
0.18.0 an offset near 2^64 wrapped the pointer to before the input buffer, and
the payload came back as memory from before it; such an advance now fails with
`-ENOBUFS`. Well-formed inputs, as the InputBox contract encodes them, decode
as before.
