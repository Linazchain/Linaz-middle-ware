import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("LinazInsurance", function() {
  let vault, insurance, user1, user2;
  
  beforeEach(async function() {
    [, user1, user2] = await hre.ethers.getSigners();
    
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
    
    const LinazInsurance = await hre.ethers.getContractFactory("LinazInsurance");
    insurance = await LinazInsurance.deploy(await vault.getAddress());
  });
  
  it("Should allow purchasing coverage", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    const premium = hre.ethers.parseEther("0.02"); // 2%
    await insurance.connect(user1).purchaseCoverage(1, { value: premium });
    
    const coverage = await insurance.getCoverage(1);
    expect(coverage.insured).to.equal(user1.address);
    expect(coverage.active).to.be.true;
  });
  
  it("Should allow claiming insurance on frozen transaction", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    const premium = hre.ethers.parseEther("0.02");
    await insurance.connect(user1).purchaseCoverage(1, { value: premium });
    
    // Freeze the transaction
    await vault.connect(user1).freeze(1);
    
    // Fund the insurance contract
    await user2.sendTransaction({ to: await insurance.getAddress(), value: amount });
    
    // Claim insurance
    const balanceBefore = await hre.ethers.provider.getBalance(user1.address);
    await insurance.connect(user1).claimInsurance(1);
    const balanceAfter = await hre.ethers.provider.getBalance(user1.address);
    
    expect(balanceAfter).to.be.gt(balanceBefore);
  });
  
  it("Should allow claiming after 24h if recipient doesn't claim", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    const premium = hre.ethers.parseEther("0.02");
    await insurance.connect(user1).purchaseCoverage(1, { value: premium });
    
    // Wait past maturity + 24 hours
    await time.increase(11 * 60 + 24 * 60 * 60);
    
    // Fund insurance
    await user2.sendTransaction({ to: await insurance.getAddress(), value: amount });
    
    // Claim insurance
    await insurance.connect(user1).claimInsurance(1);
    
    const coverage = await insurance.getCoverage(1);
    expect(coverage.claimed).to.be.true;
  });
  
  it("Should fail if premium is too low", async function() {
    const amount = hre.ethers.parseEther("1.0");
    await vault.connect(user1).wrapAndSend(user2.address, "0x0000000000000000000000000000000000000000000000000000000000000000", { value: amount });
    
    const lowPremium = hre.ethers.parseEther("0.01");
    await expect(
      insurance.connect(user1).purchaseCoverage(1, { value: lowPremium })
    ).to.be.revertedWith("Insufficient premium");
  });
});
