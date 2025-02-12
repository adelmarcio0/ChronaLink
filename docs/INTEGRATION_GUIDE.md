# ChronaLink Integration Guide

## Quick Start

This guide will help you integrate ChronaLink into your smart contract for automated scheduling.

## Prerequisites

- Deployed ChronaLink contracts on Arbitrum
- Smart contract that needs scheduled execution
- Job owner role granted by admin

## Step-by-Step Integration

### 1. Prepare Your Target Contract

Your contract should have functions that you want to execute on a schedule:

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MyDApp {
    event DailyTaskExecuted(uint256 timestamp);
    
    // This function will be called by ChronaLink
    function executeDailyTask() external {
        // Your automated logic here
        emit DailyTaskExecuted(block.timestamp);
    }
    
    // With parameters
    function executeWithParams(uint256 value, address user) external {
        // Your logic with parameters
    }
}
```

### 2. Get Job Owner Role

Request the admin to grant you job owner role:

```javascript
const accessRegistry = await ethers.getContractAt(
    "AccessRegistry",
    ACCESS_REGISTRY_ADDRESS
);

// Admin executes this
await accessRegistry.grantJobOwnerRole(YOUR_ADDRESS);
```

### 3. Create a Scheduled Job

#### One-Time Execution

Schedule a function to run once at a specific time:

```javascript
const schedulerGateway = await ethers.getContractAt(
    "SchedulerGateway",
    SCHEDULER_GATEWAY_ADDRESS
);

const targetAddress = MY_DAPP_ADDRESS;
const functionSelector = ethers.id("executeDailyTask()").slice(0, 10);
const scheduleType = 0; // OneTime
const cronRule = "";
const interval = 0;
const startTime = Math.floor(Date.now() / 1000) + 86400; // 24 hours from now
const endTime = startTime + 3600; // 1 hour execution window

const tx = await schedulerGateway.createJob(
    targetAddress,
    functionSelector,
    scheduleType,
    cronRule,
    interval,
    startTime,
    endTime
);

const receipt = await tx.wait();
// Extract jobId from JobCreated event
const jobId = receipt.events.find(e => e.event === 'JobCreated').args.jobId;
console.log("Job created with ID:", jobId);
```

#### Recurring Execution

Schedule a function to run repeatedly:

```javascript
const scheduleType = 1; // Recurring
const interval = 3600; // Every hour
const startTime = Math.floor(Date.now() / 1000) + 3600;
const endTime = startTime + (86400 * 30); // Run for 30 days

const tx = await schedulerGateway.createJob(
    targetAddress,
    functionSelector,
    scheduleType,
    "",
    interval,
    startTime,
    endTime
);
```

#### Cron-Style Scheduling

Use cron expressions for complex schedules:

```javascript
const scheduleType = 2; // Cron
const cronRule = "0 0 * * *"; // Daily at midnight UTC
const startTime = Math.floor(Date.now() / 1000) + 3600;
const endTime = startTime + (86400 * 365); // Run for 1 year

const tx = await schedulerGateway.createJob(
    targetAddress,
    functionSelector,
    scheduleType,
    cronRule,
    0,
    startTime,
    endTime
);
```

### 4. Monitor Job Execution

Listen to events to track your job:

```javascript
schedulerGateway.on("JobExecuted", (jobId, executor, timestamp, success) => {
    if (jobId.eq(YOUR_JOB_ID)) {
        console.log(`Job ${jobId} executed at ${timestamp}`);
        console.log(`Success: ${success}`);
    }
});
```

Query job status:

```javascript
const job = await schedulerGateway.getJob(jobId);
console.log("Job Status:", job.status);
console.log("Execution Count:", job.executionCount);
console.log("Last Execution:", job.lastExecutionTime);
```

### 5. Manage Your Jobs

#### Pause a Job

```javascript
await schedulerGateway.pauseJob(jobId);
```

#### Resume a Job

```javascript
await schedulerGateway.resumeJob(jobId);
```

#### Cancel a Job

```javascript
await schedulerGateway.cancelJob(jobId);
```

## Advanced Features

### Using Execution Guards

Add conditional execution based on treasury balance:

```javascript
const executionGuard = await ethers.getContractAt(
    "ExecutionGuard",
    EXECUTION_GUARD_ADDRESS
);

