# Usage Examples

## Example 1: Daily Token Vesting

```javascript
// Deploy vesting contract
const VestingSchedule = await ethers.getContractFactory("VestingSchedule");
const vesting = await VestingSchedule.deploy(tokenAddress);

// Create vesting schedule
await vesting.createVesting(
  beneficiary,
  ethers.parseEther("1000"),
  365 * 24 * 3600  // 1 year
);

// Schedule daily release via ChronaLink
await schedulerGateway.createJob(
  await vesting.getAddress(),
  vesting.interface.getFunction("releaseVestedTokens").selector,
  1, // Recurring
  "",
  86400, // Daily
  startTime,
  endTime
);
```

## Example 2: Weekly Payroll

```javascript
// Setup payroll
const PayrollManager = await ethers.getContractFactory("PayrollManager");
const payroll = await PayrollManager.deploy(paymentToken);

// Add employees
await payroll.addEmployee(employee1, ethers.parseEther("5000"));
await payroll.addEmployee(employee2, ethers.parseEther("7000"));

// Schedule weekly payroll
await schedulerGateway.createJob(
  await payroll.getAddress(),
  payroll.interface.getFunction("processPayroll").selector,
  1, // Recurring
  "",
  604800, // Weekly
  startTime,
  endTime
);
```

## Example 3: Scheduled Treasury Payment

```javascript
// Deposit funds
await treasuryModule.deposit(
  ethers.ZeroAddress,
  ethers.parseEther("100"),
  { value: ethers.parseEther("100") }
);

// Schedule payment
await treasuryModule.schedulePayment(
  ethers.ZeroAddress,
  recipient,
  ethers.parseEther("10"),
  paymentTime,
  "Milestone payment"
);
```

## Example 4: DAO Proposal Execution

```javascript
// Create recurring execution for DAO proposals
await schedulerGateway.createJob(
  daoContract,
  ethers.id("executeProposals()").slice(0, 10),
  2, // Cron
  "0 0 * * 0", // Every Sunday at midnight
  0,
  startTime,
  endTime
);
```

See `/contracts/examples` for more contract examples.

