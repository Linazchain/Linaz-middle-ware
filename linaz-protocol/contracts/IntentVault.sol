// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract IntentVault is ReentrancyGuard {
    enum TransactionState {
        LOCKED,
        CLAIMED,
        REVERSED,
        FROZEN
    }
    
    struct Transaction {
        address sender;
        address recipient;
        bytes32 intentHash;
        uint256 amount;
        uint256 maturityTime;
        TransactionState state;
    }
    
    uint256 public txCounter;
    mapping(uint256 => Transaction) public transactions;
    
    uint256 public constant SMALL_TX_THRESHOLD = 0.1 ether;
    uint256 public constant MATURITY_DELAY = 24 hours;
    
    event TransactionCreated(uint256 indexed txId, address indexed sender, address indexed recipient, uint256 amount);
    event TransactionClaimed(uint256 indexed txId);
    event TransactionReversed(uint256 indexed txId);
    event TransactionFrozen(uint256 indexed txId);
    
    function wrapAndSend(address recipient, bytes32 intentHash) external payable returns (uint256) {
        require(msg.value > 0, "Amount must be greater than 0");
        require(recipient != address(0), "Invalid recipient");
        require(recipient != msg.sender, "Cannot send to yourself");
        
        txCounter++;
        uint256 txId = txCounter;
        
        uint256 maturityTime;
        if (msg.value < SMALL_TX_THRESHOLD) {
            maturityTime = block.timestamp;
        } else {
            maturityTime = block.timestamp + MATURITY_DELAY;
        }
        
        transactions[txId] = Transaction({
            
            sender: msg.sender,
            recipient: recipient,
            amount: msg.value,
            maturityTime: maturityTime,
            state: TransactionState.LOCKED,
            intentHash: intentHash
        });
        
        emit TransactionCreated(txId, msg.sender, recipient, msg.value);
        
        return txId;
    }
    
    function claim(uint256 txId, bytes32 secret) external nonReentrant {
        Transaction storage txn = transactions[txId];
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.recipient, "Only recipient can claim");
        require(block.timestamp >= txn.maturityTime, "Transaction not yet mature");
        require(txn.state == TransactionState.LOCKED, "Invalid state");
        require(keccak256(abi.encodePacked(secret)) == txn.intentHash, "Invalid intent proof");

        txn.state = TransactionState.CLAIMED;
        uint256 amount = txn.amount;
        txn.amount = 0;
        emit TransactionClaimed(txId);

        (bool success, ) = payable(txn.recipient).call{value: amount}("");
        require(success, "Transfer failed");
    }
    function reverse(uint256 txId) external {
        Transaction storage txn = transactions[txId];
        
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.sender, "Only sender can reverse");
        require(block.timestamp < txn.maturityTime, "Cannot reverse after maturity");
        require(txn.state == TransactionState.LOCKED, "Transaction not in LOCKED state");
        
        txn.state = TransactionState.REVERSED;
        
        (bool success, ) = payable(txn.sender).call{value: txn.amount}("");
        require(success, "Transfer failed");
        
        emit TransactionReversed(txId);
    }
    
    function freeze(uint256 txId) external {
        Transaction storage txn = transactions[txId];
        
        require(txn.amount > 0, "Transaction does not exist");
        require(msg.sender == txn.sender, "Only sender can freeze");
        require(
            txn.state == TransactionState.LOCKED,
            "Can only freeze LOCKED transactions"
        );
        
        txn.state = TransactionState.FROZEN;
        
        emit TransactionFrozen(txId);
    }
    
    function getTransaction(uint256 txId) external view returns (Transaction memory) {
        return transactions[txId];
    }
}
