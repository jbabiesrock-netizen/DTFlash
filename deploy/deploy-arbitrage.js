async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  const Arbitrage = await ethers.getContractFactory("YourArbitrageContract");
  const arbitrage = await Arbitrage.deploy();
  await arbitrage.deployed();

  console.log("Arbitrage deployed to:", arbitrage.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
