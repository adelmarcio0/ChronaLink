const hre = require("hardhat");

/**
 * Script to grant roles to addresses
 * Usage: npx hardhat run scripts/grant-roles.js --network arbitrum
 */

async function main() {
  console.log("Starting role management...\n");

  const ACCESS_REGISTRY_ADDRESS = process.env.ACCESS_REGISTRY_ADDRESS;
  
  if (!ACCESS_REGISTRY_ADDRESS) {
    console.error("Please set ACCESS_REGISTRY_ADDRESS in .env");
    process.exit(1);
  }

  const [admin] = await hre.ethers.getSigners();
  console.log("Admin address:", admin.address);

  const accessRegistry = await hre.ethers.getContractAt(
    "AccessRegistry",
    ACCESS_REGISTRY_ADDRESS
  );

  // Addresses to grant roles (update these)
  const executors = process.env.EXECUTORS?.split(',') || [];
  const jobOwners = process.env.JOB_OWNERS?.split(',') || [];

  console.log("\nGranting Executor Roles...");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  
  for (const executor of executors) {
    if (!executor) continue;
    try {
      console.log(`Granting executor role to: ${executor}`);
      const tx = await accessRegistry.grantExecutorRole(executor);
      await tx.wait();
      console.log(`✅ Granted\n`);
    } catch (error) {
      console.error(`❌ Failed: ${error.message}\n`);
    }
  }

  console.log("\nGranting Job Owner Roles...");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  
  for (const owner of jobOwners) {
    if (!owner) continue;
    try {
      console.log(`Granting job owner role to: ${owner}`);
      const tx = await accessRegistry.grantJobOwnerRole(owner);
      await tx.wait();
      console.log(`✅ Granted\n`);
    } catch (error) {
      console.error(`❌ Failed: ${error.message}\n`);
    }
  }

  console.log("Role management completed!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

