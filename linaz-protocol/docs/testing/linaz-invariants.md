# LINAZ PROTOCOL INVARIANTS

## Core Safety Invariants

### Invariant 1: Fund Exit Paths
**Law:** Funds can ONLY exit the wrapper via `releaseFunds()` or `reverseFunds()`

**Functions that must enforce:**
- `releaseFunds()` - only valid exit to recipient
- `reverseFunds()` - only valid exit to sender
- No other function transfers ETH

**Test:** Any other function attempting ETH transfer → MUST REVERT

---

### Invariant 2: Reversal Destination
**Law:** Reversed funds ALWAYS go to the original sender

**Functions:**
- `reverseFunds()` must send to `transaction.sender`

**Test:** 
- Attempt to reverse to different address → MUST FAIL
- `msg.sender != transaction.sender` → MUST REVERT

---

### Invariant 3: Release Destination
**Law:** Released funds ALWAYS go to the intended recipient

**Functions:**
- `releaseFunds()` must send to `transaction.recipient`

**Test:**
- Funds must arrive at exactly `transaction.recipient`
- No intermediate redirects allowed

---

### Invariant 4: Balance Conservation
**Law:** Contract balance = sum of all LOCKED transaction amounts

**Test:**
SUM(transactions[i].amount WHERE state == LOCKED) == address(this).balance
**Violation conditions:**
- ETH appears from nowhere → BUG
- ETH disappears → BUG
- Balance mismatch after any operation → BUG

---

### Invariant 5: No Third-Party Redirect
**Law:** No function allows third parties to redirect funds

**Test:**
- Only sender can reverse (to sender)
- Anyone can release (but only to recipient)
- No function parameter allows address override

---

### Invariant 6: State Exclusivity
**Law:** A transaction CANNOT be both released AND reversed

**Test:**
- If state == RELEASED → reverse() MUST REVERT
- If state == REVERSED → release() MUST REVERT
- State transitions are one-way only

---

### Invariant 7: Frozen Immutability
**Law:** Frozen funds CANNOT be spent by recipient

**Test:**
- If state == FROZEN → release() MUST REVERT
- Freeze is terminal until unfrozen
- No backdoor unfreeze

---

### Invariant 8: Sender Authorization
**Law:** Only original sender can reverse or freeze their transaction

**Test:**
reverseFunds(txId): msg.sender == transactions[txId].sender
freezeFunds(txId): msg.sender == transactions[txId].sender
---

### Invariant 9: Time-Based Safety
**Law:** Reversal only possible BEFORE maturity time

**Test:**
- `block.timestamp < maturityTime` → reverse allowed
- `block.timestamp >= maturityTime` → reverse MUST REVERT

---

### Invariant 10: Single Execution
**Law:** Each transaction can only be claimed/reversed ONCE

**Test:**
- Second call to release() → MUST REVERT
- Second call to reverse() → MUST REVERT
- State prevents re-execution
