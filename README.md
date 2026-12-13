# Delegatecall Assignment

A small, dependency-free Foundry project that demonstrates Solidity `delegatecall` using two contracts.

## What delegatecall does

A normal call runs another contract's code with that other contract's storage and address. `delegatecall` runs the other contract's code while keeping the calling contract's storage and address context.

Here, `ContractA` calls the `updateNumber` code written in `ContractB`. That code writes `storedNumber` and `lastCaller` into storage belonging to `ContractA`. Calling `ContractB.updateNumber` directly writes into `ContractB` instead.

During a delegatecall, `msg.sender` stays as the original external caller. If Alice calls `ContractA.updateThroughDelegatecall`, the code from ContractB sees Alice as `msg.sender`, not ContractA. In a direct call to ContractB, it sees the direct caller.

## Storage layout

`ContractA` and `ContractB` declare the same types in the same order: `storedNumber` in slot 0 and `lastCaller` in slot 1. Delegatecalled code interprets the caller's storage using its own layout. Changing the order or types can write to the wrong slots and corrupt data.

## Requirements and local commands

Install Foundry (`forge`, `cast`, and `anvil`). Foundry uses Solidity 0.8.24 as configured below.

```sh
forge build
forge test -vv
```

Tests compare the two contracts' values, cover direct and delegated calls, check the value of `msg.sender`, and check failed-call handling.

## Deploy to Sepolia

Copy `.env.example` to `.env`, then set `PRIVATE_KEY` and `SEPOLIA_RPC_URL`. Keep `.env` private. Run from this project folder:

```sh
forge script script/DeploySepolia.s.sol:DeploySepolia --rpc-url sepolia --broadcast
```

The deployment script deploys `ContractB` first, then deploys `ContractA` with that implementation address. Save both deployment addresses from the command output.

## Error handling and safety

`ContractA` rejects an implementation address with no contract code. If the delegatecall fails, `DelegateCallFailed` contains the implementation's revert data. `ContractB` deliberately rejects the maximum `uint256` value so the failure path can be tested.

Delegatecall lets implementation code write the caller's storage and execute with the caller's address and balance context. Only delegatecall trusted, storage-layout-compatible code. This example is educational and intentionally small.
