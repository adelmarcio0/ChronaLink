// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IChainlinkAutomation
 * @notice Interface for Chainlink Automation integration
 * @dev Defines the contract interface for automation-compatible contracts
 */
interface IChainlinkAutomation {
    /**
     * @notice Checks if upkeep is needed
     * @param checkData Data passed to the check function
     * @return upkeepNeeded Boolean indicating if upkeep should be performed
     * @return performData Data to be used by performUpkeep function
     */
    function checkUpkeep(bytes calldata checkData)
        external
        view
        returns (bool upkeepNeeded, bytes memory performData);

    /**
     * @notice Performs the upkeep action
     * @param performData Data returned from checkUpkeep
     */
    function performUpkeep(bytes calldata performData) external;
}

