---
"@cartesi/rpc": patch
---

Track the list limit of rollups-node v2.0.0-beta.1.

The node lowers the most items a list method returns from 10 000 to 2 000, and
with it the list-work budget of a batch, so `maxBatchListWork` is now `2_000`.
A `limit` above it is clamped without an error, and `pagination.limit` in the
response reports the value the node used. The error codes and the other
constants are unchanged, and so are every method and type: the node's OpenRPC
spec is identical to the one of v2.0.0-alpha.14.
