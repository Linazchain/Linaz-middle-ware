import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("IntentVault - Claim", function() {
  let vault, user1, user2;
  
  beforeEach(async function() {
    [, user1, user2] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  it("Should allow recipient to claim after maturity", async function() {
    const amount = hre.ethers.parseEther("0.05");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    const balanceBefore = await hre.ethers.provider.getBalance(user2.address);
    await vault.connect(user2).claim(1);
    const balanceAfter = await hre.ethers.provider.getBalance(user2.address);
    
    expect(balanceAfter).to.be.gt(balanceBefore);
    
    const txn = await vault.getTransaction(1);
    expect(txn.state).to.equal(1); // CLAIMED
  });
  
  it("Should fail if claimed before maturity", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await expect(vault.connect(user2).claim(1)).to.be.revertedWith("Transaction not yet mature");
  });
  
  it("Should allow claim after time passes", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await time.increase(11 * 60); // 11 minutes
    
    await vault.connect(user2).claim(1);
    const txn = await vault.getTransaction(1);
    expect(txn.state).to.equal(1); // CLAIMED
  });
});
