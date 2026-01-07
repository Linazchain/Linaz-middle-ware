// Sources flattened with hardhat v2.28.0 https://hardhat.org

// SPDX-License-Identifier: MIT

// File @openzeppelin/contracts/utils/Context.sol@v5.4.0

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.0.1) (utils/Context.sol)

pragma solidity ^0.8.20;

/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}


// File @openzeppelin/contracts/access/Ownable.sol@v5.4.0

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.0.0) (access/Ownable.sol)

pragma solidity ^0.8.20;

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * The initial owner is set to the address provided by the deployer. This can
 * later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    /**
     * @dev The caller account is not authorized to perform an operation.
     */
    error OwnableUnauthorizedAccount(address account);

    /**
     * @dev The owner is not a valid owner account. (eg. `address(0)`)
     */
    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the address provided by the deployer as the initial owner.
     */
    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if the sender is not the owner.
     */
    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby disabling any functionality that is only available to the owner.
     */
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Internal function without access restriction.
     */
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}


// File contracts/IntentVault.sol

// Original license: SPDX_License_Identifier: MIT
pragma solidity ^0.8.20;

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