const GuardType = {
    None: 0,
    TreasuryBalance: 1,
    OraclePrice: 2,
    RoleCheck: 3,
    Custom: 4
};

await executionGuard.configureGuard(
    jobId,
    GuardType.TreasuryBalance,
    ethers.parseEther("1.0"), // Minimum 1 ETH required
    TREASURY_ADDRESS,
    "0x" // No custom data
);
```

### Scheduled Payments with Treasury Module

Schedule automated payments:

```javascript
const treasuryModule = await ethers.getContractAt(
    "TreasuryModule",
    TREASURY_MODULE_ADDRESS
);

// Deposit funds
await treasuryModule.deposit(
    ethers.ZeroAddress, // ETH
    ethers.parseEther("10"),
    { value: ethers.parseEther("10") }
);

// Schedule payment
const paymentId = await treasuryModule.schedulePayment(
    ethers.ZeroAddress, // ETH
    RECIPIENT_ADDRESS,
    ethers.parseEther("1"),
    startTime,
    "Monthly salary payment"
);
```

## Use Cases

### 1. Automated Payroll

```javascript
// Monthly salary distribution
const scheduleType = 1; // Recurring
const interval = 2592000; // 30 days
const functionSelector = ethers.id("processPayroll()").slice(0, 10);

await schedulerGateway.createJob(
    payrollContract,
    functionSelector,
    scheduleType,
    "",
    interval,
    startTime,
    endTime
);
```

### 2. Token Vesting

```javascript
// Daily vesting release
const scheduleType = 1; // Recurring
const interval = 86400; // 24 hours
const functionSelector = ethers.id("releaseVestedTokens()").slice(0, 10);

await schedulerGateway.createJob(
    vestingContract,
    functionSelector,
    scheduleType,
    "",
    interval,
    startTime,
    endTime
);
```

### 3. DAO Governance

```javascript
// Weekly proposal execution
const scheduleType = 2; // Cron
const cronRule = "0 0 * * 0"; // Every Sunday at midnight
const functionSelector = ethers.id("executeProposals()").slice(0, 10);

await schedulerGateway.createJob(
    daoContract,
    functionSelector,
    scheduleType,
    cronRule,
    0,
    startTime,
    endTime
);
```

### 4. Subscription Billing

```javascript
// Monthly subscription charge
const scheduleType = 1; // Recurring
const interval = 2592000; // 30 days
const functionSelector = ethers.id("chargeSubscriptions()").slice(0, 10);

await schedulerGateway.createJob(
    subscriptionContract,
    functionSelector,
    scheduleType,
    "",
    interval,
    startTime,
    endTime
);
```

## Testing Your Integration

### Local Testing with Hardhat

```javascript
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("ChronaLink Integration", function () {
    it("Should execute scheduled job", async function () {
        // Create job
        const tx = await schedulerGateway.createJob(...);
        const receipt = await tx.wait();
        const jobId = receipt.events[0].args.jobId;
        
        // Fast forward time
        await time.increaseTo(startTime);
        
        // Execute job
        await schedulerGateway.connect(executor).execute(jobId, "0x");
        
        // Verify execution
        const job = await schedulerGateway.getJob(jobId);
        expect(job.executionCount).to.equal(1);
    });
});
```

## Troubleshooting

### Job Not Executing

1. Check job status: `await schedulerGateway.getJob(jobId)`
2. Verify schedule: `await schedulerGateway.canExecute(jobId)`
3. Check execution guards are passing
4. Ensure executors are registered and active

### Execution Failing

1. Test target function can be called directly
2. Check gas limits are sufficient
3. Verify target contract is not paused
4. Review execution guard conditions

## Best Practices

1. **Start Time Buffer**: Set start time at least 1 hour in the future
2. **End Time**: Provide reasonable end time to prevent indefinite execution
3. **Gas Optimization**: Keep scheduled functions gas-efficient
4. **Event Monitoring**: Always listen to execution events
5. **Guard Configuration**: Use guards to prevent unnecessary executions
6. **Testing**: Thoroughly test on testnet before mainnet deployment

## Support

For questions or issues:
- GitHub Issues: [github.com/adelmarcio0/ChronaLink](https://github.com/adelmarcio0/ChronaLink)
- Documentation: See `/docs` directory
- Example Contracts: See `/contracts/examples`

