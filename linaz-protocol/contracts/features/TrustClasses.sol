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
