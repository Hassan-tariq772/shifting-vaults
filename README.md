# Shifting Vaults

Maze-crawler action RPG with on-chain loot, built for the Web3 Gaming Lab (CGD-327 L) by Team Vault.

**Play:** https://hassan-tariq772.github.io/shifting-vaults/ (connect MetaMask on **Sepolia**).

## How it plays
- The maze changes every week from a public seed. Each season has 5 floors with a boss at the end.
- Open chests, beat the boss, then claim your **GLINT** reward on-chain.
- Claim a free starter weapon (NFT), equip it for more attack power.
- Burn GLINT to upgrade your ability (the main GLINT sink).

## Smart contracts (Sepolia)
| Contract | Standard | File |
|---|---|---|
| GLINT token (`Glint`, `GLINT`) | ERC-20 | `GlintToken.sol` · [0xa7592cc3b9f444bb4bab927892c06372d96544f0](https://sepolia.etherscan.io/address/0xa7592cc3b9f444bb4bab927892c06372d96544f0) |
| Shifting Vaults Gear (`SVGEAR`) | ERC-721, on-chain metadata | `ShiftingVaultsGear.sol` · [0xb1fb174e7505480150ea7ef2b0a61d6b550615a7](https://sepolia.etherscan.io/address/0xb1fb174e7505480150ea7ef2b0a61d6b550615a7) |

**Economy rules in the contract:** chest = 10 GLINT, floor clear = 50, boss kill = 100, daily cap = 300 GLINT per wallet, ability upgrade burns 50 GLINT (max level 5).

## Team Vault
- Rayyan Rashid — Captain (admin wallet)
- Basit Khan — Economist
- Hassan Tariq — Designer & Documenter
- Muazam Bin Hasham — Team Member
