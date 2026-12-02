# @cartesi/client

## 2.0.0-beta.1

### Patch Changes

- 5741cf7: start the beta prerelease series, published under the `beta` npm tag
- Updated dependencies [5741cf7]
- Updated dependencies [2df17eb]
  - @cartesi/rpc@2.0.0-beta.1

## 2.0.0-alpha.42

### Major Changes

- 0afccf1: regenerate the PRT contracts from dave 3.0.0-beta.1. Every PRT address changed, `DaveAppFactory`, `CartesiStateTransition` and `MultiLevelTournamentFactory` among them, and `calculateDaveAppAddress` returns other addresses than before for the same arguments. The state transition now qualifies Cartesi Machine v0.23, so templates built with v0.22 are refused.
- a45ceeb: regenerate the contracts from rollups-contracts 3.0.0-beta.1. Every deployment address changed, on the livenets and the devnet alike, so any address read from these packages must be taken again — `inputBoxAddress`, the portal addresses `decodeDeposit` dispatches on, and the factory addresses among them. No existing ABI changed. `@cartesi/client` and `@cartesi/react` additionally generate the reserved deployment functions the application and authority factories gain (`newReservedApplication`, `calculateReservedApplicationAddress`, `newReservedAuthority`, `calculateReservedAuthorityAddress`).

## 2.0.0-alpha.41

### Patch Changes

- be1d592: Add `listStandingChanges` and `getStandingChange`, and the dave 3.0.0-alpha.6 PRT fields.
  
  `listStandingChanges` lists a tournament's `StandingChanged` events in log order;
  pass `descending: true` and `limit: 1` for the latest one. Its `resultAt` and
  `winnerExpiresAt` are prospective instants, not proof that the tournament has
  finished. `Tournament` gains `bondValue` and `contestedFinalStateOne`/`Two`,
  `Match` and `MatchAdvanced` gain `responderDeadline` (plus `currentHeight` on the
  advance), and `LeafMatchSeal` gains the sealed divergence and both deadlines.
- Updated dependencies [88324e8]
  - @cartesi/rpc@2.0.0-alpha.30

## 2.0.0-alpha.40

### Patch Changes

- Updated dependencies [2a3b74e]
  - @cartesi/rpc@2.0.0-alpha.29

## 2.0.0-alpha.39

### Patch Changes

- 0e9a6a2: Type `Match.deletionBlockNumber` as `bigint`, no longer nullable, mirroring
  `@cartesi/rpc`.
  
  The node reports `0x0` for a match that is not deleted, and the converter
  already turned that into `0n` rather than `null`, so the runtime value is
  unchanged; only the type now says so. A `null` check on it was dead code.
- Updated dependencies [a9ad932]
  - @cartesi/rpc@2.0.0-alpha.28

## 2.0.0-alpha.38

### Patch Changes

- 2da4195: Mirror the `@cartesi/rpc` changes for the node's PRT read models and bond events.
  
  `Tournament`, `Commitment` and `Match` gain a `snapshot`: current contract state
  read at a stated `snapshot.asOfBlock`, beside the immutable event fields they
  already carried. `tournament.winnerCommitment`, `finalStateHash` and
  `finishedAtBlock` move to `tournament.snapshot`, and reading them there is not the
  same thing as reading a settled result — an expired inner candidate is still
  `snapshot.candidate` without being `snapshot.winnerCommitment`, and two calls do
  not add up to one consistent snapshot. `Tournament` also gains `initialHash`,
  `baseCycle`, `kind`, `startInstant`, `allowance` and `creationEvent`, which is
  null for a root tournament.
  
  `Match` gains `eliminableAt`, `leafSeal`, `deletionLogIndex` and a `MatchSnapshot`
  discriminated on `phase`; `Commitment` and `MatchAdvanced` gain `logIndex`, and
  `MatchAdvanced` also `segmentStartPosition` and its own `eliminableAt`.
  `MatchSnapshot` and the new `BondEvent` are discriminated unions, so `bisection`
  and `sealed` — and `refund` and `recovery` — narrow on the discriminant instead of
  being nullable fields you have to test one by one.
  
  `getMatchAdvance` takes `txHash` and `logIndex` instead of `parent`. This is not a
  rename: repeated other-parent hashes stay distinct events, so the parent hash
  never identified one advance. Take both values from the `MatchAdvanced` records
  `listMatchAdvances` returns.
  
  `Application.dataAvailability` is gone, along with the `DataAvailability`,
  `DataAvailabilityInputBox` and `DataAvailabilityInputBoxAndEspresso` types and the
  locally kept ABI that decoded them. The node no longer serves the field, so there
  is nothing left to decode; an application's input box is on
  `Application.inputBoxAddress`.
  
  Two actions are new. `listBondEvents` lists an application's partial-refund and
  bond-recovery events, ordered by block number and block-global log index, and
  `getBondEvent` fetches one by `txHash` and `logIndex`. A failed partial refund
  records the value that was requested rather than a payment — check `refund.success`
  before treating `refund.value` as money that moved — and a failed terminal bond
  transfer emits no recovery event at all, staying recoverable in the tournament
  snapshot.
