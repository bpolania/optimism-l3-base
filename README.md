# Optimism L3 on Base Sepolia

<div align="center">
  <br />
  <h2>🚀 L3 Rollup Stack for Base Sepolia</h2>
  <p>Deploy Layer 3 rollups that settle to Base instead of Ethereum</p>
  <br />
</div>

> **Fork Notice**: This is a fork of [ethereum-optimism/optimism](https://github.com/ethereum-optimism/optimism) modified to support L3 deployments on Base Sepolia. The L3 modifications are maintained in the `l3-base-sepolia` branch.

## What is this?

This repository contains a modified version of the Optimism monorepo that enables deploying **Layer 3 (L3) rollups** that settle to Base Sepolia (L2) instead of Ethereum (L1). This demonstrates the modular nature of the OP Stack and enables building scalable chain hierarchies.

### Key Modifications

- **L1 Target**: Base Sepolia (Chain ID: 84532) instead of Ethereum
- **L3 Chain ID**: 90210 (configurable)
- **Settlement**: L3 → Base Sepolia → Ethereum Sepolia
- **Full OP Stack**: Includes op-node, op-batcher, op-proposer with L3 support

## Quick Start

### Prerequisites

- Git, Go (v1.21+), Node.js (v20+), pnpm (v8+)
- Foundry, Make, jq
- Base Sepolia ETH for deployment

### Deploy Your L3

1. **Navigate to deployment directory**:
   ```bash
   cd l3-base-deployment/
   ```

2. **Generate wallets**:
   ```bash
   ./generate-wallets.sh
   ```

3. **Fund wallets** with Base Sepolia ETH (not regular Sepolia!)

4. **Run deployment**:
   ```bash
   ./deploy-l3-to-base.sh full
   ```

For detailed instructions, see [l3-base-deployment/README.md](./l3-base-deployment/README.md)

## Repository Structure

```
optimism-l3-base/
├── l3-base-deployment/         # L3-specific deployment files
│   ├── deploy-l3-to-base.sh   # Main deployment script
│   ├── l3-deploy-config.json  # L3 configuration
│   ├── generate-wallets.sh    # Wallet generation
│   ├── patch-op-geth.sh       # op-geth compatibility patches
│   └── README.md              # Detailed L3 documentation
├── op-node/                    # Consensus client (L3 compatible)
├── op-batcher/                 # Batch submitter (targets Base)
├── op-proposer/                # Output proposer (targets Base)
└── packages/                   # Smart contracts and packages
```

## L3 Architecture

```
Ethereum Sepolia (L1)
    ↓
Base Sepolia (L2) ← Your L3 settles here
    ↓
Your L3 Chain (Chain ID: 90210)
```

## Key Differences from Standard OP Stack

| Component | Standard L2 | This L3 |
|-----------|------------|---------|
| Settlement Layer | Ethereum | Base Sepolia |
| L1 Chain ID | 1 or 11155111 | 84532 |
| L1 RPC | Ethereum RPC | https://sepolia.base.org |
| Data Availability | Ethereum blobs | Base transactions |
| Gas Costs | ETH L1 fees | Base L2 fees |

## Configuration

The L3 configuration is in `l3-base-deployment/l3-deploy-config.json`:

- **L1 (Base Sepolia)**: Chain ID 84532
- **L3**: Chain ID 90210 (configurable)
- **Block Time**: 2 seconds
- **Sequencer Window**: 3600 blocks

## Companion Repository

This repository works with [op-geth-l3](https://github.com/bpolania/op-geth-l3), which contains the execution client modifications for L3 support.

## Documentation

- [L3 Deployment Guide](./l3-base-deployment/README.md)
- [Forking Strategy](./l3-base-deployment/FORKING_STRATEGY.md)
- [op-geth Patches](./l3-base-deployment/op-geth-l3-patches.md)
- [Original Optimism Docs](https://docs.optimism.io)
- [Base Documentation](https://docs.base.org)

## Maintaining This Fork

### Syncing with Upstream

```bash
git fetch upstream
git checkout l3-base-sepolia
git rebase upstream/develop
# Resolve conflicts preserving L3 modifications
```

### Branches

- `l3-base-sepolia`: Main L3 development branch
- `develop`: Upstream tracking (do not modify)

## Status

⚠️ **Experimental**: This is a proof of concept for L3 deployments. **NOT PRODUCTION READY**.

### Why Experimental?

**Fundamental L3 Limitations** (true even on Base mainnet):
- **Economic inefficiency**: Double settlement costs (L3→Base + Base→Ethereum)
- **14+ day withdrawals**: Must wait for both Base→ETH and L3→Base finality
- **Security dilution**: L3 inherits Base's security, not Ethereum's directly
- **No tooling support**: Wallets, explorers, bridges don't understand L3s
- **Bridge complexity**: Users must navigate ETH → Base → L3

**Our Implementation Risks** (specific to this fork):
- **Unaudited code**: Critical modifications to op-geth and op-node
- **Untested patches**: Manual patching process for L3 compatibility
- **Experimental configs**: Custom superchain configurations not battle-tested
- **No production validation**: Never deployed in production environment

**Base-Specific Considerations**:
- Base Sepolia is a testnet (less reliable than mainnet)
- Base mainnet would be more stable but still has L3 limitations
- Cascade risk exists even with Base's high reliability
- You depend on Coinbase's infrastructure

### Working Features
- ✅ L3 deployment scripts
- ✅ Base Sepolia as L1 target
- ✅ Contract deployment
- ✅ Node initialization
- ✅ Batch submission to Base

### Known Issues
- 🔴 **No security audit** - Critical for production
- 🟡 **Manual op-geth patching** - Error-prone process
- 🟡 **No native L3 bridge UI** - Users must manually bridge
- 🟡 **Limited tooling** - Explorers/wallets don't recognize L3
- 🟡 **Reorg handling** - Base reorgs cascade to L3
- 🟡 **Performance overhead** - Additional settlement layer latency

## When L3 on Base Might Make Sense

Despite limitations, L3 on Base could be useful for:

- **Gaming chains**: Need app-specific rules, can tolerate longer finality
- **Enterprise testing**: Private networks for experimentation
- **Ultra-low cost apps**: Where security can be traded for cost savings
- **Regulatory isolation**: Specific compliance requirements

**NOT recommended for**:
- DeFi protocols (security too weak)
- High-value transactions (long finality)
- Production systems (too experimental)

## Contributing

To contribute L3-specific improvements:

1. Fork this repository
2. Create a feature branch from `l3-base-sepolia`
3. Make your changes
4. Submit a PR to the `l3-base-sepolia` branch

For upstream OP Stack contributions, contribute to [ethereum-optimism/optimism](https://github.com/ethereum-optimism/optimism).

## Support

- **L3 Issues**: [Open an issue](https://github.com/bpolania/optimism-l3-base/issues) in this repo
- **OP Stack Issues**: [Optimism GitHub](https://github.com/ethereum-optimism/optimism/issues)
- **Discord**: [Optimism Discord](https://discord.gg/optimism)

## License

MIT License - See [LICENSE](./LICENSE) file

## Acknowledgments

- Original OP Stack by [Optimism Foundation](https://optimism.io)
- Base network by [Coinbase](https://base.org)
- L3 concept inspired by the modular blockchain thesis

---

**Note**: This is an experimental fork for L3 research and development. For production L2 deployments, use the [official Optimism repository](https://github.com/ethereum-optimism/optimism).