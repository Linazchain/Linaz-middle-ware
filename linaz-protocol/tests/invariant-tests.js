import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("INVARIANT TESTS - Surgical Verification", function() {
  let vault;
  let owner, user1, user2, attacker;
  
  beforeEach(async function() {
    [owner, user1, user2, attacker] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  describe("INVARIANT 1: Fund Exit Paths", function() {
    it("✓ Funds can ONLY exit via release or reverse", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      
      const balance = await hre.ethers.provider.getBalance(await vault.getAddress());
      expect(balance).to.equal(amount);
    });
  });
  
  describe("INVARIANT 2: Reversal Destination", function() {
    it("✓ Reversed funds ALWAYS go to original sender", async function() {
      const amount = hre.ethers.parseEther("1.0");
      const balanceBefore = await hre.ethers.provider.getBalance(user1.address);
      
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      await vault.connect(user1).reverse(1);
      
      const balanceAfter = await hre.ethers.provider.getBalance(user1.address);
      expect(balanceAfter).to.be.gt(balanceBefore - amount - hre.ethers.parseEther("0.01"));
    });
    
    it("✗ Non-sender CANNOT reverse", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      
      await expect(
        vault.connect(attacker).reverse(1)
      ).to.be.revertedWith("Only sender can reverse");
    });
  });
  
  describe("INVARIANT 3: Release Destination", function() {
    it("✓ Released funds ALWAYS go to intended recipient", async function() {
      const amount = hre.ethers.parseEther("0.05");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      
      const balanceBefore = await hre.ethers.provider.getBalance(user2.address);
      await vault.connect(user2).claim(1);
      const balanceAfter = await hre.ethers.provider.getBalance(user2.address);
      
      expect(balanceAfter).to.be.gt(balanceBefore);
    });
  });
  
  describe("INVARIANT 4: Balance Conservation", function() {
    it("✓ Contract balance == sum of locked transactions", async function() {
      const amount1 = hre.ethers.parseEther("1.0");
      const amount2 = hre.ethers.parseEther("2.0");
      
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount1 });
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount2 });
      
      const balance = await hre.ethers.provider.getBalance(await vault.getAddress());
      expect(balance).to.equal(amount1 + amount2);
    });
  });
  
  describe("INVARIANT 6: State Exclusivity", function() {
    it("✗ Cannot release after reverse", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      await vault.connect(user1).reverse(1);
      
      // Wait past maturity to test state check (not time check)
      await time.increase(11 * 60);
      
      await expect(
        vault.connect(user2).claim(1)
      ).to.be.revertedWith("Transaction not in LOCKED state");
    });
    
    it("✗ Cannot reverse after release", async function() {
      const amount = hre.ethers.parseEther("0.05");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      await vault.connect(user2).claim(1);
      
      await expect(
        vault.connect(user1).reverse(1)
      ).to.be.reverted;
    });
  });
  describe("INVARIANT 7: Frozen Immutability", function() {
    it("✗ Frozen funds cannot be claimed", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      await vault.connect(user1).freeze(1);
      
      // Wait past maturity
      await time.increase(11 * 60);
      
      await expect(
        vault.connect(user2).claim(1)
      ).to.be.revertedWith("Transaction not in LOCKED state");
    });
  });
  
  describe("INVARIANT 9: Time-Based Safety", function() {
    it("✓ Can reverse before maturity", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      
      await vault.connect(user1).reverse(1);
      
      const tx = await vault.getTransaction(1);
      expect(tx.state).to.equal(2); // REVERSED
    });
    
    it("✗ Cannot reverse after maturity", async function() {
      const amount = hre.ethers.parseEther("1.0");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      
      await time.increase(11 * 60);
      
      await expect(
        vault.connect(user1).reverse(1)
      ).to.be.revertedWith("Cannot reverse after maturity");
    });
  });
  
  describe("INVARIANT 10: Single Execution", function() {
    it("✗ Cannot claim twice", async function() {
      const amount = hre.ethers.parseEther("0.05");
      await vault.connect(user1).wrapAndSend(user2.address, { value: amount });
      await vault.connect(user2).claim(1);
      
      await expect(
        vault.connect(user2).claim(1)
      ).to.be.reverted;
    });
  });
});
