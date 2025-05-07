// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title VestingSchedule
 * @notice Example contract for token vesting with ChronaLink integration
 * @dev Demonstrates scheduled token release functionality
 */
contract VestingSchedule {
    struct Vesting {
        address beneficiary;
        uint256 totalAmount;
        uint256 releasedAmount;
        uint256 startTime;
        uint256 duration;
        bool revoked;
    }

    IERC20 public token;
    mapping(address => Vesting) public vestingSchedules;
    
    event VestingCreated(address indexed beneficiary, uint256 amount, uint256 duration);
    event TokensReleased(address indexed beneficiary, uint256 amount);
    event VestingRevoked(address indexed beneficiary);

    constructor(address _token) {
        require(_token != address(0), "Invalid token address");
        token = IERC20(_token);
    }

    /**
     * @notice Creates a vesting schedule
     * @param beneficiary Address receiving the vested tokens
     * @param amount Total amount to vest
     * @param duration Vesting duration in seconds
     */
    function createVesting(
        address beneficiary,
        uint256 amount,
        uint256 duration
    ) external {
        require(beneficiary != address(0), "Invalid beneficiary");
        require(amount > 0, "Amount must be greater than 0");
        require(duration > 0, "Duration must be greater than 0");
        require(vestingSchedules[beneficiary].totalAmount == 0, "Vesting already exists");

        require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");

        vestingSchedules[beneficiary] = Vesting({
            beneficiary: beneficiary,
            totalAmount: amount,
            releasedAmount: 0,
            startTime: block.timestamp,
            duration: duration,
            revoked: false
        });

        emit VestingCreated(beneficiary, amount, duration);
    }

    /**
     * @notice Releases vested tokens
     * @dev Can be called by ChronaLink scheduler
     */
    function releaseVestedTokens() external {
        Vesting storage vesting = vestingSchedules[msg.sender];
        require(vesting.totalAmount > 0, "No vesting schedule");
        require(!vesting.revoked, "Vesting revoked");

        uint256 releasable = calculateReleasableAmount(msg.sender);
        require(releasable > 0, "No tokens to release");

        vesting.releasedAmount += releasable;
        require(token.transfer(msg.sender, releasable), "Transfer failed");

        emit TokensReleased(msg.sender, releasable);
    }

    /**
     * @notice Calculates releasable token amount
     * @param beneficiary Beneficiary address
     * @return Releasable amount
     */
    function calculateReleasableAmount(address beneficiary) public view returns (uint256) {
        Vesting memory vesting = vestingSchedules[beneficiary];
        
        if (vesting.totalAmount == 0 || vesting.revoked) {
            return 0;
        }

        uint256 elapsed = block.timestamp - vesting.startTime;
        
        if (elapsed >= vesting.duration) {
            return vesting.totalAmount - vesting.releasedAmount;
        }

        uint256 vestedAmount = (vesting.totalAmount * elapsed) / vesting.duration;
        return vestedAmount - vesting.releasedAmount;
    }

    /**
     * @notice Gets vesting details
     * @param beneficiary Beneficiary address
     * @return Vesting struct
     */
    function getVesting(address beneficiary) external view returns (Vesting memory) {
        return vestingSchedules[beneficiary];
    }
}

