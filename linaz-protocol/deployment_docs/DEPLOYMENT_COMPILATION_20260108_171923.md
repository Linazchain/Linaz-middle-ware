# 🚀 Linaz Protocol - Deployment Compilation

**Generated:** Thu Jan  8 17:19:23 CAT 2026
**Purpose:** Complete code compilation for mainnet deployment

## ⚠️ CRITICAL: Already Deployed Contracts

**DO NOT REDEPLOY THESE CONTRACTS:**
- **FloatingCoin.sol** - ERC20 Token (likely deployed)
- **IntentVault.sol** - Main Vault Contract (likely deployed)
- **LinazInsurance.sol** - Insurance Module (likely deployed)

**Check before deploying:**
1. Look in scripts/deploy.js for existing addresses
2. Search for '0x' in scripts/ folder
3. Contact original deployer

## 📜 Smart Contracts

### FloatingCoin.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract FloatingCoin is ERC20, ReentrancyGuard {
    uint256 public constant GROWTH_RATE = 1; // 1% per period
    uint256 public constant GROWTH_PERIOD = 30 days;
    uint256 public lastRedemptionWindow;
    uint256 public redeemedInWindow;
    uint256 public constant MAX_WINDOW_REDEEM = 10;
    bool public cooling;
    
    struct Deposit {
        uint256 amount;
        uint256 depositTime;
        uint256 lastClaimTime;
        bool active;
    }
    
    mapping(address => Deposit[]) public deposits;
    
    event Deposited(address indexed user, uint256 amount, uint256 depositId);
    event Redeemed(address indexed user, uint256 amount, uint256 growth);
    
    constructor() ERC20("Predictable ETH", "predETH") {}
    
    function deposit() external payable returns (uint256) {
        require(msg.value > 0, "Must deposit ETH");
        
        uint256 depositId = deposits[msg.sender].length;
        
        deposits[msg.sender].push(Deposit({
            amount: msg.value,
            depositTime: block.timestamp,
            lastClaimTime: block.timestamp,
            active: true
        }));
        
        _mint(msg.sender, msg.value);
        
        emit Deposited(msg.sender, msg.value, depositId);
        
        return depositId;
    }
    
    function calculateGrowth(address user, uint256 depositId) public view returns (uint256) {
        Deposit memory dep = deposits[user][depositId];
        
        if (!dep.active) return 0;
        
        uint256 periodsElapsed = (block.timestamp - dep.depositTime) / GROWTH_PERIOD;
        uint256 growth = (dep.amount * GROWTH_RATE * periodsElapsed) / 100;
        
        return growth;
    }
    
    function redeem(uint256 depositId) external {
        require(depositId < deposits[msg.sender].length, "Invalid deposit");
        Deposit storage dep = deposits[msg.sender][depositId];
        
        require(dep.active, "Deposit already redeemed");
        
        uint256 growth = calculateGrowth(msg.sender, depositId);
        uint256 totalAmount = dep.amount + growth;
        
        require(address(this).balance >= totalAmount, "Insufficient contract balance");
        
        dep.active = false;
        _burn(msg.sender, dep.amount);
        
        (bool success, ) = payable(msg.sender).call{value: totalAmount}("");
        require(success, "Transfer failed");
        
        emit Redeemed(msg.sender, dep.amount, growth);
    }
    
    function getDeposit(address user, uint256 depositId) external view returns (Deposit memory) {
        return deposits[user][depositId];
    }
    
    function getDepositCount(address user) external view returns (uint256) {
        return deposits[user].length;
    }
    
    receive() external payable {}
}

