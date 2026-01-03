import hre from "hardhat";

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  // 1. Deploy IntentVault (Already done, but script needs it for Insurance)
  const vaultAddr = "0x82F38A580AC813f4Fd2F825551C22586256D52D7";
  console.log("Using existing IntentVault at:", vaultAddr);

  // 2. Deploy FloatingCoin
  console.log("Deploying FloatingCoin...");
  const FloatingCoin = await hre.ethers.getContractFactory("FloatingCoin");
  const fCoin = await FloatingCoin.deploy();
  await fCoin.waitForDeployment();
  console.log("FloatingCoin deployed to:", await fCoin.getAddress());

  // 3. Deploy LinazInsurance
  console.log("Deploying LinazInsurance...");
  const LinazInsurance = await hre.ethers.getContractFactory("LinazInsurance");
  // Assuming Insurance needs the Vault address in constructor
  const insurance = await LinazInsurance.deploy(vaultAddr); 
  await insurance.waitForDeployment();
  console.log("LinazInsurance deployed to:", await insurance.getAddress());

  console.log("\nFull Protocol Deployment Complete!");
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
