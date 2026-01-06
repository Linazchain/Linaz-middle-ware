// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract FloatingCoin is ERC20, Ownable {
    uint256 public constant REVENUE_FEE = 10; // 0.1% fee
    uint256 public constant FEE = 10; // 0.1%

    constructor() ERC20("FloatingCoin", "FLT") Ownable(msg.sender) {
        _mint(msg.sender, 1000000 * 10**decimals());
    }

    function _applyRevenueFee(uint256 amount) internal pure returns (uint256) {
        return (amount * REVENUE_FEE) / 10000;
    }

    function transfer(address to, uint256 amount) public override returns (bool) {
        uint256 fee = _applyRevenueFee(amount);
        _transfer(_msgSender(), owner(), fee);
        return super.transfer(to, amount - fee);
    }
}
