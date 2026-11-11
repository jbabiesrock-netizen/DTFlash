require("dotenv").config();
const { ethers } = require("hardhat");

const walletsToCheck = [
  "0xYourWalletAddress1",
  "0xYourWalletAddress2",
  // Add more addresses here
];

async function main() {
  for (const address of walletsToCheck) {
    const balance = await ethers.provider.getBalance(address);
    console.log(`Wallet ${address} balance: ${ethers.utils.formatEther(balance)} ETH`);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