```

### IntentVault.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract IntentVault is ReentrancyGuard {
    enum TransactionState {
        LOCKED,
        CLAIMED,
        REVERSED,
        FROZEN
    }
    
    struct Transaction {
        address sender;
        address recipient;
        bytes32 intentHash;
        uint256 amount;
        uint256 maturityTime;
        TransactionState state;
    }
    
    uint256 public txCounter;
    mapping(uint256 => Transaction) public transactions;
    
    uint256 public constant SMALL_TX_THRESHOLD = 0.1 ether;
    uint256 public constant MATURITY_DELAY = 24 hours;
    
    event TransactionCreated(uint256 indexed txId, address indexed sender, address indexed recipient, uint256 amount);
    event TransactionClaimed(uint256 indexed txId);
    event TransactionReversed(uint256 indexed txId);
    event TransactionFrozen(uint256 indexed txId);
    
    function wrapAndSend(address recipient, bytes32 intentHash) external payable returns (uint256) {
        require(msg.value > 0, "Amount must be greater than 0");
        require(recipient != address(0), "Invalid recipient");
        require(recipient != msg.sender, "Cannot send to yourself");
        
        txCounter++;
        uint256 txId = txCounter;
        
        uint256 maturityTime;
        if (msg.value < SMALL_TX_THRESHOLD) {
            maturityTime = block.timestamp;
        } else {
            maturityTime = block.timestamp + MATURITY_DELAY;
        }
        
        transactions[txId] = Transaction({
            
            sender: msg.sender,
            recipient: recipient,
            amount: msg.value,
            maturityTime: maturityTime,
            state: TransactionState.LOCKED,
            intentHash: intentHash
        });
        
        emit TransactionCreated(txId, msg.sender, recipient, msg.value);
        
        return txId;
    }
    
    function claim(uint256 txId, bytes32 secret) external nonReentrant {
        Transaction storage txn = transactions[txId];
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.recipient, "Only recipient can claim");
        require(block.timestamp >= txn.maturityTime, "Transaction not yet mature");
        require(txn.state == TransactionState.LOCKED, "Invalid state");
        require(keccak256(abi.encodePacked(secret)) == txn.intentHash, "Invalid intent proof");

        txn.state = TransactionState.CLAIMED;
        uint256 amount = txn.amount;
        txn.amount = 0;
        emit TransactionClaimed(txId);

        (bool success, ) = payable(txn.recipient).call{value: amount}("");
        require(success, "Transfer failed");
    }
    function reverse(uint256 txId) external {
        Transaction storage txn = transactions[txId];
        
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.sender, "Only sender can reverse");
        require(block.timestamp < txn.maturityTime, "Cannot reverse after maturity");
        require(txn.state == TransactionState.LOCKED, "Transaction not in LOCKED state");
        
        txn.state = TransactionState.REVERSED;
        
        (bool success, ) = payable(txn.sender).call{value: txn.amount}("");
        require(success, "Transfer failed");
        
        emit TransactionReversed(txId);
    }
    
    function freeze(uint256 txId) external {
        Transaction storage txn = transactions[txId];
        
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.sender, "Only sender can freeze");
        require(
            txn.state == TransactionState.LOCKED,
            "Can only freeze LOCKED transactions"
        );
        
        txn.state = TransactionState.FROZEN;
        
        emit TransactionFrozen(txId);
    }
    
    function getTransaction(uint256 txId) external view returns (Transaction memory) {
        return transactions[txId];
    }
}

```

