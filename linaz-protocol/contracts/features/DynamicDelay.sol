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
