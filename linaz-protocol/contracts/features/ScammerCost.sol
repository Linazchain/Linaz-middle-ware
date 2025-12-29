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
