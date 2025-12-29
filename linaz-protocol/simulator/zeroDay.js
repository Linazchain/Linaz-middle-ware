class ZeroDay {
    static detect(tx, patterns) {
        const anomalies = [];
        
        if (tx.gasPrice > patterns.avgGas * 3) anomalies.push("Unusual gas");
        if (tx.data.length > 10000) anomalies.push("Large calldata");
        
        return { detected: anomalies.length > 0, anomalies };
    }
}

export default ZeroDay;
