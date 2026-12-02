# @cartesi/wagmi-plugin

## 1.0.0-beta.1

### Patch Changes

- 5741cf7: start the beta prerelease series, published under the `beta` npm tag

## 1.0.0-alpha.10

### Minor Changes

- a45ceeb: move the default rollups-contracts to 3.0.0-beta.1, with new SHA-256 hashes for the artifacts, deployment addresses and anvil devnet tarballs. The release is additive: the application and authority factories gain reserved deterministic deployments (`newReservedApplication`, `calculateReservedApplicationAddress`, `newReservedAuthority`, `calculateReservedAuthorityAddress`), and no existing ABI changed.

### Patch Changes

- 0afccf1: Move the default dave release to 3.0.0-beta.1.
  
  It is a new deployment generation built against rollups-contracts 3.0.0-beta.1, so every PRT address moves along with the rollups contracts it shares. dave's own `IApplicationFactory` gains the reserved deployment functions, and no other ABI changed.

## 1.0.0-alpha.9

### Patch Changes

- 769ec24: Move the default dave release to 3.0.0-alpha.6.
  
  It is a new deployment generation: every PRT address moves, while the rollups
  contracts keep their 3.0.0-alpha.10 addresses. alpha.6 publishes OP Mainnet, Base,
  their Sepolia testnets and the Arbitrum chains in a separate
  `deployment-addresses-experimental` asset. The new `prt.experimentalDeployments`
  option reads it by default, so those chains keep their entries; pass `false` to
  generate only Ethereum mainnet, Sepolia and the devnet.

## 1.0.0-alpha.8

### Patch Changes

- 2a3b74e: bump dependencies: ox 1.8.10 (codec), json-rpc-2.0 1.8.1 (rpc), modern-tar 0.8.6 (wagmi-plugin)

## 1.0.0-alpha.7

### Patch Changes

- 27deaeb: Export `prtInternals`, the PRT contracts an application has no use for.
  
  Pass it as `exclude` alongside `prt: true` to generate only the surface a
  consumer calls:
  
  ```ts
  rollupsContracts({ prt: true, exclude: prtInternals });
  ```
  
  It covers three kinds of contract: `Tournament` and `DaveConsensus`, which are
  reached through `ITournament` and `IDaveConsensus` because an application holds
  the address of a tournament the factory created rather than of a published
  deployment; `IOwnable` and `ERC165`, which are generic plumbing; and fourteen
  libraries and error-only ABIs with no functions and no events at all.
  
  Nothing is excluded by default, so what `rollupsContracts()` generates is
  unchanged.
- e7823b7: Move the default PRT release to dave `v3.0.0-alpha.5`.
  
  `PRT_DEFAULT_VERSION` and the three tarball hashes move to alpha.5. For this
  package the release is a version-and-hash bump: every contract ABI is identical
  to alpha.4, and the dave commits since are node-side.
  
  The pairing is unchanged. alpha.5 is still deployed against the
  rollups-contracts `v3.0.0-alpha.10` release that `artifacts` defaults to, and
  every address the two releases share matches on all eight public chains, so the
  cross-check that guards a mismatched pairing passes. The devnet tarball is still
  anvil `1.5.1`, so `PRT_DEFAULT_ANVIL_VERSION` stays.
  
  `prt.artifacts`, `prt.deployments` and `prt.anvil` still point wherever you aim
  them, so pinning alpha.4 is a matter of passing its three tarballs — the
  documented example does exactly that.

## 1.0.0-alpha.6

### Minor Changes

