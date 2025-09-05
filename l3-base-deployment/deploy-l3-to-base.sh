#!/bin/bash
set -e

# L3 Deployment Script for Base Sepolia
# This script deploys an L3 rollup on top of Base Sepolia

echo "========================================="
echo "L3 on Base Sepolia Deployment Script"
echo "========================================="
echo ""

# Configuration
export L1_CHAIN_ID=84532
export L1_RPC_URL="https://sepolia.base.org"
export L2_CHAIN_ID=90210  # Our L3 chain ID
export DEPLOYMENT_DIR=$(pwd)
export OPTIMISM_DIR="/Users/bpolania/Documents/GitHub/optimism"
export OP_GETH_DIR="/Users/bpolania/Documents/GitHub/op-geth"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check prerequisites
check_prerequisites() {
    echo "Checking prerequisites..."
    
    # Check for required tools
    command -v git >/dev/null 2>&1 || { echo -e "${RED}git is not installed${NC}"; exit 1; }
    command -v go >/dev/null 2>&1 || { echo -e "${RED}go is not installed${NC}"; exit 1; }
    command -v node >/dev/null 2>&1 || { echo -e "${RED}node is not installed${NC}"; exit 1; }
    command -v pnpm >/dev/null 2>&1 || { echo -e "${RED}pnpm is not installed${NC}"; exit 1; }
    command -v forge >/dev/null 2>&1 || { echo -e "${RED}foundry is not installed${NC}"; exit 1; }
    command -v cast >/dev/null 2>&1 || { echo -e "${RED}foundry cast is not installed${NC}"; exit 1; }
    command -v make >/dev/null 2>&1 || { echo -e "${RED}make is not installed${NC}"; exit 1; }
    command -v jq >/dev/null 2>&1 || { echo -e "${RED}jq is not installed${NC}"; exit 1; }
    
    echo -e "${GREEN}All prerequisites installed${NC}"
}

# Function to build optimism monorepo
build_optimism() {
    echo ""
    echo "Building Optimism monorepo..."
    cd "$OPTIMISM_DIR"
    
    # Install dependencies
    echo "Installing dependencies..."
    pnpm install
    
    # Build all packages
    echo "Building packages..."
    make op-node op-batcher op-proposer
    pnpm build
    
    echo -e "${GREEN}Optimism build complete${NC}"
}

# Function to patch op-geth for L3
patch_op_geth() {
    echo ""
    echo "Patching op-geth for L3 on Base Sepolia..."
    cd "$DEPLOYMENT_DIR"
    
    if [ -f "./patch-op-geth.sh" ]; then
        ./patch-op-geth.sh
        echo -e "${GREEN}op-geth patches applied${NC}"
    else
        echo -e "${YELLOW}Patch script not found, skipping patching${NC}"
    fi
}

# Function to build op-geth
build_op_geth() {
    echo ""
    echo "Building op-geth..."
    cd "$OP_GETH_DIR"
    
    make geth
    
    echo -e "${GREEN}op-geth build complete${NC}"
}

# Function to update config with wallet addresses
update_config_with_wallets() {
    echo ""
    echo "Updating configuration with wallet addresses..."
    cd "$DEPLOYMENT_DIR"
    
    if [ ! -d "wallets" ]; then
        echo -e "${YELLOW}Wallets not generated. Running wallet generation...${NC}"
        ./generate-wallets.sh
    fi
    
    # Read addresses
    ADMIN_ADDR=$(cat wallets/admin.address)
    BATCHER_ADDR=$(cat wallets/batcher.address)
    PROPOSER_ADDR=$(cat wallets/proposer.address)
    SEQUENCER_ADDR=$(cat wallets/sequencer.address)
    CHALLENGER_ADDR=$(cat wallets/challenger.address)
    
    # Update config file
    cp l3-deploy-config.json l3-deploy-config-updated.json
    
    # Use jq to update the config
    jq --arg seq "$SEQUENCER_ADDR" \
       --arg batch "$BATCHER_ADDR" \
       --arg prop "$PROPOSER_ADDR" \
       --arg chal "$CHALLENGER_ADDR" \
       --arg admin "$ADMIN_ADDR" \
       '.p2pSequencerAddress = $seq |
        .batchSenderAddress = $batch |
        .l2OutputOracleProposer = $prop |
        .l2OutputOracleChallenger = $chal |
        .finalSystemOwner = $admin |
        .superchainConfigGuardian = $admin |
        .proxyAdminOwner = $admin' \
       l3-deploy-config.json > l3-deploy-config-ready.json
    
    echo -e "${GREEN}Configuration updated with wallet addresses${NC}"
}

