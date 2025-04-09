// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../JobRegistry.sol";

/**
 * @title IJobRegistry
 * @notice Interface for the JobRegistry contract
 */
interface IJobRegistry {
    function registerJob(
        address owner,
        address target,
        bytes4 actionSelector,
        JobRegistry.ScheduleType scheduleType,
        string memory cronRule,
        uint256 interval,
        uint256 startTime,
        uint256 endTime
    ) external returns (uint256 jobId);

    function validateSchedule(uint256 jobId, uint256 timestamp) external view returns (bool);
    
    function updateJobStatus(uint256 jobId, JobRegistry.JobStatus status) external;
    
    function recordExecution(uint256 jobId, uint256 timestamp) external;
    
    function getJob(uint256 jobId) external view returns (JobRegistry.Job memory);
    
    function getJobsByOwner(address owner) external view returns (uint256[] memory);
    
    function getCurrentJobId() external view returns (uint256);
}

