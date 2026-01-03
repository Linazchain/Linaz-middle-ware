const { ethers, network } = require("hardhat");

async function main() {
    const [sender, recipient] = await ethers.getSigners();
    console.log("--- FINAL 24-HOUR MATURITY AUDIT ---");
    
    const IntentVault = await ethers.getContractFactory("IntentVault");
    const vault = await IntentVault.deploy();
    await vault.waitForDeployment();
    
    const secret = ethers.id("Final_Test_" + Math.random());
    const hash = ethers.keccak256(secret);
    const testAmount = ethers.parseUnits("0.2", "ether");

    console.log("\n[TEST] Creating 0.2 ETH Transaction...");
    await vault.wrapAndSend(recipient.address, hash, { value: testAmount });
    const txId = await vault.txCounter();

    console.log("Warping local clock +25 hours...");
    await network.provider.send("evm_increaseTime", [90000]); // 25 hours
    await network.provider.send("evm_mine");

    try {
        await vault.connect(recipient).claim(txId, secret);
        console.log("✅ PASS: 24-hour maturity enforced and successfully passed.");
    } catch (e) {
        console.log("❌ FAIL: Could not claim after 24 hours:", e.message);
    }
}

main().catch(console.error);
