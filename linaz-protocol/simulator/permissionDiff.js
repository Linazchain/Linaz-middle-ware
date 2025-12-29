/**
 * LAYER 2, FEATURE #12
 * Permission Diff Analysis
 */

class PermissionDiff {
    
    static analyzePermissions(claimedBehavior, actualABI) {
        const diff = {
            matches: true,
            mismatches: [],
            hiddenFunctions: [],
            riskScore: 0
        };
        
        const declaredFunctions = claimedBehavior.functions || [];
        const actualFunctions = actualABI.filter(item => item.type === 'function');
        
        // Find hidden functions
        actualFunctions.forEach(func => {
            if (!declaredFunctions.includes(func.name)) {
                diff.hiddenFunctions.push(func.name);
                diff.riskScore += 10;
            }
        });
        
        // Check for dangerous undeclared functions
        const dangerous = ['withdraw', 'drain', 'emergencyWithdraw', 'skim'];
        diff.hiddenFunctions.forEach(func => {
            if (dangerous.some(d => func.toLowerCase().includes(d))) {
                diff.mismatches.push(`Undeclared function: ${func}`);
                diff.riskScore += 30;
            }
        });
        
        diff.matches = diff.mismatches.length === 0;
        return diff;
    }
}

export default PermissionDiff;
