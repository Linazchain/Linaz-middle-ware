import hre from "hardhat";

async function main() {
  console.log("Deploying Intelligence Layer...\n");
  
  const features = [
    "HumanReadableAddress",
    "NameBehaviorBinding", 
    "DestinationConfirmation",
    "CrossChainTrace",
    "TrustClasses",
    "ReputationSystem",
    "EmergencyBrake",
    "DynamicDelay",
    "ScammerCost",
    "KillSwitch"
  ];
  
  const deployed = {};
  
  for (const name of features) {
    const Contract = await hre.ethers.getContractFactory(name);
    const contract = await Contract.deploy();
    await contract.waitForDeployment();
    deployed[name] = await contract.getAddress();
    console.log(`✓ ${name}: ${deployed[name]}`);
  }
  
  console.log("\n✅ All deployed!");
  console.log(JSON.stringify(deployed, null, 2));
}

main().catch(console.error);
