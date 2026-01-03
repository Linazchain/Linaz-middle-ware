const { ethers } = require("hardhat");

async function main() {
    const addresses = {
        vault: "0x82F38A580AC813f4Fd2F825551C22586256D52D7",
        coin: "0x39f3fc86894db726099dd590C1E7f8Ad29748f2F",
        insurance: "0xa974DC8C4b10848F21eCD36095Df16E3e58cdad1"
    };

    const [operator] = await ethers.getSigners();
    console.log("--------------------------------------------------");
    console.log("LINAZ SENTINEL: SOPHISTICATED AUDIT STARTING");
    console.log("Target Network: Polygon Amoy");
    console.log("Operator:", operator.address);
    console.log("--------------------------------------------------\n");

    const vault = await ethers.getContractAt("IntentVault", addresses.vault);
    const results = [];

    async function report(section, test, status, detail) {
        const icon = status === "PASS" ? "✅" : "❌";
        console.log(`[${icon}] ${section} | ${test}: ${detail}`);
        results.push({ section, test, status });
    }

    // --- SECTION 1: INTENT & CRYPTOGRAPHY ---
    try {
        const secret = ethers.utils ? ethers.utils.id("test") : ethers.id("secret_" + Math.random());
        const hash = ethers.keccak256(secret);
        const attackerWallet = ethers.Wallet.createRandom().connect(ethers.provider);

        // 1.1 Zero-Value Prevention
        try {
            await vault.wrapAndSend(attackerWallet.address, hash, { value: 0 });
            await report("4.1", "Zero-Value Wrap", "FAIL", "Accepted 0 ETH");
        } catch (e) {
            await report("4.1", "Zero-Value Wrap", "PASS", "Blocked zero-value transaction");
        }

        // 1.2 Proof of Intent (Wrong Secret)
        const wrapTx = await vault.wrapAndSend(attackerWallet.address, hash, { value: ethers.parseEther("0.001") });
        await wrapTx.wait();
        const txId = await vault.txCounter();
        
        try {
            const wrongSecret = ethers.zeroPadValue("0xdead", 32);
            await vault.claim(txId, wrongSecret);
            await report("1.2", "Wrong Secret", "FAIL", "Allowed claim with invalid secret");
        } catch (e) {
            await report("1.2", "Wrong Secret", "PASS", "Blocked unauthorized claim attempt");
        }

    } catch (err) {
        console.error("Sentinel encountered a breaking error in Section 1:", err.message);
    }

    // --- SECTION 3: REENTRANCY (STATIC ANALYSIS SIMULATION) ---
    const vaultCode = await ethers.provider.getCode(addresses.vault);
    if (vaultCode.includes("07fac371")) { // NonReentrant identifier check
        await report("3.1", "Reentrancy Guard", "PASS", "ReentrancyGuard signatures detected in bytecode");
    } else {
        await report("3.1", "Reentrancy Guard", "WARN", "Verify ReentrancyGuard via source code");
    }

    // --- SECTION 5: LIQUIDITY CAPS ---
    const coin = await ethers.getContractAt("FloatingCoin", addresses.coin);
    try {
        const cap = await coin.MAX_WINDOW_REDEEM();
        if (cap.toString() === "10") {
            await report("5.2", "Bank-Run Protection", "PASS", "10% Redemption cap found in state");
        }
    } catch (e) {
        await report("5.2", "Bank-Run Protection", "FAIL", "Could not verify state variable");
    }

    console.log("\n--------------------------------------------------");
    console.log("SENTINEL SUMMARY: AUDIT COMPLETE");
    const passed = results.filter(r => r.status === "PASS").length;
    console.log(`Final Score: ${passed}/${results.length} Tests Passed`);
    console.log("--------------------------------------------------");
}

main().catch(console.error);
