import re

FILES = [
    "contracts/IntentVault.sol",
    "contracts/FloatingCoin.sol",
    "contracts/LinazInsurance.sol"
]

for file in FILES:
    with open(file, "r") as f:
        code = f.read()

    if "RevenueController" in code:
        continue

    code = code.replace(
        "pragma solidity ^0.8.20;",
        "pragma solidity ^0.8.20;\n\nimport \"./RevenueController.sol\";"
    )

    code = code.replace(
        "contract ",
        "contract ",
        1
    )

    insert_point = re.search(r"contract\s+\w+\s*{", code)
    if insert_point:
        idx = insert_point.end()
        code = (
            code[:idx]
            + "\n    RevenueController public revenueController;\n"
            + code[idx:]
        )

    with open(file, "w") as f:
        f.write(code)

print("RevenueController injected.")
