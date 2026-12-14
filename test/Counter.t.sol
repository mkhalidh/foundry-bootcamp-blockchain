// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test } from "forge-std/Test.sol";
import { Counter } from "../src/Counter.sol";

contract CounterTest is Test {
    Counter private counter;

    function setUp() external {
        counter = new Counter(10);
    }

    function testIncrementSuccessfullyUpdatesNumber() external {
        counter.increment(5);

        assertEq(counter.getNumber(), 15);
    }

    function testIncrementRevertsWhenAmountIsZero() external {
        vm.expectRevert(Counter.Counter__ZeroIncrement.selector);

        counter.increment(0);
    }
}
