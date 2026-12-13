// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ContractB} from "./ContractB.sol";

/// @notice Runs ContractB code against ContractA storage.
contract ContractA {
    // Keep these declarations in exactly the same order and types as ContractB.
    uint256 public storedNumber; // storage slot 0
    address public lastCaller;   // storage slot 1

    address public immutable implementation;

    error DelegateCallFailed(bytes returnData);
    error ImplementationHasNoCode(address implementationAddress);

    constructor(address implementationAddress) {
        if (implementationAddress.code.length == 0) {
            revert ImplementationHasNoCode(implementationAddress);
        }
        implementation = implementationAddress;
    }

    function updateThroughDelegatecall(uint256 newNumber) external {
        (bool success, bytes memory returnData) = implementation.delegatecall(
            abi.encodeCall(ContractB.updateNumber, (newNumber))
        );
        if (!success) revert DelegateCallFailed(returnData);
    }
}
