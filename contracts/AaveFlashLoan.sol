// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@aave/core-v3/contracts/flashloan/base/FlashLoanSimpleReceiverBase.sol";
import "@aave/core-v3/contracts/interfaces/IPoolAddressesProvider.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AaveFlashLoan is FlashLoanSimpleReceiverBase {
    address payable public owner;

    constructor(address provider)
        FlashLoanSimpleReceiverBase(IPoolAddressesProvider(provider))
    {
        owner = payable(msg.sender);
    }

    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata params
    )
        external
        override
        returns (bool)
    {
        // ✅ Flash loan received: put your logic here (e.g., arbitrage, liquidation, etc.)

        // Approve the loan + fee repayment
        uint256 totalOwed = amount + premium;
        IERC20(asset).approve(address(POOL), totalOwed);

        return true;
    }

    function requestFlashLoan(address token, uint256 amount) public {
        require(msg.sender == owner, "Only owner can borrow");

        POOL.flashLoanSimple(
            address(this),
            token,
            amount,
            "",
            0
        );
    }

    function withdraw(address token) public {
        require(msg.sender == owner, "Only owner");
        IERC20(token).transfer(owner, IERC20(token).balanceOf(address(this)));
    }
}