# Function to deploy L1 contracts
deploy_l1_contracts() {
    echo ""
    echo "Deploying L1 contracts to Base Sepolia..."
    cd "$OPTIMISM_DIR"
    
    # Create deployment directory
    mkdir -p deployments/l3-base
    
    # Copy our config
    cp "$DEPLOYMENT_DIR/l3-deploy-config-ready.json" deployments/l3-base/deploy-config.json
    
    # Deploy using op-deployer or forge scripts
    cd packages/contracts-bedrock
    
    # Set environment variables for Base Sepolia
    export ETH_RPC_URL=$L1_RPC_URL
    export CHAIN_ID=$L1_CHAIN_ID
    export DEPLOYMENT_CONFIG="$OPTIMISM_DIR/deployments/l3-base/deploy-config.json"
    
    # Load private keys from wallets
    export PRIVATE_KEY=$(grep "Private key:" "$DEPLOYMENT_DIR/wallets/admin.txt" | awk '{print $3}')
    
    echo "Deploying contracts..."
    # Deploy contracts using forge scripts
    forge script scripts/deploy/Deploy.s.sol:Deploy \
        --rpc-url $L1_RPC_URL \
        --private-key $PRIVATE_KEY \
        --broadcast \
        --verify \
        --etherscan-api-key ${BASESCAN_API_KEY:-dummy} \
        --slow
    
    echo -e "${GREEN}L1 contracts deployed${NC}"
}

# Function to initialize L2 genesis
initialize_l2_genesis() {
    echo ""
    echo "Initializing L2 genesis..."
    cd "$OPTIMISM_DIR"
    
    # Generate genesis files
    go run op-node/cmd/main.go genesis l2 \
        --deploy-config deployments/l3-base/deploy-config.json \
        --l1-deployments deployments/l3-base/deployments.json \
        --outfile.l2 deployments/l3-base/genesis.json \
        --outfile.rollup deployments/l3-base/rollup.json \
        --l1-rpc $L1_RPC_URL
    
    echo -e "${GREEN}L2 genesis initialized${NC}"
}

# Function to start L2 components
start_l2_components() {
    echo ""
    echo "Starting L2 components..."
    
    # Create directories for data
    mkdir -p "$DEPLOYMENT_DIR/data"
    mkdir -p "$DEPLOYMENT_DIR/logs"
    
    # Generate JWT secret
    openssl rand -hex 32 > "$DEPLOYMENT_DIR/data/jwt-secret.txt"
    
    # Start op-geth
    echo "Starting op-geth..."
    cd "$OP_GETH_DIR"
    ./build/bin/geth init \
        --datadir="$DEPLOYMENT_DIR/data/geth" \
        "$OPTIMISM_DIR/deployments/l3-base/genesis.json"
    
    nohup ./build/bin/geth \
        --datadir="$DEPLOYMENT_DIR/data/geth" \
        --http \
        --http.port=9545 \
        --http.addr=0.0.0.0 \
        --http.vhosts="*" \
        --http.corsdomain="*" \
        --http.api=web3,debug,eth,txpool,net,engine \
        --ws \
        --ws.port=9546 \
        --ws.addr=0.0.0.0 \
        --ws.origins="*" \
        --ws.api=debug,eth,txpool,net,engine \
        --syncmode=full \
        --gcmode=archive \
        --nodiscover \
        --maxpeers=0 \
        --networkid=$L2_CHAIN_ID \
        --authrpc.vhosts="*" \
        --authrpc.addr=0.0.0.0 \
        --authrpc.port=9551 \
        --authrpc.jwtsecret="$DEPLOYMENT_DIR/data/jwt-secret.txt" \
        --rollup.disabletxpoolgossip=true \
        > "$DEPLOYMENT_DIR/logs/geth.log" 2>&1 &
    
    echo "op-geth started, PID: $!"
    sleep 5
    
    # Start op-node
    echo "Starting op-node..."
    cd "$OPTIMISM_DIR"
    
    SEQUENCER_KEY=$(grep "Private key:" "$DEPLOYMENT_DIR/wallets/sequencer.txt" | awk '{print $3}')
    
    nohup ./op-node/bin/op-node \
        --l2=http://localhost:9551 \
        --l2.jwt-secret="$DEPLOYMENT_DIR/data/jwt-secret.txt" \
        --sequencer.enabled \
        --sequencer.l1-confs=3 \
        --verifier.l1-confs=3 \
        --rollup.config="$OPTIMISM_DIR/deployments/l3-base/rollup.json" \
        --rpc.addr=0.0.0.0 \
        --rpc.port=8547 \
        --p2p.disable \
        --p2p.sequencer.key=$SEQUENCER_KEY \
        --l1=$L1_RPC_URL \
        --l1.rpckind=basic \
        > "$DEPLOYMENT_DIR/logs/op-node.log" 2>&1 &
    
    echo "op-node started, PID: $!"
    sleep 5
    
    # Start op-batcher
    echo "Starting op-batcher..."
    BATCHER_KEY=$(grep "Private key:" "$DEPLOYMENT_DIR/wallets/batcher.txt" | awk '{print $3}')
    
    nohup ./op-batcher/bin/op-batcher \
        --l2-eth-rpc=http://localhost:9545 \
        --rollup-rpc=http://localhost:8547 \
        --poll-interval=1s \
        --sub-safety-margin=6 \
        --num-confirmations=1 \
        --safe-abort-nonce-too-low-count=3 \
        --resubmission-timeout=30s \
        --rpc.addr=0.0.0.0 \
        --rpc.port=8548 \
        --rpc.enable-admin \
        --max-channel-duration=1 \
        --l1-eth-rpc=$L1_RPC_URL \
        --private-key=$BATCHER_KEY \
        > "$DEPLOYMENT_DIR/logs/op-batcher.log" 2>&1 &
    
    echo "op-batcher started, PID: $!"
    sleep 5
    
    # Start op-proposer
    echo "Starting op-proposer..."
    PROPOSER_KEY=$(grep "Private key:" "$DEPLOYMENT_DIR/wallets/proposer.txt" | awk '{print $3}')
    L2OO_ADDR=$(jq -r '.L2OutputOracleProxy' "$OPTIMISM_DIR/deployments/l3-base/deployments.json")
    
    nohup ./op-proposer/bin/op-proposer \
        --poll-interval=12s \
        --rpc.port=8560 \
        --rollup-rpc=http://localhost:8547 \
        --l2oo-address=$L2OO_ADDR \
        --private-key=$PROPOSER_KEY \
        --l1-eth-rpc=$L1_RPC_URL \
        > "$DEPLOYMENT_DIR/logs/op-proposer.log" 2>&1 &
    
    echo "op-proposer started, PID: $!"
    
    echo -e "${GREEN}All L2 components started${NC}"
}

