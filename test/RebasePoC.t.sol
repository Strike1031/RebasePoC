// SPDX-License-Identifier: MIT
pragma solidity 0.8.21;

import {Test} from "forge-std/Test.sol";

import {AssetsVault} from "../src/AssetsVault.sol";
import {Strategy} from "../src/Strategy.sol";
import {StrategyController} from "../src/StrategyController.sol";

/// @notice Integration PoC: deploys `StrategyController` + mocks and calls `rebaseStrategies`.
/// @dev Use this as the runnable artifact for bug bounty submissions. See `README.md` for setup.
contract RebasePoCTest is Test {
    AssetsVault internal assets;
    StrategyController internal controller;
    Strategy internal s0;
    Strategy internal s1;
    Strategy internal s2;
    Strategy internal s3;

    function setUp() public {
        s0 = new Strategy();
        s1 = new Strategy();
        s2 = new Strategy();
        s3 = new Strategy();

        assets = new AssetsVault(address(this), address(0));

        address[] memory strats = new address[](4);
        strats[0] = address(s0);
        strats[1] = address(s1);
        strats[2] = address(s2);
        strats[3] = address(s3);

        uint256[] memory rs = new uint256[](4);
        rs[0] = 250_000;
        rs[1] = 250_000;
        rs[2] = 250_000;
        rs[3] = 250_000;

        controller = new StrategyController(payable(address(assets)), strats, rs);
        assets.setStrategyController(address(controller));

        s0.setController(address(controller));
        s1.setController(address(controller));
        s2.setController(address(controller));
        s3.setController(address(controller));

        vm.deal(address(assets), 100 ether);
        vm.deal(address(controller), 20 ether);

        // Total valid value 8000; equal 25% ratios => target 2000 each.
        s0.setInvested(4000);
        s1.setInvested(4000);
        s2.setInvested(0);
        s3.setInvested(0);

        vm.deal(address(s0), 10 ether);
        vm.deal(address(s1), 10 ether);
    }

    function test_rebase_mixed_withdraw_and_deposit() public {
        controller.rebaseStrategies(0, 0);

        assertEq(s0.invested(), 2000, "s0 should withdraw 2000");
        assertEq(s1.invested(), 2000, "s1 should withdraw 2000");
        assertEq(s2.invested(), 2000, "s2 should receive deposit 2000");
        assertEq(s3.invested(), 2000, "s3 should receive deposit 2000");
    }

    function test_rebase_with_assets_pull_in() public {
        uint256 pull = 1 ether;
        vm.deal(address(controller), pull);
        uint256 pre = address(controller).balance;

        s0.setInvested(0);
        s1.setInvested(0);
        s2.setInvested(0);
        s3.setInvested(0);

        controller.rebaseStrategies(pull, 0);

        assertEq(address(assets).balance, 100 ether, "assets should end with original balance after repay");
        assertGt(s0.invested() + s1.invested() + s2.invested() + s3.invested(), 0, "deposits should land in strategies");
        assertLe(address(controller).balance, pre, "controller should not retain the pulled ETH after rebalance");
    }
}
