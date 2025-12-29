// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract EmergencyBrake {
    struct EmergencyFreeze {
        uint256 txId;
        address initiator;
        string reason;
        uint256 frozenAt;
        bool active;
    }
    
    mapping(uint256 => EmergencyFreeze) public emergencyFreezes;
    
    event EmergencyFreezeActivated(uint256 indexed txId, string reason);
    
    function activateEmergencyBrake(uint256 txId, string memory reason) external returns (bool) {
        require(bytes(reason).length > 0, "Reason required");
        
        emergencyFreezes[txId] = EmergencyFreeze({
            txId: txId,
            initiator: msg.sender,
            reason: reason,
            frozenAt: block.timestamp,
            active: true
        });
        
        emit EmergencyFreezeActivated(txId, reason);
        return true;
    }
    
    function isEmergencyFrozen(uint256 txId) external view returns (bool) {
        return emergencyFreezes[txId].active;
    }
}
