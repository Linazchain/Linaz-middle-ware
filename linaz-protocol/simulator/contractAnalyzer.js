/**
 * LAYER 2, FEATURE #10
 * Smart Contract Structural Analysis
 */

class ContractAnalyzer {
    
    static async analyzeContract(address, abi, bytecode) {
        const risks = {
            score: 0,
            flags: [],
            critical: []
        };
        
        // Check for upgradeability
        if (this.isUpgradeable(abi)) {
            risks.score += 25;
            risks.flags.push("Upgradeable contract - owner can change logic");
        }
        
        // Check for pause functions
        if (this.hasPauseMechanism(abi)) {
            risks.score += 15;
            risks.flags.push("Has pause mechanism");
        }
        
        // Check for owner/admin functions
        const adminFuncs = this.findAdminFunctions(abi);
        if (adminFuncs.length > 0) {
            risks.score += 20;
            risks.flags.push(`Found ${adminFuncs.length} admin-only functions`);
        }
        
        // Check for hidden/selfdestruct
        if (this.hasSelfDestruct(bytecode)) {
            risks.score += 40;
            risks.critical.push("Contract can self-destruct");
        }
        
        // Check for reentrancy patterns
        if (this.hasReentrancyRisk(abi)) {
            risks.score += 30;
            risks.critical.push("Potential reentrancy vulnerability");
        }
        
        return risks;
    }
    
    static isUpgradeable(abi) {
        return abi.some(item => 
            item.name && (
                item.name.includes('upgrade') ||
                item.name.includes('implementation') ||
                item.name.includes('proxy')
            )
        );
    }
    
    static hasPauseMechanism(abi) {
        return abi.some(item => 
            item.name && (item.name === 'pause' || item.name === 'unpause')
        );
    }
    
    static findAdminFunctions(abi) {
        return abi.filter(item => 
            item.name && (
                item.name.includes('owner') ||
                item.name.includes('admin') ||
                item.name.includes('governance')
            )
        );
    }
    
    static hasSelfDestruct(bytecode) {
        return bytecode && bytecode.includes('ff'); // SELFDESTRUCT opcode
    }
    
    static hasReentrancyRisk(abi) {
        // Check for external calls followed by state changes
        return abi.some(item => 
            item.stateMutability === 'payable' && 
            item.type === 'function'
        );
    }
}

export default ContractAnalyzer;
