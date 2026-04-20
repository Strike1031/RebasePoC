// SPDX-License-Identifier: MIT
pragma solidity 0.8.21;

/// @dev Minimal stand-in for StakeStone `AssetsVault` (withdraw only).
contract AssetsVault {
    address public stoneVault;
    address public strategyController;

    constructor(address _stoneVault, address _strategyController) {
        require(_stoneVault != address(0), "ZERO");
        stoneVault = _stoneVault;
        strategyController = _strategyController;
    }

    function setStrategyController(address c) external {
        require(strategyController == address(0), "set");
        require(msg.sender == stoneVault, "sv");
        strategyController = c;
    }

    modifier onlyPermit() {
        require(
            msg.sender == stoneVault || msg.sender == strategyController,
            "not permit"
        );
        _;
    }

    function withdraw(address payable to, uint256 amount) external onlyPermit {
        require(address(this).balance >= amount, "bal");
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "xfer");
    }

    receive() external payable {}
}
