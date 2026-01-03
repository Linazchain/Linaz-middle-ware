const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Linaz Protocol Security Validation", function () {
  let vault, user1, user2;
  const secret = "0x1234567812345678123456781234567812345678123456781234567812345678";
  const intentHash = ethers.keccak256(secret);

  beforeEach(async function () {
    [owner, user1, user2] = await ethers.getSigners();
    const IntentVault = await ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });

  it("Should allow claiming with the correct secret", async function () {
    // 1. Send funds with the hash of our secret
    await vault.connect(user1).wrapAndSend(user2.address, intentHash, { value: ethers.parseEther("1") });
    
    // 2. Fast forward 24 hours (maturity)
    await network.provider.send("evm_increaseTime", [86400]);
    await network.provider.send("evm_mine");

    // 3. Claim with the actual secret
    await expect(vault.connect(user2).claim(1, secret)).to.emit(vault, "TransactionClaimed");
  });

  it("Should block claiming with the wrong secret", async function () {
    await vault.connect(user1).wrapAndSend(user2.address, intentHash, { value: ethers.parseEther("1") });
    await network.provider.send("evm_increaseTime", [86400]);
    await network.provider.send("evm_mine");

    const wrongSecret = ethers.zeroPadValue("0x99", 32);
    await expect(vault.connect(user2).claim(1, wrongSecret)).to.be.revertedWith("Invalid intent proof");
  });
});