- 8f3051f: Stop generating the PRT contracts an application has no use for.
  
  Codegen now excludes `prtInternals`, so `@cartesi/client/abi` carries only the
  contracts a consumer calls. The same list is excluded in `@cartesi/react`, so
  the two packages agree on which contracts exist.
  
  What this removes:
  
  - `tournamentAbi`, `tournamentAddress` and `tournamentConfig` — use
    `iTournamentAbi` with the address of the tournament you are acting on. A
    tournament is created per dispute by `MultiLevelTournamentFactory`, so the
    address that was generated here was one devnet instance, never the contract a
    consumer calls.
  - `daveConsensusAbi` — likewise `iDaveConsensusAbi`, with the consensus address
    of the application. It had no generated address either way, being deployed
    per application rather than published.
  - `iOwnableAbi` and `erc165Abi`, which are generic plumbing.
  - Fourteen libraries and error-only ABIs with no functions and no events at
    all: `addressErrorsAbi`, `applicationCheckerAbi`, `iApplicationCheckerAbi`,
    `iApplicationFactoryErrorsAbi`, `binaryMerkleTreeErrorsAbi`, `clonesAbi`,
    `create2Abi`, `errorsAbi`, `iRefundOutputBuilderErrorsAbi`,
    `iSentryErrorsAbi`, `iWithdrawalOutputBuilderErrorsAbi`, `libMathAbi`,
    `machineValidationErrorsAbi` and `safeCastAbi`.
  
  Every other contract, ABI and address is unchanged, `daveAppFactory` and
  `multiLevelTournamentFactory` included.
- 18d4e13: Add the PRT factories to the `cartesi` devnet chain.
  
  `cartesi.contracts` from `@cartesi/client/chains` gains `daveAppFactory` and
  `multiLevelTournamentFactory`, so a devnet application can be deployed through
  PRT without hand-writing an address.
  
  Both entries are the devnet (31337) address and nothing else. dave deploys these
  two per chain, because the tournament parameters depend on the chain's block
  time, so there is no single address to put on a chain record. On any other chain
  read `daveAppFactoryAddress[chainId]` and
  `multiLevelTournamentFactoryAddress[chainId]` from `@cartesi/client/abi`, which
  is the public way to reach them; `cartesi.contracts` is for the devnet only.
- 0ca5694: bump dependencies
- 59aebb8: Generate the PRT contracts.
  
  `wagmi.config.ts` now passes `prt: true`, so `@cartesi/client/abi` carries dave's
  contracts alongside the core rollups ones. PRT Rollups is a superset — same
  `InputBox`, portals and factories, at the same addresses — so nothing that was
  exported before changes; this only adds.
  
  The one worth knowing about is `tournamentAbi`. `tryRecoveringBond()` takes no
  arguments and is `nonpayable`, so anyone can claim a finished tournament's bond
  once `tournament.snapshot.bondRecovery` says it is `RECOVERABLE`.
  
  Note the shape of the new address exports. `daveAppFactoryAddress` and
  `multiLevelTournamentFactoryAddress` are records keyed by chain ID rather than a
  single address, because dave deploys those per chain — the tournament parameters
  depend on the chain's block time. They cover the eight public chains plus the
  devnet (31337); dave publishes nothing for cannon (13370), so there is no entry
  for it. Everything dave shares with rollups-contracts keeps its single address.
- 662771d: Mirror the `INVALID_OUTPUTS_ROOT` status the node added.
  
  `InputStatus` and `ApplicationStatus` each gain `INVALID_OUTPUTS_ROOT`, widening
  the unions `Input.status` and `Application.status` carry. Both are re-exported
  from `@cartesi/rpc` and the converter passes `status` through untouched, so
  nothing in this package's source changed.
  
  Additive on the wire, breaking for a consumer whose `switch` over either union
  is exhaustive — the same caveat the earlier additions to these unions carry.
  
  `waitForInput` needs no change and neither does your call to it. `rejectErrors`
  aborts on any status that is neither `NONE` nor `ACCEPTED`, so it treats a
  status the node adds later as a failure rather than mistaking it for success.
  That is why it was written by exclusion.
