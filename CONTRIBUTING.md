# Contributing to ChronaLink

Thank you for considering contributing to ChronaLink! We welcome contributions from the community.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/adelmarcio0/ChronaLink/issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Environment details (OS, Node version, etc.)
   - Code samples or test cases

### Suggesting Enhancements

1. Check existing [Issues](https://github.com/adelmarcio0/ChronaLink/issues) for similar suggestions
2. Create a new issue with:
   - Clear description of the enhancement
   - Use cases and benefits
   - Potential implementation approach
   - Any alternatives considered

### Pull Requests

1. Fork the repository
2. Create a new branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Write or update tests
5. Ensure all tests pass (`npm test`)
6. Commit your changes (`git commit -m 'feat: add amazing feature'`)
7. Push to your branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

## Development Setup

### Prerequisites

- Node.js >= 16.0.0
- npm >= 8.0.0
- Git

### Installation

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/ChronaLink.git
cd ChronaLink

# Install dependencies
npm install

# Copy environment template
cp .env.example .env

# Compile contracts
npm run compile

# Run tests
npm test
```

## Coding Standards

### Solidity

- Follow [Solidity Style Guide](https://docs.soliditylang.org/en/latest/style-guide.html)
- Use Solidity 0.8.20 or higher
- Include comprehensive NatSpec comments
- Write gas-efficient code
- Use descriptive variable names

Example:
```solidity
/**
 * @notice Brief description
 * @dev Detailed implementation notes
 * @param paramName Parameter description
 * @return returnName Return value description
 */
function exampleFunction(uint256 paramName) external returns (uint256 returnName) {
    // Implementation
}
```

### JavaScript/Tests

- Use ES6+ features
- Follow existing code style
- Write descriptive test names
- Group related tests with `describe` blocks
- Test both success and failure cases

Example:
```javascript
describe("Feature Name", function () {
    it("Should do something specific", async function () {
        // Test implementation
    });

    it("Should revert when condition not met", async function () {
        await expect(contract.method()).to.be.revertedWith("Error message");
    });
});
```

## Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `test:` Test additions or changes
- `refactor:` Code refactoring
- `chore:` Maintenance tasks

Examples:
```
feat: add cron expression parser
fix: resolve reentrancy vulnerability in ExecutorPool
docs: update integration guide with examples
test: add comprehensive JobRegistry test suite
```

## Testing

### Running Tests

```bash
# Run all tests
npm test

# Run specific test file
npx hardhat test test/JobRegistry.test.js

# Run with gas reporting
REPORT_GAS=true npm test

# Run with coverage
npm run coverage
```

### Writing Tests

- Test all public/external functions
- Include edge cases
- Test access control
- Test event emissions
- Test error conditions

## Documentation

- Update README.md if needed
- Update relevant documentation in `/docs`
- Include code comments for complex logic
- Update CHANGELOG.md for significant changes

## Code Review Process

1. Maintainers review PRs within 7 days
2. Address review comments
3. Get approval from at least one maintainer
4. Maintainer merges PR

## Community

- Be respectful and inclusive
- Follow the [Code of Conduct](CODE_OF_CONDUCT.md)
- Help others in issues and discussions
- Share knowledge and best practices

## Recognition

Contributors will be:
- Listed in project contributors
- Acknowledged in release notes (for significant contributions)
- Invited to community discussions

## Questions?

Feel free to ask questions by:
- Opening an issue
- Starting a discussion
- Contacting maintainers

Thank you for contributing to ChronaLink! 🚀

