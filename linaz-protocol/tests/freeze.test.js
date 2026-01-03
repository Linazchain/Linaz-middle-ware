import { expect } from "chai";
import hre from "hardhat";

describe("IntentVault - Freeze", function() {
  let vault, user1, user2;
  
  beforeEach(async function() {
    [, user1, user2] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  it("Should allow sender to freeze transaction", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await vault.connect(user1).freeze(1);
    
    const txn = await vault.getTransaction(1);
    expect(txn.state).to.equal(3); // FROZEN
  });
  
  it("Should prevent claim on frozen transaction", async function() {
    const amount = hre.ethers.parseEther("0.05");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await vault.connect(user1).freeze(1);
    
    await expect(vault.connect(user2).claim(1)).to.be.revertedWith("Transaction not in LOCKED state");
  });
  
  it("Should prevent reverse on frozen transaction", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await vault.connect(user1).freeze(1);
    
    await expect(vault.connect(user1).reverse(1)).to.be.revertedWith("Transaction not in LOCKED state");
  });
});
