import { expect } from "chai";
import hre from "hardhat";
import IntelligenceOrchestrator from "../simulator/IntelligenceOrchestrator.js";

describe("Intelligence Orchestrator Integration", function() {
  let vault, insurance, orchestrator;
  let owner, user1, user2;
  
  before(async function() {
    [owner, user1, user2] = await hre.ethers.getSigners();
    
    const IntentVault = await hre.ethers.getContractFactory("IntentVault");
    vault = await IntentVault.deploy();
    
    const LinazInsurance = await hre.ethers.getContractFactory("LinazInsurance");
    insurance = await LinazInsurance.deploy(await vault.getAddress());
    
    orchestrator = new IntelligenceOrchestrator({
      rpc: hre.network.config.url
    });
  });
  
  it("Should allow safe transaction", async function() {
    const analysis = await orchestrator.analyzeTransaction({
      sender: user1.address,
      recipient: user2.address,
      amount: 0.05
    });
    
    expect(analysis.decision).to.equal("ALLOW");
    expect(analysis.riskScore).to.be.lessThan(30);
  });
  
  it("Should block zero address", async function() {
    const analysis = await orchestrator.analyzeTransaction({
      sender: user1.address,
      recipient: hre.ethers.ZeroAddress,
      amount: 1.0
    });
    
    expect(analysis.decision).to.equal("BLOCK");
    expect(analysis.riskScore).to.equal(100);
  });
});