### LinazInsurance.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "./IntentVault.sol";

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
contract LinazInsurance is ReentrancyGuard {
    IntentVault public vault;
    
    struct Coverage {
        uint256 txId;
        address insured;
        uint256 premium;
        uint256 coverageAmount;
        bool active;
        bool claimed;
    }
    
    uint256 public coverageCounter;
    mapping(uint256 => Coverage) public coverages;
    mapping(uint256 => uint256) public txToCoverage;
    
    uint256 public constant PREMIUM_RATE = 2;
    uint256 public insurancePool;
    
    event CoveragePurchased(uint256 indexed coverageId, uint256 indexed txId, address indexed insured, uint256 premium);
    event ClaimPaid(uint256 indexed coverageId, uint256 amount);
    event PoolFunded(address indexed funder, uint256 amount);
    
    constructor(address _vaultAddress) {
        vault = IntentVault(_vaultAddress);
    }
    
    receive() external payable {
        insurancePool += msg.value;
        emit PoolFunded(msg.sender, msg.value);
    }
    
    function purchaseCoverage(uint256 txId) external payable returns (uint256) {
        IntentVault.Transaction memory txn = vault.getTransaction(txId);
        
        require(txn.sender == msg.sender, "Only sender can purchase coverage");
        require(txn.state == IntentVault.TransactionState.LOCKED, "Transaction must be LOCKED");
        require(txToCoverage[txId] == 0, "Coverage already exists");
        
        uint256 requiredPremium = (txn.amount * PREMIUM_RATE) / 100;
        require(msg.value >= requiredPremium, "Insufficient premium");
        
        coverageCounter++;
        uint256 coverageId = coverageCounter;
        
        insurancePool += msg.value;
        
        coverages[coverageId] = Coverage({
            txId: txId,
            insured: msg.sender,
            premium: msg.value,
            coverageAmount: txn.amount,
            active: true,
            claimed: false
        });
        
        txToCoverage[txId] = coverageId;
        
        emit CoveragePurchased(coverageId, txId, msg.sender, msg.value);
        
        return coverageId;
    }
    
    function claimInsurance(uint256 coverageId) external {
        Coverage storage coverage = coverages[coverageId];
        
        require(coverage.active, "Coverage not active");
        require(!coverage.claimed, "Already claimed");
        require(msg.sender == coverage.insured, "Only insured can claim");
        require(insurancePool >= coverage.coverageAmount, "Insufficient pool funds");
        
        IntentVault.Transaction memory txn = vault.getTransaction(coverage.txId);
        
        
        require(
            txn.state == IntentVault.TransactionState.FROZEN ||
            (block.timestamp > txn.maturityTime + 24 hours && txn.state == IntentVault.TransactionState.LOCKED),
            "Not eligible for insurance claim"
        );
        
        coverage.claimed = true;
        coverage.active = false;
        insurancePool -= coverage.coverageAmount;
        
        coverage.claimed = true;
        coverage.active = false;
        insurancePool -= coverage.coverageAmount;
        (bool success, ) = payable(coverage.insured).call{value: coverage.coverageAmount}("");
        require(success, "Insurance payout failed");
        
        emit ClaimPaid(coverageId, coverage.coverageAmount);
    }
    
    function getCoverage(uint256 coverageId) external view returns (Coverage memory) {
        return coverages[coverageId];
    }
}

```

### MaliciousRegistry.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MaliciousRegistry {
    mapping(address => bool) public blacklisted;
    address public owner;

    constructor() { owner = msg.sender; }

    function blacklist(address _addr) external {
        require(msg.sender == owner, "Only owner");
        blacklisted[_addr] = true;
    }

    function isBlacklisted(address _addr) external view returns (bool) {
        return blacklisted[_addr];
    }
}

```

### CrossChainTrace.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CrossChainTrace {
    struct TraceData {
        address originalSender;
        uint256[] chainPath;
        bytes32 addressDNA;
        uint8 riskScore;
    }
    
    mapping(bytes32 => TraceData) public traces;
    
    function recordTrace(bytes32 txHash, address sender, uint256 chainId, bytes32 dna, uint8 risk) external {
        traces[txHash] = TraceData(sender, new uint256[](0), dna, risk);
        traces[txHash].chainPath.push(chainId);
    }
    
    function getTrace(bytes32 txHash) external view returns (TraceData memory) {
        return traces[txHash];
    }
}

