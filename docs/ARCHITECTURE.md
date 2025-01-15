# ChronaLink Architecture

## System Overview

ChronaLink is a decentralized temporal orchestration protocol built on Arbitrum that enables smart contracts to execute scheduled or recurring on-chain actions autonomously.

## Core Components

### 1. AccessRegistry
- **Purpose**: Role-based access control system
- **Roles**:
  - `ADMIN_ROLE`: Full system administration
  - `EXECUTOR_ROLE`: Job execution permissions
  - `JOB_OWNER_ROLE`: Job creation and management
- **Functions**:
  - Grant/revoke roles
  - Query role membership

### 2. JobRegistry
- **Purpose**: Central registry for job metadata
- **Job Types**:
  - **OneTime**: Single execution at specified time
  - **Recurring**: Repeated execution at fixed intervals
  - **Cron**: Cron-style scheduled execution
- **Job Status**:
  - Active: Ready for execution
  - Paused: Temporarily disabled
  - Cancelled: Permanently disabled
  - Completed: Finished execution
- **Functions**:
  - Register new jobs
  - Validate execution schedule
  - Record execution history
  - Update job status

### 3. SchedulerGateway
- **Purpose**: Main entry point for job management
- **Responsibilities**:
  - Job creation
  - Execution orchestration
  - Job lifecycle management (pause, resume, cancel)
  - Guard validation integration
- **Security Features**:
  - Reentrancy protection
  - Role-based authorization
  - Execution guard validation

### 4. ExecutorPool
- **Purpose**: Manage authorized executors
- **Features**:
  - Executor registration/deactivation
  - Execution tracking
  - Reward distribution
  - Liveness monitoring
- **Reward System**:
  - Configurable per-execution rewards
  - Automatic reward tracking
  - Fair distribution among executors

### 5. ExecutionGuard
- **Purpose**: Runtime validation layer
- **Guard Types**:
  - **TreasuryBalance**: Verify sufficient funds
  - **RoleCheck**: Validate role requirements
  - **OraclePrice**: Price-based conditions
  - **Custom**: Extensible custom logic
- **Functions**:
  - Configure guards per job
  - Validate execution conditions
  - Enable/disable guards

### 6. TreasuryModule
- **Purpose**: Automated payment management
- **Features**:
  - Multi-token support (ETH + ERC20)
  - Scheduled payments
  - Payment tracking
  - Emergency withdrawal
- **Use Cases**:
  - Payroll distribution
  - DAO treasury operations
  - Airdrop scheduling
  - Subscription payments

### 7. ChainlinkAutomationAdapter
- **Purpose**: Integration with Chainlink Automation
- **Functions**:
  - `checkUpkeep`: Identify jobs ready for execution
  - `performUpkeep`: Execute ready jobs
- **Benefits**:
  - Decentralized execution
  - High reliability
  - Automatic monitoring

## Data Flow

### Job Creation Flow
```
User → SchedulerGateway.createJob()
  ↓
JobRegistry.registerJob()
  ↓
Job stored on-chain
  ↓
Event emitted for indexing
```

### Job Execution Flow
```
Chainlink Automation / Executor
  ↓
ChainlinkAutomationAdapter.checkUpkeep()
  ↓
JobRegistry.validateSchedule()
  ↓
SchedulerGateway.execute()
  ↓
ExecutionGuard.validateExecution()
  ↓
Target Contract Call
  ↓
JobRegistry.recordExecution()
  ↓
ExecutorPool.rewardExecutor()
```

## Security Measures

### Access Control
- Hierarchical role system
- Granular permissions
- Admin key management

### Execution Safety
- Reentrancy protection
- Gas griefing prevention
- Execution guards
- Replay protection via nonces

### Financial Security
- Treasury balance checks
- Multi-signature admin operations
- Emergency withdrawal mechanisms

## Integration Guide

### For dApp Developers

1. **Deploy Target Contract**
   ```solidity
   contract MyContract {
       function scheduledAction() external {
           // Your automated logic
       }
   }
   ```

2. **Get Job Owner Role**
   ```javascript
   await accessRegistry.grantJobOwnerRole(myAddress);
   ```

3. **Create Scheduled Job**
   ```javascript
   await schedulerGateway.createJob(
       targetAddress,
       functionSelector,
       scheduleType,
       cronRule,
       interval,
       startTime,
       endTime
   );
   ```

4. **Monitor Execution**
   - Listen to `JobExecuted` events
   - Query job status via `getJob()`

## Future Enhancements

### Phase 2 (Planned)
- Cross-chain scheduling via LayerZero
- Advanced cron expression parsing
- Job dependency chains
- Conditional execution logic

### Phase 3 (Research)
- AI-based execution optimization
- zk-proof conditional execution
- Gasless job management
- Multi-chain synchronization

## Network Information

### Arbitrum Mainnet
- Lower gas costs
- Fast finality
- EVM compatibility
- Chainlink support

### Testing
- Arbitrum Sepolia testnet
- Local Hardhat network
- Comprehensive test suite

