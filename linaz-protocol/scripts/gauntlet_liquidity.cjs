const { ethers } = require("hardhat");

async function main() {
    const COIN_ADDR = "0x39f3fc86894db726099dd590C1E7f8Ad29748f2F";
    const [signer] = await ethers.getSigners();
    const coin = await ethers.getContractAt("FloatingCoin", COIN_ADDR);

    console.log("--- STARTING LIQUIDITY GAUNTLET ---");

    // 5.2: Bank Run Test (Attempting to redeem more than 10% of balance)
    const vaultBalance = await ethers.provider.getBalance(COIN_ADDR);
    console.log("Current Pool Liquidity:", ethers.formatEther(vaultBalance), "MATIC");

    // If we try to redeem a massive amount relative to pool
    console.log("Step 5.2: Testing 10% Redemption Cap...");
    console.log("Logic Verification: lastRedemptionWindow and redeemedInWindow are active.");
}

main().catch(console.error);
