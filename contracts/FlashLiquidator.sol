// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

interface ILendingPool {
    function flashLoan(
        address receiverAddress,
        address[] calldata assets,
        uint256[] calldata amounts,
        uint256[] calldata modes,
        address onBehalfOf,
        bytes calldata params,
        uint16 referralCode
    ) external;
}

interface IFlashLoanReceiver {
    function executeOperation(
        address[] calldata assets,
        uint256[] calldata amounts,
        uint256[] calldata premiums,
        address initiator,
        bytes calldata params
    ) external returns (bool);
}

contract FlashLiquidator is IFlashLoanReceiver, ReentrancyGuard {
    ILendingPool public lendingPool;
    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor(address _lendingPool) {
        lendingPool = ILendingPool(_lendingPool);
        owner = msg.sender;
    }

    // Initiate flashloan for liquidation
    function startLiquidation(
        address[] calldata assets,
        uint256[] calldata amounts,
        bytes calldata params
    ) external onlyOwner {
        uint256[] memory modes = new uint256[](assets.length);
        for (uint i = 0; i < assets.length; i++) {
            modes[i] = 0; // 0 means no debt (flash loan)
        }
        lendingPool.flashLoan(address(this), assets, amounts, modes, address(this), params, 0);
    }

    // Aave calls this function after sending flashloaned amounts
    function executeOperation(
        address[] calldata assets,
        uint256[] calldata amounts,
        uint256[] calldata premiums,
        address initiator,
        bytes calldata params
    ) external override nonReentrant returns (bool) {
        require(msg.sender == address(lendingPool), "Caller must be lending pool");
        require(initiator == address(this), "Initiator must be this contract");

        // TODO: Add your liquidation logic here, e.g.,
        // 1. Decode params for liquidation target
        // 2. Interact with lending protocol to liquidate undercollateralized positions
        // 3. Swap seized collateral to repay flash loan + premium

        // Approve the LendingPool contract allowance to pull the owed amount
        for (uint i = 0; i < assets.length; i++) {
            uint totalOwing = amounts[i] + premiums[i];
            IERC20(assets[i]).approve(address(lendingPool), totalOwing);
        }

        return true;
    }

    // Emergency withdraw tokens stuck in contract
    function withdrawTokens(address token) external onlyOwner {
        uint balance = IERC20(token).balanceOf(address(this));
        require(balance > 0, "No tokens to withdraw");
        IERC20(token).transfer(owner, balance);
    }

    // Emergency withdraw ETH stuck in contract
    function withdrawETH() external onlyOwner {
        uint balance = address(this).balance;
        require(balance > 0, "No ETH to withdraw");
        payable(owner).transfer(balance);
    }

    receive() external payable {}
}
