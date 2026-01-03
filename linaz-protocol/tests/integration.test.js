import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("IntentVault - Integration Tests", function() {
  let vault, user1, user2, user3;
  
  beforeEach(async function() {
    [, user1, user2, user3] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  it("Full flow: Send → Reverse → Get refund", async function() {
    const amount = hre.ethers.parseEther("1.0");
    const balanceBefore = await hre.ethers.provider.getBalance(user1.address);
    
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await vault.connect(user1).reverse(1);
    
    const balanceAfter = await hre.ethers.provider.getBalance(user1.address);
    expect(balanceAfter).to.be.gt(balanceBefore - amount - hre.ethers.parseEther("0.01"));
  });
  
  it("Full flow: Send → Wait → Claim", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await time.increase(11 * 60);
    
    const balanceBefore = await hre.ethers.provider.getBalance(user2.address);
    await vault.connect(user2).claim(1);
    const balanceAfter = await hre.ethers.provider.getBalance(user2.address);
    
    expect(balanceAfter).to.be.gt(balanceBefore);
  });
  
  it("Edge case: Freeze prevents all actions", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await vault.connect(user1).freeze(1);
    
    await expect(vault.connect(user2).claim(1)).to.be.reverted;
    await expect(vault.connect(user1).reverse(1)).to.be.reverted;
  });
  
  it("Edge case: Cannot reverse after claiming", async function() {
    const amount = hre.ethers.parseEther("0.05");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await vault.connect(user2).claim(1);
    
    await expect(vault.connect(user1).reverse(1)).to.be.reverted;
  });
  
  it("Multiple transactions work independently", async function() {
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: hre.ethers.parseEther("1.0") });
    await vault.connect(user1).wrapAndSend(user3.address, { value: hre.ethers.parseEther("0.05") }); // Small amount = instant maturity
    
    await vault.connect(user1).reverse(1);
    await vault.connect(user3).claim(2);
    
    const tx1 = await vault.getTransaction(1);
    const tx2 = await vault.getTransaction(2);
    
    expect(tx1.state).to.equal(2); // REVERSED
    expect(tx2.state).to.equal(1); // CLAIMED
  });
});