- 2891af1: move the default rollups-contracts to 3.0.0-alpha.10, with new SHA-256 hashes for the artifacts, deployment addresses and anvil devnet tarballs. The release is additive: it publishes the ERC-165, ERC-20, ERC-721 and ERC-1155 interfaces its contracts are compiled against, and no existing ABI changed.
- 8fde483: add the `prt` option to `rollupsContracts`, which additionally generates the PRT (Permissionless Refereed Tournaments) contracts from a [dave](https://github.com/cartesi/dave) release, defaulting to v3.0.0-alpha.4. PRT Rollups is a superset of the core rollups contracts — same `InputBox`, portals and factories, at the same addresses — so this adds to what `rollupsContracts()` generates rather than replacing it: dave does not rebuild the rollups contracts, so their ABIs still come from the `artifacts` tarball, and both releases' deployment addresses are read.
  
  Contracts and addresses published by more than one release are generated once, and the copies must agree. ABIs are compared as unordered sets of canonicalized entries, so that equivalent ABIs are not reported as conflicting because the compiler emitted their entries in a different order; an address the releases disagree on fails the generation, which catches a dave release paired with a rollups-contracts one it was not deployed against. Extraction directories are also now removed when a sibling download fails, not only when every download succeeds.

### Patch Changes

- 28cb878: upgrade modern-tar to 0.8.4. Its 0.8.0 breaking changes are all in the web entrypoint, which this package does not use: the `unpackTar` signature, its options and its path-traversal guards are unchanged.

## 1.0.0-alpha.5

### Patch Changes

- e00fb19: ship the Apache-2.0 licence with the package: every tarball now carries `LICENSE` and `NOTICE`, and the packages that declared no `license` field (`client`, `codec`, `rpc`, `react`, `wagmi-plugin`) declare `Apache-2.0`

## 1.0.0-alpha.4

### Minor Changes

-   1eb2a24: bump the default rollups-contracts release from v3.0.0-alpha.6 to v3.0.0-alpha.9, updating `DEFAULT_VERSION`, the tarball URLs (release assets are now named `cartesi-rollups-contracts-<version>-*.tar.gz`) and their SHA-256 hashes

    deployment addresses are now read from the plaintext `<chainId>/<Contract>.txt` files introduced in 3.0.0-alpha.8, which deprecates the JSON ones. The JSON files are no longer read at all, so `deployments` must point at a 3.0.0-alpha.8 (or later) tarball; an earlier one fails with an explicit error instead of generating contracts without addresses.

    generate the devnet (chain 31337) addresses as well, read from the release's anvil tarball through the new `anvil` option (`DEFAULT_ANVIL`, alongside `DEFAULT_ANVIL_VERSION`). It defaults to the `DEFAULT_VERSION` release tarball and can be set to `false` to generate livenet addresses only. This is what brings in the devnet-only test tokens and the `TestUsdWithdrawalOutputBuilder`, whose ABI is aliased to `IUsdWithdrawalOutputBuilder` because the release publishes no artifact for the concrete contract it instantiates.

## 1.0.0-alpha.3

### Patch Changes

-   9b89834: stop caching the downloaded tarballs. Extracting them into the OS temporary directory and caching that left codegen unable to recover once a temporary directory cleaner had swept the extraction: a leftover directory made every later run fail with `ENOTEMPTY` while renaming a fresh extraction onto it, and a surviving completion marker over reaped contents made codegen silently resolve no contracts. The tarballs are a few hundred KB, so they are now simply downloaded on every run and extracted to a throwaway directory, removed once the contracts have been read. Generating contracts therefore always needs network access.

## 1.0.0-alpha.2

### Patch Changes

-   b4de9f1: bump dependencies

## 1.0.0-alpha.1

### Patch Changes

-   dccf64a: apply `include`/`exclude` to all contracts, deployed or not: when neither is given all contracts in the artifacts are included, `include` narrows generation to the matching contracts, and `exclude` is applied after `include`. Deployed contracts are no longer implicitly included, so configs relying on that must list them in `include`.

## 1.0.0-alpha.0

### Major Changes

-   e8cf85b: first public release of the wagmi CLI plugin for Cartesi Rollups contracts, with `artifacts` and `deployments` defaulting to the rollups-contracts v3.0.0-alpha.6 GitHub release tarballs (hash-verified)
