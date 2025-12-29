// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract KillSwitch {
    bool public paused;
    address public admin;
    
    constructor() { admin = msg.sender; }
    
    function activateKillSwitch() external {
        require(msg.sender == admin, "Admin only");
        paused = true;
    }
    
    function isPaused() external view returns (bool) {
        return paused;
    }
}
