// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAuthorizationManager {
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        bytes32 authorizationId,
        bytes calldata signature
    ) external returns (bool);
}

contract SecureVault {
    /// @notice authorization manager reference
    IAuthorizationManager public authorizationManager;

    /// @notice tracks total vault balance
    uint256 public totalBalance;

    /// @notice ensures initialization happens only once
    bool private initialized;

    /// @notice emitted when funds are deposited
    event Deposit(address indexed sender, uint256 amount);

    /// @notice emitted when funds are withdrawn
    event Withdrawal(address indexed recipient, uint256 amount, bytes32 authorizationId);

    /// @notice initialize vault with authorization manager
    function initialize(address _authorizationManager) external {
        require(!initialized, "Already initialized");
        require(_authorizationManager != address(0), "Invalid authorization manager");
        authorizationManager = IAuthorizationManager(_authorizationManager);
        initialized = true;
    }

    /// @notice accept native currency deposits
    receive() external payable {
        require(msg.value > 0, "Zero deposit");
        totalBalance += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    /// @notice withdraw funds after authorization validation
    function withdraw(
        address recipient,
        uint256 amount,
        bytes32 authorizationId,
        bytes calldata signature
    ) external {
        require(amount > 0, "Invalid amount");
        require(amount <= totalBalance, "Insufficient vault balance");

        bool authorized = authorizationManager.verifyAuthorization(
            address(this),
            recipient,
            amount,
            authorizationId,
            signature
        );

        require(authorized, "Authorization failed");

        totalBalance -= amount;

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawal(recipient, amount, authorizationId);
    }
}
