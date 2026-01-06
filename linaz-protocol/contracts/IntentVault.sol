// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract IntentVault is Ownable {
    uint256 public totalRevenue;
    uint256 public intentCount;

    struct IntentTxn {
        address sender;
        address recipient;
        uint256 amount;
        bytes32 secretHash;
        bool claimed;
        bool reversed;
    }

    mapping(uint256 => IntentTxn) public intents;

    event IntentCreated(
        uint256 indexed intentId,
        address indexed sender,
        address indexed recipient,
        uint256 amount,
        bytes32 secretHash
    );

    event TransactionClaimed(
        uint256 indexed intentId,
        address indexed recipient,
        uint256 amount
    );

    constructor() Ownable(msg.sender) {}

    function _applyRevenueFee(uint256 amount) internal pure returns (uint256) {
        return (amount * 10) / 10000;
    }

    function deposit() external payable {
        uint256 fee = _applyRevenueFee(msg.value);
        totalRevenue += fee;
    }

    function withdrawRevenue() external onlyOwner {
        uint256 amount = totalRevenue;
        totalRevenue = 0;
        payable(owner()).transfer(amount);
    }

    function wrapAndSend(
        address recipient,
        bytes32 secretHash
    ) external payable returns (uint256) {
        require(msg.value > 0, "No value sent");
        require(recipient != address(0), "Invalid recipient");

        uint256 fee = _applyRevenueFee(msg.value);
        uint256 amountAfterFee = msg.value - fee;
        totalRevenue += fee;

        intentCount += 1;
        intents[intentCount] = IntentTxn({
            sender: msg.sender,
            recipient: recipient,
            amount: amountAfterFee,
            secretHash: secretHash,
            claimed: false,
            reversed: false
        });

        emit IntentCreated(
            intentCount,
            msg.sender,
            recipient,
            amountAfterFee,
            secretHash
        );

        return intentCount;
    }

    function claim(uint256 intentId, bytes32 secret) external {
        IntentTxn storage intent = intents[intentId];

        require(!intent.claimed, "Already claimed");
        require(!intent.reversed, "Intent reversed");
        require(intent.recipient == msg.sender, "Not recipient");
        require(
            keccak256(abi.encodePacked(secret)) == intent.secretHash,
            "Invalid intent proof"
        );

        intent.claimed = true;
        payable(intent.recipient).transfer(intent.amount);

        emit TransactionClaimed(intentId, intent.recipient, intent.amount);
    }
}
