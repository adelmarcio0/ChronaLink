const hre = require("hardhat");

async function main() {
  const jobId = process.env.JOB_ID;
  const SCHEDULER_GATEWAY = process.env.SCHEDULER_GATEWAY_ADDRESS;

  if (!jobId || !SCHEDULER_GATEWAY) {
    console.error("Set JOB_ID and SCHEDULER_GATEWAY_ADDRESS");
    process.exit(1);
  }

  const schedulerGateway = await hre.ethers.getContractAt(
    "SchedulerGateway",
    SCHEDULER_GATEWAY
  );

  console.log(`Resuming job ${jobId}...`);
  const tx = await schedulerGateway.resumeJob(jobId);
  await tx.wait();
  console.log("✅ Job resumed");
}

main().then(() => process.exit(0)).catch(console.error);

