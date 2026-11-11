require("dotenv").config();
const { ethers } = require("hardhat");

async function main() {
  const [wallet] = await ethers.getSigners();

  console.log(`Balance monitor for wallet: ${wallet.address}`);

  const balance = await wallet.getBalance();
  console.log("ETH Balance:", ethers.utils.formatEther(balance));
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("Error in balance-monitor.js", error);
    process.exit(1);
  });
