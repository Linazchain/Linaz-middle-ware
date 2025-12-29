class ThreatIntelligence {
    static sharedThreats = new Map();
    
    static reportThreat(address, type, severity) {
        const key = address.toLowerCase();
        if (!this.sharedThreats.has(key)) {
            this.sharedThreats.set(key, []);
        }
        this.sharedThreats.get(key).push({ type, severity, time: Date.now() });
    }
    
    static checkThreat(address) {
        const threats = this.sharedThreats.get(address.toLowerCase()) || [];
        return { flagged: threats.length > 0, threats };
    }
}

export default ThreatIntelligence;
