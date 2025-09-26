// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Test, console2} from "forge-std/Test.sol";
import {DeployVyqnoToken} from "../script/vyqnoDeploy.s.sol";
import {Vyqno} from "../src/vyqnoERC20.sol";

contract DeployVyqnoTokenTest is Test {
    DeployVyqnoToken public deployer;
    address public recipientAddress;
    address public initialOwner;

    function setUp() public {
        deployer = new DeployVyqnoToken();
        recipientAddress = makeAddr("recipient");
        initialOwner = makeAddr("owner");
        vm.setEnv("RECIPIENT_ADDRESS", vm.toString(recipientAddress));
        vm.setEnv("INITIAL_OWNER", vm.toString(initialOwner));
    }

    function testDeploymentReturnsValidContract() public {
        Vyqno deployedToken = deployer.run();
        assertTrue(address(deployedToken) != address(0)); // proof that contract was deployed successfully
        console2.log("Deployed token address:", address(deployedToken));
    }

    function testDeployedTokenHasCorrectName() public {
        Vyqno deployedToken = deployer.run();
        assertEq(deployedToken.name(), "vyqno");
        console2.log("Token name:", deployedToken.name());
    }

    function testDeployedTokenHasCorrectSymbol() public {
        Vyqno deployedToken = deployer.run();

        assertEq(deployedToken.symbol(), "vq");
        console2.log("Token symbol:", deployedToken.symbol());
    }

    function testDeployedTokenHasCorrectDecimals() public {
        Vyqno deployedToken = deployer.run();

        assertEq(deployedToken.decimals(), 18);
        console2.log("Token decimals:", deployedToken.decimals());
    }
}
