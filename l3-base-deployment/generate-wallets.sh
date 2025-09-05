#!/bin/bash

# Generate wallets for L3 deployment on Base Sepolia
# This script generates the necessary wallets for an L3 rollup deployment

echo "========================================="
echo "Generating L3 Deployment Wallets"
echo "========================================="
echo ""

# Create wallets directory
mkdir -p wallets

# Function to generate wallet
generate_wallet() {
    local name=$1
    local filename=$2
    
    echo "Generating $name wallet..."
    cast wallet new > "wallets/$filename.txt" 2>&1
    
    # Extract address and private key
    address=$(grep "Address:" "wallets/$filename.txt" | awk '{print $2}')
    private_key=$(grep "Private key:" "wallets/$filename.txt" | awk '{print $3}')
    
    echo "$name Address: $address"
    echo "$name Private Key saved to: wallets/$filename.txt"
    echo ""
    
    # Return address for use in script
    echo "$address" > "wallets/$filename.address"
}

# Generate all required wallets
echo "Generating Admin wallet..."
generate_wallet "Admin" "admin"

echo "Generating Batcher wallet..."
generate_wallet "Batcher" "batcher"

echo "Generating Proposer wallet..."
generate_wallet "Proposer" "proposer"

echo "Generating Sequencer wallet..."
generate_wallet "Sequencer" "sequencer"

echo "Generating Challenger wallet..."
generate_wallet "Challenger" "challenger"

# Create a summary file
echo "=========================================" > wallets/summary.txt
echo "L3 Deployment Wallet Summary" >> wallets/summary.txt
echo "=========================================" >> wallets/summary.txt
echo "" >> wallets/summary.txt

for wallet in admin batcher proposer sequencer challenger; do
    if [ -f "wallets/$wallet.address" ]; then
        address=$(cat "wallets/$wallet.address")
        echo "${wallet^} Address: $address" >> wallets/summary.txt
    fi
done

echo "" >> wallets/summary.txt
echo "IMPORTANT: Fund these addresses with Base Sepolia ETH before deployment!" >> wallets/summary.txt
echo "Use Base Sepolia faucet or bridge ETH from Ethereum Sepolia to Base Sepolia." >> wallets/summary.txt
echo "" >> wallets/summary.txt
echo "Recommended minimum funding:" >> wallets/summary.txt
echo "- Admin: 0.5 ETH" >> wallets/summary.txt
echo "- Batcher: 0.5 ETH" >> wallets/summary.txt
echo "- Proposer: 0.5 ETH" >> wallets/summary.txt
echo "- Sequencer: 0.5 ETH" >> wallets/summary.txt
echo "- Challenger: 0.1 ETH" >> wallets/summary.txt

echo ""
echo "Wallet generation complete!"
echo "Summary saved to: wallets/summary.txt"
echo ""
echo "Next steps:"
echo "1. Fund the wallets with Base Sepolia ETH"
echo "2. Update l3-deploy-config.json with the generated addresses"
echo "3. Run the deployment script"