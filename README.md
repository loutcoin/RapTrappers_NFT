# RapTrappers NFT Project

## Overview

RapTrappers is a rap parody-themed multi-contract system built around a humorous 12-card NFT collection. It features an ERC-20 utility token and a bridge contract for purchases and staking functionality.

## Project Context

This project was originally developed as part of the Metana Solidity Bootcamp. The objective was to design an NFT system according to their specifications, including the functionality mentioned above. It now serves as a clean self-contained example of earlier development work in my portfolio.

## Project Structure

The project consists of three main smart contracts:

- **RapTrapToken (RTTK)**: An ERC-20 token used as the in-ecosystem currency for purchasing NFTs and receiving staking rewards.
- **RapTrappers (RPTP)**: An ERC-721 contract representing the 12-card NFT collection featuring parody rapper "Yung Gas Station."
- **RapTrapBridge (RPTB)**: A custom contract that manages interactions between RTTK and RPTP.

## Features

### NFT Traits and Styles

Each NFT card features the rapper "Yung Gas Station" with the following variations:

- **Income Variations**:
  1. **Low-Income**: No chains, wristwatches, or "Dior" print.
  2. **High-Income**: Two wristwatches, a chain, and "Dior" jacket print.

- **Style Variations**:
  1. **Classic**: Realistic grayscale clothing palette.
  2. **Federal Agent**: Featuring a brown mustache with various brown-tinted clothing items.

- **Background Variations**:
  1. **Elemental**: Features a colorful background of dark hues.
  2. **Whimsical**: Features a bright background of contrasting color. 
  3. **Gloom**: Features a dark background of gray and black shades.

### Parody Terminology

This project uses humorous stat labels such as:

- **Cost**: `[COST: |<X>BARS|]`.
- **Damage**: "AURA DMG".
- **Damage Reduction**: "BP-VEST" (&&) "Social Media Scandal Shield".

### Staking Mechanism

The RapTrapBridge contract enables:

- **NFT Purchase**: Users send RTTK to the bridge which tracks balances and enables NFT purchases.
- **NFT Staking**: Users stake NFTs into the bridge and earn 10 RTTK every 24 hours.
- **NFT Withdrawal**: Users can unstake and retrieve their NFTs at any time.

## Deployment

The system is fully deployed and verified on the Sepolia testnet.

**RapTrapToken (Sepolia)**: "0x7e8922C6fb822233d95C006E5B2a19891596B6Ac"
**RapTrappers (Sepolia)**: "0xcE86E506431CF1AFC8B7484a2A56EfefDc3FC444" 
**RapTrapBridge (Sepolia)**: "0xA0b706B04cC8CBBe4852b7461db2cCf29F7E654C"


