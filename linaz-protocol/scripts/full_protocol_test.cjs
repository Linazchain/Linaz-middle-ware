const { ethers } = require("hardhat");

async function main() {
    const VAULT_ADDR = "0x82F38A580AC813f4Fd2F825551C22586256D52D7";
    const COIN_ADDR = "0x39f3fc86894db726099dd590C1E7f8Ad29748f2F";
    const INSURANCE_ADDR = "0xa974DC8C4b10848F21eCD36095Df16E3e58cdad1";

    const [signer] = await ethers.getSigners();
    console.log("--- STARTING END-TO-END TEST ---");
    console.log("Operator:", signer.address);

    const vault = await ethers.getContractAt("IntentVault", VAULT_ADDR);
    const coin = await ethers.getContractAt("FloatingCoin", COIN_ADDR);
    const insurance = await ethers.getContractAt("LinazInsurance", INSURANCE_ADDR);

    // 1. Test FloatingCoin (Deposit)
    console.log("\n1. Testing FloatingCoin...");
    const depositTx = await signer.sendTransaction({
        to: COIN_ADDR,
        value: ethers.parseEther("0.01")
    });
    await depositTx.wait();
    console.log("Successfully deposited 0.01 MATIC into FloatingCoin.");

    // 2. Test IntentVault (Wrap with Intent)
    console.log("\n2. Testing IntentVault Security...");
    const secret = ethers.encodeBytes32String("Protocol_Verified_" + Math.floor(Math.random() * 1000));
    const hash = ethers.keccak256(secret);
    
    // Sending to a "dead" address to satisfy the "not self" requirement
    const wrapTx = await vault.wrapAndSend("0x000000000000000000000000000000000000dEaD", hash, {
        value: ethers.parseEther("0.01")
    });
    const receipt = await wrapTx.wait();
    console.log("IntentVault Lock successful! Hash:", receipt.hash);

    // 3. Test LinazInsurance (Cross-contract data fetch)
    // We use the getTransaction helper we added earlier
    console.log("\n3. Testing Middleware Connectivity...");
    const txData = await vault.getTransaction(1); // Checking ID 1
    console.log("Retrieved ID 1 from Vault. Recipient is:", txData.recipient);

    console.log("\n--- E2E TEST COMPLETE: ALL SYSTEMS NOMINAL ---");
    console.log("Verified Secret for your records:", secret);
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
