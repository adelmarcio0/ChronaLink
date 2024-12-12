const hre = require("hardhat");

async function main() {
  console.log("Starting ChronaLink deployment...");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);
  console.log("Account balance:", (await deployer.provider.getBalance(deployer.address)).toString());

  // Deploy AccessRegistry
  console.log("\n1. Deploying AccessRegistry...");
  const AccessRegistry = await hre.ethers.getContractFactory("AccessRegistry");
  const accessRegistry = await AccessRegistry.deploy(deployer.address);
  await accessRegistry.waitForDeployment();
  console.log("AccessRegistry deployed to:", await accessRegistry.getAddress());

  // Deploy JobRegistry
  console.log("\n2. Deploying JobRegistry...");
  const JobRegistry = await hre.ethers.getContractFactory("JobRegistry");
  const jobRegistry = await JobRegistry.deploy();
  await jobRegistry.waitForDeployment();
  console.log("JobRegistry deployed to:", await jobRegistry.getAddress());

  // Deploy ExecutorPool
  console.log("\n3. Deploying ExecutorPool...");
  const ExecutorPool = await hre.ethers.getContractFactory("ExecutorPool");
  const executorPool = await ExecutorPool.deploy(
    await accessRegistry.getAddress(),
    hre.ethers.parseEther("0.01") // 0.01 ETH reward per execution
  );
  await executorPool.waitForDeployment();
  console.log("ExecutorPool deployed to:", await executorPool.getAddress());

  // Deploy ExecutionGuard
  console.log("\n4. Deploying ExecutionGuard...");
  const ExecutionGuard = await hre.ethers.getContractFactory("ExecutionGuard");
  const executionGuard = await ExecutionGuard.deploy(await accessRegistry.getAddress());
  await executionGuard.waitForDeployment();
  console.log("ExecutionGuard deployed to:", await executionGuard.getAddress());

  // Deploy SchedulerGateway
  console.log("\n5. Deploying SchedulerGateway...");
  const SchedulerGateway = await hre.ethers.getContractFactory("SchedulerGateway");
  const schedulerGateway = await SchedulerGateway.deploy(
    await accessRegistry.getAddress(),
    await jobRegistry.getAddress(),
    await executorPool.getAddress(),
    await executionGuard.getAddress()
  );
  await schedulerGateway.waitForDeployment();
  console.log("SchedulerGateway deployed to:", await schedulerGateway.getAddress());

  // Deploy TreasuryModule
  console.log("\n6. Deploying TreasuryModule...");
  const TreasuryModule = await hre.ethers.getContractFactory("TreasuryModule");
  const treasuryModule = await TreasuryModule.deploy(await accessRegistry.getAddress());
  await treasuryModule.waitForDeployment();
  console.log("TreasuryModule deployed to:", await treasuryModule.getAddress());

  // Deploy ChainlinkAutomationAdapter
  console.log("\n7. Deploying ChainlinkAutomationAdapter...");
  const ChainlinkAutomationAdapter = await hre.ethers.getContractFactory("ChainlinkAutomationAdapter");
  const automationAdapter = await ChainlinkAutomationAdapter.deploy(
    await schedulerGateway.getAddress(),
    await jobRegistry.getAddress()
  );
  await automationAdapter.waitForDeployment();
  console.log("ChainlinkAutomationAdapter deployed to:", await automationAdapter.getAddress());

  // Setup initial roles
  console.log("\n8. Setting up initial roles...");
  await accessRegistry.grantJobOwnerRole(deployer.address);
  console.log("Granted JOB_OWNER_ROLE to deployer");

  console.log("\n✅ Deployment completed successfully!");
  console.log("\n📋 Contract Addresses:");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("AccessRegistry:              ", await accessRegistry.getAddress());
  console.log("JobRegistry:                 ", await jobRegistry.getAddress());
  console.log("ExecutorPool:                ", await executorPool.getAddress());
  console.log("ExecutionGuard:              ", await executionGuard.getAddress());
  console.log("SchedulerGateway:            ", await schedulerGateway.getAddress());
  console.log("TreasuryModule:              ", await treasuryModule.getAddress());
  console.log("ChainlinkAutomationAdapter:  ", await automationAdapter.getAddress());
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

