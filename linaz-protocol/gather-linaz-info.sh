#!/bin/bash

echo "=================================================="
echo " LINAZ PROTOCOL - COMPLETE PROJECT INFORMATION"
echo "=================================================="
echo "Generated: $(date)"
echo ""

# 1. CONTRACT DEPLOYMENT STATUS
echo "1. CONTRACT DEPLOYMENTS & ADDRESSES"
echo "-----------------------------------"
find . -name "deployments" -type d 2>/dev/null | while read dir; do
  echo "Found deployments in: $dir"
  find "$dir" -name "*.json" -exec basename {} \; | head -10
done

# Check for deployment scripts
echo ""
echo "Deployment scripts found:"
find scripts -name "*deploy*" -o -name "*setup*" 2>/dev/null | head -5

# 2. CONTRACT DETAILS
echo ""
echo "2. SMART CONTRACTS"
echo "------------------"
find contracts -name "*.sol" 2>/dev/null | while read contract; do
  echo "Contract: $(basename $contract)"
  # Extract contract name and main functions
  grep -E "contract [A-Za-z0-9_]+|function [A-Za-z0-9_]+" "$contract" | head -10
  echo ""
done

# 3. NETWORK CONFIGURATION
echo ""
echo "3. NETWORK CONFIGURATION"
echo "-------------------------"
if [ -f "hardhat.config.js" ]; then
  echo "Hardhat config networks:"
  grep -A20 "networks:" hardhat.config.js | grep -E "(url:|chainId:|accounts:)" | head -10
fi

# 4. ENVIRONMENT VARIABLES (names only)
echo ""
echo "4. ENVIRONMENT CONFIGURATION"
echo "----------------------------"
if [ -f ".env" ]; then
  echo "Environment variables defined:"
  grep -E '^[A-Z][A-Z0-9_]+=' .env | sed 's/=.*/=[SET]/'
fi

# 5. TEST CONTRACTS & DEPLOYMENTS
echo ""
echo "5. TEST DEPLOYMENTS"
echo "-------------------"
if [ -d "test" ] || [ -d "tests" ]; then
  grep -r "deploy\|getAddress\|address" test* 2>/dev/null | grep -i "0x" | head -5
fi

# 6. PACKAGE DEPENDENCIES FOR ADMIN
echo ""
echo "6. CURRENT DEPENDENCIES"
echo "-----------------------"
grep -E '"(express|socket|axios|web3|ethers|graph|postgres|mysql|mongodb|redis)"' package.json 2>/dev/null || echo "No admin-specific deps found"

# 7. EXISTING API/BACKEND
echo ""
echo "7. EXISTING BACKEND/API"
echo "-----------------------"
find . -name "*.js" -o -name "*.ts" | xargs grep -l "app\.get\|app\.post\|router\|API\|endpoint" 2>/dev/null | head -5

# 8. DATABASE/STORAGE CONFIG
echo ""
echo "8. STORAGE CONFIGURATION"
echo "-------------------------"
find . -name "*.js" -o -name "*.ts" -o -name "*.json" | xargs grep -l "mongoose\|sequelize\|prisma\|typeorm\|postgres\|mysql\|mongodb" 2>/dev/null | head -5

# 9. BLOCKCHAIN INDEXING
echo ""
echo "9. INDEXING/SUBGRAPH SETUP"
echo "--------------------------"
find . -name "subgraph.yaml" -o -name "subgraph.json" -o -name "*.graphql" 2>/dev/null

# 10. MONITORING/LOGGING
echo ""
echo "10. MONITORING SETUP"
echo "---------------------"
find . -name "*.js" -o -name "*.ts" | xargs grep -l "winston\|pino\|morgan\|sentry\|datadog" 2>/dev/null | head -3

echo ""
echo "=================================================="
echo " INFORMATION GATHERING COMPLETE"
echo "=================================================="
