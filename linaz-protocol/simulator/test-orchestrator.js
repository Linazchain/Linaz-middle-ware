import IntelligenceOrchestrator from './IntelligenceOrchestrator.js';

async function testOrchestrator() {
    const orchestrator = new IntelligenceOrchestrator({
        rpc: 'https://rpc-amoy.polygon.technology'
    });
    
    console.log('\n=== TEST 1: Safe Transaction ===');
    const safeTx = {
        sender: '0x1234567890123456789012345678901234567890',
        recipient: '0xabcdefabcdefabcdefabcdefabcdefabcdefabcd',
        amount: 0.05,
        copiedAddress: '0xabcdefabcdefabcdefabcdefabcdefabcdefabcd'
    };
    const result1 = await orchestrator.analyzeTransaction(safeTx);
    console.log('Risk:', result1.riskScore, 'Decision:', result1.decision);
    
    console.log('\n=== TEST 2: Zero Address (Block) ===');
    const riskyTx = {
        sender: '0x1234567890123456789012345678901234567890',
        recipient: '0x0000000000000000000000000000000000000000',
        amount: 10
    };
    const result2 = await orchestrator.analyzeTransaction(riskyTx);
    console.log('Risk:', result2.riskScore, 'Decision:', result2.decision);
}

testOrchestrator().catch(console.error);
