# INCIDENT RESPONSE PLAYBOOK

## Emergency Contacts
- **Deployer:** 0x1a09f5DF7aDF4299B7b9ac35ED049ee952C717ad
- **KillSwitch Admin:** 0x1a09f5DF7aDF4299B7b9ac35ED049ee952C717ad

## Emergency Actions

### 1. ACTIVATE KILLSWITCH
**When:** Critical vulnerability discovered
**Who:** KillSwitch admin
**Command:**
```bash
npx hardhat run --network polygon scripts/emergency_pause.cjs
```

### 2. FREEZE SPECIFIC TRANSACTION
**When:** Suspicious transaction detected
**Who:** Transaction sender
**Via:** Call `freeze(txId)` on IntentVault

### 3. EMERGENCY BRAKE
**When:** Individual transaction needs immediate stop
**Who:** Anyone (publicly callable)
**Via:** Call `activateEmergencyBrake(txId, reason)`

## Monitoring Checklist
- [ ] FloatingCoin backing ratio > 100%
- [ ] Insurance pool > 0
- [ ] No stuck transactions
- [ ] KillSwitch not paused (unless intentional)

## Recovery Procedures
1. Identify issue
2. Assess scope
3. Activate appropriate emergency measure
4. Communicate with users
5. Deploy fix if needed (requires new contracts - immutable)
6. Resume operations

---
Generated: 2026-01-09T08:12:25.784Z
