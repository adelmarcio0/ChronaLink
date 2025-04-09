// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../JobRegistry.sol";

/**
 * @title ISchedulerGateway
 * @notice Interface for the SchedulerGateway contract
 */
interface ISchedulerGateway {
    function createJob(
        address target,
        bytes4 actionSelector,
        JobRegistry.ScheduleType scheduleType,
        string memory cronRule,
        uint256 interval,
        uint256 startTime,
        uint256 endTime
    ) external returns (uint256 jobId);

    function execute(uint256 jobId, bytes memory data) external returns (bool success);
    
    function pauseJob(uint256 jobId) external;
    
    function resumeJob(uint256 jobId) external;
    
    function cancelJob(uint256 jobId) external;
    
    function getJob(uint256 jobId) external view returns (JobRegistry.Job memory);
    
    function canExecute(uint256 jobId) external view returns (bool);
}

