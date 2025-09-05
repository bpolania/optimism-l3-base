#!/bin/bash
set -e

# Setup Git Forks for L3 Repositories
# This script helps set up the forked repositories for L3 development

echo "========================================="
echo "Git Fork Setup for L3 Repositories"
echo "========================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Get GitHub username
read -p "Enter your GitHub username: " GITHUB_USERNAME
echo ""

# Repository names
read -p "Name for Optimism fork (default: optimism-l3-base): " OPTIMISM_FORK_NAME
OPTIMISM_FORK_NAME=${OPTIMISM_FORK_NAME:-optimism-l3-base}

read -p "Name for op-geth fork (default: op-geth-l3): " OPGETH_FORK_NAME
OPGETH_FORK_NAME=${OPGETH_FORK_NAME:-op-geth-l3}

echo ""
echo -e "${BLUE}Using repository names:${NC}"
echo "  Optimism fork: $OPTIMISM_FORK_NAME"
echo "  op-geth fork: $OPGETH_FORK_NAME"
echo ""

# Function to setup optimism repository
setup_optimism_repo() {
    echo -e "${YELLOW}Setting up Optimism repository...${NC}"
    cd /Users/bpolania/Documents/GitHub/optimism
    
    # Check if upstream remote exists
    if ! git remote | grep -q upstream; then
        echo "Adding upstream remote..."
        git remote add upstream https://github.com/ethereum-optimism/optimism.git
    else
        echo "Upstream remote already exists"
    fi
    
    # Check if origin needs to be updated
    echo "Current remotes:"
    git remote -v
    echo ""
    
    read -p "Update origin to point to your fork? (y/n): " UPDATE_ORIGIN
    if [ "$UPDATE_ORIGIN" = "y" ]; then
        git remote remove origin 2>/dev/null || true
        git remote add origin "https://github.com/$GITHUB_USERNAME/$OPTIMISM_FORK_NAME.git"
        echo -e "${GREEN}Origin updated to: https://github.com/$GITHUB_USERNAME/$OPTIMISM_FORK_NAME.git${NC}"
    fi
    
    # Create L3 branch
    echo "Creating L3 branch..."
    if git branch | grep -q "l3-base-sepolia"; then
        echo "Branch l3-base-sepolia already exists"
        git checkout l3-base-sepolia
    else
        git checkout -b l3-base-sepolia
        echo -e "${GREEN}Created branch: l3-base-sepolia${NC}"
    fi
    
    # Check for uncommitted changes
    if [ -n "$(git status --porcelain l3-base-deployment/)" ]; then
        echo ""
        echo -e "${YELLOW}Found uncommitted L3 changes${NC}"
        read -p "Stage and commit L3 deployment files? (y/n): " COMMIT_FILES
        
        if [ "$COMMIT_FILES" = "y" ]; then
            git add l3-base-deployment/
            git commit -m "feat: Add L3 deployment configuration for Base Sepolia

- Add deployment scripts for L3 on Base Sepolia
- Add wallet generation scripts  
- Add configuration files targeting Base as L1
- Add op-geth patching scripts
- Add documentation for L3 deployment process
- Configure chain ID 90210 for L3
- Target Base Sepolia (84532) instead of Ethereum

Co-authored-by: Claude <noreply@anthropic.com>"
            echo -e "${GREEN}Changes committed${NC}"
        fi
    else
        echo "No uncommitted L3 changes found"
    fi
    
    echo -e "${GREEN}Optimism repository setup complete${NC}"
}

