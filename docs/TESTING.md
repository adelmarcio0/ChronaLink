# Testing Guide

## Running Tests

```bash
# Run all tests
npm test

# Run specific test file
npx hardhat test test/JobRegistry.test.js

# Run with gas reporting
REPORT_GAS=true npm test

# Run with coverage
npm run test:coverage
```

## Test Structure

Tests are organized by contract:
- `AccessRegistry.test.js`
- `JobRegistry.test.js`
- `ExecutorPool.test.js`
- `ExecutionGuard.test.js`
- `TreasuryModule.test.js`

## Writing Tests

Example test structure:

```javascript
describe("ContractName", function () {
  beforeEach(async function () {
    // Setup
  });

  describe("Feature", function () {
    it("Should do something", async function () {
      // Test
    });
  });
});
```

## Test Coverage

Target: 90%+ coverage

Check coverage:
```bash
npm run test:coverage
```

## Integration Testing

Test complete workflows:
1. Create job
2. Execute job
3. Verify results

## Gas Optimization

Monitor gas usage:
```bash
REPORT_GAS=true npm test
```

