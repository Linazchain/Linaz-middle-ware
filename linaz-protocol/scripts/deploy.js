import hre from "hardhat";

async function main() {
  console.log("Deploying IntentVault to Polygon Amoy...");
  
  const IntentVault = await hre.ethers.getContractFactory("IntentVault");
  const vault = await IntentVault.deploy();
  
  await vault.waitForDeployment();
  const address = await vault.getAddress();
  
  console.log("IntentVault deployed to:", address);
  console.log("Save this address!");
  
  // Wait for block confirmations
  console.log("Waiting for block confirmations...");
  await vault.deploymentTransaction().wait(5);
  
  console.log("Deployment complete!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
