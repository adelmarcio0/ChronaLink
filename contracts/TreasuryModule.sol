// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "./AccessRegistry.sol";

/**
 * @title TreasuryModule
 * @notice Manages scheduled payouts for payroll, DAO operations, and airdrops
 * @dev Integrates with ERC20 tokens for automated payment distribution
 * @author ChronaLink Team
 * @custom:security-contact adelmarcio0@gmail.com
 */
contract TreasuryModule is ReentrancyGuard {
    AccessRegistry public accessRegistry;

    struct Payment {
        uint256 paymentId;
        address token;
        address recipient;
        uint256 amount;
        uint256 scheduledTime;
        bool executed;
        string description;
    }

    uint256 private _paymentIdCounter;
    mapping(uint256 => Payment) public payments;
    mapping(address => uint256[]) public recipientPayments;
    mapping(address => uint256) public tokenBalances;

    event PaymentScheduled(
        uint256 indexed paymentId,
        address indexed token,
        address indexed recipient,
        uint256 amount,
        uint256 scheduledTime
    );
    event PaymentExecuted(uint256 indexed paymentId, address indexed executor);
    event PaymentCancelled(uint256 indexed paymentId);
    event FundsDeposited(address indexed token, uint256 amount, address indexed depositor);
    event FundsWithdrawn(address indexed token, uint256 amount, address indexed recipient);

    modifier onlyAdmin() {
        require(accessRegistry.isAdmin(msg.sender), "Only admin can call this");
        _;
    }

    modifier onlyExecutor() {
        require(accessRegistry.isExecutor(msg.sender), "Only executor can call this");
        _;
    }

    constructor(address _accessRegistry) {
        require(_accessRegistry != address(0), "Invalid access registry address");
        accessRegistry = AccessRegistry(_accessRegistry);
    }

    /**
     * @notice Deposits tokens into the treasury
     * @param token Token address (address(0) for ETH)
     * @param amount Amount to deposit
     */
    function deposit(address token, uint256 amount) external payable nonReentrant {
        if (token == address(0)) {
            require(msg.value == amount, "Incorrect ETH amount");
            tokenBalances[address(0)] += amount;
        } else {
            require(msg.value == 0, "Do not send ETH with token deposit");
            require(
                IERC20(token).transferFrom(msg.sender, address(this), amount),
                "Token transfer failed"
            );
            tokenBalances[token] += amount;
        }

        emit FundsDeposited(token, amount, msg.sender);
    }

    /**
     * @notice Schedules a payment
     * @param token Token address (address(0) for ETH)
     * @param recipient Payment recipient
     * @param amount Payment amount
     * @param scheduledTime When the payment should be executed
     * @param description Payment description
     * @return paymentId Unique identifier for the payment
     */
    function schedulePayment(
        address token,
        address recipient,
        uint256 amount,
        uint256 scheduledTime,
        string memory description
    ) external onlyAdmin returns (uint256 paymentId) {
        require(recipient != address(0), "Invalid recipient");
        require(amount > 0, "Amount must be greater than 0");
        require(scheduledTime > block.timestamp, "Scheduled time must be in future");
        require(tokenBalances[token] >= amount, "Insufficient treasury balance");

        paymentId = ++_paymentIdCounter;

        payments[paymentId] = Payment({
            paymentId: paymentId,
            token: token,
            recipient: recipient,
            amount: amount,
            scheduledTime: scheduledTime,
            executed: false,
            description: description
        });

        recipientPayments[recipient].push(paymentId);

        emit PaymentScheduled(paymentId, token, recipient, amount, scheduledTime);
    }

    /**
     * @notice Executes a scheduled payment
     * @param paymentId Payment identifier
     */
    function executePayment(uint256 paymentId) external onlyExecutor nonReentrant {
        Payment storage payment = payments[paymentId];
        
        require(payment.paymentId != 0, "Payment does not exist");
        require(!payment.executed, "Payment already executed");
        require(block.timestamp >= payment.scheduledTime, "Payment not ready");
        require(tokenBalances[payment.token] >= payment.amount, "Insufficient balance");

        payment.executed = true;
        tokenBalances[payment.token] -= payment.amount;

        if (payment.token == address(0)) {
            (bool success, ) = payment.recipient.call{value: payment.amount}("");
            require(success, "ETH transfer failed");
        } else {
            require(
                IERC20(payment.token).transfer(payment.recipient, payment.amount),
                "Token transfer failed"
            );
        }

        emit PaymentExecuted(paymentId, msg.sender);
    }

    /**
     * @notice Cancels a scheduled payment
     * @param paymentId Payment identifier
     */
    function cancelPayment(uint256 paymentId) external onlyAdmin {
        Payment storage payment = payments[paymentId];
        
        require(payment.paymentId != 0, "Payment does not exist");
        require(!payment.executed, "Payment already executed");

        payment.executed = true; // Mark as executed to prevent future execution

        emit PaymentCancelled(paymentId);
    }

    /**
     * @notice Withdraws funds from treasury (emergency function)
     * @param token Token address
     * @param amount Amount to withdraw
     * @param recipient Withdrawal recipient
     */
    function emergencyWithdraw(
        address token,
        uint256 amount,
        address recipient
    ) external onlyAdmin nonReentrant {
        require(recipient != address(0), "Invalid recipient");
        require(tokenBalances[token] >= amount, "Insufficient balance");

        tokenBalances[token] -= amount;

        if (token == address(0)) {
            (bool success, ) = recipient.call{value: amount}("");
            require(success, "ETH transfer failed");
        } else {
            require(
                IERC20(token).transfer(recipient, amount),
                "Token transfer failed"
            );
        }

        emit FundsWithdrawn(token, amount, recipient);
    }

    /**
     * @notice Gets payment details
     * @param paymentId Payment identifier
     * @return Payment struct
     */
    function getPayment(uint256 paymentId) external view returns (Payment memory) {
        require(payments[paymentId].paymentId != 0, "Payment does not exist");
        return payments[paymentId];
    }

    /**
     * @notice Gets all payments for a recipient
     * @param recipient Recipient address
     * @return Array of payment IDs
     */
    function getRecipientPayments(address recipient) external view returns (uint256[] memory) {
        return recipientPayments[recipient];
    }

    /**
     * @notice Gets treasury balance for a token
     * @param token Token address
     * @return Balance amount
     */
    function getTreasuryBalance(address token) external view returns (uint256) {
        return tokenBalances[token];
    }

    /**
     * @notice Checks if a payment can be executed
     * @param paymentId Payment identifier
     * @return bool True if payment can be executed
     */
    function canExecutePayment(uint256 paymentId) external view returns (bool) {
        Payment memory payment = payments[paymentId];
        
        if (payment.paymentId == 0 || payment.executed) {
            return false;
        }

        if (block.timestamp < payment.scheduledTime) {
            return false;
        }

        if (tokenBalances[payment.token] < payment.amount) {
            return false;
        }

        return true;
    }

    receive() external payable {
        tokenBalances[address(0)] += msg.value;
        emit FundsDeposited(address(0), msg.value, msg.sender);
    }
}

