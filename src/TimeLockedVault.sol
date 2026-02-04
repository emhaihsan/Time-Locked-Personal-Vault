// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
/**
 * @title TimeLockedVault
 * @author emhaihsan
 * @notice A simple vault that locks Ether for a specified period of time.
 * @dev The vault can only be withdrawn from after the unlock time has passed.
 * The owner can extend the lock period.
 */

contract TimeLockedVault {
    error FundsLocked();
    error NoFundsToWithdraw();
    error TransferFailed();
    error WrongUnlockTime();

    address public owner;
    uint256 public unlockTime = block.timestamp + 5 minutes;
    
    event Deposit(address sender, uint256 amount);
    event Withdrawal(uint256 amount, uint256 timestamp);
    event ExtendLock(address owner, uint256 newUnlockTime);
  
    constructor(uint256 _unlockTime) {
        if (_unlockTime <= block.timestamp) {
            revert WrongUnlockTime();
        }
        owner = msg.sender;
        unlockTime = _unlockTime;
    }

    modifier isUnlocked() {
        if (block.timestamp < unlockTime) {
            revert FundsLocked();
        }
        _;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    
    function deposit() public payable {
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw() public onlyOwner isUnlocked {
        uint256 amount = address(this).balance;
        if (amount <= 0) {
            revert NoFundsToWithdraw();
        }
        emit Withdrawal(amount, block.timestamp);         
        (bool success, ) = owner.call{value: amount}(""); 
        if (!success) {
            revert TransferFailed();
        }
    }

    function unlock() public onlyOwner {
        if (block.timestamp <= unlockTime) {
            revert WrongUnlockTime();
        }
        unlockTime = block.timestamp;
    }
    function extendLock(uint256 _newUnlockTime) public onlyOwner {
        if (_newUnlockTime <= unlockTime) {
            revert WrongUnlockTime();
        }
        unlockTime = _newUnlockTime;
    }
    
}


