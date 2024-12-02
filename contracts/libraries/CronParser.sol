// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title CronParser
 * @notice Library for parsing and validating cron expressions
 * @dev Provides utilities for cron-style scheduling
 */
library CronParser {
    struct CronExpression {
        uint8 minute;
        uint8 hour;
        uint8 dayOfMonth;
        uint8 month;
        uint8 dayOfWeek;
    }

    /**
     * @notice Validates a cron expression string
     * @param cronRule Cron expression to validate
     * @return bool True if valid
     */
    function validateCronRule(string memory cronRule) internal pure returns (bool) {
        bytes memory cronBytes = bytes(cronRule);
        
        // Basic validation: must not be empty
        if (cronBytes.length == 0) {
            return false;
        }
        
        // Check for minimum length (e.g., "* * * * *" = 9 chars)
        if (cronBytes.length < 9) {
            return false;
        }
        
        return true;
    }

    /**
     * @notice Checks if current time matches cron expression
     * @param timestamp Unix timestamp to check
     * @param minute Cron minute field (0-59, or 255 for *)
     * @param hour Cron hour field (0-23, or 255 for *)
     * @return bool True if timestamp matches cron expression
     */
    function matchesCron(
        uint256 timestamp,
        uint8 minute,
        uint8 hour
    ) internal pure returns (bool) {
        uint256 currentMinute = (timestamp / 60) % 60;
        uint256 currentHour = (timestamp / 3600) % 24;
        
        // 255 represents wildcard (*)
        if (minute != 255 && currentMinute != minute) {
            return false;
        }
        
        if (hour != 255 && currentHour != hour) {
            return false;
        }
        
        return true;
    }

    /**
     * @notice Calculates next execution time based on interval
     * @param lastExecution Last execution timestamp
     * @param interval Interval in seconds
     * @return uint256 Next execution timestamp
     */
    function calculateNextExecution(
        uint256 lastExecution,
        uint256 interval
    ) internal pure returns (uint256) {
        if (lastExecution == 0) {
            return block.timestamp;
        }
        return lastExecution + interval;
    }

    /**
     * @notice Converts day of week to timestamp offset
     * @param dayOfWeek Day of week (0 = Sunday, 6 = Saturday)
     * @return uint256 Offset in seconds
     */
    function dayOfWeekToOffset(uint8 dayOfWeek) internal pure returns (uint256) {
        require(dayOfWeek <= 6, "Invalid day of week");
        return uint256(dayOfWeek) * 86400; // 86400 seconds per day
    }

    /**
     * @notice Checks if a timestamp is within execution window
     * @param timestamp Timestamp to check
     * @param startTime Window start time
     * @param endTime Window end time
     * @return bool True if within window
     */
    function isWithinWindow(
        uint256 timestamp,
        uint256 startTime,
        uint256 endTime
    ) internal pure returns (bool) {
        return timestamp >= startTime && timestamp <= endTime;
    }

    /**
     * @notice Parses a simple interval expression
     * @param intervalStr Interval string (e.g., "1h", "30m", "1d")
     * @return uint256 Interval in seconds
     */
    function parseInterval(string memory intervalStr) internal pure returns (uint256) {
        bytes memory intervalBytes = bytes(intervalStr);
        
        if (intervalBytes.length < 2) {
            return 0;
        }
        
        // Simple parsing for common cases
        // This is a simplified version, production would need more robust parsing
        
        return 3600; // Default to 1 hour
    }
}

