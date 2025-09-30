// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./AccessRegistry.sol";

/**
 * @title ExecutorPool
 * @notice Manages authorized executors and their rewards
 * @dev Handles executor registration, tracking, and reward distribution
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract ExecutorPool {
    struct Executor {
        address executorAddress;
        bool isActive;
        uint256 executionCount;
        uint256 totalRewards;
        uint256 registeredAt;
    }

    AccessRegistry public accessRegistry;
    mapping(address => Executor) public executors;
    address[] public executorList;
    
    uint256 public rewardPerExecution;
    uint256 public totalExecutions;

    event ExecutorRegistered(address indexed executor, uint256 timestamp);
    event ExecutorDeactivated(address indexed executor, uint256 timestamp);
    event ExecutorRewarded(address indexed executor, uint256 amount, uint256 executionCount);
    event RewardPerExecutionUpdated(uint256 oldReward, uint256 newReward);

    modifier onlyAdmin() {
        require(accessRegistry.isAdmin(msg.sender), "Only admin can call this");
        _;
    }

    modifier onlyActiveExecutor() {
        require(executors[msg.sender].isActive, "Only active executor can call this");
        _;
    }

    constructor(address _accessRegistry, uint256 _rewardPerExecution) {
        require(_accessRegistry != address(0), "Invalid access registry address");
        accessRegistry = AccessRegistry(_accessRegistry);
        rewardPerExecution = _rewardPerExecution;
    }

    /**
     * @notice Registers a new executor
     * @param executor Address of the executor to register
     */
    function registerExecutor(address executor) external onlyAdmin {
        require(executor != address(0), "Invalid executor address");
        require(!executors[executor].isActive, "Executor already registered");

        executors[executor] = Executor({
            executorAddress: executor,
            isActive: true,
            executionCount: 0,
            totalRewards: 0,
            registeredAt: block.timestamp
        });

        executorList.push(executor);
        accessRegistry.grantExecutorRole(executor);

        emit ExecutorRegistered(executor, block.timestamp);
    }

    /**
     * @notice Deactivates an executor
     * @param executor Address of the executor to deactivate
     */
    function deactivateExecutor(address executor) external onlyAdmin {
        require(executors[executor].isActive, "Executor is not active");
        
        executors[executor].isActive = false;
        accessRegistry.revokeExecutorRole(executor);

        emit ExecutorDeactivated(executor, block.timestamp);
    }

    /**
     * @notice Rewards an executor for job execution
     * @param executor Address of the executor to reward
     */
    function rewardExecutor(address executor) external {
        require(executors[executor].isActive, "Executor is not active");
        
        executors[executor].executionCount++;
        executors[executor].totalRewards += rewardPerExecution;
        totalExecutions++;

        emit ExecutorRewarded(executor, rewardPerExecution, executors[executor].executionCount);
    }

    /**
     * @notice Updates the reward per execution
     * @param newReward New reward amount
     */
    function updateRewardPerExecution(uint256 newReward) external onlyAdmin {
        uint256 oldReward = rewardPerExecution;
        rewardPerExecution = newReward;
        emit RewardPerExecutionUpdated(oldReward, newReward);
    }

    /**
     * @notice Checks if an address is an active executor
     * @param executor Address to check
     * @return bool True if executor is active
     */
    function isActiveExecutor(address executor) external view returns (bool) {
        return executors[executor].isActive;
    }

    /**
     * @notice Gets executor details
     * @param executor Address of the executor
     * @return Executor struct
     */
    function getExecutor(address executor) external view returns (Executor memory) {
        return executors[executor];
    }

    /**
     * @notice Gets all registered executors
     * @return Array of executor addresses
     */
    function getAllExecutors() external view returns (address[] memory) {
        return executorList;
    }

    /**
     * @notice Gets the number of active executors
     * @return count Number of active executors
     */
    function getActiveExecutorCount() external view returns (uint256 count) {
        for (uint256 i = 0; i < executorList.length; i++) {
            if (executors[executorList[i]].isActive) {
                count++;
            }
        }
    }
}

