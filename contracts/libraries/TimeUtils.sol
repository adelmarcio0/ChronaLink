// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title TimeUtils
 * @notice Utility library for time-related calculations
 * @dev Provides helper functions for timestamp manipulation and validation
 */
library TimeUtils {
    uint256 constant SECONDS_PER_MINUTE = 60;
    uint256 constant SECONDS_PER_HOUR = 3600;
    uint256 constant SECONDS_PER_DAY = 86400;
    uint256 constant SECONDS_PER_WEEK = 604800;
    uint256 constant SECONDS_PER_MONTH = 2592000; // Approximate: 30 days
    uint256 constant SECONDS_PER_YEAR = 31536000; // Approximate: 365 days

    /**
     * @notice Adds days to a timestamp
     * @param timestamp Base timestamp
     * @param daysToAdd Number of days to add
     * @return uint256 New timestamp
     */
    function addDays(uint256 timestamp, uint256 daysToAdd) internal pure returns (uint256) {
        return timestamp + (daysToAdd * SECONDS_PER_DAY);
    }

    /**
     * @notice Adds hours to a timestamp
     * @param timestamp Base timestamp
     * @param hoursToAdd Number of hours to add
     * @return uint256 New timestamp
     */
    function addHours(uint256 timestamp, uint256 hoursToAdd) internal pure returns (uint256) {
        return timestamp + (hoursToAdd * SECONDS_PER_HOUR);
    }

    /**
     * @notice Adds minutes to a timestamp
     * @param timestamp Base timestamp
     * @param minutesToAdd Number of minutes to add
     * @return uint256 New timestamp
     */
    function addMinutes(uint256 timestamp, uint256 minutesToAdd) internal pure returns (uint256) {
        return timestamp + (minutesToAdd * SECONDS_PER_MINUTE);
    }

    /**
     * @notice Gets the current hour (0-23)
     * @param timestamp Timestamp to extract hour from
     * @return uint256 Hour of day
     */
    function getHour(uint256 timestamp) internal pure returns (uint256) {
        return (timestamp / SECONDS_PER_HOUR) % 24;
    }

    /**
     * @notice Gets the current minute (0-59)
     * @param timestamp Timestamp to extract minute from
     * @return uint256 Minute of hour
     */
    function getMinute(uint256 timestamp) internal pure returns (uint256) {
        return (timestamp / SECONDS_PER_MINUTE) % 60;
    }

    /**
     * @notice Gets the current day of week (0 = Thursday Jan 1 1970)
     * @param timestamp Timestamp to extract day from
     * @return uint256 Day of week
     */
    function getDayOfWeek(uint256 timestamp) internal pure returns (uint256) {
        return ((timestamp / SECONDS_PER_DAY) + 4) % 7;
    }

    /**
     * @notice Checks if timestamp is in the past
     * @param timestamp Timestamp to check
     * @return bool True if timestamp is in the past
     */
    function isPast(uint256 timestamp) internal view returns (bool) {
        return timestamp < block.timestamp;
    }

    /**
     * @notice Checks if timestamp is in the future
     * @param timestamp Timestamp to check
     * @return bool True if timestamp is in the future
     */
    function isFuture(uint256 timestamp) internal view returns (bool) {
        return timestamp > block.timestamp;
    }

    /**
     * @notice Calculates time difference in days
     * @param timestamp1 First timestamp
     * @param timestamp2 Second timestamp
     * @return uint256 Difference in days
     */
    function daysDifference(uint256 timestamp1, uint256 timestamp2) internal pure returns (uint256) {
        uint256 diff = timestamp1 > timestamp2 ? timestamp1 - timestamp2 : timestamp2 - timestamp1;
        return diff / SECONDS_PER_DAY;
    }

    /**
     * @notice Rounds timestamp down to start of day
     * @param timestamp Timestamp to round
     * @return uint256 Rounded timestamp
     */
    function toStartOfDay(uint256 timestamp) internal pure returns (uint256) {
        return (timestamp / SECONDS_PER_DAY) * SECONDS_PER_DAY;
    }

    /**
     * @notice Rounds timestamp down to start of hour
     * @param timestamp Timestamp to round
     * @return uint256 Rounded timestamp
     */
    function toStartOfHour(uint256 timestamp) internal pure returns (uint256) {
        return (timestamp / SECONDS_PER_HOUR) * SECONDS_PER_HOUR;
    }

    /**
     * @notice Validates that a time range is valid
     * @param startTime Start of range
     * @param endTime End of range
     * @return bool True if valid
     */
    function isValidTimeRange(uint256 startTime, uint256 endTime) internal pure returns (bool) {
        return startTime < endTime;
    }

    /**
     * @notice Checks if current time is within a range
     * @param startTime Start of range
     * @param endTime End of range
     * @return bool True if current time is within range
     */
    function isCurrentlyWithinRange(uint256 startTime, uint256 endTime) internal view returns (bool) {
        return block.timestamp >= startTime && block.timestamp <= endTime;
    }
}

