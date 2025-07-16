const hre = require("hardhat");

/**
 * Deploy example contracts for testing
 */
async function main() {
  console.log("Deploying example contracts...\n");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deployer:", deployer.address);

  // Deploy ExampleTarget
  const ExampleTarget = await hre.ethers.getContractFactory("ExampleTarget");
  const exampleTarget = await ExampleTarget.deploy();
  await exampleTarget.waitForDeployment();
  console.log("✅ ExampleTarget:", await exampleTarget.getAddress());

  console.log("\nExample contracts deployed!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

