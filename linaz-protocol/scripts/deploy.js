import hre from "hardhat";

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with:", deployer.address);

  // Deploy IntentVault
  const IntentVault = await hre.ethers.getContractFactory("IntentVault");
  const vault = await IntentVault.deploy();
  await vault.waitForDeployment();
  const vaultAddr = await vault.getAddress();
  console.log("IntentVault deployed to:", vaultAddr);

  // Deploy FloatingCoin
  const FloatingCoin = await hre.ethers.getContractFactory("FloatingCoin");
  const coin = await FloatingCoin.deploy();
  await coin.waitForDeployment();
  console.log("FloatingCoin deployed to:", await coin.getAddress());

  // Deploy LinazInsurance (NO constructor args)
  const LinazInsurance = await hre.ethers.getContractFactory("LinazInsurance");
  const insurance = await LinazInsurance.deploy();
  await insurance.waitForDeployment();
  console.log("LinazInsurance deployed to:", await insurance.getAddress());

  console.log("✅ Deployment complete");
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
