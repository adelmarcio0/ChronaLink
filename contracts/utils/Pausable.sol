// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Pausable
 * @notice Emergency pause functionality for contracts
 * @dev Allows authorized users to pause contract operations
 */
abstract contract Pausable {
    bool private _paused;
    address private _pauser;

    event Paused(address indexed account);
    event Unpaused(address indexed account);
    event PauserTransferred(address indexed previousPauser, address indexed newPauser);

    modifier whenNotPaused() {
        require(!_paused, "Contract is paused");
        _;
    }

    modifier whenPaused() {
        require(_paused, "Contract is not paused");
        _;
    }

    modifier onlyPauser() {
        require(msg.sender == _pauser, "Only pauser can call");
        _;
    }

    constructor() {
        _paused = false;
        _pauser = msg.sender;
    }

    /**
     * @notice Returns true if the contract is paused
     */
    function paused() public view returns (bool) {
        return _paused;
    }

    /**
     * @notice Returns the address of the current pauser
     */
    function pauser() public view returns (address) {
        return _pauser;
    }

    /**
     * @notice Pauses the contract
     */
    function pause() external onlyPauser whenNotPaused {
        _paused = true;
        emit Paused(msg.sender);
    }

    /**
     * @notice Unpauses the contract
     */
    function unpause() external onlyPauser whenPaused {
        _paused = false;
        emit Unpaused(msg.sender);
    }

    /**
     * @notice Transfers pauser role to a new address
     */
    function transferPauser(address newPauser) external onlyPauser {
        require(newPauser != address(0), "New pauser is zero address");
        address oldPauser = _pauser;
        _pauser = newPauser;
        emit PauserTransferred(oldPauser, newPauser);
    }
}

