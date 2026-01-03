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
