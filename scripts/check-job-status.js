const hre = require("hardhat");

/**
 * Check job status and details
 * Usage: JOB_ID=1 npx hardhat run scripts/check-job-status.js --network arbitrum
 */

async function main() {
  const jobId = process.env.JOB_ID;
  const SCHEDULER_GATEWAY_ADDRESS = process.env.SCHEDULER_GATEWAY_ADDRESS;

  if (!jobId) {
    console.error("Please set JOB_ID environment variable");
    process.exit(1);
  }

  if (!SCHEDULER_GATEWAY_ADDRESS) {
    console.error("Please set SCHEDULER_GATEWAY_ADDRESS in .env");
    process.exit(1);
  }

  console.log(`Checking status for Job ID: ${jobId}\n`);

  const schedulerGateway = await hre.ethers.getContractAt(
    "SchedulerGateway",
    SCHEDULER_GATEWAY_ADDRESS
  );

  try {
    const job = await schedulerGateway.getJob(jobId);
    const canExecuteNow = await schedulerGateway.canExecute(jobId);

    console.log("Job Details");
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    console.log("Job ID:", job.jobId.toString());
    console.log("Owner:", job.owner);
    console.log("Target:", job.target);
    console.log("Schedule Type:", getScheduleTypeName(job.scheduleType));
    console.log("Status:", getStatusName(job.status));
    console.log("\nTiming");
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    console.log("Start Time:", new Date(Number(job.startTime) * 1000).toISOString());
    console.log("End Time:", new Date(Number(job.endTime) * 1000).toISOString());
    
    if (job.scheduleType === 1) {
      console.log("Interval:", job.interval.toString(), "seconds");
    } else if (job.scheduleType === 2) {
      console.log("Cron Rule:", job.cronRule);
    }

    console.log("\nExecution Stats");
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    console.log("Execution Count:", job.executionCount.toString());
    console.log("Last Execution:", 
      job.lastExecutionTime > 0 
        ? new Date(Number(job.lastExecutionTime) * 1000).toISOString()
        : "Never"
    );
    console.log("Nonce:", job.nonce.toString());
    
    console.log("\nCurrent Status");
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    console.log("Can Execute Now:", canExecuteNow ? "✅ Yes" : "❌ No");
    
    const now = Math.floor(Date.now() / 1000);
    if (now < job.startTime) {
      const timeUntilStart = Number(job.startTime) - now;
      console.log(`Starts in: ${formatDuration(timeUntilStart)}`);
    } else if (now > job.endTime) {
      console.log("Status: Ended");
    } else if (job.status === 0) {
      console.log("Status: Active and within execution window");
    }

  } catch (error) {
    console.error("Error fetching job:", error.message);
  }
}

function getScheduleTypeName(type) {
  const types = ["OneTime", "Recurring", "Cron"];
  return types[type] || "Unknown";
}

function getStatusName(status) {
  const statuses = ["Active", "Paused", "Cancelled", "Completed"];
  return statuses[status] || "Unknown";
}

function formatDuration(seconds) {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const secs = seconds % 60;
  return `${hours}h ${minutes}m ${secs}s`;
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

