// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.4.0
pragma solidity ^0.8.27;

import {Test, console2} from "forge-std/Test.sol";
import {Vyqno} from "../src/vyqnoERC20.sol";
import {DeployVyqnoToken} from "../script/vyqnoDeploy.s.sol";

contract VyqnoTest is Test {
    Vyqno public vyqno;
    DeployVyqnoToken public deployer;
    address public addressOfRecipient;
    address public addressOfInitialOwner;
    address public testAddress;
    address public testAddress2;

    function setUp() public {
        deployer = new DeployVyqnoToken();
        addressOfRecipient = makeAddr("Recipient");
        addressOfInitialOwner = makeAddr("Initial_Owner");
        testAddress = makeAddr("TestAddress");
        testAddress2 = makeAddr("TestAddress2");
        vyqno = new Vyqno(addressOfRecipient, addressOfInitialOwner);
    }

    function testIfInitialSupplyGivenToRecipient() public view {
        assertEq(vyqno.balanceOf(addressOfRecipient), 1000 * 10 ** vyqno.decimals());
        console2.log("Initial Supply given to Recipient is:", vyqno.balanceOf(addressOfRecipient));
    }

    function testIfInitialOwnerHasMintingRights() public {
        uint256 amountToMint = 500 * 10 ** vyqno.decimals();
        vm.prank(addressOfInitialOwner);
        vyqno.mint(testAddress, amountToMint);
        assertEq(vyqno.balanceOf(testAddress), amountToMint);
        console2.log(
            "Minting rights are verified for Initial Owner. Balance of Test Address is:", vyqno.balanceOf(testAddress)
        );
    }

    function testIfOtherAddressCanMint() public {
        uint256 amountToMint = 1000 * 10 ** vyqno.decimals();

        vm.prank(testAddress);
        vm.expectRevert();
        vyqno.mint(testAddress2, amountToMint);
        assertEq(vyqno.balanceOf(testAddress2), 0);
        console2.log("Balance of Test Address2 is:", vyqno.balanceOf(testAddress2));
    }

    function testAllowance() public {
        uint256 initialAllowance = 200;
        uint256 transferAmount = 100;

        // Owner (who has 1000 tokens) approves testAddress to spend initialAllowance
        vm.prank(addressOfRecipient); // Recipient has the initial supply
        vyqno.approve(testAddress, initialAllowance);

        // testAddress transfers from recipient to testAddress2
        vm.prank(testAddress);
        vyqno.transferFrom(addressOfRecipient, testAddress2, transferAmount);

        assertEq(vyqno.balanceOf(testAddress2), transferAmount);
        assertEq(vyqno.balanceOf(addressOfRecipient), (1000 * 10 ** vyqno.decimals() - transferAmount));
        console2.log("testAddress successfully transferred", transferAmount, "to testAddress2");
    }

    function testBurnTokenByCaller() public {
        uint256 burnAmount = 50 * 10 ** vyqno.decimals();
        uint256 initialBalance = vyqno.balanceOf(addressOfRecipient);
        uint256 initialTotalSupply = vyqno.totalSupply();

        console2.log("Initial balance of recipient:", initialBalance);
        console2.log("Initial total supply:", initialTotalSupply);

        // Test burning tokens by the token holder
        vm.prank(addressOfRecipient);
        vyqno.burn(burnAmount);
        assertEq(vyqno.balanceOf(addressOfRecipient), (initialBalance - burnAmount));
        assertEq(vyqno.totalSupply(), (initialTotalSupply - burnAmount));

        console2.log("Balance after burn:", vyqno.balanceOf(addressOfRecipient));
        console2.log("Total supply after burn:", vyqno.totalSupply());
    }

    function testBurnFromWithAllowance() public {
        uint256 burnAmount = 100 * 10 ** vyqno.decimals();
        uint256 initialBalance = vyqno.balanceOf(addressOfRecipient);
        uint256 initialTotalSupply = vyqno.totalSupply();

        // recipient approves testAddress to spend tokens
        vm.prank(addressOfRecipient);
        vyqno.approve(testAddress, burnAmount);
        console2.log("Allowance given to testAddress:", vyqno.allowance(addressOfRecipient, testAddress));

        // testAddress burns tokens from recipient's account
        vm.prank(testAddress);
        vyqno.burnFrom(addressOfRecipient, burnAmount);
        assertEq(vyqno.balanceOf(addressOfRecipient), initialBalance - burnAmount);
        assertEq(vyqno.totalSupply(), initialTotalSupply - burnAmount);
        assertEq(vyqno.allowance(addressOfRecipient, testAddress), 0);

        console2.log("Balance after burnFrom:", vyqno.balanceOf(addressOfRecipient));
        console2.log("Remaining allowance:", vyqno.allowance(addressOfRecipient, testAddress));
    }

    function testBurnFromWithInsufficientAllowance() public {
        uint256 allowanceAmount = 50 * 10 ** vyqno.decimals();
        uint256 burnAmount = 100 * 10 ** vyqno.decimals();

        // Recipient approves testAddress for less than burn amount
        vm.prank(addressOfRecipient);
        vyqno.approve(testAddress, allowanceAmount);

        // Attempt to burn more than allowance should fail
        vm.prank(testAddress);
        vm.expectRevert(); // ERC20InsufficientAllowance error in OpenZeppelin v5
        vyqno.burnFrom(addressOfRecipient, burnAmount);
    }

    function testBurnWithInsufficientBalance() public {
        uint256 burnAmount = vyqno.balanceOf(addressOfRecipient) + 1; // More than balance

        vm.prank(addressOfRecipient);
        vm.expectRevert(); // ERC20InsufficientBalance error in OpenZeppelin v5
        vyqno.burn(burnAmount);
    }
}
