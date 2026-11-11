// scripts/deploy.js
require("dotenv").config();
const { ethers, run } = require("hardhat");

async function main() {
    const [deployer] = await ethers.getSigners();

    console.log("DTFlash, deployer.address);
    console.log("💰 Account balance:", ethers.utils.formatEther(await deployer.getBalance()), "ETH");

    // Aave v3 Ethereum mainnet PoolAddressesProvider
    const AAVE_ADDRESSES_PROVIDER = "0x2f39d218133AFaB8F2B6C4F5fC0cB9d4C34F6F2F"; 

    // Deploy contract
    const DTFlash = await ethers.getContractFactory("DTFlash");
    const DTFlash = await DTFlash.deploy(AAVE_ADDRESSES_PROVIDER);

    await DTFlash.deployed();
    console.log("DTFlash at:", DTFlash.address);

    // Optional: Verify on Etherscan if API key exists
    if (process.env.ETHERSCAN_API_KEY) {
        console.log("⏳ Verifying contract on Etherscan...");
        await run("verify:verify", {
            address: DTFlash.address,
            constructorArguments: [AAVE_ADDRESSES_PROVIDER],
        });
    } else {
        console.log("⚠️ No ETHERSCAN_API_KEY found, skipping verification.");
    }

    console.log("✅ Deployment complete!");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
