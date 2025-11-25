// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MonksNFT is ERC721, Ownable {
    using Strings for uint256;
    uint256 public constant MAX_SUPPLY = 9; // Max supply of 9
    uint256 public constant MINT_PRICE = 0.005 ether; //Mint price of 0.005ETH
    uint256 public constant MAX_PER_WALLET = 2; // Mint of 2 per wallet
    uint256 private _tokenIdCounter; // Keeps track of next token ID to mint, starts at 0, increment with each mint
    string private _baseTokenURI; // Base Url for the Metadata
    mapping ( address => uint256) public mintedPerWallet; //Tracks NFTS each address has minted

    constructor(string memory baseURI) ERC721 ("MONKS NFT Collection", "MNFT") Ownable(msg.sender) // runs once when contract is deployed
    {
        _baseTokenURI = baseURI;
    }

    function mint(uint256 quantity) external payable { // users can receive ETH and how many quantity each users can mint
        require(
            _tokenIdCounter + quantity <= MAX_SUPPLY, // to prevent minting beyond 500 supply of the NFT
            "Max supply exceeded"
        );

        require(
            mintedPerWallet[msg.sender] + quantity <= MAX_PER_WALLET, // to prevent minting more than 1 wallet
            "Exceed max per wallet"
        );

        require(
            msg.value >= MINT_PRICE * quantity, // amount of ETH sent with transaction
            "Insufficient payment"
        );

        mintedPerWallet[msg.sender] += quantity; // prevent them from minting again the max per wallet
        for(uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = _tokenIdCounter; // get current token ID for the NFT

            _tokenIdCounter++; // Ensure each NFT gets a token ID
            _safeMint(msg.sender, tokenId); // updates ownership on the blockchain and emit transfer event
        }

        uint256 refund = msg.value - (MINT_PRICE * quantity);// calculate overpayment and refund
        if (refund > 0) {
            (bool success, ) = payable(msg.sender).call{value: refund}(""); // sends refuns back to user
            require(success, "Withdrawal failed"); // protect users from losing money
        }
    }        

        function _baseURI() internal view override returns (string memory) {
            return _baseTokenURI;
        }

        function tokenURI(uint256 tokenId) public view override
        returns (string memory) {
            require (tokenId < _tokenIdCounter, "Token does not exist"); // check if token ID has been minted
            return string (abi.encodePacked(_baseURI(), tokenId.toString(), ".json"));
        }

        function totalSupply() public view returns(uint256) { // returns how many NFT has been minted so far
            return _tokenIdCounter;
        }

        function remainingSupply() public view returns(uint256) { // returns how many NFT can still be minted
            return MAX_SUPPLY - _tokenIdCounter; // calculate remaiing supply
        }   
    }

    