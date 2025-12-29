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
