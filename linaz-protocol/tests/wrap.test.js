import { expect } from "chai";
import hre from "hardhat";

describe("IntentVault - Wrap", function() {
  let vault;
  let owner, user1, user2;
  
  beforeEach(async function() {
    [owner, user1, user2] = await hre.ethers.getSigners();
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
  });
  
  it("Should wrap and send ETH", async function() {
    const amount = hre.ethers.parseEther("1.0");
    
    const tx = await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    await tx.wait();
    
    const transaction = await vault.getTransaction(1);
    
    expect(transaction.sender).to.equal(user1.address);
    expect(transaction.recipient).to.equal(user2.address);
    expect(transaction.amount).to.equal(amount);
    expect(transaction.state).to.equal(0); // LOCKED
  });
  
  it("Should set maturity instantly for small amounts", async function() {
    const smallAmount = hre.ethers.parseEther("0.05");
    
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: smallAmount });
    
    const transaction = await vault.getTransaction(1);
    const currentTime = (await hre.ethers.provider.getBlock('latest')).timestamp;
    
    expect(transaction.maturityTime).to.be.closeTo(currentTime, 5);
  });
  
  it("Should set maturity delay for large amounts", async function() {
    const largeAmount = hre.ethers.parseEther("1.0");
    
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: largeAmount });
    
    const transaction = await vault.getTransaction(1);
    const currentTime = (await hre.ethers.provider.getBlock('latest')).timestamp;
    
    expect(transaction.maturityTime).to.be.greaterThan(currentTime);
  });
});
