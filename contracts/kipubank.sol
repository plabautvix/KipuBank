// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;


// Rules to create a contract

// function name (params) visibility mutability payable custom modifiers returns
/// @notice Thrown when the requested amount exceeds the available balance or the per-withdraw limit.
/// @param available The sender's available balance at the time of withdrawal.
/// @param required The amount the sender attempted to withdraw.
error WithoutBalance(uint256 available, uint256 required);
/// @notice Thrown when a deposit would make total deposited exceed the global cap.
/// @param maxDeposit The allowed global deposit cap.
/// @param attemptedDeposit The total that would be reached after the attempted deposit (totalDeposited + amount).
error ExceedMaxDeposit(uint256 maxDeposit, uint256 attemptedDeposit);
/// @notice Thrown when a native ETH transfer via call fails.
/// @param to Recipient attempted.
/// @param amount Amount in wei attempted.
error NativeTransferFailed(address to, uint256 amount);
/// @title KiputBank - A simple banking contract with deposit and withdrawal functionality.
/// @author Pedro Lucas Andrade Braganca
/// @notice This contract allows users to deposit and withdraw ETH with certain constraints.
contract KiputBank {
    /// @notice Maps each address to its balance (in wei) held in the contract.
    mapping(address => uint256) public accountAndValues;

    /// @notice Counter of total withdrawal operations performed.
    uint256 public totalWithdrawn;
    /// @notice Total amount of ETH ever deposited, in wei.
    uint256 public totalDeposited;
    /// @notice Counter of total deposit operations performed.
    uint256 public depositCount;
    /// @notice Global cap that restricts the accumulated total deposited.
    uint256 public maxDepositGlobal;

    /// @notice Maximum amount allowed for a single withdrawal.
    uint256 public immutable MAX_WITHDRAW = 10;

    /// @notice Emitted when a deposit is made.
    /// @param sender The address that made the deposit.
    /// @param amount The amount deposited in wei.
    event Deposit(address indexed sender, uint256 amount);
    /// @notice Emitted when a withdrawal is performed.
    /// @param receiver The address that received the withdrawn funds.
    /// @param amount The amount withdrawn in wei.
    event WithdrawEvent (address indexed receiver, uint256 amount);

    /// @notice Ensures the sender can withdraw the provided amount.
    /// @dev Reverts with {WithoutBalance} if the amount exceeds the per-operation limit or the sender's balance.
    /// @param quantity Amount requested for withdrawal, in wei.
    modifier canWithdraw(uint256 quantity) {
        if (
            quantity > MAX_WITHDRAW ||
            quantity > accountAndValues[msg.sender]
        ) {
            revert WithoutBalance(accountAndValues[msg.sender], quantity);
        }
        _;
    }

    /// @notice Ensures the deposit does not exceed the global deposits cap.
    /// @dev Reverts with {ExceedMaxDeposit} if totalDeposited + quantity is greater than maxDepositGlobal.
    /// @param quantity Amount to be considered in the cap calculation, in wei.
    modifier belowMaxDeposit(uint256 quantity) {
        if (totalDeposited + quantity > maxDepositGlobal) {
            revert ExceedMaxDeposit(maxDepositGlobal, totalDeposited + quantity);
        }
        _;
    }

    /// @notice Initializes the contract with a maximum global deposit cap.
    /// @param _maxDeposit Maximum allowed value for the accumulated total of deposits.
    constructor (uint256 _maxDeposit) {
        maxDepositGlobal = _maxDeposit;
    }

    /// @notice Deposits ETH into the contract and credits the sender's balance.
    /// @dev Uses the {belowMaxDeposit} modifier based on msg.value.
    /// @custom:security No reentrancy constraint is needed here since no external call is made before state is updated.
    /// @custom:event Emits {Deposit}.
    function deposit() external payable belowMaxDeposit(msg.value) {
        accountAndValues[msg.sender] += msg.value;
        totalDeposited += msg.value;
        depositCount += 1;
        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Withdraws an amount of ETH from the sender's balance.
    /// @dev Reverts via {WithoutBalance} if the amount is invalid.
    /// @param quantity Amount to withdraw, in wei.
    /// @custom:event Emits {WithdrawEvent}.
    function withdraw(uint256 quantity) external canWithdraw(quantity) {
        accountAndValues[msg.sender] -= quantity;
        totalWithdrawn += 1;
        _sendValue(payable(msg.sender), quantity);
        emit WithdrawEvent(msg.sender, quantity);
    }


    /// @notice Returns the sender's balance stored in the contract.
    /// @return The sender's balance in wei.
    function verifyBalance() external view returns (uint256) {
        return accountAndValues[msg.sender];
    }

    /// @notice Safely sends native ETH using call, reverting on failure.
    /// @dev Reverts with NativeTransferFailed if the low-level call fails.
    /// @param to The recipient of the ETH.
    /// @param amount The amount to send in wei.
    function _sendValue(address payable to, uint256 amount) private {
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert NativeTransferFailed(to, amount);
    }
}
