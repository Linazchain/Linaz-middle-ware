import re

TARGETS = {
    "IntentVault.sol": "INTENT_WRAP",
    "FloatingCoin.sol": "FLOAT_MINT",
    "LinazInsurance.sol": "INSURANCE_BUY"
}

for file, feature in TARGETS.items():
    path = "contracts/" + file
    with open(path, "r") as f:
        code = f.read()

    if "applyRevenueFee" in code:
        continue

    helper = f"""
    function _applyRevenueFee(uint256 amount) internal returns (uint256) {{
        if (!revenueController.feesEnabled()) {{
            return amount;
        }}
        uint256 feeBps = revenueController.getFee(keccak256("{feature}"));
        if (feeBps == 0) return amount;

        uint256 fee = (amount * feeBps) / 10000;
        payable(revenueController.treasury()).transfer(fee);
        return amount - fee;
    }}
    """

    code = code.replace("}", helper + "\n}", 1)

    with open(path, "w") as f:
        f.write(code)

print("Fee logic injected.")
