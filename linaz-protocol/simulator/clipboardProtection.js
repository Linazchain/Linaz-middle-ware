/**
 * LAYER 1, FEATURE #6
 * Clipboard & Paste Protection
 * Detects typosquatting and paste attacks
 */

class ClipboardProtection {
    
    /**
     * Check for address similarity (typosquatting)
     */
    static checkAddressSimilarity(intended, pasted) {
        if (intended === pasted) return { safe: true, score: 0 };
        
        const diff = this.levenshteinDistance(intended, pasted);
        const similarity = 1 - (diff / Math.max(intended.length, pasted.length));
        
        // Very similar but not exact = suspicious
        if (similarity > 0.85 && similarity < 1.0) {
            return {
                safe: false,
                score: 90,
                reason: "Address very similar but not exact - possible typosquatting"
            };
        }
        
        return { safe: true, score: 0 };
    }
    
    /**
     * Detect clipboard replacement attack
     */
    static detectClipboardAttack(originalCopied, actualPasted, timeDiff) {
        // If addresses don't match and paste happened quickly
        if (originalCopied !== actualPasted && timeDiff < 2000) {
            return {
                detected: true,
                risk: 95,
                reason: "Clipboard content changed between copy and paste"
            };
        }
        
        return { detected: false, risk: 0 };
    }
    
    /**
     * Check for known malicious patterns
     */
    static checkMaliciousPatterns(address) {
        const patterns = [
            /^0x0+$/, // All zeros
            /^0xdead/i, // Dead address patterns
            /^0x000000000000/i // Burn patterns
        ];
        
        for (let pattern of patterns) {
            if (pattern.test(address)) {
                return {
                    malicious: true,
                    reason: "Known malicious pattern detected"
                };
            }
        }
        
        return { malicious: false };
    }
    
    /**
     * Levenshtein distance for similarity check
     */
    static levenshteinDistance(a, b) {
        const matrix = [];
        
        for (let i = 0; i <= b.length; i++) {
            matrix[i] = [i];
        }
        
        for (let j = 0; j <= a.length; j++) {
            matrix[0][j] = j;
        }
        
        for (let i = 1; i <= b.length; i++) {
            for (let j = 1; j <= a.length; j++) {
                if (b.charAt(i - 1) === a.charAt(j - 1)) {
                    matrix[i][j] = matrix[i - 1][j - 1];
                } else {
                    matrix[i][j] = Math.min(
                        matrix[i - 1][j - 1] + 1,
                        matrix[i][j - 1] + 1,
                        matrix[i - 1][j] + 1
                    );
                }
            }
        }
        
        return matrix[b.length][a.length];
    }
}

export default ClipboardProtection;
