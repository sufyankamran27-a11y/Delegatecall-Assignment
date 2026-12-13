// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice Code contract whose functions can also be called directly.
/// @dev Its storage declarations must stay in exactly the same order as ContractA.
contract ContractB {
    uint256 public storedNumber; // storage slot 0
    address public lastCaller;   // storage slot 1

    error NumberTooLarge(uint256 attemptedNumber);

    function updateNumber(uint256 newNumber) external {
        if (newNumber == type(uint256).max) revert NumberTooLarge(newNumber);
        storedNumber = newNumber;
        lastCaller = msg.sender;
    }
}