```

### DestinationConfirmation.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title DestinationConfirmation
 * @notice LAYER 1, FEATURE #7
 * @dev Optional confirmation by recipient via signature
 * Critical for high-value transfers
 */
contract DestinationConfirmation {
    
    struct ConfirmationRequest {
        uint256 txId;
        address sender;
        address recipient;
        uint256 amount;
        bool confirmed;
        bytes recipientSignature;
        uint256 requestedAt;
        uint256 confirmedAt;
    }
    
    mapping(uint256 => ConfirmationRequest) public confirmations;
    uint256 public confirmationCounter;
    
    event ConfirmationRequested(uint256 indexed confirmId, uint256 indexed txId, address recipient);
    event ConfirmationReceived(uint256 indexed confirmId, address recipient);
    
    function requestConfirmation(
        uint256 txId,
        address sender,
        address recipient,
        uint256 amount
    ) external returns (uint256) {
        confirmationCounter++;
        
        confirmations[confirmationCounter] = ConfirmationRequest({
            txId: txId,
            sender: sender,
            recipient: recipient,
            amount: amount,
            confirmed: false,
            recipientSignature: "",
            requestedAt: block.timestamp,
            confirmedAt: 0
        });
        
        emit ConfirmationRequested(confirmationCounter, txId, recipient);
        return confirmationCounter;
    }
    
    function confirmReceipt(uint256 confirmId, bytes memory signature) external {
        ConfirmationRequest storage req = confirmations[confirmId];
        require(msg.sender == req.recipient, "Only recipient can confirm");
        require(!req.confirmed, "Already confirmed");
        
        req.confirmed = true;
        req.recipientSignature = signature;
        req.confirmedAt = block.timestamp;
        
        emit ConfirmationReceived(confirmId, msg.sender);
    }
    
    function isConfirmed(uint256 confirmId) external view returns (bool) {
        return confirmations[confirmId].confirmed;
    }
}

```

### DynamicDelay.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * LAYER 3, FEATURE #15
 * Dynamic Delay Assignment
 */
contract DynamicDelay {
    
    function calculateDelay(
        uint8 riskScore,
        uint256 amount,
        address /* recipient */,
        bool /* isContract */
    ) external pure returns (uint256 delay) {
        
        if (riskScore < 20 && amount < 0.1 ether) {
            return 0;
        }
        
        if (riskScore < 40 && amount < 1 ether) {
            return 5 minutes;
        }
        
        if (riskScore < 60) {
            return 30 minutes;
        }
        
        if (riskScore < 80) {
            return 2 hours;
        }
        
        return 24 hours;
    }
}

```

### EmergencyBrake.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract EmergencyBrake {
    struct EmergencyFreeze {
        uint256 txId;
        address initiator;
        string reason;
        uint256 frozenAt;
        bool active;
    }
    
    mapping(uint256 => EmergencyFreeze) public emergencyFreezes;
    
    event EmergencyFreezeActivated(uint256 indexed txId, string reason);
    
    function activateEmergencyBrake(uint256 txId, string memory reason) external returns (bool) {
        require(bytes(reason).length > 0, "Reason required");
        
        emergencyFreezes[txId] = EmergencyFreeze({
            txId: txId,
            initiator: msg.sender,
            reason: reason,
            frozenAt: block.timestamp,
            active: true
        });
        
        emit EmergencyFreezeActivated(txId, reason);
        return true;
    }
    
    function isEmergencyFrozen(uint256 txId) external view returns (bool) {
        return emergencyFreezes[txId].active;
    }
}

```

### HumanReadableAddress.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title HumanReadableAddress (HRA)
 * @notice LAYER 1, FEATURE #4
 */
contract HumanReadableAddress {
    
    struct AddressRecord {
        address owner;
        string name;
        address[] resolvedAddresses;
        uint256 createdAt;
        uint256 lastModified;
        bool verified;
        bytes signature;
    }
    
    mapping(string => AddressRecord) public nameRegistry;
    mapping(address => string[]) public ownedNames;
    mapping(string => uint256) public nameChangeCount;
    
    event NameRegistered(string indexed name, address indexed owner);
    event NameUpdated(string indexed name, address newAddress);
    event NameVerified(string indexed name);
    
    function registerName(string memory name, address[] memory addresses) external returns (bool) {
        require(bytes(name).length > 0 && bytes(name).length <= 32, "Invalid name length");
        require(nameRegistry[name].owner == address(0), "Name taken");
        require(addresses.length > 0, "Need addresses");
        
        nameRegistry[name] = AddressRecord({
            owner: msg.sender,
            name: name,
            resolvedAddresses: addresses,
            createdAt: block.timestamp,
            lastModified: block.timestamp,
            verified: false,
            signature: ""
        });
        
        ownedNames[msg.sender].push(name);
        emit NameRegistered(name, msg.sender);
        return true;
    }
    
    function resolveName(string memory name) external view returns (address[] memory) {
        require(nameRegistry[name].owner != address(0), "Name not found");
        return nameRegistry[name].resolvedAddresses;
    }
    
    function isRecentlyChanged(string memory name) external view returns (bool) {
        AddressRecord memory record = nameRegistry[name];
        if (record.owner == address(0)) return false;
        return (block.timestamp - record.lastModified) < 24 hours;
    }
}

