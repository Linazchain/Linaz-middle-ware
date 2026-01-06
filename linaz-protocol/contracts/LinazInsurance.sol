// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract LinazInsurance is Ownable {
    uint256 public constant PREMIUM = 100 wei;

    constructor() Ownable(msg.sender) {}

    function payPremium() external payable {
        require(msg.value >= PREMIUM, "Insufficient premium");
    }
}
