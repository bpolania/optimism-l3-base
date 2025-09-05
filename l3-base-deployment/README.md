# L3 Rollup Deployment on Base Sepolia

This directory contains all the necessary scripts and configurations to deploy an L3 rollup on top of Base Sepolia testnet.

## Overview

This deployment creates a Layer 3 (L3) OP Stack chain that settles to Base Sepolia (which itself is an L2 on Ethereum Sepolia). The key differences from the standard L2 deployment are:

- **L1 Chain**: Base Sepolia (Chain ID: 84532) instead of Ethereum
- **L2 Chain**: Our custom L3 (Chain ID: 90210)
- **Settlement**: Transactions settle to Base Sepolia instead of Ethereum

## Prerequisites

Before starting, ensure you have the following installed:

- Git (v2+)
- Go (v1.21+)
- Node.js (v20+)
- pnpm (v8+)
- Foundry (v0.2.0+)
- Make (v3+)
- jq (v1.6+)

You can check prerequisites by running:
```bash
./deploy-l3-to-base.sh prerequisites
```

## Quick Start

### 1. Generate Wallets

First, generate the deployment wallets:

```bash
./generate-wallets.sh
```

This creates 5 wallets:
- Admin (system owner)
- Batcher (submits transaction batches)
- Proposer (submits L2 output proposals)
- Sequencer (sequences transactions)
- Challenger (can challenge outputs)

### 2. Fund Wallets

**IMPORTANT**: Fund each wallet with Base Sepolia ETH (not regular Sepolia ETH!):

Recommended amounts:
- Admin: 0.5 ETH
- Batcher: 0.5 ETH
- Proposer: 0.5 ETH
- Sequencer: 0.5 ETH
- Challenger: 0.1 ETH

You can get Base Sepolia ETH from:
1. Bridge from Ethereum Sepolia: https://bridge.base.org/
2. Base Sepolia Faucet (if available)

### 3. Apply Patches and Build Components

First, apply the necessary patches to op-geth for L3 compatibility:

```bash
./deploy-l3-to-base.sh patch
```

Then build the Optimism monorepo and op-geth:

```bash
./deploy-l3-to-base.sh build
```

This will:
- Apply L3 compatibility patches to op-geth
- Build op-node, op-batcher, op-proposer
- Build op-geth with L3 support
- Compile smart contracts

**Note**: The build command automatically includes patching, so you can skip the separate patch step if desired.

### 4. Deploy Contracts

Deploy the L1 contracts to Base Sepolia:

```bash
./deploy-l3-to-base.sh deploy
```

This will:
- Deploy all necessary contracts to Base Sepolia
- Initialize the L2 genesis state
- Generate rollup configuration

### 5. Start L3 Components

Start all L3 services:

```bash
./deploy-l3-to-base.sh start
```

This starts:
- op-geth (execution client) on port 9545
- op-node (consensus client) on port 8547
- op-batcher (batch submitter)
- op-proposer (output proposer)

### 6. Check Status

Verify everything is running:

```bash
./deploy-l3-to-base.sh status
```

## Full Deployment

To run all steps automatically:

```bash
./deploy-l3-to-base.sh full
```

## Configuration Details

### Chain Configuration

- **L1 (Base Sepolia)**
  - Chain ID: 84532
  - RPC: https://sepolia.base.org
  - Block Time: 2 seconds

- **L2 (Your L3)**
  - Chain ID: 90210
  - RPC: http://localhost:9545
  - Block Time: 2 seconds

### Key Addresses

The deployment uses custom addresses in the 0x42...90xx range to avoid conflicts:
- Batch Inbox: 0x42000000000000000000000000000000000090ff
- Base Fee Vault: 0x4200000000000000000000000000000000090f5
- L1 Fee Vault: 0x4200000000000000000000000000000000090f6
- Sequencer Fee Vault: 0x4200000000000000000000000000000000090f7

### Ports

- L2 RPC HTTP: 9545
- L2 RPC WebSocket: 9546
- L2 Engine API: 9551
- Op-node RPC: 8547
- Op-batcher RPC: 8548
- Op-proposer RPC: 8560

## Interacting with Your L3

### Connect MetaMask

1. Open MetaMask
2. Add Network:
   - Network Name: L3 on Base
   - RPC URL: http://localhost:9545
   - Chain ID: 90210
   - Currency Symbol: ETH

### Deploy Contracts

Use Foundry to deploy contracts:

```bash
forge create MyContract \
  --rpc-url http://localhost:9545 \
  --private-key YOUR_PRIVATE_KEY
```

### Send Transactions

```bash
cast send --rpc-url http://localhost:9545 \
  --private-key YOUR_PRIVATE_KEY \
  TO_ADDRESS \
  --value 0.1ether
```

## Important Notes on op-geth Modifications

The standard op-geth has hardcoded references to Ethereum as L1. For L3 deployment on Base Sepolia, we've created patches that:

1. **Add L3 network support** - New `--base-sepolia-l3` flag
2. **Update chain configurations** - L3 chain ID (90210) with Base Sepolia as L1
3. **Modify superchain configs** - Point to Base Sepolia instead of Ethereum
4. **Update L1 references** - Change from Ethereum chain IDs to Base Sepolia (84532)

The patches are automatically applied when you run the build script. If you encounter issues, you can manually review and apply patches using:
- `op-geth-l3-patches.md` - Documentation of required changes
- `patch-op-geth.sh` - Automated patching script
- Superchain configs in `/op-geth/superchain/configs/base-sepolia-l3/`

## Troubleshooting

### Check Logs

All logs are stored in the `logs/` directory:
- `geth.log` - L2 execution client logs
- `op-node.log` - L2 consensus client logs
- `op-batcher.log` - Batch submitter logs
- `op-proposer.log` - Output proposer logs

### Stop All Services

```bash
./deploy-l3-to-base.sh stop
```

### Common Issues

1. **"Insufficient funds" errors**
   - Ensure wallets are funded with Base Sepolia ETH, not Ethereum Sepolia ETH

2. **Connection refused on RPC**
   - Check if services are running: `./deploy-l3-to-base.sh status`
   - Review logs in the `logs/` directory

3. **Contract deployment fails**
   - Verify Base Sepolia RPC is accessible
   - Ensure admin wallet has sufficient funds
   - Check Base Sepolia network status

## Security Notes

- **Private Keys**: Keep all private keys in `wallets/` directory secure
- **Production**: This setup is for testing only. For production:
  - Use hardware wallets or secure key management
  - Enable P2P networking
  - Configure proper monitoring and alerting
  - Set up redundancy for critical components

## Advanced Configuration

### Modify Chain Parameters

Edit `l3-deploy-config.json` to customize:
- Block time
- Sequencer window size
- Fee parameters
- Finalization periods

### Enable Fault Proofs

To enable fault proofs, set in config:
```json
"useFaultProofs": true
```

### Custom Gas Token

To use a custom gas token, update:
```json
"useCustomGasToken": true,
"customGasTokenAddress": "YOUR_TOKEN_ADDRESS"
```

## Resources

- [Optimism Documentation](https://docs.optimism.io)
- [OP Stack Guide](https://docs.optimism.io/stack/getting-started)
- [Base Documentation](https://docs.base.org)
- [Discord Support](https://discord.gg/optimism)

## Next Steps

1. Test deposits and withdrawals between Base Sepolia and your L3
2. Deploy and test smart contracts on your L3
3. Configure monitoring and alerting
4. Set up a block explorer (optional)
5. Configure a bridge UI (optional)