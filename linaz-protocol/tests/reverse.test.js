import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("IntentVault - Reverse", function() {
  let vault, user1, user2;
  
  beforeEach(async function() {
    [, user1, user2] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  it("Should allow sender to reverse before maturity", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await vault.connect(user1).reverse(1);
    
    const txn = await vault.getTransaction(1);
    expect(txn.state).to.equal(2); // REVERSED
  });
  
  it("Should fail to reverse after maturity", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await time.increase(11 * 60);
    
    await expect(vault.connect(user1).reverse(1)).to.be.revertedWith("Cannot reverse after maturity");
  });
  
  it("Should fail if non-sender tries to reverse", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    await expect(vault.connect(user2).reverse(1)).to.be.revertedWith("Only sender can reverse");
  });
});
