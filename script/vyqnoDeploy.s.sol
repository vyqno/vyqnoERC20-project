// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console2} from "forge-std/Script.sol";
import {Vyqno} from "../src/vyqnoERC20.sol";

contract DeployVyqnoToken is Script {
    function run() external returns (Vyqno) {
        address recipientAddress = vm.envAddress("RECIPIENT_ADDRESS");
        address initialOwner = vm.envAddress("INITIAL_OWNER");

        vm.startBroadcast();
        Vyqno ourToken = new Vyqno(recipientAddress, initialOwner);
        vm.stopBroadcast();

        return ourToken;
    }
}
