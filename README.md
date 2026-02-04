# Time-Locked Personal Vault

## Challenge Overview

**Challenge:** Time-Locked Personal Vault  
**Context:** Ethereum Foundations Capstone (Free Tier)  
**Difficulty:** Beginner  
**Type:** Smart Contract Logic & Value Handling  

### Goal
Design and deploy a Savings Vault Smart Contract that enforces a "mandatory holding period." Users can deposit ETH into the contract, but the funds remain locked and strictly inaccessible until a specific future timestamp has passed.

### Tech Stack
- **Language:** Solidity v0.8.0+
- **Framework:** Foundry
- **Chain:** ETH Sepolia
- **Asset:** Native ETH (No ERC-20 tokens required)

## Core Requirements

### ✅ Deposit Functionality
- Owner can easily deposit ETH into the vault
- Payable `deposit()` function accepts ETH
- Emits `Deposit(address sender, uint256 amount)` event for tracking

### ✅ Time-Lock Mechanism
- Funds locked rigidly until specific `unlockTime`
- Withdrawal attempts before time limit fail with custom error
- Uses `block.timestamp` for time comparisons

### ✅ Access Control
- Only owner can withdraw funds after time limit expires
- `onlyOwner` modifier enforced on sensitive functions
- Owner can extend lock time but never reduce it

## Implementation Details

### Vault Configuration
```solidity
constructor(uint256 _unlockTime) {
    if (_unlockTime <= block.timestamp) {
        revert WrongUnlockTime();
    }
    owner = msg.sender;
    unlockTime = _unlockTime;
}
```
- ✅ Initialize owner and unlockTime (5+ minutes in future)
- ✅ Public state variables: `owner` and `unlockTime`
- ✅ Validation: Cannot deploy with past unlockTime

### State Variables
```solidity
address public owner;
uint256 public unlockTime;
```
- ✅ Publicly accessible owner address
- ✅ Publicly accessible unlock timestamp

### Events
```solidity
event Deposit(address sender, uint256 amount);
event Withdrawal(uint256 amount, uint256 timestamp);
event ExtendLock(address owner, uint256 newUnlockTime);
```
- ✅ Track deposits with sender and amount
- ✅ Track withdrawals with amount and timestamp
- ✅ Track lock extensions

### Custom Errors
```solidity
error FundsLocked();
error NoFundsToWithdraw();
error TransferFailed();
error WrongUnlockTime();
```
- ✅ Gas-efficient error handling
- ✅ Clear error messages for different failure scenarios

### Security Features
- ✅ Solidity ^0.8.0 (built-in overflow safety)
- ✅ Checks-Effects-Interactions pattern in `withdraw()`
- ✅ Proper access control with modifiers
- ✅ Input validation for all functions

## Usage

### Build
```shell
forge build
```

### Test
```shell
forge test
```

### Deploy to Sepolia
```shell
forge script script/Deploy.s.sol --rpc-url sepolia --broadcast
```

## Contract Functions

### `deposit() public payable`
- Accepts ETH deposits
- Emits Deposit event
- Funds stored in contract balance

### `withdraw() public onlyOwner isUnlocked`
- Only callable by owner after unlock time
- Checks for available funds
- Emits Withdrawal event
- Transfers entire balance to owner
- Follows Checks-Effects-Interactions pattern

### `extendLock(uint256 _newUnlockTime) public onlyOwner`
- Only callable by owner
- New unlock time must be later than current
- Emits ExtendLock event

### `unlock() public onlyOwner`
- Additional utility function
- Sets unlock time to current timestamp
- Only callable if already past current unlock time

## Security Considerations

1. **Reentrancy Protection:** Checks-Effects-Interactions pattern
2. **Access Control:** Strict owner-only modifiers
3. **Input Validation:** All parameters validated
4. **Gas Optimization:** Custom errors instead of strings
5. **Time Manipulation:** Uses `block.timestamp` securely

## Testing

Comprehensive test suite covering:
- ✅ Constructor validation
- ✅ Deposit functionality and events
- ✅ Withdrawal restrictions and success
- ✅ Lock extension logic
- ✅ Access control enforcement
- ✅ Full integration flow

## License

MIT License
