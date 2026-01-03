// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract FloatingCoin is ERC20, ReentrancyGuard {
    uint256 public constant GROWTH_RATE = 1; // 1% per period
    uint256 public constant GROWTH_PERIOD = 30 days;
    uint256 public lastRedemptionWindow;
    uint256 public redeemedInWindow;
    uint256 public constant MAX_WINDOW_REDEEM = 10;
    bool public cooling;
    
    struct Deposit {
        uint256 amount;
        uint256 depositTime;
        uint256 lastClaimTime;
        bool active;
    }
    
    mapping(address => Deposit[]) public deposits;
    
    event Deposited(address indexed user, uint256 amount, uint256 depositId);
    event Redeemed(address indexed user, uint256 amount, uint256 growth);
    
    constructor() ERC20("Predictable ETH", "predETH") {}
    
    function deposit() external payable returns (uint256) {
        require(msg.value > 0, "Must deposit ETH");
        
        uint256 depositId = deposits[msg.sender].length;
        
        deposits[msg.sender].push(Deposit({
            amount: msg.value,
            depositTime: block.timestamp,
            lastClaimTime: block.timestamp,
            active: true
        }));
        
        _mint(msg.sender, msg.value);
        
        emit Deposited(msg.sender, msg.value, depositId);
        
        return depositId;
    }
    
    function calculateGrowth(address user, uint256 depositId) public view returns (uint256) {
        Deposit memory dep = deposits[user][depositId];
        
        if (!dep.active) return 0;
        
        uint256 periodsElapsed = (block.timestamp - dep.depositTime) / GROWTH_PERIOD;
        uint256 growth = (dep.amount * GROWTH_RATE * periodsElapsed) / 100;
        
        return growth;
    }
    
    function redeem(uint256 depositId) external {
        require(depositId < deposits[msg.sender].length, "Invalid deposit");
        Deposit storage dep = deposits[msg.sender][depositId];
        
        require(dep.active, "Deposit already redeemed");
        
        uint256 growth = calculateGrowth(msg.sender, depositId);
        uint256 totalAmount = dep.amount + growth;
        
        require(address(this).balance >= totalAmount, "Insufficient contract balance");
        
        dep.active = false;
        _burn(msg.sender, dep.amount);
        
        (bool success, ) = payable(msg.sender).call{value: totalAmount}("");
        require(success, "Transfer failed");
        
        emit Redeemed(msg.sender, dep.amount, growth);
    }
    
    function getDeposit(address user, uint256 depositId) external view returns (Deposit memory) {
        return deposits[user][depositId];
    }
    
    function getDepositCount(address user) external view returns (uint256) {
        return deposits[user].length;
    }
    
    receive() external payable {}
}