```

### KillSwitch.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract KillSwitch {
    bool public paused;
    address public admin;
    
    constructor() { admin = msg.sender; }
    
    function activateKillSwitch() external {
        require(msg.sender == admin, "Admin only");
        paused = true;
    }
    
    function isPaused() external view returns (bool) {
        return paused;
    }
}

```

### NameBehaviorBinding.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title NameBehaviorBinding
 * @notice LAYER 1, FEATURE #5
 * @dev Links human-readable names to on-chain behavior patterns
 * Alerts user if address behavior diverges from expected
 */
contract NameBehaviorBinding {
    
    struct BehaviorProfile {
        string name;
        address trackedAddress;
        uint256 avgTransactionAmount;
        uint256 transactionCount;
        uint256 lastActiveTime;
        bool isContract;
        string[] expectedBehaviors; // "merchant", "personal", "protocol", etc
        uint256 deviationCount;
    }
    
    mapping(string => BehaviorProfile) public nameProfiles;
    mapping(address => string) public addressToName;
    
    event BehaviorRecorded(string indexed name, address indexed addr, uint256 amount);
    event DeviationDetected(string indexed name, string reason);
    event ProfileCreated(string indexed name, address indexed addr, string[] behaviors);
    
    /**
     * @notice Create behavior profile for a name
     */
    function createProfile(
        string memory name,
        address addr,
        string[] memory expectedBehaviors
    ) external returns (bool) {
        require(bytes(name).length > 0, "Name required");
        require(addr != address(0), "Invalid address");
        require(nameProfiles[name].trackedAddress == address(0), "Profile exists");
        
        nameProfiles[name] = BehaviorProfile({
            name: name,
            trackedAddress: addr,
            avgTransactionAmount: 0,
            transactionCount: 0,
            lastActiveTime: block.timestamp,
            isContract: isContractAddr(addr),
            expectedBehaviors: expectedBehaviors,
            deviationCount: 0
        });
        
        addressToName[addr] = name;
        
        emit ProfileCreated(name, addr, expectedBehaviors);
        return true;
    }
    
    /**
     * @notice Record transaction behavior
     */
    function recordBehavior(
        string memory name,
        uint256 amount
    ) external {
        BehaviorProfile storage profile = nameProfiles[name];
        require(profile.trackedAddress != address(0), "Profile not found");
        
        // Update average
        uint256 totalAmount = (profile.avgTransactionAmount * profile.transactionCount) + amount;
        profile.transactionCount++;
        profile.avgTransactionAmount = totalAmount / profile.transactionCount;
        profile.lastActiveTime = block.timestamp;
        
        // Check for unusual behavior
        if (profile.transactionCount > 5) {
            // Amount 10x higher than average = deviation
            if (amount > profile.avgTransactionAmount * 10) {
                profile.deviationCount++;
                emit DeviationDetected(name, "Unusually large transaction");
            }
        }
        
        emit BehaviorRecorded(name, profile.trackedAddress, amount);
    }
    
    /**
     * @notice Check if behavior matches expected pattern
     */
    function checkBehaviorMatch(
        string memory name,
        string memory observedBehavior
    ) external view returns (bool matches) {
        BehaviorProfile memory profile = nameProfiles[name];
        require(profile.trackedAddress != address(0), "Profile not found");
        
        for (uint i = 0; i < profile.expectedBehaviors.length; i++) {
            if (keccak256(bytes(profile.expectedBehaviors[i])) == keccak256(bytes(observedBehavior))) {
                return true;
            }
        }
        return false;
    }
    
    /**
     * @notice Get behavior deviation score (0-100)
     */
    function getDeviationScore(string memory name) 
        external 
        view 
        returns (uint8) 
    {
        BehaviorProfile memory profile = nameProfiles[name];
        if (profile.transactionCount == 0) return 0;
        
        // Score based on deviation frequency
        uint256 deviationRate = (profile.deviationCount * 100) / profile.transactionCount;
        return uint8(deviationRate > 100 ? 100 : deviationRate);
    }
    
    /**
     * @notice Check if address is inactive (dormant account risk)
     */
    function isInactive(string memory name) 
        external 
        view 
        returns (bool) 
    {
        BehaviorProfile memory profile = nameProfiles[name];
        if (profile.trackedAddress == address(0)) return true;
        
        // Inactive if no activity for 90 days
        return (block.timestamp - profile.lastActiveTime) > 90 days;
    }
    
    function isContractAddr(address addr) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(addr)
        }
        return size > 0;
    }
    
    function getProfile(string memory name) 
        external 
        view 
        returns (BehaviorProfile memory) 
    {
        return nameProfiles[name];
    }
}

