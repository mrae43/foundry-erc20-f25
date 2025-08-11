// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";
import {Test, console} from "forge-std/Test.sol";

interface MintableToken {
    function mint(address to, uint256 amount) external;
}

contract OurTokenTest is Test {
    DeployOurToken public deployer;
    OurToken public ourToken;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    uint256 public constant TRANSFER_AMOUNT = 100 * 1e18;

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        // Give Alice some tokens to test transfers
        deal(address(ourToken), alice, 1000 * 1e18);
    }

    function testInitialSupply() public view {
        assertEq(ourToken.totalSupply(), deployer.INITIAL_SUPPLY());
    }

    function testUsersCantMint() public {
        vm.expectRevert();
        MintableToken(address(ourToken)).mint(address(this), 1);
    }

    function testTransferWorks() public {
        uint256 initialBalanceAlice = ourToken.balanceOf(alice);
        uint256 initialBalanceBob = ourToken.balanceOf(bob);

        vm.prank(alice);
        ourToken.transfer(bob, TRANSFER_AMOUNT);

        assertEq(
            ourToken.balanceOf(alice),
            initialBalanceAlice - TRANSFER_AMOUNT
        );
        assertEq(ourToken.balanceOf(bob), initialBalanceBob + TRANSFER_AMOUNT);
    }

    function testTransferFailsIfInsufficientBalance() public {
        vm.prank(bob);
        vm.expectRevert();
        ourToken.transfer(alice, 1);
    }

    function testApproveAndTransferFrom() public {
        uint256 aliceInitial = ourToken.balanceOf(alice);
        uint256 carolInitial = ourToken.balanceOf(msg.sender);

        vm.prank(alice);
        ourToken.approve(bob, TRANSFER_AMOUNT);

        assertEq(ourToken.allowance(alice, bob), TRANSFER_AMOUNT);

        // Bob uses allowance to send from Alice to Carol
        vm.prank(bob);
        ourToken.transferFrom(alice, msg.sender, TRANSFER_AMOUNT);

        assertEq(ourToken.balanceOf(alice), aliceInitial - TRANSFER_AMOUNT);
        assertEq(
            ourToken.balanceOf(msg.sender),
            carolInitial + TRANSFER_AMOUNT
        );
        assertEq(ourToken.allowance(alice, bob), 0); // should decrease
    }

    function testTransferFromFailsIfNotEnoughAllowance() public {
        vm.prank(alice);
        ourToken.approve(bob, TRANSFER_AMOUNT - 1);

        vm.prank(bob);
        vm.expectRevert();
        ourToken.transferFrom(alice, msg.sender, TRANSFER_AMOUNT);
    }

    function testApproveOverwritesAllowance() public {
        vm.prank(alice);
        ourToken.approve(bob, 123);

        assertEq(ourToken.allowance(alice, bob), 123);

        vm.prank(alice);
        ourToken.approve(bob, 456);

        assertEq(ourToken.allowance(alice, bob), 456);
    }

    function testIncreaseAllowance() public {
        vm.prank(alice);
        ourToken.approve(bob, 100);

        vm.prank(alice);
        ourToken.increaseAllowance(bob, 50);

        assertEq(ourToken.allowance(alice, bob), 150);
    }

    function testDecreaseAllowance() public {
        vm.prank(alice);
        ourToken.approve(bob, 100);

        vm.prank(alice);
        ourToken.decreaseAllowance(bob, 40);

        assertEq(ourToken.allowance(alice, bob), 60);
    }

    function testDecreaseAllowanceBelowZeroReverts() public {
        vm.prank(alice);
        ourToken.approve(bob, 40);

        vm.prank(alice);
        vm.expectRevert();
        ourToken.decreaseAllowance(bob, 50);
    }

    function testTransferEmitsEvent() public {
        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit Transfer(alice, bob, TRANSFER_AMOUNT);
        ourToken.transfer(bob, TRANSFER_AMOUNT);
    }

    function testApproveEmitsEvent() public {
        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit Approval(alice, bob, 500);
        ourToken.approve(bob, 500);
    }
}
