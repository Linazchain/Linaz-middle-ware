# Linaz Protocol - Deployment Summary

## Network: Polygon Amoy Testnet

### Deployed Contracts

| Contract | Address | Explorer |
|----------|---------|----------|
| IntentVault | `0xCa6859Fa4d20b45679D49deEFa11a664A069A435` | [View](https://amoy.polygonscan.com/address/0xCa6859Fa4d20b45679D49deEFa11a664A069A435) |
| LinazInsurance | `0xc4133AB61f591eaEa92D886Ab12a84d7D76D16a0` | [View](https://amoy.polygonscan.com/address/0xc4133AB61f591eaEa92D886Ab12a84d7D76D16a0) |
| FloatingCoin (predETH) | `0x9C5Ea585D4A302EA1F61C42891873b354e8302C0` | [View](https://amoy.polygonscan.com/address/0x9C5Ea585D4A302EA1F61C42891873b354e8302C0) |

## Features Live

### ✅ IntentVault
- Wrap & Send with undo protection
- 10-minute maturity window for large transactions
- Reverse (undo) before maturity
- Claim after maturity
- Freeze for compliance

### ✅ LinazInsurance
- 2% premium coverage
- Protection against frozen transactions
- 24-hour grace period coverage
- Automatic payouts

### ✅ FloatingCoin (predETH)
- Predictable 1% monthly growth
- Deposit ETH → mint predETH
- Redeem with accrued growth
- ERC20 compatible

## Test Coverage
- 26/26 tests passing
- Full integration testing complete

## Frontend
Located in `frontend/index.html`

## Next Steps
- Update frontend with new contracts
- Add cross-chain functionality
- Risk token marketplace
- Enhanced UX
