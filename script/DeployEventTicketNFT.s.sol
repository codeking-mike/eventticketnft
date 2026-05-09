// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Script} from "forge-std/Script.sol";
import {EventTicketNFT} from "../src/EventTicketNFT.sol";
import {TestToken} from "../test/mocks/TestToken.sol"; // Import your mock

contract DeployEventTicket is Script {
    function run() external returns (EventTicketNFT, TestToken) {
        // 1. Setup the private key
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // 2. Start broadcasting transactions to the blockchain
        vm.startBroadcast(deployerPrivateKey);

        // Step A: Deploy the Mock Token first
        TestToken testToken = new TestToken();
        
        // Step B: Deploy the NFT using the address of the token we JUST created
        EventTicketNFT nft = new EventTicketNFT(address(testToken));

        vm.stopBroadcast();
        
        return (nft, testToken);
    }
}