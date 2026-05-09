//SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";   
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";


contract EventTicketNFT is ERC721, Ownable {
    uint256 public nextTokenId;
    uint256 public constant MAX_TICKETS = 500;
    uint256 public constant TICKETS_PER_WALLET = 1;
    
    // Prices
    uint256 public ethPrice = 0.001 ether;
    uint256 public tokenPrice = 10 * 10**18; // 10 Tokens
    IERC20 public paymentToken;

    mapping(address => uint256) public ticketsMinted;

    constructor(address _tokenAddress) ERC721("TechCrushEvent", "TCE") Ownable(msg.sender) {
        paymentToken = IERC20(_tokenAddress);
    }

    // Allow users to mint with ETH
    function mintWithETH() public payable {
        require(msg.value >= ethPrice, "Not enough ETH");
        _performMint(msg.sender);
    }

    // Minting with ERC20 Token
    function mintWithToken() public {
        // The user must have "Approved" this contract to spend their tokens first!
        require(paymentToken.balanceOf(msg.sender) >= tokenPrice, "Not enough tokens");
        
        bool success = paymentToken.transferFrom(msg.sender, address(this), tokenPrice);
        require(success, "Token transfer failed");

        _performMint(msg.sender);
    }

// Internal function to handle minting logic
    function _performMint(address _to) internal {
        require(nextTokenId < MAX_TICKETS, "Event Sold Out");
        require(ticketsMinted[_to] < TICKETS_PER_WALLET, "Limit reached per wallet");

        uint256 tokenId = nextTokenId;
        nextTokenId++;
        ticketsMinted[_to]++;
        
        _safeMint(_to, tokenId);
    }

    // Owner can withdraw the collected funds
    function withdraw() public onlyOwner {
       (bool success, ) = payable(owner()).call{value: address(this).balance}("");
        require(success, "ETH transfer failed");
        paymentToken.transfer(owner(), paymentToken.balanceOf(address(this)));
    }
}