- 5eebdd0: Mirror the `@cartesi/rpc` changes for the node's terminal machine outcomes and
  state proofs.
  
  `Epoch` loses `outputsMerkleRoot` and `outputsMerkleProof` and gains
  `txBufferDataBlock`/`txBufferProof`, `iflagsYDataBlock`/`iflagsYProof` and
  `htifTohostDataBlock`/`htifTohostProof`, each proved against `machineHash`. The
  node no longer serves the outputs Merkle root at all — read it from the L1
  `Outputs` contract instead. The `outputsMerkleRoot` exported through
  `@cartesi/client/abi` is a different thing and is unchanged.
  
  `Input.outputsHash` is now `txBufferDataBlock`. This is a change of meaning,
  not a rename: the field was a digest of the input's outputs and is now the
  32-byte CMIO TX-buffer memory block of the machine state the input produced.
  Renaming the property without revisiting what you do with the value is wrong.
  
  `InputStatus` gains `OVERFLOW` and `UNEXPECTED_YIELD`; `ApplicationStatus`
  gains `GUEST_EXCEPTION`, `MACHINE_HALTED`, `MCYCLE_OVERFLOW` and
  `UNEXPECTED_YIELD`. An exhaustive `switch` over either union no longer
  compiles. `reason` is non-null for every status but `OK`.
  
  `waitForInput` with `rejectErrors` now aborts on any status that is neither
  `NONE` nor `ACCEPTED`, so it covers the two new outcomes. It is checked by
  exclusion rather than by listing the terminal statuses, so a status the node
  adds later aborts instead of resolving as a success. `waitProcessing` still
  governs `NONE` on its own.
- Updated dependencies [0ca5694]
- Updated dependencies [475a5cd]
- Updated dependencies [fa16494]
- Updated dependencies [e233105]
  - @cartesi/rpc@2.0.0-alpha.27

## 2.0.0-alpha.37

### Major Changes

- 2891af1: regenerate the contracts from rollups-contracts 3.0.0-alpha.10. Every deployment address changed, on the livenets and the devnet alike, so any address read from these packages must be taken again — `inputBoxAddress`, the portal addresses `decodeDeposit` dispatches on, and the factory addresses among them. No ABI changed, and `@cartesi/client` and `@cartesi/react` additionally generate the ERC-165, ERC-20, ERC-721 and ERC-1155 interfaces the release now publishes.

## 2.0.0-alpha.36

### Major Changes

