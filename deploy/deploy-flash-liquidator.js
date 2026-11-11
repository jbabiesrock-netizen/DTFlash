require("dotenv").config();
const { ethers, run } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying FlashLiquidator with account:", deployer.address);
  console.log("Account balance:", ethers.utils.formatEther(await deployer.getBalance()));

  const lendingPoolAddressesProvider = "0xb53c1a33016b2dc2ff3653530bff1848a515c8c5"; // Aave v2 mainnet

  const FlashLiquidator = await ethers.getContractFactory("FlashLiquidator");
  const flashLiquidator = await FlashLiquidator.deploy(lendingPoolAddressesProvider);

  await flashLiquidator.deployed();

  console.log("FlashLiquidator deployed to:", flashLiquidator.address);

  if (process.env.ETHERSCAN_API_KEY) {
    console.log("Waiting for contract verification...");
    try {
      await run("verify:verify", {
        address: flashLiquidator.address,
        constructorArguments: [lendingPoolAddressesProvider],
      });
      console.log("Contract verified");
    } catch (err) {
      console.warn("Verification failed:", err.message);
    }
  } else {
    console.log("ETHERSCAN_API_KEY not set; skipping verification.");
  }
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
