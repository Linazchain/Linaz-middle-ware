/**
 * LAYER 3, FEATURE #19
 * Cognitive Risk Detection
 */

class CognitiveRisk {
    
    static detectAnomalies(user, transaction, history) {
        const risks = [];
        let score = 0;
        
        // Unusual amount
        if (history.length > 0) {
            const avgAmount = history.reduce((sum, tx) => sum + tx.amount, 0) / history.length;
            if (transaction.amount > avgAmount * 5) {
                score += 30;
                risks.push("Amount 5x higher than average");
            }
        }
        
        // Panic sending (multiple txs in short time)
        const recentTxs = history.filter(tx => Date.now() - tx.timestamp < 3600000);
        if (recentTxs.length > 5) {
            score += 25;
            risks.push("Multiple transactions in 1 hour - possible panic");
        }
        
        // Repeated mistakes
        const reversedCount = history.filter(tx => tx.reversed).length;
        if (reversedCount > 3) {
            score += 20;
            risks.push("Pattern of reversed transactions");
        }
        
        return { score, risks, recommendation: score > 40 ? "PAUSE" : "PROCEED" };
    }
}

export default CognitiveRisk;
