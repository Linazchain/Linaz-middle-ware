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
