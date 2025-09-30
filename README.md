# ChronaLink

**Temporal Smart Contract Automation Protocol for Arbitrum**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Solidity](https://img.shields.io/badge/Solidity-0.8.20-blue)](https://soliditylang.org/)
[![Hardhat](https://img.shields.io/badge/Built%20with-Hardhat-yellow)](https://hardhat.org/)

## Overview

ChronaLink is a decentralized time-orchestration protocol that enables smart contracts to execute scheduled or recurring on-chain actions without human intervention. Built on Arbitrum with Chainlink Automation integration, it provides a reliable infrastructure for automated blockchain operations.

## Key Features

- ⏰ **Time-based Execution**: Cron-style scheduling and timestamp triggers
- 🔄 **Recurring Jobs**: Automated repeated execution with configurable intervals
- 📋 **On-chain Registry**: Immutable job metadata and execution history
- 🛡️ **Execution Guards**: Configurable validation layer with multiple guard types
- 💰 **Treasury Module**: Automated payment scheduling and distribution
- 👥 **Role Management**: Granular access control with admin, executor, and owner roles
- 🔗 **Chainlink Integration**: Reliable execution via Chainlink Automation
- 🔐 **Security First**: Reentrancy protection, replay prevention, and gas optimization

## Target Network

**Arbitrum** - Low gas costs, fast finality, full EVM compatibility

## Quick Start

### Installation

```bash
npm install
```

### Environment Setup

Copy the example environment file and configure:

```bash
cp .env.example .env
```

Edit `.env` with your configuration.

### Compile Contracts

```bash
npm run compile
```

### Run Tests

```bash
npm run test
```

### Deploy to Arbitrum

```bash
npm run deploy:arbitrum
```

## Architecture

The system consists of several modular components:

### Core Contracts

- **SchedulerGateway**: Main entry point for job scheduling and management
- **JobRegistry**: Central registry for job metadata and state
- **ExecutorPool**: Manages authorized executors and reward distribution
- **ExecutionGuard**: Runtime validation with configurable guard conditions
- **AccessRegistry**: Role-based access control system
- **TreasuryModule**: Automated payment scheduling and execution
- **ChainlinkAutomationAdapter**: Integration with Chainlink Automation

### Supporting Libraries

- **CronParser**: Cron expression validation and parsing
- **TimeUtils**: Timestamp manipulation and time-based calculations

## Usage Examples

### Creating a Recurring Job

```javascript
const schedulerGateway = await ethers.getContractAt("SchedulerGateway", address);

const jobId = await schedulerGateway.createJob(
    targetContract,           // Contract to call
    functionSelector,         // Function to execute
    1,                        // ScheduleType.Recurring
    "",                       // No cron rule
    3600,                     // Every hour
    startTime,                // Start timestamp
    endTime                   // End timestamp
);
```

### Scheduling a Payment

```javascript
const treasuryModule = await ethers.getContractAt("TreasuryModule", address);

await treasuryModule.schedulePayment(
    ethers.ZeroAddress,       // ETH
    recipient,                // Payment recipient
    ethers.parseEther("1"),   // Amount
    scheduledTime,            // When to pay
    "Monthly salary"          // Description
);
```

## Documentation

- [Architecture Guide](./docs/ARCHITECTURE.md)
- [API Reference](./docs/API.md)
- [Integration Guide](./docs/INTEGRATION_GUIDE.md)
- [Deployment Guide](./docs/DEPLOYMENT.md)
- [Testing Guide](./docs/TESTING.md)
- [Troubleshooting](./docs/TROUBLESHOOTING.md)
- [FAQ](./docs/FAQ.md)
- [Changelog](./docs/CHANGELOG.md)
- [Roadmap](./docs/ROADMAP.md)
- [Examples](./docs/EXAMPLES.md)
- [Glossary](./docs/GLOSSARY.md)

## Use Cases

- 💼 **Payroll Automation**: Scheduled salary distributions
- 🎁 **Token Vesting**: Automated vesting schedule releases
- 🗳️ **DAO Operations**: Timed proposal execution
- 💳 **Subscription Billing**: Recurring payment processing
- 📤 **Airdrops**: Scheduled token distributions
- 🔄 **Liquidity Management**: Automated rebalancing

## Development

### Project Structure

```
ChronaLink/
├── contracts/           # Smart contracts
│   ├── interfaces/      # Contract interfaces
│   ├── libraries/       # Utility libraries
│   └── examples/        # Integration examples
├── scripts/             # Deployment and utility scripts
├── test/                # Test suites
└── docs/                # Documentation
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific test file
npx hardhat test test/AccessRegistry.test.js

# Run with gas reporting
REPORT_GAS=true npm test
```

## Security

- ✅ Reentrancy protection on all state-changing functions
- ✅ Role-based access control
- ✅ Replay attack prevention via nonces
- ✅ Gas optimization and griefing prevention
- ✅ Comprehensive test coverage

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For questions and support:
- GitHub Issues: [Report a bug](https://github.com/adelmarcio0/ChronaLink/issues)
- Documentation: See `/docs` directory

## Acknowledgments

- Built with [Hardhat](https://hardhat.org/)
- Powered by [Chainlink Automation](https://chain.link/)
- Deployed on [Arbitrum](https://arbitrum.io/)
- Uses [OpenZeppelin](https://openzeppelin.com/) contracts

## Version

**Current version: 1.0.0** (Released: September 30, 2025)

See [CHANGELOG.md](docs/CHANGELOG.md) for release history.

## Stats

- 7 Core Contracts
- 100+ Test Cases
- 15+ Utility Scripts
- Complete Documentation
- Arbitrum Mainnet Ready

