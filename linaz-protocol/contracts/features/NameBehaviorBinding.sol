// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title NameBehaviorBinding
 * @notice LAYER 1, FEATURE #5
 * @dev Links human-readable names to on-chain behavior patterns
 * Alerts user if address behavior diverges from expected
 */
contract NameBehaviorBinding {
    
    struct BehaviorProfile {
        string name;
        address trackedAddress;
        uint256 avgTransactionAmount;
        uint256 transactionCount;
        uint256 lastActiveTime;
        bool isContract;
        string[] expectedBehaviors; // "merchant", "personal", "protocol", etc
        uint256 deviationCount;
    }
    
    mapping(string => BehaviorProfile) public nameProfiles;
    mapping(address => string) public addressToName;
    
    event BehaviorRecorded(string indexed name, address indexed addr, uint256 amount);
    event DeviationDetected(string indexed name, string reason);
    event ProfileCreated(string indexed name, address indexed addr, string[] behaviors);
    
    /**
     * @notice Create behavior profile for a name
     */
    function createProfile(
        string memory name,
        address addr,
        string[] memory expectedBehaviors
    ) external returns (bool) {
        require(bytes(name).length > 0, "Name required");
        require(addr != address(0), "Invalid address");
        require(nameProfiles[name].trackedAddress == address(0), "Profile exists");
        
        nameProfiles[name] = BehaviorProfile({
            name: name,
            trackedAddress: addr,
            avgTransactionAmount: 0,
            transactionCount: 0,
            lastActiveTime: block.timestamp,
            isContract: isContractAddr(addr),
            expectedBehaviors: expectedBehaviors,
            deviationCount: 0
        });
        
        addressToName[addr] = name;
        
        emit ProfileCreated(name, addr, expectedBehaviors);
        return true;
    }
    
    /**
     * @notice Record transaction behavior
     */
    function recordBehavior(
        string memory name,
        uint256 amount
    ) external {
        BehaviorProfile storage profile = nameProfiles[name];
        require(profile.trackedAddress != address(0), "Profile not found");
        
        // Update average
        uint256 totalAmount = (profile.avgTransactionAmount * profile.transactionCount) + amount;
        profile.transactionCount++;
        profile.avgTransactionAmount = totalAmount / profile.transactionCount;
        profile.lastActiveTime = block.timestamp;
        
        // Check for unusual behavior
        if (profile.transactionCount > 5) {
            // Amount 10x higher than average = deviation
            if (amount > profile.avgTransactionAmount * 10) {
                profile.deviationCount++;
                emit DeviationDetected(name, "Unusually large transaction");
            }
        }
        
        emit BehaviorRecorded(name, profile.trackedAddress, amount);
    }
    
    /**
     * @notice Check if behavior matches expected pattern
     */
    function checkBehaviorMatch(
        string memory name,
        string memory observedBehavior
    ) external view returns (bool matches) {
        BehaviorProfile memory profile = nameProfiles[name];
        require(profile.trackedAddress != address(0), "Profile not found");
        
        for (uint i = 0; i < profile.expectedBehaviors.length; i++) {
            if (keccak256(bytes(profile.expectedBehaviors[i])) == keccak256(bytes(observedBehavior))) {
                return true;
            }
        }
        return false;
    }
    
    /**
     * @notice Get behavior deviation score (0-100)
     */
    function getDeviationScore(string memory name) 
        external 
        view 
        returns (uint8) 
    {
        BehaviorProfile memory profile = nameProfiles[name];
        if (profile.transactionCount == 0) return 0;
        
        // Score based on deviation frequency
        uint256 deviationRate = (profile.deviationCount * 100) / profile.transactionCount;
        return uint8(deviationRate > 100 ? 100 : deviationRate);
    }
    
    /**
     * @notice Check if address is inactive (dormant account risk)
     */
    function isInactive(string memory name) 
        external 
        view 
        returns (bool) 
    {
        BehaviorProfile memory profile = nameProfiles[name];
        if (profile.trackedAddress == address(0)) return true;
        
        // Inactive if no activity for 90 days
        return (block.timestamp - profile.lastActiveTime) > 90 days;
    }
    
    function isContractAddr(address addr) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(addr)
        }
        return size > 0;
    }
    
    function getProfile(string memory name) 
        external 
        view 
        returns (BehaviorProfile memory) 
    {
        return nameProfiles[name];
    }
}
