// SPDX-License-Identifier: MIT
pragma solidity 0.8.21;

import {TransferHelper} from "./TransferHelper.sol";

/// @dev Minimal strategy for local rebalance / force-withdraw tests.
contract Strategy {
    address public controller;
    uint256 public invested;

    event Deposited(uint256 amount);
    event Withdrawn(uint256 amount);

    function setController(address c) external {
        controller = c;
    }

    function setInvested(uint256 v) external {
        invested = v;
    }

    function getInvestedValue() external returns (uint256) {
        return invested;
    }

    function getAllValue() external returns (uint256) {
        return invested;
    }

    function getPendingValue() external returns (uint256) {
        return 0;
    }

    function clear() external {
        invested = 0;
    }

    function deposit() external payable {
        invested += msg.value;
        emit Deposited(msg.value);
    }

    function withdraw(uint256 amount) external {
        uint256 w = amount > invested ? invested : amount;
        invested -= w;
        TransferHelper.safeTransferETH(payable(msg.sender), w);
        emit Withdrawn(w);
    }

    function instantWithdraw(uint256 amount) external returns (uint256) {
        uint256 w = amount > invested ? invested : amount;
        invested -= w;
        TransferHelper.safeTransferETH(payable(msg.sender), w);
        return w;
    }

    receive() external payable {}
}
