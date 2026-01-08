#!/bin/bash

echo "📄 Creating deployment compilation document..."

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DOC_FILE="DEPLOYMENT_COMPILATION_${TIMESTAMP}.md"
DOC_DIR="deployment_docs"

mkdir -p "$DOC_DIR"

echo "# 🚀 Linaz Protocol - Deployment Compilation" > "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"
echo "**Generated:** $(date)" >> "$DOC_DIR/$DOC_FILE"
echo "**Purpose:** Complete code compilation for mainnet deployment" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"

# CRITICAL SECTION
echo "## ⚠️ CRITICAL: Already Deployed Contracts" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"
echo "**DO NOT REDEPLOY THESE CONTRACTS:**" >> "$DOC_DIR/$DOC_FILE"
echo "- **FloatingCoin.sol** - ERC20 Token (likely deployed)" >> "$DOC_DIR/$DOC_FILE"
echo "- **IntentVault.sol** - Main Vault Contract (likely deployed)" >> "$DOC_DIR/$DOC_FILE"
echo "- **LinazInsurance.sol** - Insurance Module (likely deployed)" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"
echo "**Check before deploying:**" >> "$DOC_DIR/$DOC_FILE"
echo "1. Look in scripts/deploy.js for existing addresses" >> "$DOC_DIR/$DOC_FILE"
echo "2. Search for '0x' in scripts/ folder" >> "$DOC_DIR/$DOC_FILE"
echo "3. Contact original deployer" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"

# CONTRACTS
echo "## 📜 Smart Contracts" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"

find contracts/ -name "*.sol" ! -path "./node_modules/*" ! -path "./.git/*" | sort | while read file; do
    echo "### $(basename "$file")" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
    echo "\`\`\`solidity" >> "$DOC_DIR/$DOC_FILE"
    cat "$file" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
    echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
done

# DEPLOYMENT SCRIPTS
echo "## 🚀 Deployment Scripts" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"

find scripts/ -name "*deploy*" -type f \( -name "*.js" -o -name "*.cjs" -o -name "*.ts" \) \
  ! -path "./node_modules/*" ! -path "./.git/*" | sort | while read file; do
    echo "### $(basename "$file")" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
    echo "\`\`\`javascript" >> "$DOC_DIR/$DOC_FILE"
    cat "$file" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
    echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE"
    echo "" >> "$DOC_DIR/$DOC_FILE"
done

# CONFIG FILES
echo "## ⚙️ Configuration Files" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"

[ -f "package.json" ] && echo "### package.json" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`json" >> "$DOC_DIR/$DOC_FILE" && cat package.json >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE"
[ -f "hardhat.config.js" ] && echo "### hardhat.config.js" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`javascript" >> "$DOC_DIR/$DOC_FILE" && cat hardhat.config.js >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE"
[ -f "hardhat.config.cjs" ] && echo "### hardhat.config.cjs" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`javascript" >> "$DOC_DIR/$DOC_FILE" && cat hardhat.config.cjs >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE" && echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE" && echo "" >> "$DOC_DIR/$DOC_FILE"

# SUMMARY
echo "## 📊 Summary" >> "$DOC_DIR/$DOC_FILE"
echo "" >> "$DOC_DIR/$DOC_FILE"
echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE"
echo "Total contracts: $(find contracts/ -name "*.sol" ! -path "./node_modules/*" ! -path "./.git/*" | wc -l)" >> "$DOC_DIR/$DOC_FILE"
echo "Total deployment scripts: $(find scripts/ -name "*deploy*" -type f ! -path "./node_modules/*" ! -path "./.git/*" | wc -l)" >> "$DOC_DIR/$DOC_FILE"
echo "Document lines: $(wc -l < "$DOC_DIR/$DOC_FILE")" >> "$DOC_DIR/$DOC_FILE"
echo "Document size: $(wc -c < "$DOC_DIR/$DOC_FILE" | awk '{print $1/1024 " KB"}')" >> "$DOC_DIR/$DOC_FILE"
echo "\`\`\`" >> "$DOC_DIR/$DOC_FILE"

echo ""
echo "✅ DEPLOYMENT DOCUMENT CREATED!"
echo "==============================="
echo "📄 File: $DOC_DIR/$DOC_FILE"
echo ""
echo "📋 Quick stats:"
wc -l "$DOC_DIR/$DOC_FILE"
ls -lh "$DOC_DIR/$DOC_FILE"
echo ""
echo "🌐 To view on GitHub after pushing:"
echo "https://github.com/Linazchain/Linaz-middle-ware/blob/main/linaz-protocol/$DOC_DIR/$DOC_FILE"
