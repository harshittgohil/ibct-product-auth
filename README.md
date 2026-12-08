# ChainAuth: Blockchain-based Fake Product Identification

ChainAuth lets approved manufacturers register products on the Ethereum Sepolia test network, tracks ownership through the supply chain, and lets any customer verify a product by scanning its QR code.

## Features

- Only manufacturers approved by the admin can register products
- Each serial number can be registered once (only its keccak256 hash is stored on-chain)
- Ownership transfer with a full ownership history
- Manufacturer or admin can flag a product as fake or cloned
- Free verification: GENUINE, FLAGGED AS FAKE or NOT FOUND
- QR code generation and a downloadable authenticity certificate (PNG)

## Tech stack

Solidity ^0.8.20, Remix IDE, Ethereum Sepolia, MetaMask, HTML/CSS/JavaScript, ethers.js v6, qrcodejs

## Project structure

```
ChainAuth/
  contracts/ProductAuthenticator.sol   smart contract
  index.html                           web application (single file)
  docs/screenshots/                    report screenshots
  README.md
```

## How to run

1. Install MetaMask, switch to the Sepolia network and get free test ETH from a faucet.
2. Open [Remix](https://remix.ethereum.org), paste `contracts/ProductAuthenticator.sol`, compile it, choose **Browser Extension** as the environment and click **Deploy**.
3. Copy the deployed contract address.
4. Serve the web page: run `python -m http.server 8000` in this folder and open http://localhost:8000
5. Open **Settings**, paste the contract address, click **Save settings** and **Connect Wallet**.
6. In the Admin tab, approve your wallet as a manufacturer.
7. In the Manufacturer tab, register a product and get its QR code.
8. Verify the product from the search bar.

## Deployed contract (Sepolia)

`0x2E0Ed03EC0AbF0AB136C7914607776EeBD120943`

## Team

| Name | Roll No. | SAP ID |
|---|---|---|
| [Name 1] | [Roll] | [SAP ID] |
| [Name 2] | [Roll] | [SAP ID] |
| [Name 3] | [Roll] | [SAP ID] |
| [Name 4] | [Roll] | [SAP ID] |

## Security note

This is an academic project that runs on a test network. Never commit private keys or seed phrases to this repository.
