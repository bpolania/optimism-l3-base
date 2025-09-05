#!/bin/bash
set -e

# Patch op-geth for L3 on Base Sepolia compatibility

OP_GETH_DIR="/Users/bpolania/Documents/GitHub/op-geth"
PATCH_DIR="$(pwd)/op-geth-patches"

echo "========================================="
echo "Patching op-geth for L3 on Base Sepolia"
echo "========================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Create patch directory
mkdir -p "$PATCH_DIR"

# Function to backup file before patching
backup_file() {
    local file=$1
    if [ ! -f "$file.backup" ]; then
        cp "$file" "$file.backup"
        echo -e "${GREEN}Backed up: $file${NC}"
    fi
}

# Patch 1: Add L3 network flag to cmd/utils/flags.go
patch_network_flags() {
    echo "Patching network flags..."
    local file="$OP_GETH_DIR/cmd/utils/flags.go"
    backup_file "$file"
    
    # Check if already patched
    if grep -q "base-sepolia-l3" "$file"; then
        echo -e "${YELLOW}Network flags already patched${NC}"
        return
    fi
    
    # Add L3 network flag after OPSepoliaFlag
    sed -i.tmp '/OPSepoliaFlag = &cli.BoolFlag{/a\
\	OPL3TestnetFlag = &cli.BoolFlag{\
\		Name:  "base-sepolia-l3",\
\		Usage: "OP L3 on Base Sepolia testnet",\
\	}' "$file"
    
    echo -e "${GREEN}Network flags patched${NC}"
}

# Patch 2: Add L3 chain configuration to params/config.go
patch_chain_config() {
    echo "Patching chain configuration..."
    local file="$OP_GETH_DIR/params/config.go"
    backup_file "$file"
    
    # Check if already patched
    if grep -q "L3BaseSepoliaChainConfig" "$file"; then
        echo -e "${YELLOW}Chain config already patched${NC}"
        return
    fi
    
    # Create the L3 config to append
    cat > "$PATCH_DIR/l3_chain_config.go" << 'EOF'

// L3BaseSepoliaChainConfig is the chain configuration for L3 on Base Sepolia
var L3BaseSepoliaChainConfig = &ChainConfig{
	ChainID:                       big.NewInt(90210),
	HomesteadBlock:                big.NewInt(0),
	DAOForkBlock:                  nil,
	DAOForkSupport:                false,
	EIP150Block:                   big.NewInt(0),
	EIP155Block:                   big.NewInt(0),
	EIP158Block:                   big.NewInt(0),
	ByzantiumBlock:                big.NewInt(0),
	ConstantinopleBlock:           big.NewInt(0),
	PetersburgBlock:               big.NewInt(0),
	IstanbulBlock:                 big.NewInt(0),
	MuirGlacierBlock:              big.NewInt(0),
	BerlinBlock:                   big.NewInt(0),
	LondonBlock:                   big.NewInt(0),
	ArrowGlacierBlock:             big.NewInt(0),
	GrayGlacierBlock:              big.NewInt(0),
	MergeNetsplitBlock:            big.NewInt(0),
	TerminalTotalDifficulty:       big.NewInt(0),
	TerminalTotalDifficultyPassed: true,
	ShanghaiTime:                  newUint64(0),
	CancunTime:                    newUint64(0),
	BedrockBlock:                  big.NewInt(0),
	RegolithTime:                  newUint64(0),
	CanyonTime:                    newUint64(0),
	DeltaTime:                     newUint64(0),
	EcotoneTime:                   newUint64(0),
	FjordTime:                     newUint64(0),
	GraniteTime:                   newUint64(0),
	HoloceneTime:                  newUint64(0),
	Optimism: &OptimismConfig{
		EIP1559Elasticity:        10,
		EIP1559Denominator:       50,
		EIP1559DenominatorCanyon: newUint64(250),
	},
}

// L3BaseSepoliaGenesisHash is the genesis hash for L3 on Base Sepolia
var L3BaseSepoliaGenesisHash = common.HexToHash("0x0000000000000000000000000000000000000000000000000000000000000000")
EOF
    
    # Append to the config file
    cat "$PATCH_DIR/l3_chain_config.go" >> "$file"
    
    echo -e "${GREEN}Chain config patched${NC}"
}