- 07e4357: Track the JSON-RPC API changes of rollups-node.
  
  New methods:
  
  - `cartesi_getEpochByVirtualIndex` — fetch an epoch by its dense insertion rank, exposed as `getEpochByVirtualIndex` / `useEpochByVirtualIndex`.
  - `cartesi_getExecutedOutputCount` and `cartesi_getPendingExecutableOutputCount`, exposed as `getExecutedOutputCount` / `useExecutedOutputCount` and `getPendingExecutableOutputCount` / `usePendingExecutableOutputCount`. The executed count is monotone and meant to be polled for change detection; the pending count is a gauge and is not.
  - `cartesi_getNodeInfo` — chain ID, node version and the node's default block tag in one call, exposed as `getNodeInfo` / `useNodeInfo`. It replaces `getChainId` and `getNodeVersion`, which the node deprecated and which are now marked `@deprecated`.
  
  New filters on the listing methods:
  
  - `from` and `to`, an inclusive index range, on `listEpochs`, `listInputs`, `listOutputs` and `listReports`.
  - `listEpochs` takes a list of statuses (`status?: EpochStatus | NonEmptyArray<EpochStatus>`), so unsettled epochs can be watched by filtering on the non-terminal ones.
  - `listOutputs` takes a list of output types (`outputType?: OutputType | NonEmptyArray<OutputType>`) and a new `executed?: boolean` filter. Because executions happen out of index order, `executed` must not be used to build a resume cursor keyed on the output index — poll `getExecutedOutputCount` instead.
  
  The node rejects an empty filter list with invalid params, so both list-valued filters use the new `NonEmptyArray` type exported by `@cartesi/rpc` (and re-exported by `@cartesi/client`): `status: []` and `outputType: []` are compile errors rather than failed requests.
  
  Input completion changes:
  
  - `InputStatus` lost its resource-limit members. The node collapsed `OUTPUTS_LIMIT_EXCEEDED`, `REPORTS_LIMIT_EXCEEDED`, `CYCLE_LIMIT_EXCEEDED`, `TIME_LIMIT_EXCEEDED` and `PAYLOAD_LENGTH_LIMIT_EXCEEDED` into the remaining outcomes, so the union is now `NONE | ACCEPTED | REJECTED | EXCEPTION | MACHINE_HALTED`. Code that switches on the removed members no longer compiles; `waitForInput` with `rejectErrors` now aborts on `EXCEPTION`, `MACHINE_HALTED` and `REJECTED`, which is every terminal status other than `ACCEPTED`.
  - `Input` gained `exceptionData: Hex | null` (`exception_data` on the wire), the raw guest-provided CMIO exception payload. It is non-null only when `status` is `EXCEPTION`, and an empty payload is `0x`. The bytes are passed through undecoded.
  
  Breaking changes:
  
  - `cartesi_getMatchAdvanced` was renamed to `cartesi_getMatchAdvance`, following the node. The `getMatchAdvanced` action is now `getMatchAdvance`, the `useMatchAdvanced` hook is now `useMatchAdvance` (with `matchAdvanceOptions` / `matchAdvanceQueryKey`), and `GetMatchAdvancedParams` / `GetMatchAdvancedReturnType` are now `GetMatchAdvanceParams` / `GetMatchAdvanceReturnType`.
  - The node's application-level error codes moved out of the JSON-RPC reserved range: application not found is now `-31002` (was `-32002`) and resource not found is now `-31001` (was `-32001`). `@cartesi/rpc` exports them as `errorCodes`, along with the new batch (`-32040`), timeout (`-32070`), response-size-limit (`-31003`) and batch-list-work (`-31004`) codes, plus the `maxBatchSize`, `maxBatchListWork` and `defaultListLimit` constants that bound a batch.

### Patch Changes

- e00fb19: ship the Apache-2.0 licence with the package: every tarball now carries `LICENSE` and `NOTICE`, and the packages that declared no `license` field (`client`, `codec`, `rpc`, `react`, `wagmi-plugin`) declare `Apache-2.0`
- Updated dependencies [e00fb19]
- Updated dependencies [07e4357]
  - @cartesi/rpc@2.0.0-alpha.26

## 2.0.0-alpha.35

### Major Changes

-   38f0751: upgrade the generated contracts to rollups-contracts 3.0.0-alpha.9

    -   deployment addresses changed for every contract on every chain
    -   `ERC` is now spelled `Erc` in contract names since 3.0.0-alpha.7, so the generated ABI, address and hook identifiers follow: `ISafeERC20Transfer` becomes `ISafeErc20Transfer`, and the portal deposit functions become `depositErc20Tokens`, `depositErc721Token`, `depositSingleErc1155Token` and `depositBatchErc1155Token` (`erc20PortalAbi` and friends keep their names)
    -   the `DataAvailability` library was removed from rollups-contracts in 3.0.0-alpha.7, so its ABI is no longer generated; `@cartesi/client` keeps decoding the node's `data_availability` field against a local copy of it, leaving the `Application.dataAvailability` shape unchanged
    -   the release artifacts are restricted to the contracts clients are expected to use, so `@cartesi/client` and `@cartesi/react` no longer curate a list of contracts to generate and now cover the whole set: `RefundOutputBuilder`, deployed as a core contract, and the devnet `TestFungibleToken`, `TestNonFungibleToken`, `TestMultiToken` and `TestUsdc` tokens join the previously generated contracts
    -   addresses now cover the local devnet (chain 31337) too, so the devnet-only contracts — the test tokens and `TestUsdWithdrawalOutputBuilder` — carry an address, and the core contracts keep their single collapsed address, since the devnet deploys them at the same addresses as the livenets

## 2.0.0-alpha.34

### Minor Changes

-   e4cf760: Rename the package from `@cartesi/viem` to `@cartesi/client`. Update imports from `@cartesi/viem` to `@cartesi/client`, including the subpath entrypoints (`@cartesi/client/abi`, `@cartesi/client/actions`, `@cartesi/client/chains`); the exported actions, clients, decorators, and types are unchanged.

### Patch Changes

-   b4de9f1: bump dependencies
-   Updated dependencies [b4de9f1]
    -   @cartesi/rpc@2.0.0-alpha.25

