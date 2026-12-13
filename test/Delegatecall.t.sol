// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ContractA} from "../src/ContractA.sol";
import {ContractB} from "../src/ContractB.sol";

interface Vm {
    function expectRevert(bytes calldata) external;
    function prank(address) external;
}

contract DelegatecallTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ContractA private app;
    ContractB private implementation;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);

    function setUp() public {
        implementation = new ContractB();
        app = new ContractA(address(implementation));
    }

    function testDelegatecallUpdatesContractAOnly() public {
        app.updateThroughDelegatecall(42);
        require(app.storedNumber() == 42, "A number not updated");
        require(implementation.storedNumber() == 0, "B number changed");
    }

    function testDirectCallUpdatesContractBOnly() public {
        implementation.updateNumber(7);
        require(implementation.storedNumber() == 7, "B number not updated");
        require(app.storedNumber() == 0, "A number changed");
    }

    function testDelegatecallPreservesExternalMsgSender() public {
        vm.prank(ALICE);
        app.updateThroughDelegatecall(99);
        require(app.lastCaller() == ALICE, "sender should be external caller");
        require(implementation.lastCaller() == address(0), "B caller should stay empty");
    }

    function testDirectCallRecordsContractBCaller() public {
        vm.prank(BOB);
        implementation.updateNumber(12);
        require(implementation.lastCaller() == BOB, "wrong direct caller");
    }

    function testConstructorRejectsAddressWithoutCode() public {
        vm.expectRevert(abi.encodeWithSelector(ContractA.ImplementationHasNoCode.selector, address(0x1234)));
        new ContractA(address(0x1234));
    }

    function testDelegatecallFailureIsReported() public {
        bytes memory implementationError = abi.encodeWithSelector(
            ContractB.NumberTooLarge.selector,
            type(uint256).max
        );
        vm.expectRevert(abi.encodeWithSelector(ContractA.DelegateCallFailed.selector, implementationError));
        app.updateThroughDelegatecall(type(uint256).max);
        require(app.storedNumber() == 0, "failed call changed A storage");
        require(implementation.storedNumber() == 0, "failed call changed B storage");
    }

    function testStorageLayoutValuesRemainIndependent() public {
        app.updateThroughDelegatecall(1234);
        implementation.updateNumber(5678);
        require(app.storedNumber() == 1234, "A storage overwritten");
        require(implementation.storedNumber() == 5678, "B storage overwritten");
    }
}
