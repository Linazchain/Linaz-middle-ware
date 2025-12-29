import hre from "hardhat";

async function main() {
  console.log("Deploying all Linaz contracts to Polygon Amoy...");
  
  // Deploy IntentVault
  console.log("\n1. Deploying IntentVault...");
  const IntentVault = await hre.ethers.getContractFactory("IntentVault");
  const vault = await IntentVault.deploy();
  await vault.waitForDeployment();
  const vaultAddress = await vault.getAddress();
  console.log("✓ IntentVault deployed to:", vaultAddress);
  
  // Deploy LinazInsurance
  console.log("\n2. Deploying LinazInsurance...");
  const LinazInsurance = await hre.ethers.getContractFactory("LinazInsurance");
  const insurance = await LinazInsurance.deploy(vaultAddress);
  await insurance.waitForDeployment();
  const insuranceAddress = await insurance.getAddress();
  console.log("✓ LinazInsurance deployed to:", insuranceAddress);
  
  // Deploy FloatingCoin
  console.log("\n3. Deploying FloatingCoin...");
  const FloatingCoin = await hre.ethers.getContractFactory("FloatingCoin");
  const floatingCoin = await FloatingCoin.deploy();
  await floatingCoin.waitForDeployment();
  const floatingCoinAddress = await floatingCoin.getAddress();
  console.log("✓ FloatingCoin deployed to:", floatingCoinAddress);
  
  // Wait for confirmations
  console.log("\n4. Waiting for block confirmations...");
  await vault.deploymentTransaction().wait(5);
  await insurance.deploymentTransaction().wait(5);
  await floatingCoin.deploymentTransaction().wait(5);
  
  console.log("\n✅ All contracts deployed successfully!");
  console.log("\n📋 Contract Addresses:");
  console.log("IntentVault:", vaultAddress);
  console.log("LinazInsurance:", insuranceAddress);
  console.log("FloatingCoin:", floatingCoinAddress);
  
  console.log("\n💾 Save these addresses!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
