// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IChainlinkAutomation.sol";
import "./SchedulerGateway.sol";
import "./JobRegistry.sol";

/**
 * @title ChainlinkAutomationAdapter
 * @notice Adapter contract for Chainlink Automation integration
 * @dev Bridges ChronaLink protocol with Chainlink's automation system
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract ChainlinkAutomationAdapter is IChainlinkAutomation {
    SchedulerGateway public schedulerGateway;
    JobRegistry public jobRegistry;
    
    uint256 public checkInterval = 60; // Check every 60 seconds
    uint256 public lastCheckTime;
    uint256[] public activeJobIds;

    event UpkeepPerformed(uint256 indexed jobId, uint256 timestamp);
    event JobsChecked(uint256 jobCount, uint256 readyCount);

    constructor(address _schedulerGateway, address _jobRegistry) {
        require(_schedulerGateway != address(0), "Invalid scheduler gateway");
        require(_jobRegistry != address(0), "Invalid job registry");
        
        schedulerGateway = SchedulerGateway(_schedulerGateway);
        jobRegistry = JobRegistry(_jobRegistry);
        lastCheckTime = block.timestamp;
    }

    /**
     * @notice Implements checkUpkeep for Chainlink Automation
     * @param checkData Additional data for checking (unused)
     * @return upkeepNeeded True if upkeep is needed
     * @return performData Encoded job IDs that need execution
     */
    function checkUpkeep(bytes calldata checkData)
        external
        view
        override
        returns (bool upkeepNeeded, bytes memory performData)
    {
        checkData; // Suppress unused parameter warning
        
        uint256[] memory readyJobs = new uint256[](100); // Max 100 jobs per check
        uint256 readyCount = 0;
        
        uint256 currentJobId = jobRegistry.getCurrentJobId();
        
        for (uint256 i = 1; i <= currentJobId && readyCount < 100; i++) {
            try jobRegistry.getJob(i) returns (JobRegistry.Job memory job) {
                if (job.status == JobRegistry.JobStatus.Active) {
                    if (schedulerGateway.canExecute(i)) {
                        readyJobs[readyCount] = i;
                        readyCount++;
                    }
                }
            } catch {
                // Job doesn't exist or error, continue
                continue;
            }
        }
        
        if (readyCount > 0) {
            // Create array with exact size
            uint256[] memory jobsToExecute = new uint256[](readyCount);
            for (uint256 i = 0; i < readyCount; i++) {
                jobsToExecute[i] = readyJobs[i];
            }
            
            upkeepNeeded = true;
            performData = abi.encode(jobsToExecute);
        }
    }

    /**
     * @notice Implements performUpkeep for Chainlink Automation
     * @param performData Encoded job IDs to execute
     */
    function performUpkeep(bytes calldata performData) external override {
        uint256[] memory jobIds = abi.decode(performData, (uint256[]));
        
        for (uint256 i = 0; i < jobIds.length; i++) {
            uint256 jobId = jobIds[i];
            
            try schedulerGateway.execute(jobId, "") returns (bool success) {
                if (success) {
                    emit UpkeepPerformed(jobId, block.timestamp);
                }
            } catch {
                // Execution failed, continue to next job
                continue;
            }
        }
        
        lastCheckTime = block.timestamp;
        emit JobsChecked(jobIds.length, jobIds.length);
    }

    /**
     * @notice Manually triggers upkeep check (for testing)
     * @return upkeepNeeded True if upkeep is needed
     */
    function manualCheck() external view returns (bool upkeepNeeded) {
        (upkeepNeeded, ) = this.checkUpkeep("");
    }

    /**
     * @notice Updates check interval
     * @param newInterval New interval in seconds
     */
    function updateCheckInterval(uint256 newInterval) external {
        require(newInterval >= 10, "Interval too short");
        checkInterval = newInterval;
    }
}

