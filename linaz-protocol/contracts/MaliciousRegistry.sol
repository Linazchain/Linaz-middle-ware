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
