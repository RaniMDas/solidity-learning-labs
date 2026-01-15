// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title VaultLedger
 * @notice Educational smart contract for managing ETH deposits and withdrawals
 * @dev Independently implemented by studying open-source Solidity examples.
 * Inspired by learning repositories such as Shajar77/SmartContracts-solidity
 */
contract VaultLedger {
    /*//////////////////////////////////////////////////////////////
                                ERRORS
    //////////////////////////////////////////////////////////////*/
    error ZeroDeposit();
    error InsufficientBalance();
    error TransferFailed();

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/
    event FundsDeposited(address indexed user, uint256 amount);
    event FundsWithdrawn(address indexed user, uint256 amount);

    /*//////////////////////////////////////////////////////////////
                               STORAGE
    //////////////////////////////////////////////////////////////*/
    mapping(address => uint256) private balances;
    bool private locked;

    /*//////////////////////////////////////////////////////////////
                              MODIFIERS
    //////////////////////////////////////////////////////////////*/
    modifier nonReentrant() {
        require(!locked, "Reentrancy blocked");
        locked = true;
        _;
        locked = false;
    }

    /*//////////////////////////////////////////////////////////////
                              FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /// @notice Deposit ETH into the vault
    function deposit() external payable {
        if (msg.value == 0) revert ZeroDeposit();

        balances[msg.sender] += msg.value;
        emit FundsDeposited(msg.sender, msg.value);
    }

    /// @notice Withdraw caller's ETH balance
    function withdraw(uint256 amount) external nonReentrant {
        uint256 userBalance = balances[msg.sender];
        if (amount == 0 || amount > userBalance) revert InsufficientBalance();

        balances[msg.sender] -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) revert TransferFailed();

        emit FundsWithdrawn(msg.sender, amount);
    }

    /// @notice Returns ETH balance of a user
    function balanceOf(address user) external view returns (uint256) {
        return balances[user];
    }

    /// @notice Accept direct ETH transfers
    receive() external payable {
        balances[msg.sender] += msg.value;
        emit FundsDeposited(msg.sender, msg.value);
    }
}
