const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contract with address:", deployer.address);

  const balance = await deployer.getBalance();
  console.log("Deployer balance:", ethers.utils.formatEther(balance), "ETH");

  const AaveFlashLoan = await ethers.getContractFactory("AaveFlashLoan");

  // Aave PoolAddressesProvider for Mainnet (needed by Aave V3)
  const providerAddress = "0xb53c1a33016b2dc2ff3653530bff1848a515c8c5"; // Aave v2 (mainnet)

  const flashLoanContract = await AaveFlashLoan.deploy(providerAddress);
  await flashLoanContract.deployed();

  console.log("FlashLoan contract deployed to:", flashLoanContract.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
