import { expect } from "chai";
import hre from "hardhat";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("FloatingCoin", function() {
  let floatingCoin, user1, user2;
  
  beforeEach(async function() {
    [, user1, user2] = await hre.ethers.getSigners();
    const FloatingCoin = await hre.ethers.getContractFactory("FloatingCoin");
    floatingCoin = await FloatingCoin.deploy();
  });
  
  it("Should allow deposits and mint tokens", async function() {
    const amount = hre.ethers.parseEther("10.0");
    await floatingCoin.connect(user1).deposit({ value: amount });
    
    const balance = await floatingCoin.balanceOf(user1.address);
    expect(balance).to.equal(amount);
    
    const depositCount = await floatingCoin.getDepositCount(user1.address);
    expect(depositCount).to.equal(1);
  });
  
  it("Should calculate growth correctly", async function() {
    const amount = hre.ethers.parseEther("100.0");
    await floatingCoin.connect(user1).deposit({ value: amount });
    
    await time.increase(30 * 24 * 60 * 60);
    
    const growth = await floatingCoin.calculateGrowth(user1.address, 0);
    const expectedGrowth = hre.ethers.parseEther("1.0");
    
    expect(growth).to.equal(expectedGrowth);
  });
  
  it("Should allow redemption with growth", async function() {
    const amount = hre.ethers.parseEther("100.0");
    
    await user2.sendTransaction({ 
      to: await floatingCoin.getAddress(), 
      value: hre.ethers.parseEther("10.0") 
    });
    
    await floatingCoin.connect(user1).deposit({ value: amount });
    
    await time.increase(60 * 24 * 60 * 60);
    
    const balanceBefore = await hre.ethers.provider.getBalance(user1.address);
    await floatingCoin.connect(user1).redeem(0);
    const balanceAfter = await hre.ethers.provider.getBalance(user1.address);
    
    expect(balanceAfter).to.be.gt(balanceBefore);
  });
  
  it("Should handle multiple deposits independently", async function() {
    await floatingCoin.connect(user1).deposit({ value: hre.ethers.parseEther("10.0") });
    await time.increase(30 * 24 * 60 * 60); // 30 days - full growth period
    await floatingCoin.connect(user1).deposit({ value: hre.ethers.parseEther("20.0") });
    
    const growth1 = await floatingCoin.calculateGrowth(user1.address, 0);
    const growth2 = await floatingCoin.calculateGrowth(user1.address, 1);
    
    expect(growth1).to.be.gt(growth2); // First deposit should have more growth
  });
  
  it("Should burn tokens on redemption", async function() {
    const amount = hre.ethers.parseEther("10.0");
    await floatingCoin.connect(user1).deposit({ value: amount });
    
    await user2.sendTransaction({ 
      to: await floatingCoin.getAddress(), 
      value: hre.ethers.parseEther("1.0") 
    });
    
    await floatingCoin.connect(user1).redeem(0);
    
    const balance = await floatingCoin.balanceOf(user1.address);
    expect(balance).to.equal(0);
  });
});
