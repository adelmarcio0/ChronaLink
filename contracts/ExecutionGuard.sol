// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./AccessRegistry.sol";

/**
 * @title ExecutionGuard
 * @notice Provides runtime validation for job execution
 * @dev Implements various guard conditions to prevent invalid or unsafe executions
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract ExecutionGuard {
    AccessRegistry public accessRegistry;

    enum GuardType {
        None,
        TreasuryBalance,
        OraclePrice,
        RoleCheck,
        Custom
    }

    struct Guard {
        GuardType guardType;
        bool enabled;
        uint256 threshold;
        address targetAddress;
        bytes customData;
    }

    mapping(uint256 => Guard) public jobGuards;

    event GuardConfigured(uint256 indexed jobId, GuardType guardType, uint256 threshold);
    event GuardValidated(uint256 indexed jobId, bool passed, string reason);
    event GuardEnabled(uint256 indexed jobId);
    event GuardDisabled(uint256 indexed jobId);

    modifier onlyAdmin() {
        require(accessRegistry.isAdmin(msg.sender), "Only admin can call this");
        _;
    }

    constructor(address _accessRegistry) {
        require(_accessRegistry != address(0), "Invalid access registry address");
        accessRegistry = AccessRegistry(_accessRegistry);
    }

    /**
     * @notice Configures a guard for a specific job
     * @param jobId Job identifier
     * @param guardType Type of guard to apply
     * @param threshold Threshold value for validation
     * @param targetAddress Target address for validation (if applicable)
     * @param customData Custom data for complex validations
     */
    function configureGuard(
        uint256 jobId,
        GuardType guardType,
        uint256 threshold,
        address targetAddress,
        bytes memory customData
    ) external onlyAdmin {
        jobGuards[jobId] = Guard({
            guardType: guardType,
            enabled: true,
            threshold: threshold,
            targetAddress: targetAddress,
            customData: customData
        });

        emit GuardConfigured(jobId, guardType, threshold);
    }

    /**
     * @notice Validates execution conditions for a job
     * @param jobId Job identifier
     * @return passed True if all guards pass
     * @return reason Reason for validation failure (if any)
     */
    function validateExecution(uint256 jobId) external view returns (bool passed, string memory reason) {
        Guard memory guard = jobGuards[jobId];

        if (!guard.enabled || guard.guardType == GuardType.None) {
            return (true, "No guard configured");
        }

        if (guard.guardType == GuardType.TreasuryBalance) {
            return _validateTreasuryBalance(guard);
        }

        if (guard.guardType == GuardType.RoleCheck) {
            return _validateRoleCheck(guard);
        }

        if (guard.guardType == GuardType.OraclePrice) {
            return _validateOraclePrice(guard);
        }

        return (true, "Guard type not implemented");
    }

    /**
     * @notice Enables guard for a job
     * @param jobId Job identifier
     */
    function enableGuard(uint256 jobId) external onlyAdmin {
        jobGuards[jobId].enabled = true;
        emit GuardEnabled(jobId);
    }

    /**
     * @notice Disables guard for a job
     * @param jobId Job identifier
     */
    function disableGuard(uint256 jobId) external onlyAdmin {
        jobGuards[jobId].enabled = false;
        emit GuardDisabled(jobId);
    }

    /**
     * @notice Validates treasury balance against threshold
     * @param guard Guard configuration
     * @return passed True if balance exceeds threshold
     * @return reason Validation reason
     */
    function _validateTreasuryBalance(Guard memory guard) private view returns (bool passed, string memory reason) {
        if (guard.targetAddress == address(0)) {
            return (false, "Invalid treasury address");
        }

        uint256 balance = guard.targetAddress.balance;
        if (balance >= guard.threshold) {
            return (true, "Treasury balance sufficient");
        }

        return (false, "Insufficient treasury balance");
    }

    /**
     * @notice Validates role check
     * @param guard Guard configuration
     * @return passed True if role check passes
     * @return reason Validation reason
     */
    function _validateRoleCheck(Guard memory guard) private view returns (bool passed, string memory reason) {
        if (guard.targetAddress == address(0)) {
            return (false, "Invalid address for role check");
        }

        if (accessRegistry.isJobOwner(guard.targetAddress)) {
            return (true, "Role check passed");
        }

        return (false, "Role check failed");
    }

    /**
     * @notice Validates oracle price (placeholder for future implementation)
     * @param guard Guard configuration
     * @return passed True if oracle price validation passes
     * @return reason Validation reason
     */
    function _validateOraclePrice(Guard memory guard) private pure returns (bool passed, string memory reason) {
        // Placeholder for oracle integration
        guard; // Suppress unused parameter warning
        return (true, "Oracle price validation not yet implemented");
    }

    /**
     * @notice Gets guard configuration for a job
     * @param jobId Job identifier
     * @return Guard struct
     */
    function getGuard(uint256 jobId) external view returns (Guard memory) {
        return jobGuards[jobId];
    }
}

