// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title JobRegistry
 * @notice Stores and validates job metadata for scheduled executions
 * @dev Central registry for all job configurations and state management
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract JobRegistry {
    enum ScheduleType {
        OneTime,
        Recurring,
        Cron
    }

    enum JobStatus {
        Active,
        Paused,
        Cancelled,
        Completed
    }

    struct Job {
        uint256 jobId;
        address owner;
        address target;
        bytes4 actionSelector;
        ScheduleType scheduleType;
        string cronRule;
        uint256 interval;
        uint256 startTime;
        uint256 endTime;
        uint256 lastExecutionTime;
        uint256 executionCount;
        JobStatus status;
        uint256 nonce;
    }

    uint256 private _jobIdCounter;
    mapping(uint256 => Job) private _jobs;
    mapping(address => uint256[]) private _ownerJobs;

    event JobRegistered(
        uint256 indexed jobId,
        address indexed owner,
        address indexed target,
        ScheduleType scheduleType
    );
    event JobStatusUpdated(uint256 indexed jobId, JobStatus status);
    event JobExecuted(uint256 indexed jobId, uint256 timestamp);

    /**
     * @notice Registers a new job in the registry
     * @param owner Address of the job owner
     * @param target Target contract address
     * @param actionSelector Function selector to call
     * @param scheduleType Type of schedule (OneTime, Recurring, Cron)
     * @param cronRule Cron expression (if applicable)
     * @param interval Execution interval in seconds (for recurring jobs)
     * @param startTime Job start timestamp
     * @param endTime Job end timestamp
     * @return jobId Unique identifier for the job
     */
    function registerJob(
        address owner,
        address target,
        bytes4 actionSelector,
        ScheduleType scheduleType,
        string memory cronRule,
        uint256 interval,
        uint256 startTime,
        uint256 endTime
    ) external returns (uint256 jobId) {
        require(owner != address(0), "Invalid owner address");
        require(target != address(0), "Invalid target address");
        require(startTime > block.timestamp, "Start time must be in the future");
        
        if (scheduleType == ScheduleType.Recurring) {
            require(interval > 0, "Interval must be greater than 0");
        }

        jobId = ++_jobIdCounter;

        _jobs[jobId] = Job({
            jobId: jobId,
            owner: owner,
            target: target,
            actionSelector: actionSelector,
            scheduleType: scheduleType,
            cronRule: cronRule,
            interval: interval,
            startTime: startTime,
            endTime: endTime,
            lastExecutionTime: 0,
            executionCount: 0,
            status: JobStatus.Active,
            nonce: 0
        });

        _ownerJobs[owner].push(jobId);

        emit JobRegistered(jobId, owner, target, scheduleType);
    }

    /**
     * @notice Validates if a job can be executed at a given timestamp
     * @param jobId Job identifier
     * @param timestamp Timestamp to validate
     * @return bool True if job can be executed
     */
    function validateSchedule(uint256 jobId, uint256 timestamp) external view returns (bool) {
        Job memory job = _jobs[jobId];
        
        if (job.status != JobStatus.Active) {
            return false;
        }

        if (timestamp < job.startTime || timestamp > job.endTime) {
            return false;
        }

        if (job.scheduleType == ScheduleType.OneTime) {
            return job.executionCount == 0;
        }

        if (job.scheduleType == ScheduleType.Recurring) {
            if (job.lastExecutionTime == 0) {
                return timestamp >= job.startTime;
            }
            return timestamp >= job.lastExecutionTime + job.interval;
        }

        return true;
    }

    /**
     * @notice Updates job status
     * @param jobId Job identifier
     * @param status New status
     */
    function updateJobStatus(uint256 jobId, JobStatus status) external {
        require(_jobs[jobId].jobId != 0, "Job does not exist");
        _jobs[jobId].status = status;
        emit JobStatusUpdated(jobId, status);
    }

    /**
     * @notice Records job execution
     * @param jobId Job identifier
     * @param timestamp Execution timestamp
     */
    function recordExecution(uint256 jobId, uint256 timestamp) external {
        require(_jobs[jobId].jobId != 0, "Job does not exist");
        
        Job storage job = _jobs[jobId];
        job.lastExecutionTime = timestamp;
        job.executionCount++;
        job.nonce++;

        if (job.scheduleType == ScheduleType.OneTime) {
            job.status = JobStatus.Completed;
        }

        emit JobExecuted(jobId, timestamp);
    }

    /**
     * @notice Retrieves job details
     * @param jobId Job identifier
     * @return Job struct
     */
    function getJob(uint256 jobId) external view returns (Job memory) {
        require(_jobs[jobId].jobId != 0, "Job does not exist");
        return _jobs[jobId];
    }

    /**
     * @notice Gets all jobs owned by an address
     * @param owner Address of the owner
     * @return Array of job IDs
     */
    function getJobsByOwner(address owner) external view returns (uint256[] memory) {
        return _ownerJobs[owner];
    }

    /**
     * @notice Gets the current job ID counter
     * @return Current counter value
     */
    function getCurrentJobId() external view returns (uint256) {
        return _jobIdCounter;
    }
}

