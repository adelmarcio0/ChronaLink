// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "./AccessRegistry.sol";
import "./JobRegistry.sol";
import "./ExecutorPool.sol";
import "./ExecutionGuard.sol";

/**
 * @title SchedulerGateway
 * @notice Entry point for scheduling and managing jobs in the ChronaLink protocol
 * @dev Orchestrates job creation, execution, and lifecycle management
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract SchedulerGateway is ReentrancyGuard {
    AccessRegistry public accessRegistry;
    JobRegistry public jobRegistry;
    ExecutorPool public executorPool;
    ExecutionGuard public executionGuard;

    event JobCreated(
        uint256 indexed jobId,
        address indexed owner,
        address indexed target,
        uint256 startTime
    );
    event JobExecuted(
        uint256 indexed jobId,
        address indexed executor,
        uint256 timestamp,
        bool success
    );
    event JobPaused(uint256 indexed jobId, address indexed owner);
    event JobCancelled(uint256 indexed jobId, address indexed owner);
    event JobResumed(uint256 indexed jobId, address indexed owner);

    modifier onlyJobOwner(uint256 jobId) {
        JobRegistry.Job memory job = jobRegistry.getJob(jobId);
        require(
            msg.sender == job.owner || accessRegistry.isAdmin(msg.sender),
            "Not job owner or admin"
        );
        _;
    }

    modifier onlyExecutor() {
        require(
            accessRegistry.isExecutor(msg.sender),
            "Only authorized executor"
        );
        _;
    }

    constructor(
        address _accessRegistry,
        address _jobRegistry,
        address _executorPool,
        address _executionGuard
    ) {
        require(_accessRegistry != address(0), "Invalid access registry");
        require(_jobRegistry != address(0), "Invalid job registry");
        require(_executorPool != address(0), "Invalid executor pool");
        require(_executionGuard != address(0), "Invalid execution guard");

        accessRegistry = AccessRegistry(_accessRegistry);
        jobRegistry = JobRegistry(_jobRegistry);
        executorPool = ExecutorPool(_executorPool);
        executionGuard = ExecutionGuard(_executionGuard);
    }

    /**
     * @notice Creates a new scheduled job
     * @param target Target contract address
     * @param actionSelector Function selector to execute
     * @param scheduleType Type of schedule (OneTime, Recurring, Cron)
     * @param cronRule Cron expression (if applicable)
     * @param interval Execution interval in seconds
     * @param startTime Job start timestamp
     * @param endTime Job end timestamp
     * @return jobId Unique identifier for the created job
     */
    function createJob(
        address target,
        bytes4 actionSelector,
        JobRegistry.ScheduleType scheduleType,
        string memory cronRule,
        uint256 interval,
        uint256 startTime,
        uint256 endTime
    ) external returns (uint256 jobId) {
        require(
            accessRegistry.isJobOwner(msg.sender) || accessRegistry.isAdmin(msg.sender),
            "Not authorized to create jobs"
        );

        jobId = jobRegistry.registerJob(
            msg.sender,
            target,
            actionSelector,
            scheduleType,
            cronRule,
            interval,
            startTime,
            endTime
        );

        emit JobCreated(jobId, msg.sender, target, startTime);
    }

    /**
     * @notice Executes a scheduled job
     * @param jobId Job identifier
     * @param data Calldata to pass to the target function
     * @return success True if execution succeeded
     */
    function execute(uint256 jobId, bytes memory data) 
        external 
        onlyExecutor 
        nonReentrant 
        returns (bool success) 
    {
        // Validate schedule
        require(
            jobRegistry.validateSchedule(jobId, block.timestamp),
            "Job not ready for execution"
        );

        // Validate execution guards
        (bool guardPassed, string memory reason) = executionGuard.validateExecution(jobId);
        require(guardPassed, reason);

        // Get job details
        JobRegistry.Job memory job = jobRegistry.getJob(jobId);

        // Execute the job
        (success, ) = job.target.call(
            abi.encodePacked(job.actionSelector, data)
        );

        if (success) {
            // Record execution
            jobRegistry.recordExecution(jobId, block.timestamp);
            
            // Reward executor
            executorPool.rewardExecutor(msg.sender);
        }

        emit JobExecuted(jobId, msg.sender, block.timestamp, success);
    }

    /**
     * @notice Pauses a job
     * @param jobId Job identifier
     */
    function pauseJob(uint256 jobId) external onlyJobOwner(jobId) {
        jobRegistry.updateJobStatus(jobId, JobRegistry.JobStatus.Paused);
        emit JobPaused(jobId, msg.sender);
    }

    /**
     * @notice Resumes a paused job
     * @param jobId Job identifier
     */
    function resumeJob(uint256 jobId) external onlyJobOwner(jobId) {
        jobRegistry.updateJobStatus(jobId, JobRegistry.JobStatus.Active);
        emit JobResumed(jobId, msg.sender);
    }

    /**
     * @notice Cancels a job
     * @param jobId Job identifier
     */
    function cancelJob(uint256 jobId) external onlyJobOwner(jobId) {
        jobRegistry.updateJobStatus(jobId, JobRegistry.JobStatus.Cancelled);
        emit JobCancelled(jobId, msg.sender);
    }

    /**
     * @notice Gets job details
     * @param jobId Job identifier
     * @return Job struct
     */
    function getJob(uint256 jobId) external view returns (JobRegistry.Job memory) {
        return jobRegistry.getJob(jobId);
    }

    /**
     * @notice Checks if a job can be executed
     * @param jobId Job identifier
     * @return bool True if job can be executed
     */
    function canExecute(uint256 jobId) external view returns (bool) {
        if (!jobRegistry.validateSchedule(jobId, block.timestamp)) {
            return false;
        }

        (bool guardPassed, ) = executionGuard.validateExecution(jobId);
        return guardPassed;
    }
}

