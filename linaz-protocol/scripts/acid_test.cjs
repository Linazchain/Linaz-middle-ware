const { ethers } = require("hardhat");

async function main() {
    const vaultAddress = "0x82F38A580AC813f4Fd2F825551C22586256D52D7";
    const [deployer] = await ethers.getSigners();

    console.log("Starting Acid Test on Amoy...");
    console.log("Using Wallet:", deployer.address);

    const vault = await ethers.getContractAt("IntentVault", vaultAddress);

    // 1. Generate a real secret and hash
    const secretValue = "Linaz_Test_" + Math.floor(Math.random() * 1000000);
    const secretBytes = ethers.encodeBytes32String(secretValue);
    const intentHash = ethers.keccak256(secretBytes);

    console.log("\n--- SAVE THIS DATA ---");
    console.log("SECRET STRING:", secretValue);
    console.log("SECRET BYTES32:", secretBytes);
    console.log("INTENT HASH:", intentHash);
    console.log("----------------------\n");

    // 2. Wrap 0.01 MATIC
    console.log("Step 1: Wrapping 0.01 MATIC...");
    const tx = await vault.wrapAndSend("0x000000000000000000000000000000000000dEaD", intentHash, {
        value: ethers.parseEther("0.01")
    });
    
    const receipt = await tx.wait();
    console.log("Transaction Hash:", receipt.hash);

    // Hardhat typically emits events; let's find the txId
    const txId = 1; // Since it is a fresh deployment, it starts at 1
    console.log("Assigned Transaction ID:", txId);

    console.log("\nNEXT STEP:");
    console.log("Wait for the maturity period (24 hours in your contract).");
    console.log("Then run the claim command using the SECRET BYTES32 above.");
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
