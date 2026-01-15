// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {
    ERC721
} from "lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import {
    ERC721URIStorage
} from "lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {RapTrapToken} from "../src/RapTrapToken.sol";

contract RapTrappers is ERC721, ERC721URIStorage {
    event RapTrapBridgeAssigned(address indexed _rapTrapBridgeAddr);

    error RapTrappers__AccessNotPermitted();
    error RapTrappers__RapTrapBridgeZeroAddress();

    RapTrapToken RTTK;
    address public RPTB;
    address private immutable i_owner;
    uint256 private tokenIdCounter;

    /**
     * @notice Deploys the RapTrappers ERC-721 contract.
     * @dev Stores the RapTrapToken address for ecosystem integration.
     * @param _rapTrapTokenAddress Deployed address of the RapTrapToken ERC-20 contract.
     */
    constructor(address _rapTrapTokenAddress) ERC721("RapTrappers", "RPTP") {
        i_owner = msg.sender;
        RTTK = RapTrapToken(_rapTrapTokenAddress);
        tokenIdCounter = 0;
    }

    /**
     * @notice Sets the address of the RapTrapBridge contract.
     * @dev Only callable by the contract owner.
     * @param _rapTrapBridgeAddr Deployed address of the RapTrapBridge contract.
     */
    function setBridgeAddress(address _rapTrapBridgeAddr) external {
        onlyOwner();
        if (_rapTrapBridgeAddr == address(0)) {
            revert RapTrappers__RapTrapBridgeZeroAddress();
        }
        RPTB = _rapTrapBridgeAddr;
        emit RapTrapBridgeAssigned(_rapTrapBridgeAddr);
    }

    /**
     * @notice Mints a single RapTrappers NFT to a specified address.
     * @dev Only callable by the owner. Automatically increments tokenId. counter.
     * @param _to The address receiving the newly minted NFT.
     * @param _tokenURI The metadata URI associated with the NFT.
     */
    function safeMint(address _to, string memory _tokenURI) public {
        onlyOwner();
        uint256 tokenId = ++tokenIdCounter;
        _safeMint(_to, tokenId);
        _setTokenURI(tokenId, _tokenURI);
    }

    /**
     * @notice Mints a batch of RapTrappers NFTs to a specified address.
     * @dev Only callable by the owner. Automatically increments tokenId. counter.
     * @param _to The address receiving the newly minted NFT.
     * @param _tokenURIs Batch of metadata URIs associated with each NFT.
     */
    function mintBatch(address _to, string[] memory _tokenURIs) public {
        onlyOwner();
        for (uint256 i = 0; i < _tokenURIs.length; i++) {
            uint256 tokenId = ++tokenIdCounter;
            _safeMint(_to, tokenId);
            _setTokenURI(tokenId, _tokenURIs[i]);
        }
    }

    /**
     * @notice Returns the metadata URI for specified tokenId.
     * @dev Uses ERC721URIStorage implementation.
     * @param tokenId The ID of the NFT being queried.
     */
    function tokenURI(
        uint256 tokenId
    ) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    /**
     * @notice Indicates whether the contracct supports a given interface.
     * @dev Required override due to inheritance.
     * @param interfaceId The interface indentifier as specified in ERC-165.
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view virtual override(ERC721, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @notice Returns the address of the RapTrapBridge contract.
     * @dev Helper for external integrations.
     */
    function rapTrapBridgeLocation() external view returns (address) {
        return RPTB;
    }

    /**
     * @notice Restricts function access to the contract owner.
     * @dev Reverts with custom error if the caller is not the owner address.
     */
    function onlyOwner() private view {
        if (msg.sender != i_owner) {
            revert RapTrappers__AccessNotPermitted();
        }
    }
}
