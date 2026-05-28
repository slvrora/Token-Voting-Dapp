# Token Voting dApp

A decentralized token-weighted governance voting dApp built using Solidity, ERC-20 tokens, ethers.js, and MetaMask on the Sepolia testnet.

## Features

- ERC-20 token weighted voting
- One vote per wallet address
- Candidate management by contract owner
- MetaMask wallet integration
- Live vote updates on frontend
- Sepolia testnet deployment
- Verified smart contract on Etherscan

---

## Tech Stack

- Solidity
- OpenZeppelin IERC20
- ethers.js
- HTML / CSS / JavaScript
- MetaMask
- Remix IDE

---

## Smart Contracts

### ERC-20 Token Contract
Used as the governance token for voting.

### TokenVoting Contract
Allows users to:
- approve tokens
- cast weighted votes
- view candidates
- view live vote counts
- determine winner after voting closes