# Function to check deployment status
check_deployment_status() {
    echo ""
    echo "Checking deployment status..."
    
    # Check if services are running
    echo "Checking service status:"
    
    if pgrep -f "geth.*9545" > /dev/null; then
        echo -e "${GREEN}✓ op-geth is running${NC}"
    else
        echo -e "${RED}✗ op-geth is not running${NC}"
    fi
    
    if pgrep -f "op-node" > /dev/null; then
        echo -e "${GREEN}✓ op-node is running${NC}"
    else
        echo -e "${RED}✗ op-node is not running${NC}"
    fi
    
    if pgrep -f "op-batcher" > /dev/null; then
        echo -e "${GREEN}✓ op-batcher is running${NC}"
    else
        echo -e "${RED}✗ op-batcher is not running${NC}"
    fi
    
    if pgrep -f "op-proposer" > /dev/null; then
        echo -e "${GREEN}✓ op-proposer is running${NC}"
    else
        echo -e "${RED}✗ op-proposer is not running${NC}"
    fi
    
    # Check RPC endpoints
    echo ""
    echo "Testing RPC endpoints:"
    
    # Test L2 RPC
    if curl -s -X POST http://localhost:9545 \
        -H "Content-Type: application/json" \
        -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' | grep -q "result"; then
        echo -e "${GREEN}✓ L2 RPC is responding${NC}"
    else
        echo -e "${RED}✗ L2 RPC is not responding${NC}"
    fi
    
    # Get latest block
    echo ""
    echo "Latest L2 block:"
    curl -s -X POST http://localhost:9545 \
        -H "Content-Type: application/json" \
        -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' | jq -r '.result'
}

# Main deployment flow
main() {
    echo "Starting L3 deployment on Base Sepolia..."
    echo ""
    
    # Parse arguments
    case "${1:-}" in
        prerequisites)
            check_prerequisites
            ;;
        wallets)
            cd "$DEPLOYMENT_DIR"
            ./generate-wallets.sh
            ;;
        patch)
            patch_op_geth
            ;;
        build)
            check_prerequisites
            patch_op_geth
            build_optimism
            build_op_geth
            ;;
        deploy)
            update_config_with_wallets
            deploy_l1_contracts
            initialize_l2_genesis
            ;;
        start)
            start_l2_components
            ;;
        status)
            check_deployment_status
            ;;
        full)
            check_prerequisites
            patch_op_geth
            build_optimism
            build_op_geth
            update_config_with_wallets
            deploy_l1_contracts
            initialize_l2_genesis
            start_l2_components
            check_deployment_status
            ;;
        stop)
            echo "Stopping all L2 components..."
            pkill -f "geth.*9545" || true
            pkill -f "op-node" || true
            pkill -f "op-batcher" || true
            pkill -f "op-proposer" || true
            echo "All components stopped"
            ;;
        *)
            echo "Usage: $0 {prerequisites|wallets|patch|build|deploy|start|status|full|stop}"
            echo ""
            echo "Commands:"
            echo "  prerequisites - Check if all required tools are installed"
            echo "  wallets      - Generate deployment wallets"
            echo "  patch        - Apply L3 compatibility patches to op-geth"
            echo "  build        - Build Optimism and op-geth (includes patching)"
            echo "  deploy       - Deploy L1 contracts and initialize genesis"
            echo "  start        - Start all L2 components"
            echo "  status       - Check deployment status"
            echo "  full         - Run complete deployment (all steps)"
            echo "  stop         - Stop all running components"
            exit 1
            ;;
    esac
}

# Run main function
main "$@"