```

### ReputationSystem.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ReputationSystem {
    struct Reputation {
        uint256 longevity;
        uint256 compliantTxs;
        uint256 disputes;
        uint256 reversals;
        uint256 score;
    }
    
    mapping(address => Reputation) public reputations;
    
    function recordCompliance(address addr) external {
        reputations[addr].compliantTxs++;
        updateScore(addr);
    }
    
    function recordDispute(address addr) external {
        reputations[addr].disputes++;
        updateScore(addr);
    }
    
    function updateScore(address addr) internal {
        Reputation storage rep = reputations[addr];
        uint256 score = 50;
        
        if (rep.compliantTxs > 10) score += 20;
        if (rep.disputes > 0) score -= rep.disputes * 5;
        if (rep.reversals > 3) score -= 15;
        
        rep.score = score > 100 ? 100 : score;
    }
    
    function getReputation(address addr) external view returns (uint256) {
        return reputations[addr].score;
    }
}

```

### ScammerCost.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ScammerCost {
    mapping(address => uint256) public penaltyMultiplier;
    
    function increaseCost(address addr) external {
        penaltyMultiplier[addr] += 1;
    }
    
    function calculateFee(address addr, uint256 baseFee) external view returns (uint256) {
        return baseFee * (1 + penaltyMultiplier[addr]);
    }
}

```

### TrustClasses.sol

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TrustClasses {
    enum TrustClass { SELF, KNOWN, MERCHANT, PROTOCOL, UNKNOWN, HIGH_RISK }
    
    mapping(address => TrustClass) public trustClass;
    mapping(address => address[]) public knownAddresses;
    
    function setTrustClass(address addr, TrustClass class) external {
        trustClass[addr] = class;
    }
    
    function addKnownAddress(address known) external {
        knownAddresses[msg.sender].push(known);
        if (trustClass[known] == TrustClass.UNKNOWN) {
            trustClass[known] = TrustClass.KNOWN;
        }
    }
    
    function getTrustClass(address addr) external view returns (TrustClass) {
        return trustClass[addr];
    }
}

```

## 🚀 Deployment Scripts

### deploy-all.js

```javascript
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

```

### deploy-intelligence.js

```javascript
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

```

### deploy-remaining.js

```javascript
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

```

### deploy.js

```javascript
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

```

### deploy_linked_system.cjs

```javascript
const { ethers } = require("hardhat");

async function main() {
    const [deployer] = await ethers.getSigners();
    console.log("🚀 Deploying Linaz Trinity with account:", deployer.address);
    console.log("Balance:", (await ethers.provider.getBalance(deployer.address)).toString());

    // 1. Deploy IntentVault
    const IntentVault = await ethers.getContractFactory("IntentVault");
    const vault = await IntentVault.deploy();
    await vault.waitForDeployment();
    const vaultAddr = await vault.getAddress();
    console.log("✅ IntentVault deployed to:", vaultAddr);

    // 2. Deploy FloatingCoin
    const FloatingCoin = await ethers.getContractFactory("FloatingCoin");
    const coin = await FloatingCoin.deploy();
    await coin.waitForDeployment();
    const coinAddr = await coin.getAddress();
    console.log("✅ FloatingCoin deployed to:", coinAddr);

    // 3. Deploy LinazInsurance (Linked to Vault)
    const LinazInsurance = await ethers.getContractFactory("LinazInsurance");
    // Passing vault address to constructor
    const insurance = await LinazInsurance.deploy(vaultAddr);
    await insurance.waitForDeployment();
    const insuranceAddr = await insurance.getAddress();
    console.log("✅ LinazInsurance deployed to:", insuranceAddr);

    console.log("\n--- DEPLOYMENT SUMMARY ---");
    console.log(JSON.stringify({
        vault: vaultAddr,
        coin: coinAddr,
        insurance: insuranceAddr
    }, null, 2));
}

main().catch(console.error);

```

