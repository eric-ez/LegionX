# LegionX

## Overview

**LegionX** is a **crypto collectible battler** built on the Stacks blockchain, where each NFT represents a unique warrior with combat attributes, ranks, and rarity tiers. Players can **mint**, **battle**, and **upgrade** their characters in a decentralized arena, with on-chain battle logs ensuring fairness and transparency.

## Key Features

* **Dynamic NFT Warriors:** Each minted NFT carries unique stats—offense, resilience, vitality, rank, and tier—that define its power level.
* **Tier-Based Attributes:** Tiers (common, rare, legendary) influence initial stats and progression potential.
* **On-Chain Combat:** Players engage their NFTs in direct battles against others, with combat outcomes determined by on-chain logic.
* **Upgradeable Characters:** NFT owners can level up their warriors to improve battle performance.
* **Immutable Battle Records:** Every combat is permanently logged, recording participants, victor, and block height for historical verification.

## Core Data Structures

* **`nft_data`** – Stores each character’s combat stats and tier.
* **`nft_ownership`** – Tracks ownership of NFTs by principal.
* **`combat_log`** – Maintains a chronological record of all battles.
* **`creation_cost`**, **`token_id_counter`**, **`nft_supply`** – Control NFT minting cost, next ID, and supply metrics.

## Major Functions

### Minting

* **`mint_nft`** – Mints a new NFT character for 0.1 STX.

  * Stats and rarity tiers (common, rare, legendary) define the initial strength.
  * Automatically assigns ownership and updates the total NFT supply.

### Combat System

* **`initiate_combat`** – Conducts a battle between two NFTs.

  * Calculates offense vs. resilience to determine the victor.
  * Prevents self-battles and logs every encounter in `combat_log`.

### Character Progression

* **`upgrade_nft`** – Allows NFT owners to boost character stats and rank.

  * Offense and resilience increase by +5 each, vitality by +10, and rank by +1.
  * Only the NFT holder can initiate upgrades.

### Read-Only Queries

* **`get-nft-stats`** – Returns a character’s stats, including title, tier, and attributes.
* **`get-nft-holder`** – Retrieves the current owner of a specific NFT.

## Error Handling

* `ERR-UNAUTHORIZED` – Triggered when a non-owner attempts an upgrade.
* `ERR-INVALID-NFT` – For invalid or non-existent NFT references.
* `ERR-LOW-BALANCE` – Used when minting fee transfer fails.
* `ERR-COMBAT-PROHIBITED` – Prevents combat between characters owned by the same address.

## Summary

**LegionX** merges NFT collectibles with on-chain strategy gameplay. Every character’s growth, victory, and battle legacy is transparently recorded on the blockchain, ensuring **verifiable ownership, fair competition, and lasting digital valor.**
