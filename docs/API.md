# ChronaLink API Documentation

## SchedulerGateway

### createJob

Creates a new scheduled job.

```solidity
function createJob(
    address target,
    bytes4 actionSelector,
    JobRegistry.ScheduleType scheduleType,
    string memory cronRule,
    uint256 interval,
    uint256 startTime,
    uint256 endTime
) external returns (uint256 jobId)
```

**Parameters:**
- `target`: Target contract address to call
- `actionSelector`: Function selector to execute
- `scheduleType`: Type of schedule (0=OneTime, 1=Recurring, 2=Cron)
- `cronRule`: Cron expression (for Cron type)
- `interval`: Execution interval in seconds (for Recurring type)
- `startTime`: Job start timestamp
- `endTime`: Job end timestamp

**Returns:**
- `jobId`: Unique identifier for the created job

**Requirements:**
- Caller must have `JOB_OWNER_ROLE` or `ADMIN_ROLE`
- Start time must be in the future
- For recurring jobs, interval must be > 0

### execute

Executes a scheduled job.

```solidity
function execute(uint256 jobId, bytes memory data) 
    external 
    returns (bool success)
```

**Parameters:**
- `jobId`: Job identifier
- `data`: Additional calldata to pass to target function

**Returns:**
- `success`: True if execution succeeded

**Requirements:**
- Caller must have `EXECUTOR_ROLE`
- Job must be ready for execution
- Execution guards must pass

### pauseJob

Pauses a job temporarily.

```solidity
function pauseJob(uint256 jobId) external
```

**Parameters:**
- `jobId`: Job identifier

**Requirements:**
- Caller must be job owner or admin

### resumeJob

Resumes a paused job.

```solidity
function resumeJob(uint256 jobId) external
```

**Parameters:**
- `jobId`: Job identifier

**Requirements:**
- Caller must be job owner or admin

### cancelJob

Cancels a job permanently.

```solidity
function cancelJob(uint256 jobId) external
```

**Parameters:**
- `jobId`: Job identifier

**Requirements:**
- Caller must be job owner or admin

### getJob

Retrieves job details.

```solidity
function getJob(uint256 jobId) 
    external 
    view 
    returns (JobRegistry.Job memory)
```

**Parameters:**
- `jobId`: Job identifier

**Returns:**
- Job struct with all details

### canExecute

Checks if a job can be executed.

```solidity
function canExecute(uint256 jobId) 
    external 
    view 
    returns (bool)
```

**Parameters:**
- `jobId`: Job identifier

**Returns:**
- `bool`: True if job can be executed now

## JobRegistry

### registerJob

Registers a new job in the registry.

```solidity
function registerJob(
    address owner,
    address target,
    bytes4 actionSelector,
    ScheduleType scheduleType,
    string memory cronRule,
    uint256 interval,
    uint256 startTime,
    uint256 endTime
) external returns (uint256 jobId)
```

**Parameters:**
- Similar to `createJob` in SchedulerGateway

**Returns:**
- `jobId`: Unique job identifier

### validateSchedule

Validates if a job can be executed at a given time.

```solidity
function validateSchedule(uint256 jobId, uint256 timestamp) 
    external 
    view 
    returns (bool)
```

**Parameters:**
- `jobId`: Job identifier
- `timestamp`: Time to validate

**Returns:**
- `bool`: True if schedule is valid

### getJobsByOwner

Gets all jobs owned by an address.

```solidity
function getJobsByOwner(address owner) 
    external 
    view 
    returns (uint256[] memory)
```

**Parameters:**
- `owner`: Owner address

**Returns:**
- Array of job IDs

## AccessRegistry

### grantExecutorRole

Grants executor role to an address.

```solidity
function grantExecutorRole(address executor) external
```

**Parameters:**
- `executor`: Address to grant role

**Requirements:**
- Caller must have `ADMIN_ROLE`

### grantJobOwnerRole

Grants job owner role to an address.

```solidity
function grantJobOwnerRole(address owner) external
```

**Parameters:**
- `owner`: Address to grant role

**Requirements:**
- Caller must have `ADMIN_ROLE`

### isExecutor

Checks if an address has executor role.

```solidity
function isExecutor(address account) 
    external 
    view 
    returns (bool)
```

