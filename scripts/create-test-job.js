const hre = require("hardhat");

/**
 * Creates a test job for demonstration purposes
 * Usage: npx hardhat run scripts/create-test-job.js --network localhost
 */

async function main() {
  console.log("Creating test job...\n");

  const [signer] = await hre.ethers.getSigners();
  console.log("Using account:", signer.address);

  // Contract addresses (update these)
  const SCHEDULER_GATEWAY = process.env.SCHEDULER_GATEWAY_ADDRESS;
  const EXAMPLE_TARGET = process.env.EXAMPLE_TARGET_ADDRESS;

  if (!SCHEDULER_GATEWAY || !EXAMPLE_TARGET) {
    console.error("Please set SCHEDULER_GATEWAY_ADDRESS and EXAMPLE_TARGET_ADDRESS in .env");
    process.exit(1);
  }

  // Get contract instances
  const schedulerGateway = await hre.ethers.getContractAt(
    "SchedulerGateway",
    SCHEDULER_GATEWAY
  );

  const exampleTarget = await hre.ethers.getContractAt(
    "ExampleTarget",
    EXAMPLE_TARGET
  );

  // Job parameters
  const target = await exampleTarget.getAddress();
  const functionSelector = exampleTarget.interface.getFunction("executeScheduledAction").selector;
  const scheduleType = 1; // Recurring
  const cronRule = "";
  const interval = 300; // 5 minutes
  const startTime = Math.floor(Date.now() / 1000) + 60; // Start in 1 minute
  const endTime = startTime + (3600 * 24); // Run for 24 hours

  console.log("Job Configuration:");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("Target Contract:", target);
  console.log("Function Selector:", functionSelector);
  console.log("Schedule Type: Recurring");
  console.log("Interval:", interval, "seconds");
  console.log("Start Time:", new Date(startTime * 1000).toISOString());
  console.log("End Time:", new Date(endTime * 1000).toISOString());
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

  // Create job
  console.log("Creating job...");
  const tx = await schedulerGateway.createJob(
    target,
    functionSelector,
    scheduleType,
    cronRule,
    interval,
    startTime,
    endTime
  );

  console.log("Transaction sent:", tx.hash);
  const receipt = await tx.wait();
  console.log("Transaction confirmed in block:", receipt.blockNumber);

  // Extract job ID from event
  const jobCreatedEvent = receipt.logs
    .map(log => {
      try {
        return schedulerGateway.interface.parseLog(log);
      } catch {
        return null;
      }
    })
    .find(event => event && event.name === "JobCreated");

  if (jobCreatedEvent) {
    const jobId = jobCreatedEvent.args.jobId;
    console.log("\n✅ Job created successfully!");
    console.log("Job ID:", jobId.toString());
    
    // Get job details
    const job = await schedulerGateway.getJob(jobId);
    console.log("\nJob Details:");
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    console.log("Owner:", job.owner);
    console.log("Status:", getStatusName(job.status));
    console.log("Execution Count:", job.executionCount.toString());
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  } else {
    console.log("\n⚠️  Job created but could not extract job ID");
  }
}

function getStatusName(status) {
  const statuses = ["Active", "Paused", "Cancelled", "Completed"];
  return statuses[status] || "Unknown";
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

