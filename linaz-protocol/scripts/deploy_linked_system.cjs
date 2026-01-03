const { ethers } = require("hardhat");

async function main() {
    const [deployer] = await ethers.getSigners();
    console.log("🚀 Deploying Linaz Trinity with account:", deployer.address);
    console.log("Balance:", (await ethers.provider.getBalance(deployer.address)).toString());

    // 1. Deploy IntentVault
    const IntentVault = await ethers.getContractFactory("IntentVault");
    const vault = await IntentVault.deploy();
    await vault.waitForDeployment();
    const vaultAddr = await vault.getAddress();
    console.log("✅ IntentVault deployed to:", vaultAddr);

    // 2. Deploy FloatingCoin
    const FloatingCoin = await ethers.getContractFactory("FloatingCoin");
    const coin = await FloatingCoin.deploy();
    await coin.waitForDeployment();
    const coinAddr = await coin.getAddress();
    console.log("✅ FloatingCoin deployed to:", coinAddr);

    // 3. Deploy LinazInsurance (Linked to Vault)
    const LinazInsurance = await ethers.getContractFactory("LinazInsurance");
    // Passing vault address to constructor
    const insurance = await LinazInsurance.deploy(vaultAddr);
    await insurance.waitForDeployment();
    const insuranceAddr = await insurance.getAddress();
    console.log("✅ LinazInsurance deployed to:", insuranceAddr);

    console.log("\n--- DEPLOYMENT SUMMARY ---");
    console.log(JSON.stringify({
        vault: vaultAddr,
        coin: coinAddr,
        insurance: insuranceAddr
    }, null, 2));
}

main().catch(console.error);
