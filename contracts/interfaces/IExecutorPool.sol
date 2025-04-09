// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../ExecutorPool.sol";

/**
 * @title IExecutorPool
 * @notice Interface for the ExecutorPool contract
 */
interface IExecutorPool {
    function registerExecutor(address executor) external;
    
    function deactivateExecutor(address executor) external;
    
    function rewardExecutor(address executor) external;
    
    function updateRewardPerExecution(uint256 newReward) external;
    
    function isActiveExecutor(address executor) external view returns (bool);
    
    function getExecutor(address executor) external view returns (ExecutorPool.Executor memory);
    
    function getAllExecutors() external view returns (address[] memory);
    
    function getActiveExecutorCount() external view returns (uint256);
}

