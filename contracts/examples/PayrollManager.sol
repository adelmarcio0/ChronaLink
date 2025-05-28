// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title PayrollManager
 * @notice Example contract for automated payroll with ChronaLink
 */
contract PayrollManager {
    struct Employee {
        address wallet;
        uint256 salary;
        uint256 lastPaid;
        bool active;
    }

    IERC20 public paymentToken;
    mapping(address => Employee) public employees;
    address[] public employeeList;
    
    event EmployeeAdded(address indexed employee, uint256 salary);
    event SalaryPaid(address indexed employee, uint256 amount, uint256 timestamp);
    event EmployeeRemoved(address indexed employee);

    constructor(address _paymentToken) {
        paymentToken = IERC20(_paymentToken);
    }

    function addEmployee(address employee, uint256 salary) external {
        require(employee != address(0), "Invalid address");
        require(salary > 0, "Salary must be > 0");
        require(!employees[employee].active, "Employee exists");

        employees[employee] = Employee({
            wallet: employee,
            salary: salary,
            lastPaid: block.timestamp,
            active: true
        });
        employeeList.push(employee);

        emit EmployeeAdded(employee, salary);
    }

    function processPayroll() external {
        for (uint256 i = 0; i < employeeList.length; i++) {
            address empAddress = employeeList[i];
            Employee storage emp = employees[empAddress];
            
            if (emp.active) {
                require(paymentToken.transfer(emp.wallet, emp.salary), "Payment failed");
                emp.lastPaid = block.timestamp;
                emit SalaryPaid(emp.wallet, emp.salary, block.timestamp);
            }
        }
    }

    function removeEmployee(address employee) external {
        employees[employee].active = false;
        emit EmployeeRemoved(employee);
    }
}

