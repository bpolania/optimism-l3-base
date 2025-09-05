#!/bin/bash
set -e

# Update Git Remotes for L3 Forks
echo "========================================="
echo "Updating Git Remotes for L3 Repositories"
echo "========================================="
echo ""

# Get GitHub username
read -p "Enter your GitHub username: " GITHUB_USERNAME

# Update optimism repository
echo "Updating optimism repository remotes..."
cd /Users/bpolania/Documents/GitHub/optimism

# Add upstream if not exists
if ! git remote | grep -q upstream; then
    git remote add upstream https://github.com/ethereum-optimism/optimism.git
    echo "Added upstream remote for optimism"
else
    echo "Upstream already exists for optimism"
fi

# Update origin to point to your fork
git remote set-url origin "https://github.com/$GITHUB_USERNAME/optimism-l3-base.git"
echo "Updated origin to: https://github.com/$GITHUB_USERNAME/optimism-l3-base.git"

# Update op-geth repository
echo ""
echo "Updating op-geth repository remotes..."
cd /Users/bpolania/Documents/GitHub/op-geth

# Add upstream if not exists
if ! git remote | grep -q upstream; then
    git remote add upstream https://github.com/ethereum-optimism/op-geth.git
    echo "Added upstream remote for op-geth"
else
    echo "Upstream already exists for op-geth"
fi

# Update origin to point to your fork
git remote set-url origin "https://github.com/$GITHUB_USERNAME/op-geth-l3.git"
echo "Updated origin to: https://github.com/$GITHUB_USERNAME/op-geth-l3.git"

# Show updated remotes
echo ""
echo "========================================="
echo "Updated Remotes:"
echo "========================================="
echo ""
echo "Optimism repository:"
cd /Users/bpolania/Documents/GitHub/optimism
git remote -v | head -4
echo ""
echo "op-geth repository:"
cd /Users/bpolania/Documents/GitHub/op-geth
git remote -v | head -4

echo ""
echo "========================================="
echo "Ready to push! Run these commands:"
echo "========================================="
echo ""
echo "cd /Users/bpolania/Documents/GitHub/optimism"
echo "git push -u origin l3-base-sepolia"
echo ""
echo "cd /Users/bpolania/Documents/GitHub/op-geth"
echo "git push -u origin l3-base-sepolia"