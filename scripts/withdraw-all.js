require("dotenv").config();
const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();

  const CONTRACT_ADDRESS = process.env.CONTRACT_ADDRESS;
  if (!CONTRACT_ADDRESS) {
    throw new Error("Set CONTRACT_ADDRESS in .env file");
  }

  const FlashLiquidator = await ethers.getContractFactory("FlashLiquidator");
  const contract = await FlashLiquidator.attach(CONTRACT_ADDRESS);

  console.log(`Withdrawing all tokens and ETH from contract at ${CONTRACT_ADDRESS}`);

  // Example tokens to withdraw; add your tokens here as needed
  const tokens = [
    "0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2", // WETH
    "0xA0b86991c6218b36c1d19d4a2e9eb0ce3606eb48", // USDC
    "0x6B175474E89094C44Da98b954EedeAC495271d0F", // DAI
  ];

  for (const tokenAddress of tokens) {
    try {
      const token = await ethers.getContractAt("IERC20", tokenAddress);
      const balance = await token.balanceOf(contract.address);
      if (balance.gt(0)) {
        console.log(`Withdrawing ${ethers.utils.formatUnits(balance, 18)} tokens from ${tokenAddress}`);
        const tx = await contract.withdrawTokens(tokenAddress);
        await tx.wait();
        console.log(`Withdrawn tokens from ${tokenAddress}`);
      }
    } catch (err) {
      console.warn(`Failed to withdraw tokens from ${tokenAddress}: ${err.message}`);
    }
  }

  // Withdraw ETH
  const ethBalance = await ethers.provider.getBalance(contract.address);
  if (ethBalance.gt(0)) {
    console.log(`Withdrawing ${ethers.utils.formatEther(ethBalance)} ETH`);
    const tx = await contract.withdrawETH();
    await tx.wait();
    console.log("ETH withdrawn");
  } else {
    console.log("No ETH to withdraw");
  }

  console.log("Withdraw all completed.");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("Withdraw-all script error:", error);
    process.exit(1);
  });

