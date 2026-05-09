// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test, console} from "forge-std/Test.sol";
import {EventTicketNFT} from "../src/EventTicketNFT.sol";
import {TestToken} from "./mocks/TestToken.sol";

contract EventTicketTest is Test {
    EventTicketNFT public nft;
    TestToken public token;

    address public admin = address(1);
    address public user = address(2);

    uint256 public constant TOKEN_PRICE = 10 * 1e18;

    function setUp() public {
        // 1. Admin deploys the token and the NFT contract
        vm.startPrank(admin);
        token = new TestToken();
        nft = new EventTicketNFT(address(token));
        
        // 2. Give the user some tokens to play with
        token.transfer(user, 100 * 1e18);
        vm.stopPrank();
    }

    function test_MintWithTokenSuccess() public {
        // Arrange: Check initial state
        assertEq(token.balanceOf(user), 100 * 1e18);
        assertEq(nft.balanceOf(user), 0);

        // Act: User must perform the "Two-Step"
        vm.startPrank(user);
        
        // Step 1: Approve the NFT contract to take the tokens
        token.approve(address(nft), TOKEN_PRICE);
        
        // Step 2: Call the mint function
        nft.mintWithToken();
        vm.stopPrank();

        // Assert: Check if the swap happened
        assertEq(nft.balanceOf(user), 1);
        assertEq(token.balanceOf(user), 90 * 1e18);
        assertEq(token.balanceOf(address(nft)), TOKEN_PRICE);
        
        // Check if Metadata URI is set correctly
       // assertEq(nft.tokenURI(0), "ipfs://QmYourJsonHashHere");
    }

    function test_RevertIfLimitReached() public {
        vm.startPrank(user);
        token.approve(address(nft), TOKEN_PRICE * 2);
        
        // Mint the first one
        nft.mintWithToken();

        // Try to mint a second one (Should Fail)
        vm.expectRevert("Limit reached per wallet");
        nft.mintWithToken();
        vm.stopPrank();
    }
}