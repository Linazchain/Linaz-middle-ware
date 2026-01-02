#!/bin/bash

# Navigate to project
cd ~/Linaz-middle-ware/linaz-protocol

echo "Pulling latest changes..."
git pull

echo "Compiling code documentation..."
# Run your compilation script
./compile_linaz.sh

echo "Adding to git..."
git add LINAZ_PROTOCOL_COMPILATION.md

echo "Committing..."
git commit -m "Update code compilation: $(date +'%Y-%m-%d %H:%M:%S')"

echo "Pushing to GitHub..."
git push origin main

echo "✓ Documentation updated and pushed to GitHub!"
echo "Access at: https://github.com/Linazchain/Linaz-middle-ware/blob/main/linaz-protocol/LINAZ_PROTOCOL_COMPILATION.md"
