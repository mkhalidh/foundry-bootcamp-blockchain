// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Counter
/// @notice Stores a number that can only be increased by a positive amount.
contract Counter {
    error Counter__ZeroIncrement();

    uint256 private s_number;

    event NumberIncremented(address indexed caller, uint256 amount, uint256 newNumber);

    constructor(uint256 initialNumber) {
        s_number = initialNumber;
    }

    /// @notice Increases the stored number.
    /// @dev Reverts when `amount` is zero so the revert path can be tested.
    function increment(uint256 amount) external {
        if (amount == 0) revert Counter__ZeroIncrement();

        s_number += amount;
        emit NumberIncremented(msg.sender, amount, s_number);
    }

    function getNumber() external view returns (uint256) {
        return s_number;
    }
}
