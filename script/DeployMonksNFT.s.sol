// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MonksNFT} from "../src/MonksNFT.sol";

contract DeployMonksNFT is Script { // Deployment script contract

function run() external returns(MonksNFT) { // foundry automatically calls this
    string memory baseURI = vm.envString("BASE_TOKEN_URI"); // foundry function to read from .env file
    vm.startBroadcast(); // tells foundry to start recording transactions from here
    MonksNFT nft = new MonksNFT(baseURI); // Deploys the NFT contract
    vm.stopBroadcast(); // stop recording send transactions from now on
    return nft; // returns deployed contract so you can see the address
}
}
