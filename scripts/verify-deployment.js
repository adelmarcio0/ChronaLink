const hre = require("hardhat");

/**
 * Verifies deployed contracts on Arbiscan
 * Usage: npx hardhat run scripts/verify-deployment.js --network arbitrum
 */

async function main() {
  console.log("Starting contract verification...\n");

  // Contract addresses (update these after deployment)
  const contracts = {
    AccessRegistry: process.env.ACCESS_REGISTRY_ADDRESS || "",
    JobRegistry: process.env.JOB_REGISTRY_ADDRESS || "",
    ExecutorPool: process.env.EXECUTOR_POOL_ADDRESS || "",
    ExecutionGuard: process.env.EXECUTION_GUARD_ADDRESS || "",
    SchedulerGateway: process.env.SCHEDULER_GATEWAY_ADDRESS || "",
    TreasuryModule: process.env.TREASURY_MODULE_ADDRESS || "",
    ChainlinkAutomationAdapter: process.env.AUTOMATION_ADAPTER_ADDRESS || ""
  };

  // Verify each contract
  for (const [name, address] of Object.entries(contracts)) {
    if (!address) {
      console.log(`⚠️  Skipping ${name}: No address provided`);
      continue;
    }

    try {
      console.log(`Verifying ${name} at ${address}...`);
      
      await hre.run("verify:verify", {
        address: address,
        constructorArguments: getConstructorArgs(name, contracts)
      });

      console.log(`✅ ${name} verified successfully\n`);
    } catch (error) {
      if (error.message.includes("Already Verified")) {
        console.log(`✅ ${name} already verified\n`);
      } else {
        console.error(`❌ Error verifying ${name}:`, error.message, "\n");
      }
    }
  }

  console.log("Verification process completed!");
}

function getConstructorArgs(contractName, contracts) {
  const [deployer] = await hre.ethers.getSigners();
  
  switch (contractName) {
    case "AccessRegistry":
      return [deployer.address];
    
    case "JobRegistry":
      return [];
    
    case "ExecutorPool":
      return [
        contracts.AccessRegistry,
        hre.ethers.parseEther("0.01")
      ];
    
    case "ExecutionGuard":
      return [contracts.AccessRegistry];
    
    case "SchedulerGateway":
      return [
        contracts.AccessRegistry,
        contracts.JobRegistry,
        contracts.ExecutorPool,
        contracts.ExecutionGuard
      ];
    
    case "TreasuryModule":
      return [contracts.AccessRegistry];
    
    case "ChainlinkAutomationAdapter":
      return [
        contracts.SchedulerGateway,
        contracts.JobRegistry
      ];
    
    default:
      return [];
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

