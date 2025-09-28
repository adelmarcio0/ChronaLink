const hre = require("hardhat");

async function main() {
  const SCHEDULER_GATEWAY = process.env.SCHEDULER_GATEWAY_ADDRESS;
  const JOB_REGISTRY = process.env.JOB_REGISTRY_ADDRESS;
  const owner = process.env.OWNER_ADDRESS;

  if (!SCHEDULER_GATEWAY || !JOB_REGISTRY || !owner) {
    console.error("Set required env vars");
    process.exit(1);
  }

  const jobRegistry = await hre.ethers.getContractAt("JobRegistry", JOB_REGISTRY);
  const jobIds = await jobRegistry.getJobsByOwner(owner);

  console.log(`Found ${jobIds.length} jobs for ${owner}\n`);

  for (const jobId of jobIds) {
    const job = await jobRegistry.getJob(jobId);
    console.log(`Job ${jobId}:`);
    console.log(`  Status: ${getStatusName(job.status)}`);
    console.log(`  Type: ${getScheduleType(job.scheduleType)}`);
    console.log(`  Executions: ${job.executionCount.toString()}\n`);
  }
}

function getStatusName(status) {
  return ["Active", "Paused", "Cancelled", "Completed"][status] || "Unknown";
}

function getScheduleType(type) {
  return ["OneTime", "Recurring", "Cron"][type] || "Unknown";
}

main().then(() => process.exit(0)).catch(console.error);

