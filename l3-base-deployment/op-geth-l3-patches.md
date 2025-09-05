# op-geth L3 Compatibility Patches

This document contains the necessary patches to make op-geth work as an L3 on Base Sepolia.

## 1. Add L3 Network Flag Support

### File: `/Users/bpolania/Documents/GitHub/op-geth/cmd/utils/flags.go`

Add support for the L3 network flag. Find the section with network flags (around line 172) and add:

```go
var (
    // ... existing flags ...
    
    OPL3TestnetFlag = &cli.BoolFlag{
        Name:  "base-sepolia-l3",
        Usage: "OP L3 on Base Sepolia testnet",
    }
)
```

## 2. Update Network Detection Logic

### File: `/Users/bpolania/Documents/GitHub/op-geth/params/config.go`

Add L3 chain configuration. After the existing chain configs (around line 321), add:

```go
var (
    // L3 on Base Sepolia Configuration
    L3BaseSepoliaChainConfig = &ChainConfig{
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
        ShanghaiTime:                  u64(0),
        CancunTime:                    u64(0),
        BedrockBlock:                  big.NewInt(0),
        RegolithTime:                  u64(0),
        CanyonTime:                    u64(0),
        DeltaTime:                     u64(0),
        EcotoneTime:                   u64(0),
        FjordTime:                     u64(0),
        GraniteTime:                   u64(0),
        HoloceneTime:                  u64(0),
        Optimism: &OptimismConfig{
            EIP1559Elasticity:        10,
            EIP1559Denominator:       50,
            EIP1559DenominatorCanyon: u64(250),
        },
    }
)
```

## 3. Update Superchain Loading Logic

### File: `/Users/bpolania/Documents/GitHub/op-geth/cmd/geth/config.go`

Add logic to load the L3 configuration when the appropriate flag is set. In the `loadChainConfig` function or similar initialization code:

```go
if ctx.IsSet(utils.OPL3TestnetFlag.Name) {
    // Load L3 on Base Sepolia configuration
    genesis.Config = params.L3BaseSepoliaChainConfig
    // Set L1 chain info to Base Sepolia instead of Ethereum
    genesis.L1ChainID = big.NewInt(84532) // Base Sepolia chain ID
}
```

## 4. Update L1 Block Data Source

### File: `/Users/bpolania/Documents/GitHub/op-geth/core/types/rollup_cost.go`

The L1Block contract reading should work as-is since it reads from the predeploy address generically, but ensure the L1 attributes being posted are from Base Sepolia, not Ethereum.

## 5. Update Build Scripts

### File: `/Users/bpolania/Documents/GitHub/op-geth/Makefile`

Add a build target for L3:

```makefile
geth-l3: 
	go build -v -tags l3 ./cmd/geth
	@echo "Built op-geth with L3 support"
```

## Manual Patches Required

Since these files need careful modifications, here's how to apply them:

1. **Add network flag support**:
```bash
cd /Users/bpolania/Documents/GitHub/op-geth
# Edit cmd/utils/flags.go to add OPL3TestnetFlag
```

2. **Add chain configuration**:
```bash
# Edit params/config.go to add L3BaseSepoliaChainConfig
```

3. **Update initialization logic**:
```bash
# Edit cmd/geth/config.go or main.go to handle the new flag
```

## Testing the Patches

After applying patches, build op-geth:
```bash
cd /Users/bpolania/Documents/GitHub/op-geth
make geth
```

Then run with the L3 configuration:
```bash
./build/bin/geth \
  --base-sepolia-l3 \
  --datadir ./l3-data \
  --http \
  --http.port 9545 \
  --networkid 90210
```

## Alternative: Use Configuration Override

Instead of modifying code, you can also:

1. Use `--override.canyon`, `--override.delta`, etc. flags to set hardfork times
2. Use `--networkid 90210` to set the chain ID
3. Use custom genesis.json with proper L1 references
4. Set L1 RPC endpoints via environment variables

This approach requires no code changes but needs careful configuration management.