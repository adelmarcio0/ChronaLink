# Frequently Asked Questions

## General Questions

### What is ChronaLink?

ChronaLink is a decentralized temporal orchestration protocol that enables smart contracts to execute scheduled or recurring on-chain actions automatically without human intervention.

### Which blockchain does ChronaLink support?

ChronaLink is currently deployed on Arbitrum, with plans to expand to other EVM-compatible chains in the future.

### How does ChronaLink ensure reliable execution?

ChronaLink integrates with Chainlink Automation, which provides decentralized and reliable job execution through a network of independent nodes.

## Technical Questions

### What types of schedules are supported?

Three types:
1. **OneTime**: Execute once at a specific timestamp
2. **Recurring**: Execute repeatedly at fixed intervals
3. **Cron**: Execute based on cron expressions

### How much does it cost to use ChronaLink?

Costs include:
- Gas fees for job creation and execution
- Executor rewards (configurable per execution)
- Chainlink Automation fees (if applicable)

### Can I cancel or pause a job?

Yes, job owners can:
- Pause jobs temporarily
- Resume paused jobs
- Cancel jobs permanently

### What is the maximum execution duration?

Jobs can run indefinitely within their start and end time window, as long as they meet execution conditions.

## Integration Questions

### Do I need to modify my existing contracts?

Not necessarily. You can schedule calls to existing contract functions as long as they are external or public.

### How do I get started?

1. Get job owner role from admin
2. Deploy or identify your target contract
3. Create a job via SchedulerGateway
4. Monitor execution events

### Can I schedule functions with parameters?

Yes, you can pass parameters via the execution data field.

## Security Questions

### Is ChronaLink audited?

A professional audit is planned. Current security measures include comprehensive testing and best practices implementation.

### Who can execute my jobs?

Only authorized executors registered in the ExecutorPool can execute jobs.

### How are funds protected in TreasuryModule?

- Admin-only fund management
- Scheduled payment validation
- Emergency withdrawal capability
- Balance checks before execution

### What happens if an executor acts maliciously?

- Executors are whitelisted and monitored
- Failed executions don't affect job state
- Admins can deactivate malicious executors

## Troubleshooting

### My job isn't executing. Why?

Check:
1. Current time is within job's time window
2. Job status is Active (not Paused/Cancelled)
3. Execution guards are passing
4. Executors are active
5. Target contract is not paused

### How do I test my integration?

1. Deploy contracts on testnet (Arbitrum Sepolia)
2. Create test jobs with short intervals
3. Monitor events and execution
4. Verify target contract behavior

### Can I modify a job after creation?

No, but you can:
- Pause/resume jobs
- Cancel and create a new job
- Update execution guards

## Advanced Features

### What are Execution Guards?

Conditional validation layers that check:
- Treasury balance thresholds
- Role requirements
- Oracle price conditions
- Custom validation logic

### How do I schedule payments?

Use TreasuryModule:
```javascript
await treasuryModule.schedulePayment(
    token,
    recipient,
    amount,
    scheduledTime,
    description
);
```

### Can I chain multiple jobs?

Not directly, but you can:
- Use target contract logic to trigger subsequent actions
- Create multiple jobs with staggered timing
- Implement custom coordination logic

## Pricing & Limits

### Are there rate limits?

No hard limits, but consider:
- Gas costs for high-frequency jobs
- Executor availability
- Network congestion

### What's the minimum interval for recurring jobs?

No technical minimum, but consider:
- Block time (~2 seconds on Arbitrum)
- Executor check intervals
- Gas efficiency

## Support

### How do I get help?

- GitHub Issues for bugs
- Documentation in `/docs`
- Community discussions

### How do I report a bug?

Create an issue on GitHub with:
- Description
- Steps to reproduce
- Expected vs actual behavior
- Environment details

### Where can I find examples?

Check:
- `/contracts/examples` directory
- Integration guide in docs
- Test files for usage patterns

## Future Plans

### What's on the roadmap?

- Cross-chain scheduling
- Advanced cron parsing
- AI-based optimization
- zk-proof conditions
- Enhanced dashboard

### Can I contribute?

Yes! See [CONTRIBUTING.md](../CONTRIBUTING.md) for guidelines.

### When will feature X be released?

Check the roadmap in [ARCHITECTURE.md](ARCHITECTURE.md) for planned features.