## ⚙️ Configuration Files

### package.json
```json
{
  "name": "linaz-protocol",
  "version": "1.0.0",
  "description": "Linaz Protocol - Human-Centric Transaction Safety Layer",
  "type": "module",
  "scripts": {
    "test": "hardhat test",
    "compile": "hardhat compile",
    "deploy": "hardhat run scripts/deploy.js"
  },
  "keywords": [
    "blockchain",
    "ethereum",
    "polygon",
    "defi"
  ],
  "author": "",
  "license": "MIT",
  "devDependencies": {
    "@chainlink/contracts": "^1.5.0",
    "@nomicfoundation/hardhat-chai-matchers": "^2.0.0",
    "@nomicfoundation/hardhat-ethers": "^3.0.0",
    "@nomicfoundation/hardhat-ignition": "^0.15.16",
    "@nomicfoundation/hardhat-ignition-ethers": "^0.15.17",
    "@nomicfoundation/hardhat-network-helpers": "^1.1.2",
    "@nomicfoundation/hardhat-toolbox": "^5.0.0",
    "@nomicfoundation/hardhat-verify": "^2.0.0",
    "@nomicfoundation/ignition-core": "^0.15.15",
    "@openzeppelin/contracts": "^5.0.0",
    "@openzeppelin/contracts-upgradeable": "^5.0.0",
    "@typechain/ethers-v6": "^0.5.0",
    "@typechain/hardhat": "^9.0.0",
    "@types/mocha": "^10.0.10",
    "@uniswap/v3-core": "^1.0.1",
    "@uniswap/v3-periphery": "^1.4.4",
    "chai": "^4.3.10",
    "dotenv": "^16.3.1",
    "ethers": "^6.9.0",
    "hardhat": "^2.19.0",
    "hardhat-gas-reporter": "^1.0.9",
    "prettier": "^3.1.0",
    "prettier-plugin-solidity": "^1.2.0",
    "solhint": "^4.0.0",
    "solidity-coverage": "^0.8.5",
    "ts-node": "^10.9.2",
    "typechain": "^8.3.2",
    "typescript": "^5.9.3"
  },
  "dependencies": {
    "@maticnetwork/maticjs": "^3.9.6",
    "@maticnetwork/maticjs-ethers": "^1.1.0",
    "alchemy-sdk": "^3.0.0",
    "axios": "^1.6.0",
    "bcryptjs": "^2.4.3",
    "bignumber.js": "^9.3.1",
    "bullmq": "^5.66.3",
    "cors": "^2.8.5",
    "dayjs": "^1.11.10",
    "express": "^4.18.2",
    "ioredis": "^5.3.0",
    "jsonwebtoken": "^9.0.2",
    "socket.io": "^4.8.3",
    "uuid": "^9.0.1",
    "validator": "^13.15.26",
    "web3": "^4.3.0",
    "winston": "^3.11.0",
    "ws": "^8.15.0"
  }
}

```

### hardhat.config.cjs
```javascript
require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

module.exports = {
  solidity: "0.8.24",
  networks: {
    hardhat: {
      // Forking disabled for local logic testing
    },
    amoy: {
      url: "https://rpc-amoy.polygon.technology",
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : []
    }
  }
};

```

## 📊 Summary

```
Total contracts: 14
Total deployment scripts: 5
Document lines: 1230
Document size: 35.1084 KB
```
