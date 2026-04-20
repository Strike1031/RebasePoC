// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity 0.8.21;

library TransferHelper {
    function safeTransferETH(address to, uint256 value) internal {
        (bool success, ) = to.call{value: value}("");
        require(success, "TransferHelper: ETH_TRANSFER_FAILED");
    }
}
