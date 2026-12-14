// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Script } from "forge-std/Script.sol";
import { Counter } from "../src/Counter.sol";

contract DeployCounter is Script {
    function run() external returns (Counter counter) {
        uint256 initialNumber = vm.envOr("INITIAL_NUMBER", uint256(10));

        vm.startBroadcast();
        counter = new Counter(initialNumber);
        vm.stopBroadcast();
    }
}
