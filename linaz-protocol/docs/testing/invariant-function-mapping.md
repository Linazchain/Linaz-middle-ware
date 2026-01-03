# Invariant → Function Mapping

## Invariant 1: Fund Exit Paths
**Enforced by:** All functions
- ✓ `releaseFunds()` - legitimate exit
- ✓ `reverseFunds()` - legitimate exit
- ✓ `wrapAndSend()` - no exit, only entry
- ✓ `freeze()` - no transfer
**Violations:** Any receive/fallback that transfers → BUG

## Invariant 2: Reversal Destination
**Enforced by:** `reverseFunds()`
**Code check:**
```solidity
require(msg.sender == txn.sender);
payable(txn.sender).call{value: txn.amount}
Invariant 3: Release Destination
Enforced by: releaseFunds()
Code check:
payable(txn.recipient).call{value: txn.amount}
Invariant 4: Balance Conservation
Enforced by: All state-changing functions
Test: After every operation, verify balance == sum(LOCKED amounts)
Invariant 5: No Third-Party Redirect
Enforced by: Function signatures contain NO address override params
Invariant 6: State Exclusivity
Enforced by: State checks in release() and reverse()
require(txn.state == LOCKED)
Invariant 7: Frozen Immutability
Enforced by: releaseFunds() checks state != FROZEN
Invariant 8: Sender Authorization
Enforced by:
require(msg.sender == txn.sender)
Invariant 9: Time-Based Safety
Enforced by:
require(block.timestamp < txn.maturityTime)
Invariant 10: Single Execution
Enforced by: State transitions prevent re-entry
