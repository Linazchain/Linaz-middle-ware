// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract RevenueController is Ownable {
    mapping(address => uint256) public revenue;

    constructor() Ownable(msg.sender) {}

    function _applyRevenueFee(uint256 amount) internal pure returns (uint256) {
        return (amount * 10) / 10000;
    }

    function collectRevenue() external payable {
        uint256 fee = _applyRevenueFee(msg.value);
        revenue[msg.sender] += fee;
    }

    function withdraw() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}
