# Deployment Guide

## Prerequisites

- Node.js >= 16.0.0
- npm >= 8.0.0  
- Hardhat
- Arbitrum RPC endpoint
- Deployment wallet with ARB for gas

## Environment Setup

Create `.env` file:

```bash
ARBITRUM_RPC_URL=https://arb1.arbitrum.io/rpc
PRIVATE_KEY=your_private_key_here
ARBISCAN_API_KEY=your_arbiscan_key_here
```

## Deployment Steps

### 1. Compile Contracts

```bash
npm run compile
```

### 2. Run Tests

```bash
npm test
```

### 3. Deploy to Testnet

```bash
npm run deploy -- --network arbitrumSepolia
```

### 4. Deploy to Mainnet

```bash
npm run deploy:arbitrum
```

### 5. Verify Contracts

Update `.env` with deployed addresses, then:

```bash
npm run verify
```

## Post-Deployment

### Configure Access Control

```bash
export EXECUTORS=0x1234...,0x5678...
export JOB_OWNERS=0xabcd...,0xef01...
npm run grant-roles
```

### Register Executors

In ExecutorPool:
```javascript
await executorPool.registerExecutor(executorAddress);
```

### Fund Treasury (Optional)

```javascript
await treasuryModule.deposit(
    ethers.ZeroAddress,
    amount,
    { value: amount }
);
```

## Deployment Checklist

- [ ] Contracts compiled successfully
- [ ] All tests passing
- [ ] Environment variables configured
- [ ] Sufficient gas in deployment wallet
- [ ] Deployed to testnet and verified
- [ ] Access control configured
- [ ] Executors registered
- [ ] Treasury funded (if needed)
- [ ] Contracts verified on Arbiscan
- [ ] Documentation updated with addresses

## Addresses

Update after deployment:

```
AccessRegistry: 
JobRegistry:
ExecutorPool:
ExecutionGuard:
SchedulerGateway:
TreasuryModule:
ChainlinkAutomationAdapter:
```

## Troubleshooting

### Deployment Failed

- Check wallet balance
- Verify RPC endpoint
- Check gas price settings
- Review error message

### Verification Failed

- Ensure constructor args match
- Check Arbiscan API key
- Wait a few blocks after deployment
- Verify compiler version matches

## Security Considerations

- Use hardware wallet for mainnet
- Enable multi-sig for admin
- Set up monitoring
- Configure timelock for sensitive operations
- Test thoroughly on testnet first

## Next Steps

After deployment:

1. Create test job
2. Monitor execution
3. Configure guards
4. Set up monitoring
5. Update documentation