## 2.0.0-alpha.33

### Major Changes

-   6b3cf3b: Remove custom L1 actions in favor of plain viem contract actions.

    The `addInput`, `depositEther`, `depositERC20Tokens`, `depositERC721Token`, `depositSingleERC1155Token`, `depositBatchERC1155Token`, `executeOutput`, `validateOutput` actions, all `estimate*Gas` actions, and the `walletActionsL1` / `publicActionsL1` decorators were removed. Use viem's own `writeContract` / `readContract` / `estimateContractGas` with the typed ABIs and addresses exported by `@cartesi/viem/abi`, the generated actions and hooks of `@cartesi/wagmi`, or generate your own code with `@cartesi/wagmi-plugin`.

    The new `toOutputArgs` export converts an `Output` returned by the node API into the arguments of `IApplication.executeOutput` / `IApplication.validateOutput`. Note that `IApplication.validateOutput` reverts when the output is invalid, unlike the removed `validateOutput` action which returned `false`.

### Minor Changes

-   58f793a: align types with the node's OpenRPC schema: rename `Input.transaction_reference` to `transaction_hash`, add `Input.log_index`, add `Report.epochIndex` to the viem `Report` type, make `Commitment.submitterAddress` non-nullable, and tighten `chain_id`, `prev_randao` and `cartesi_getChainId` result types to hex-encoded values

### Patch Changes

-   45043f5: Add new cartesi_listInputs optional query parameter transaction_hash.
-   Updated dependencies [45043f5]
-   Updated dependencies [58f793a]
    -   @cartesi/rpc@2.0.0-alpha.24

## 2.0.0-alpha.32

### Patch Changes

-   ba44c32: migration from tsup to tsdown
-   ba44c32: bump dependencies
-   ba44c32: migration to typescript 6
-   ea5f62f: excluding several imported contracts
-   Updated dependencies [ba44c32]
-   Updated dependencies [ba44c32]
-   Updated dependencies [ba44c32]
-   Updated dependencies [cf2ffe4]
    -   @cartesi/rpc@2.0.0-alpha.23

## 2.0.0-alpha.31

### Patch Changes

-   Updated dependencies [123f24b]
    -   @cartesi/rpc@2.0.0-alpha.22

## 2.0.0-alpha.30

### Patch Changes

-   6f8cbf9: Implement the new methods getWithdrawal and listWithdrawals including the new withdrawal converter. Also update the application-converter.
-   76ea041: Upgrade rollups-contracts to version 3.0.0-alpha.6. The dependencies on Cannon and NPM packages were removed.
    The information is collected from a GitHub release.
-   Updated dependencies [c99de89]
    -   @cartesi/rpc@2.0.0-alpha.21

## 2.0.0-alpha.29

### Patch Changes

-   c096acf: adding nullable to some RPC return fields
-   f950a4a: bump dependencies
-   9b690ab: Bump @cartesi/rollups package to v2.2.0 and cannon inspection to lookup version 2.2.0
-   Updated dependencies [c096acf]
-   Updated dependencies [f950a4a]
-   Updated dependencies [0285ea5]
    -   @cartesi/rpc@2.0.0-alpha.20

## 2.0.0-alpha.28

### Patch Changes

-   060c58f: fix build

## 2.0.0-alpha.27

### Patch Changes

-   55f18c4: bump dependencies

## 2.0.0-alpha.26

### Patch Changes

-   bb7f20e: Change chainId from 13370 to 31337
-   Updated dependencies [bb7f20e]
    -   @cartesi/rpc@2.0.0-alpha.19

## 2.0.0-alpha.25

### Patch Changes

-   f8ae86a: rename claim_hash to outputs_merkle_root
-   Updated dependencies [f8ae86a]
    -   @cartesi/rpc@2.0.0-alpha.18

## 2.0.0-alpha.24

### Patch Changes

-   de930c1: fix list params

## 2.0.0-alpha.23

### Patch Changes

-   7f99c5e: fix missing listTournaments params

## 2.0.0-alpha.22

### Patch Changes

-   7c629af: fix match winner commitment definition
-   Updated dependencies [7c629af]
    -   @cartesi/rpc@2.0.0-alpha.17

## 2.0.0-alpha.21

### Patch Changes

-   af101d3: Defining enum types
-   Updated dependencies [af101d3]
    -   @cartesi/rpc@2.0.0-alpha.16

## 2.0.0-alpha.20

### Patch Changes

