# Troubleshooting Guide

## Common Issues

### Job Not Executing

**Symptoms**: Job created but never executes

**Solutions**:
1. Check job status: `npm run check-job`
2. Verify time window (startTime < now < endTime)
3. Check job is Active, not Paused
4. Verify executors are registered
5. Check execution guards are passing

### Transaction Failed

**Symptoms**: Transaction reverts

**Solutions**:
1. Check error message
2. Verify sufficient gas
3. Check permissions/roles
4. Verify contract state

### Deployment Issues

**Problem**: Deployment fails

**Solutions**:
1. Check wallet balance
2. Verify RPC endpoint
3. Check network congestion
4. Review constructor parameters

### Compilation Errors

**Problem**: Contracts won't compile

**Solutions**:
1. Run `npm run clean`
2. Delete `artifacts` and `cache`
3. Run `npm install`
4. Check Solidity version

## Error Messages

### "Only admin can call this"
- Solution: Use admin account

### "Job does not exist"
- Solution: Verify job ID

### "Payment not ready"
- Solution: Wait until scheduled time

### "Insufficient treasury balance"
- Solution: Deposit more funds

## Getting Help

1. Check documentation
2. Search GitHub issues
3. Create new issue with details

