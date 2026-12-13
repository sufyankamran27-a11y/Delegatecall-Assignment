// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ContractA} from "../src/ContractA.sol";
import {ContractB} from "../src/ContractB.sol";

interface Vm {
    function expectRevert(bytes calldata) external;
    function prank(address) external;
    function startBroadcast(uint256) external;
    function stopBroadcast() external;
    function envUint(string calldata) external returns (uint256);
}

contract DeploySepolia {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ContractA app, ContractB implementation) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerKey);
        implementation = new ContractB();
        app = new ContractA(address(implementation));
        vm.stopBroadcast();
    }
}
