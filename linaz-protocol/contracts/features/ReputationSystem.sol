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