# Function to setup op-geth repository
setup_opgeth_repo() {
    echo ""
    echo -e "${YELLOW}Setting up op-geth repository...${NC}"
    cd /Users/bpolania/Documents/GitHub/op-geth
    
    # Check if upstream remote exists
    if ! git remote | grep -q upstream; then
        echo "Adding upstream remote..."
        git remote add upstream https://github.com/ethereum-optimism/op-geth.git
    else
        echo "Upstream remote already exists"
    fi
    
    # Check if origin needs to be updated
    echo "Current remotes:"
    git remote -v
    echo ""
    
    read -p "Update origin to point to your fork? (y/n): " UPDATE_ORIGIN
    if [ "$UPDATE_ORIGIN" = "y" ]; then
        git remote remove origin 2>/dev/null || true
        git remote add origin "https://github.com/$GITHUB_USERNAME/$OPGETH_FORK_NAME.git"
        echo -e "${GREEN}Origin updated to: https://github.com/$GITHUB_USERNAME/$OPGETH_FORK_NAME.git${NC}"
    fi
    
    # Create L3 branch
    echo "Creating L3 branch..."
    if git branch | grep -q "l3-base-sepolia"; then
        echo "Branch l3-base-sepolia already exists"
        git checkout l3-base-sepolia
    else
        git checkout -b l3-base-sepolia
        echo -e "${GREEN}Created branch: l3-base-sepolia${NC}"
    fi
    
    # Check for uncommitted changes
    if [ -d "superchain/configs/base-sepolia-l3" ]; then
        if [ -n "$(git status --porcelain superchain/configs/base-sepolia-l3/)" ]; then
            echo ""
            echo -e "${YELLOW}Found uncommitted L3 configuration${NC}"
            read -p "Stage and commit L3 configuration? (y/n): " COMMIT_FILES
            
            if [ "$COMMIT_FILES" = "y" ]; then
                git add superchain/configs/base-sepolia-l3/
                git commit -m "feat: Add L3 support for Base Sepolia

- Add superchain configuration for L3 on Base Sepolia
- Configure Base Sepolia (84532) as L1 chain
- Add L3 testnet configuration with chain ID 90210
- Update L1 references from Ethereum to Base

Co-authored-by: Claude <noreply@anthropic.com>"
                echo -e "${GREEN}Changes committed${NC}"
            fi
        else
            echo "No uncommitted L3 configuration found"
        fi
    fi
    
    echo -e "${GREEN}op-geth repository setup complete${NC}"
}

# Function to create push commands
create_push_commands() {
    echo ""
    echo "========================================="
    echo -e "${BLUE}Next Steps:${NC}"
    echo "========================================="
    echo ""
    echo "1. Create forks on GitHub:"
    echo "   - Go to https://github.com/ethereum-optimism/optimism"
    echo "   - Click 'Fork' and name it: $OPTIMISM_FORK_NAME"
    echo ""
    echo "   - Go to https://github.com/ethereum-optimism/op-geth"  
    echo "   - Click 'Fork' and name it: $OPGETH_FORK_NAME"
    echo ""
    echo "2. Push your L3 branches:"
    echo -e "${YELLOW}# For Optimism fork:${NC}"
    echo "cd /Users/bpolania/Documents/GitHub/optimism"
    echo "git push -u origin l3-base-sepolia"
    echo ""
    echo -e "${YELLOW}# For op-geth fork:${NC}"
    echo "cd /Users/bpolania/Documents/GitHub/op-geth"
    echo "git push -u origin l3-base-sepolia"
    echo ""
    echo "3. Update README in both repos to reflect L3 purpose"
    echo ""
    echo "4. Create releases:"
    echo "   git tag -a v1.0.0-l3 -m 'Initial L3 on Base Sepolia release'"
    echo "   git push origin v1.0.0-l3"
}

# Function to show current status
show_status() {
    echo ""
    echo "========================================="
    echo "Current Repository Status"
    echo "========================================="
    
    echo ""
    echo -e "${BLUE}Optimism Repository:${NC}"
    cd /Users/bpolania/Documents/GitHub/optimism
    echo "Branch: $(git branch --show-current)"
    echo "Remotes:"
    git remote -v | head -2
    echo "L3 files status:"
    git status --short l3-base-deployment/ 2>/dev/null || echo "  No L3 deployment directory"
    
    echo ""
    echo -e "${BLUE}op-geth Repository:${NC}"
    cd /Users/bpolania/Documents/GitHub/op-geth
    echo "Branch: $(git branch --show-current)"
    echo "Remotes:"
    git remote -v | head -2
    echo "L3 config status:"
    git status --short superchain/configs/base-sepolia-l3/ 2>/dev/null || echo "  No L3 config directory"
}

# Main menu
main() {
    while true; do
        echo ""
        echo "========================================="
        echo "L3 Git Fork Setup Menu"
        echo "========================================="
        echo "1. Setup Optimism repository"
        echo "2. Setup op-geth repository"
        echo "3. Setup both repositories"
        echo "4. Show current status"
        echo "5. Show push commands"
        echo "6. Exit"
        echo ""
        read -p "Choose an option (1-6): " CHOICE
        
        case $CHOICE in
            1)
                setup_optimism_repo
                ;;
            2)
                setup_opgeth_repo
                ;;
            3)
                setup_optimism_repo
                setup_opgeth_repo
                create_push_commands
                ;;
            4)
                show_status
                ;;
            5)
                create_push_commands
                ;;
            6)
                echo "Exiting..."
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                ;;
        esac
    done
}

# Run main menu
main