# Patch 3: Update network initialization in cmd/geth/main.go
patch_network_init() {
    echo "Patching network initialization..."
    local file="$OP_GETH_DIR/cmd/geth/main.go"
    backup_file "$file"
    
    # Check if already patched
    if grep -q "OPL3TestnetFlag" "$file"; then
        echo -e "${YELLOW}Network init already patched${NC}"
        return
    fi
    
    # Add L3 flag to app flags if not present
    sed -i.tmp '/utils.OPSepoliaFlag,/a\
\		utils.OPL3TestnetFlag,' "$file"
    
    echo -e "${GREEN}Network init patched${NC}"
}

# Patch 4: Add network detection in cmd/geth/config.go
patch_config_loading() {
    echo "Patching config loading..."
    local file="$OP_GETH_DIR/cmd/geth/config.go"
    backup_file "$file"
    
    # Check if already patched
    if grep -q "OPL3TestnetFlag" "$file"; then
        echo -e "${YELLOW}Config loading already patched${NC}"
        return
    fi
    
    # Find the makeConfigNode function and add L3 handling
    # This is complex, so we'll create a patch file
    cat > "$PATCH_DIR/config_patch.txt" << 'EOF'
// Add this in the network flag handling section
if ctx.IsSet(utils.OPL3TestnetFlag.Name) {
    log.Info("Starting op-geth in L3 on Base Sepolia mode")
    cfg.Eth.NetworkId = 90210
    // Additional L3-specific configuration
}
EOF
    
    echo -e "${YELLOW}Manual patch needed for config.go - see $PATCH_DIR/config_patch.txt${NC}"
}

# Patch 5: Update superchain config loading
patch_superchain_loading() {
    echo "Checking superchain configuration..."
    
    # The superchain configs we created earlier should be sufficient
    if [ -d "$OP_GETH_DIR/superchain/configs/base-sepolia-l3" ]; then
        echo -e "${GREEN}Superchain L3 config already exists${NC}"
    else
        echo -e "${RED}Superchain L3 config missing - run main deployment script${NC}"
    fi
}

# Apply genesis template for L3
create_genesis_template() {
    echo "Creating L3 genesis template..."
    
    cat > "$PATCH_DIR/l3-genesis-template.json" << 'EOF'
{
  "config": {
    "chainId": 90210,
    "homesteadBlock": 0,
    "eip150Block": 0,
    "eip155Block": 0,
    "eip158Block": 0,
    "byzantiumBlock": 0,
    "constantinopleBlock": 0,
    "petersburgBlock": 0,
    "istanbulBlock": 0,
    "muirGlacierBlock": 0,
    "berlinBlock": 0,
    "londonBlock": 0,
    "arrowGlacierBlock": 0,
    "grayGlacierBlock": 0,
    "mergeNetsplitBlock": 0,
    "terminalTotalDifficulty": 0,
    "terminalTotalDifficultyPassed": true,
    "shanghaiTime": 0,
    "cancunTime": 0,
    "bedrockBlock": 0,
    "regolithTime": 0,
    "canyonTime": 0,
    "deltaTime": 0,
    "ecotoneTime": 0,
    "fjordTime": 0,
    "graniteTime": 0,
    "holoceneTime": 0,
    "optimism": {
      "eip1559Elasticity": 10,
      "eip1559Denominator": 50,
      "eip1559DenominatorCanyon": 250,
      "l1ChainID": 84532,
      "l1BlockTime": 2
    }
  },
  "alloc": {},
  "difficulty": "0x1",
  "gasLimit": "0x1c9c380",
  "baseFeePerGas": "0x3b9aca00"
}
EOF
    
    echo -e "${GREEN}Genesis template created at $PATCH_DIR/l3-genesis-template.json${NC}"
}

# Main patching flow
main() {
    echo "Starting op-geth patching process..."
    echo ""
    
    # Check if op-geth directory exists
    if [ ! -d "$OP_GETH_DIR" ]; then
        echo -e "${RED}op-geth directory not found at $OP_GETH_DIR${NC}"
        exit 1
    fi
    
    # Apply patches
    patch_network_flags
    patch_chain_config
    patch_network_init
    patch_config_loading
    patch_superchain_loading
    create_genesis_template
    
    echo ""
    echo -e "${GREEN}Patching complete!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Review the patches applied"
    echo "2. Manually apply config.go patch from $PATCH_DIR/config_patch.txt"
    echo "3. Build op-geth: cd $OP_GETH_DIR && make geth"
    echo "4. Use the genesis template at $PATCH_DIR/l3-genesis-template.json"
    echo ""
    echo "To revert patches, restore from backup files (.backup extension)"
}

# Run main function
main "$@"