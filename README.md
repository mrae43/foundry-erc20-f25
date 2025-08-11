# OurToken – Educational ERC-20 Token (Foundry)

A minimal ERC-20 token implementation built for **educational purposes** using [OpenZeppelin](https://github.com/OpenZeppelin/openzeppelin-contracts) and [Foundry](https://book.getfoundry.sh/).  
This project demonstrates:
- Writing a simple ERC-20 token in Solidity
- Setting up deployment scripts
- Writing unit tests for token functionality
- Running tests locally using Anvil

---

## 📜 Overview

`OurToken` is a standard ERC-20 token with:
- A fixed **initial supply** minted to the deployer
- **No public minting** after deployment
- Standard ERC-20 `transfer`, `approve`, `transferFrom` flows
- Additional `increaseAllowance` and `decreaseAllowance` convenience functions

---

## 📂 Project Structure
├── src
│ └── OurToken.sol # ERC-20 token contract
├── script
│ └── DeployOurToken.s.sol # Deployment script
├── test
│ └── OurToken.t.sol # Unit tests for ERC-20 functionality
└── foundry.toml # Foundry config


## ✅ Features Covered in Tests
- Initial Supply check

- Transfer functionality & balance updates

- Transfer reverts on insufficient balance

- Allowance flow: approve → transferFrom

- Allowance modifications: increase / decrease

- Event emission: Transfer, Approval

- Unauthorized minting prevention


## 🛠 Tech Stack
Language: Solidity 0.8.19

Framework: Foundry

Library: OpenZeppelin ERC-20


## 📄 License
This project is licensed under the MIT License.

## 🙏 Acknowledgements
OpenZeppelin for the ERC-20 implementation

Foundry for a great smart contract development toolkit

# foundry-erc20-f25
