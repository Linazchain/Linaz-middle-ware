// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract LinazNameRegistry is Ownable {
    struct NameRecord {
        address owner;
        string name;
    }

    mapping(bytes32 => NameRecord) private records;
    mapping(address => bytes32) private reverse;

    event NameRegistered(string name, address indexed owner);
    event NameTransferred(string name, address indexed from, address indexed to);

    constructor() Ownable(msg.sender) {}

    function _normalize(string memory input) internal pure returns (bytes32) {
        bytes memory b = bytes(input);
        require(b.length >= 4 && b.length <= 32, "Invalid length");

        bytes memory out = new bytes(b.length);
        for (uint i = 0; i < b.length; i++) {
            bytes1 c = b[i];
            require(
                (c >= 0x61 && c <= 0x7A) || // a-z
                (c >= 0x30 && c <= 0x39) || // 0-9
                (c == 0x2D),               // -
                "Invalid character"
            );
            out[i] = c;
        }

        require(out[0] != 0x2D && out[out.length-1] != 0x2D, "Invalid dash");
        return keccak256(out);
    }

    function register(string calldata name) external {
        bytes32 hash = _normalize(name);
        require(records[hash].owner == address(0), "Name taken");
        require(reverse[msg.sender] == bytes32(0), "Address already named");

        records[hash] = NameRecord(msg.sender, name);
        reverse[msg.sender] = hash;

        emit NameRegistered(name, msg.sender);
    }

    function resolve(string calldata name) external view returns (address) {
        bytes32 hash = _normalize(name);
        return records[hash].owner;
    }

    function reverseResolve(address user) external view returns (string memory) {
        bytes32 hash = reverse[user];
        require(hash != bytes32(0), "No name");
        return records[hash].name;
    }

    function transferName(address to) external {
        bytes32 hash = reverse[msg.sender];
        require(hash != bytes32(0), "No name");
        require(reverse[to] == bytes32(0), "Recipient already named");

        records[hash].owner = to;
        reverse[to] = hash;
        reverse[msg.sender] = bytes32(0);

        emit NameTransferred(records[hash].name, msg.sender, to);
    }
}
