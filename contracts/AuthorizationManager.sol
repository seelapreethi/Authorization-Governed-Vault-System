// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title AuthorizationManager
/// @notice Validates and tracks one-time withdrawal authorizations
contract AuthorizationManager {
    /// @dev Tracks whether an authorization hash has been consumed
    mapping(bytes32 => bool) public authorizationUsed;

    /// @dev Address allowed to sign withdrawal authorizations
    address public authorizedSigner;

    /// @dev Ensures initialization can happen only once
    bool private initialized;

    event AuthorizationConsumed(bytes32 indexed authHash);

    /// @notice Initializes the authorization manager
    /// @param _signer Address whose signatures are considered valid
    function initialize(address _signer) external {
        require(!initialized, "Already initialized");
        require(_signer != address(0), "Invalid signer");
        authorizedSigner = _signer;
        initialized = true;
    }

    /// @notice Verifies and consumes a withdrawal authorization
    /// @param vault Address of the vault contract
    /// @param recipient Address receiving funds
    /// @param amount Amount authorized for withdrawal
    /// @param authId Unique authorization identifier
    /// @param signature Off-chain signature
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 authId,
        bytes calldata signature
    ) external returns (bool) {
        require(initialized, "Not initialized");

        bytes32 messageHash = keccak256(
            abi.encodePacked(
                block.chainid,
                vault,
                recipient,
                amount,
                authId
            )
        );

        require(!authorizationUsed[messageHash], "Authorization already used");

        address recoveredSigner = _recoverSigner(messageHash, signature);
        require(recoveredSigner == authorizedSigner, "Invalid authorization");

        authorizationUsed[messageHash] = true;

        emit AuthorizationConsumed(messageHash);

        return true;
    }

    /// @dev Recovers signer address from signature
    function _recoverSigner(
        bytes32 messageHash,
        bytes calldata signature
    ) internal pure returns (address) {
        require(signature.length == 65, "Invalid signature length");

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := calldataload(signature.offset)
            s := calldataload(add(signature.offset, 32))
            v := byte(0, calldataload(add(signature.offset, 64)))
        }

        if (v < 27) {
            v += 27;
        }

        require(v == 27 || v == 28, "Invalid signature v");

        bytes32 ethSignedMessageHash = keccak256(
            abi.encodePacked(
                "\x19Ethereum Signed Message:\n32",
                messageHash
            )
        );

        return ecrecover(ethSignedMessageHash, v, r, s);
    }
}
