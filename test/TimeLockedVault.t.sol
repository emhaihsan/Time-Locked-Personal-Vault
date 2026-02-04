// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/TimeLockedVault.sol";

contract TimeLockedVaultTest is Test {
    TimeLockedVault vault;

    address owner = address(0xA11CE);
    address attacker = address(0xBEEF);

    uint256 initialUnlock;

    // mirror events (agar bisa expectEmit)
    event Deposit(address sender, uint256 amount);
event Withdrawal(uint256 amount, uint256 timestamp);

    function setUp() public {
        vm.deal(owner, 10 ether);
        vm.deal(attacker, 10 ether);

        initialUnlock = block.timestamp + 5 minutes;

        vm.prank(owner);
        vault = new TimeLockedVault(initialUnlock);
    }

    /*//////////////////////////////////////////////////////////////
                            CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    function testConstructorSetsOwnerAndUnlockTime() public {
        assertEq(vault.owner(), owner);
        assertEq(vault.unlockTime(), initialUnlock);
    }

    function testCannotDeployWithPastUnlockTime() public {
        uint256 past = block.timestamp - 1;

        vm.prank(owner);
        vm.expectRevert();
        new TimeLockedVault(past);
    }

    /*//////////////////////////////////////////////////////////////
                              DEPOSIT
    //////////////////////////////////////////////////////////////*/

    function testDepositEmitsEventAndIncreasesBalance() public {
        vm.prank(owner);

        vm.expectEmit(true, false, false, true);
        emit Deposit(owner, 1 ether);

        vault.deposit{value: 1 ether}();

        assertEq(address(vault).balance, 1 ether);
    }

    /*//////////////////////////////////////////////////////////////
                              WITHDRAW
    //////////////////////////////////////////////////////////////*/

    function testWithdrawRevertsBeforeUnlock() public {
        vm.prank(owner);
        vault.deposit{value: 1 ether}();

        vm.prank(owner);
        vm.expectRevert(); // FundsLocked()
        vault.withdraw();
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(owner);
        vault.deposit{value: 1 ether}();

        vm.warp(initialUnlock + 1);

        vm.prank(attacker);
        vm.expectRevert();
        vault.withdraw();
    }

    function testWithdrawSucceedsAfterUnlock() public {
        vm.prank(owner);
        vault.deposit{value: 2 ether}();

        uint256 ownerBalanceBefore = owner.balance;

        vm.warp(initialUnlock + 1);

        vm.prank(owner);

        vm.expectEmit(true, false, false, true);  // receiver indexed
        emit Withdrawal(2 ether, block.timestamp);

        vault.withdraw();

        assertEq(address(vault).balance, 0);
        assertEq(owner.balance, ownerBalanceBefore + 2 ether);
    }

    /*//////////////////////////////////////////////////////////////
                            EXTEND LOCK
    //////////////////////////////////////////////////////////////*/

    function testOwnerCanExtendLockForward() public {
        uint256 newUnlock = initialUnlock + 10 minutes;

        vm.prank(owner);
        vault.extendLock(newUnlock);

        assertEq(vault.unlockTime(), newUnlock);
    }

    function testCannotReduceLockTime() public {
        uint256 earlier = initialUnlock - 1;

        vm.prank(owner);
        vm.expectRevert();
        vault.extendLock(earlier);
    }

    function testOnlyOwnerCanExtendLock() public {
        uint256 later = initialUnlock + 1 minutes;

        vm.prank(attacker);
        vm.expectRevert();
        vault.extendLock(later);
    }

    /*//////////////////////////////////////////////////////////////
                          INTEGRATION FLOW
    //////////////////////////////////////////////////////////////*/

    function testFullFlowDepositExtendWithdraw() public {
        vm.prank(owner);
        vault.deposit{value: 1 ether}();

        uint256 extended = initialUnlock + 30 minutes;

        vm.prank(owner);
        vault.extendLock(extended);

        // masih terkunci
        vm.warp(initialUnlock + 1);
        vm.prank(owner);
        vm.expectRevert();
        vault.withdraw();

        // lewat waktu baru
        vm.warp(extended + 1);

        uint256 before = owner.balance;

        vm.prank(owner);
        vault.withdraw();

        assertEq(owner.balance, before + 1 ether);
        assertEq(address(vault).balance, 0);
    }
}
