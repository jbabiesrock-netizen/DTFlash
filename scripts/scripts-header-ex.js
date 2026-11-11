require("dotenv").config();
const { ethers } = require("hardhat");

const provider = new ethers.providers.JsonRpcProvider(process.env.MAINNET_RPC_URL);
const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