**Parameters:**
- `account`: Address to check

**Returns:**
- `bool`: True if address is executor

## ExecutorPool

### registerExecutor

Registers a new executor.

```solidity
function registerExecutor(address executor) external
```

**Parameters:**
- `executor`: Executor address

**Requirements:**
- Caller must have `ADMIN_ROLE`

### rewardExecutor

Rewards an executor for job execution.

```solidity
function rewardExecutor(address executor) external
```

**Parameters:**
- `executor`: Executor to reward

### getExecutor

Gets executor details.

```solidity
function getExecutor(address executor) 
    external 
    view 
    returns (Executor memory)
```

**Parameters:**
- `executor`: Executor address

**Returns:**
- Executor struct with statistics

## TreasuryModule

### deposit

Deposits tokens into the treasury.

```solidity
function deposit(address token, uint256 amount) external payable
```

**Parameters:**
- `token`: Token address (address(0) for ETH)
- `amount`: Amount to deposit

**Requirements:**
- For ETH: `msg.value` must equal `amount`
- For tokens: Caller must approve token transfer

### schedulePayment

Schedules a future payment.

```solidity
function schedulePayment(
    address token,
    address recipient,
    uint256 amount,
    uint256 scheduledTime,
    string memory description
) external returns (uint256 paymentId)
```

**Parameters:**
- `token`: Token address (address(0) for ETH)
- `recipient`: Payment recipient
- `amount`: Payment amount
- `scheduledTime`: When to execute payment
- `description`: Payment description

**Returns:**
- `paymentId`: Unique payment identifier

**Requirements:**
- Caller must have `ADMIN_ROLE`
- Treasury must have sufficient balance

### executePayment

Executes a scheduled payment.

```solidity
function executePayment(uint256 paymentId) external
```

**Parameters:**
- `paymentId`: Payment identifier

**Requirements:**
- Caller must have `EXECUTOR_ROLE`
- Current time must be >= scheduled time

## ExecutionGuard

### configureGuard

Configures a guard for a job.

```solidity
function configureGuard(
    uint256 jobId,
    GuardType guardType,
    uint256 threshold,
    address targetAddress,
    bytes memory customData
) external
```

**Parameters:**
- `jobId`: Job identifier
- `guardType`: Type of guard (0=None, 1=TreasuryBalance, 2=OraclePrice, 3=RoleCheck, 4=Custom)
- `threshold`: Threshold value
- `targetAddress`: Target address for validation
- `customData`: Custom validation data

**Requirements:**
- Caller must have `ADMIN_ROLE`

### validateExecution

Validates execution conditions.

```solidity
function validateExecution(uint256 jobId) 
    external 
    view 
    returns (bool passed, string memory reason)
```

**Parameters:**
- `jobId`: Job identifier

**Returns:**
- `passed`: True if validation passes
- `reason`: Reason for failure (if any)

## Events

### SchedulerGateway Events

```solidity
event JobCreated(uint256 indexed jobId, address indexed owner, address indexed target, uint256 startTime);
event JobExecuted(uint256 indexed jobId, address indexed executor, uint256 timestamp, bool success);
event JobPaused(uint256 indexed jobId, address indexed owner);
event JobCancelled(uint256 indexed jobId, address indexed owner);
event JobResumed(uint256 indexed jobId, address indexed owner);
```

### JobRegistry Events

```solidity
event JobRegistered(uint256 indexed jobId, address indexed owner, address indexed target, ScheduleType scheduleType);
event JobStatusUpdated(uint256 indexed jobId, JobStatus status);
event JobExecuted(uint256 indexed jobId, uint256 timestamp);
```

### ExecutorPool Events

```solidity
event ExecutorRegistered(address indexed executor, uint256 timestamp);
event ExecutorDeactivated(address indexed executor, uint256 timestamp);
event ExecutorRewarded(address indexed executor, uint256 amount, uint256 executionCount);
```

### TreasuryModule Events

```solidity
event PaymentScheduled(uint256 indexed paymentId, address indexed token, address indexed recipient, uint256 amount, uint256 scheduledTime);
event PaymentExecuted(uint256 indexed paymentId, address indexed executor);
event FundsDeposited(address indexed token, uint256 amount, address indexed depositor);
```

