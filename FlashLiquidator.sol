// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

interface ILendingPoolAddressesProvider {
    function getLendingPool() external view returns (address);
}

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

contract FlashLiquidator is IFlashLoanReceiver, Ownable, ReentrancyGuard {
    ILendingPoolAddressesProvider public immutable addressesProvider;
    ILendingPool public immutable lendingPool;

    event LiquidationExecuted(address[] assets, uint256[] amounts, uint256[] premiums);
    event Withdrawn(address token, uint256 amount);
    event WithdrawnETH(uint256 amount);

    constructor(address _addressesProvider) {
        addressesProvider = ILendingPoolAddressesProvider(_addressesProvider);
        lendingPool = ILendingPool(addressesProvider.getLendingPool());
    }

    // Initiate flashloan for liquidation
    function startLiquidation(
        address[] calldata assets,
        uint256[] calldata amounts,
        bytes calldata params
    ) external onlyOwner {
        uint256[] memory modes = new uint256[](assets.length);
        for (uint256 i = 0; i < assets.length; i++) {
            modes[i] = 0; // 0 = flash loan mode (no debt)
        }
        lendingPool.flashLoan(address(this), assets, amounts, modes, address(this), params, 0);
    }

    // Aave callback after flashloaned assets sent
    function executeOperation(
        address[] calldata assets,
        uint256[] calldata amounts,
        uint256[] calldata premiums,
        address initiator,
        bytes calldata params
    ) external override nonReentrant returns (bool) {
        require(msg.sender == address(lendingPool), "Caller must be lending pool");
        require(initiator == address(this), "Initiator must be this contract");

        // TODO: Implement liquidation logic here using `params` to decode liquidation target

        // Approve the LendingPool contract the owed amounts to repay flashloan + premium
        for (uint256 i = 0; i < assets.length; i++) {
            uint256 amountOwing = amounts[i] + premiums[i];
            IERC20(assets[i]).approve(address(lendingPool), amountOwing);
        }

        emit LiquidationExecuted(assets, amounts, premiums);
        return true;
    }

    // Withdraw any ERC20 tokens stuck in contract
    function withdrawTokens(address token) external onlyOwner {
        uint256 balance = IERC20(token).balanceOf(address(this));
        require(balance > 0, "No token balance");
        IERC20(token).transfer(owner(), balance);
        emit Withdrawn(token, balance);
    }

    // Withdraw ETH stuck in contract
    function withdrawETH() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No ETH balance");
        payable(owner()).transfer(balance);
        emit WithdrawnETH(balance);
    }

    receive() external payable {}
}
