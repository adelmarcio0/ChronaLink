// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ExampleTarget
 * @notice Example contract demonstrating scheduled action execution
 * @dev Shows how to integrate with ChronaLink for automated operations
 */
contract ExampleTarget {
    uint256 public executionCount;
    uint256 public lastExecutionTime;
    string public lastMessage;
    
    event ActionExecuted(uint256 timestamp, string message);
    event PayrollProcessed(address indexed recipient, uint256 amount, uint256 timestamp);
    event StatusUpdated(bool newStatus, uint256 timestamp);

    /**
     * @notice Simple scheduled action
     * @dev Can be called by ChronaLink scheduler
     */
    function executeScheduledAction() external {
        executionCount++;
        lastExecutionTime = block.timestamp;
        lastMessage = "Scheduled action executed";
        
        emit ActionExecuted(block.timestamp, lastMessage);
    }

    /**
     * @notice Scheduled action with parameters
     * @param message Custom message to record
     */
    function executeWithMessage(string memory message) external {
        executionCount++;
        lastExecutionTime = block.timestamp;
        lastMessage = message;
        
        emit ActionExecuted(block.timestamp, message);
    }

    /**
     * @notice Simulates payroll processing
     * @param recipient Payroll recipient
     * @param amount Payment amount
     */
    function processPayroll(address recipient, uint256 amount) external {
        require(recipient != address(0), "Invalid recipient");
        require(amount > 0, "Invalid amount");
        
        executionCount++;
        lastExecutionTime = block.timestamp;
        
        emit PayrollProcessed(recipient, amount, block.timestamp);
    }

    /**
     * @notice Updates system status
     * @param newStatus New status value
     */
    function updateStatus(bool newStatus) external {
        executionCount++;
        lastExecutionTime = block.timestamp;
        
        emit StatusUpdated(newStatus, block.timestamp);
    }

    /**
     * @notice Gets execution statistics
     * @return count Total execution count
     * @return lastTime Last execution timestamp
     * @return message Last execution message
     */
    function getExecutionStats() 
        external 
        view 
        returns (uint256 count, uint256 lastTime, string memory message) 
    {
        return (executionCount, lastExecutionTime, lastMessage);
    }
}

