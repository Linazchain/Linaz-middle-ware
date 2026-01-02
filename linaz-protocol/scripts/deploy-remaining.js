import hre from "hardhat";

async function main() {
  console.log("Deploying remaining intelligence contracts...\n");
  
  const contracts = [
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
  
  for (const name of contracts) {
    console.log(`Deploying ${name}...`);
    const Contract = await hre.ethers.getContractFactory(name);
    const contract = await Contract.deploy();
    await contract.waitForDeployment();
    const addr = await contract.getAddress();
    deployed[name] = addr;
    console.log(`✓ ${name}: ${addr}\n`);
    
    // Wait between deployments to avoid nonce issues
    await new Promise(resolve => setTimeout(resolve, 2000));
  }
  
  console.log("\n✅ ALL DEPLOYED!\n");
  console.log("=== Copy these addresses ===");
  console.log(JSON.stringify(deployed, null, 2));
  
  // Save to file
  const fs = await import('fs');
  const existing = fs.readFileSync('DEPLOYED_ADDRESSES.md', 'utf8');
  const newAddresses = Object.entries(deployed)
    .map(([name, addr]) => `- ${name}: \`${addr}\``)
    .join('\n');
  
  fs.writeFileSync('DEPLOYED_ADDRESSES.md', 
    existing + '\n\n### Remaining Intelligence (New Deploy)\n' + newAddresses
  );
  
  console.log("\n📝 Addresses saved to DEPLOYED_ADDRESSES.md");
}

main()
  .then(() => process.exit(0))
  .catch(error => {
    console.error(error);
    process.exit(1);
  });