-   86238a5: Fix nullable results
-   Updated dependencies [86238a5]
    -   @cartesi/rpc@2.0.0-alpha.15

## 2.0.0-alpha.19

### Patch Changes

-   ec3cfa1: RPC changes
-   Updated dependencies [ec3cfa1]
    -   @cartesi/rpc@2.0.0-alpha.14

## 2.0.0-alpha.18

### Patch Changes

-   d2357b8: tournament winner
-   Updated dependencies [d2357b8]
    -   @cartesi/rpc@2.0.0-alpha.13

## 2.0.0-alpha.17

### Patch Changes

-   1b4585b: fix commitments list

## 2.0.0-alpha.16

### Patch Changes

-   c396f9e: PRT methods
-   Updated dependencies [b9a2482]
    -   @cartesi/rpc@2.0.0-alpha.12

## 2.0.0-alpha.15

### Patch Changes

-   9cffb8b: fix return type of cartesi_getProcessedInputCount
-   Updated dependencies [9cffb8b]
    -   @cartesi/rpc@2.0.0-alpha.11

## 2.0.0-alpha.14

### Patch Changes

-   365dabb: reverting back to tsup
-   Updated dependencies [365dabb]
    -   @cartesi/rpc@2.0.0-alpha.10

## 2.0.0-alpha.13

### Patch Changes

-   8c498fd: add descending optional parameter
-   2ab9548: tsdown packaging
-   34017b2: New getNodeVersion and getChainId methods
-   1ae67fb: add all rollups abis to package
-   Updated dependencies [15915c3]
-   Updated dependencies [8c498fd]
-   Updated dependencies [2ab9548]
    -   @cartesi/rpc@2.0.0-alpha.9

## 2.0.0-alpha.12

### Patch Changes

-   a6a79d7: definition of cartesi chain
-   4946810: add dataAvailability info
-   9b3fa22: Bump dependencies
-   Updated dependencies [5e00d57]
    -   @cartesi/rpc@2.0.0-alpha.8

## 2.0.0-alpha.11

### Patch Changes

-   e63018a: bump rollups-contracts to 2.0.0
-   7a88f7e: bump dependencies
-   3ff8e20: fix files in package

## 2.0.0-alpha.10

### Patch Changes

-   aaf61ca: fix queries with optional fields

## 2.0.0-alpha.9

### Patch Changes

-   7ce81ae: fix output type: output_hashes_siblings is nullable
-   Updated dependencies [7ce81ae]
    -   @cartesi/rpc@2.0.0-alpha.7

## 2.0.0-alpha.8

### Patch Changes

-   715df3f: bump dependencies
-   7e06ba6: lint
-   Updated dependencies [715df3f]
-   Updated dependencies [7e06ba6]
    -   @cartesi/rpc@2.0.0-alpha.6

## 2.0.0-alpha.7

### Patch Changes

-   871fb13: fix packaging and bump dependencies
-   Updated dependencies [871fb13]
    -   @cartesi/rpc@2.0.0-alpha.5

## 2.0.0-alpha.6

### Patch Changes

-   7bc3da2: type for OutputType
-   Updated dependencies [967147d]
    -   @cartesi/rpc@2.0.0-alpha.4

## 2.0.0-alpha.5

### Patch Changes

-   c0f29cb: replace LastAcceptedEpoch with LastAcceptedEpochIndex
-   Updated dependencies [c0f29cb]
    -   @cartesi/rpc@2.0.0-alpha.3

## 2.0.0-alpha.4

### Patch Changes

-   2cefdee: adding some types

## 2.0.0-alpha.3

### Patch Changes

-   f4caca5: fix output typings
-   Updated dependencies [f4caca5]
    -   @cartesi/rpc@2.0.0-alpha.2

## 2.0.0-alpha.2

### Patch Changes

-   1044dae: fix dataAvailability parsing
-   604c8e6: Fix executionParameters fields types
-   fd69855: fix CartesiPublicClient type definition
-   adc342b: export additional types
-   07a529e: make reason optional
-   Updated dependencies [1dbff18]
-   Updated dependencies [2d39391]
    -   @cartesi/rpc@2.0.0-alpha.1

## 2.0.0-alpha.1

### Patch Changes

-   1dbb582: fix wagmi cli config
-   1b203cf: remove unused graphql lib

## 2.0.0-alpha.0

### Major Changes

-   8a1982e: initial version

### Patch Changes

-   Updated dependencies [c45c0c7]
    -   @cartesi/rpc@2.0.0-alpha.0
