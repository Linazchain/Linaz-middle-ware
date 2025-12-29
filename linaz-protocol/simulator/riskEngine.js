/**
 * LAYER 3, FEATURE #16
 * Risk Scoring & Recommendation Engine
 */

class RiskEngine {
    
    static calculateRisk(transaction, analysis) {
        let score = 0;
        const factors = [];
        
        // Address age
        if (analysis.recipient.age < 7) {
            score += 20;
            factors.push("New address (<7 days)");
        }
        
        // Contract risks
        if (analysis.recipient.isContract) {
            score += analysis.contract.riskScore;
            factors.push(...analysis.contract.flags);
        }
        
        // Amount-based risk
        if (transaction.amount > 1) {
            score += 15;
            factors.push("Large amount");
        }
        
        // Lineage risks
        if (analysis.lineage.scamScore > 50) {
            score += 30;
            factors.push("Suspicious transaction history");
        }
        
        // Behavioral anomalies
        if (analysis.behavior.deviationScore > 70) {
            score += 25;
            factors.push("Unusual behavior pattern");
        }
        
        return {
            score: Math.min(score, 100),
            factors,
            recommendation: this.getRecommendation(score)
        };
    }
    
    static getRecommendation(score) {
        if (score < 20) return { action: "SAFE", message: "Low risk - proceed normally" };
        if (score < 40) return { action: "CAUTION", message: "Minor risks detected - review carefully" };
        if (score < 60) return { action: "WARNING", message: "Moderate risk - enable protections" };
        if (score < 80) return { action: "DANGER", message: "High risk - maximum protection recommended" };
        return { action: "BLOCK", message: "Critical risk - transaction not recommended" };
    }
}

export default RiskEngine;
