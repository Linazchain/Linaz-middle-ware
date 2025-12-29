// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title DestinationConfirmation
 * @notice LAYER 1, FEATURE #7
 * @dev Optional confirmation by recipient via signature
 * Critical for high-value transfers
 */
contract DestinationConfirmation {
    
    struct ConfirmationRequest {
        uint256 txId;
        address sender;
        address recipient;
        uint256 amount;
        bool confirmed;
        bytes recipientSignature;
        uint256 requestedAt;
        uint256 confirmedAt;
    }
    
    mapping(uint256 => ConfirmationRequest) public confirmations;
    uint256 public confirmationCounter;
    
    event ConfirmationRequested(uint256 indexed confirmId, uint256 indexed txId, address recipient);
    event ConfirmationReceived(uint256 indexed confirmId, address recipient);
    
    function requestConfirmation(
        uint256 txId,
        address sender,
        address recipient,
        uint256 amount
    ) external returns (uint256) {
        confirmationCounter++;
        
        confirmations[confirmationCounter] = ConfirmationRequest({
            txId: txId,
            sender: sender,
            recipient: recipient,
            amount: amount,
            confirmed: false,
            recipientSignature: "",
            requestedAt: block.timestamp,
            confirmedAt: 0
        });
        
        emit ConfirmationRequested(confirmationCounter, txId, recipient);
        return confirmationCounter;
    }
    
    function confirmReceipt(uint256 confirmId, bytes memory signature) external {
        ConfirmationRequest storage req = confirmations[confirmId];
        require(msg.sender == req.recipient, "Only recipient can confirm");
        require(!req.confirmed, "Already confirmed");
        
        req.confirmed = true;
        req.recipientSignature = signature;
        req.confirmedAt = block.timestamp;
        
        emit ConfirmationReceived(confirmId, msg.sender);
    }
    
    function isConfirmed(uint256 confirmId) external view returns (bool) {
        return confirmations[confirmId].confirmed;
    }
}
