// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {RapTrappers} from "../src/RapTrappers.sol";
import {RapTrapToken} from "../src/RapTrapToken.sol";
import {
    IERC721Receiver
} from "lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol";

contract RapTrapBridge is IERC721Receiver {
    error RapTrapBridge__AppovalFailed();
    error RapTrapBridge__OnlyStakeTokenIdOnceDaily();
    error RapTrapBridge__StakedTokenNotFound();
    error RapTrapBridge__MinimumTimestampNotMet();
    error RapTrapBridge__IsNotTokenOwner();
    error RapTrapBridge__SenderIsNotContractRTTK();

    RapTrappers public RPTP;
    RapTrapToken public RTTK;

    mapping(address user => mapping(uint256 tokenId => uint256 timeStamp))
        public s_lastStakedTokenId;
    mapping(address user => uint256 RapTrapTokenValue)
        public s_RTTKFromToBridge;

    /**
     * @notice Deploys RapTrapBridge and binds it to the RapTrappers (ERC-721) and RapTrapToken (ERC-20) contracts.
     * @dev Stores immutable references to the NFT and token contracts for all future interactions.
     * @param _RapTrappersAddress The deployed address of the RapTrappers ERC-721 contract.
     * @param _RapTrapTokenAddress The deployed address of the RapTrapToken ERC-20 contract.
     */
    constructor(address _RapTrappersAddress, address _RapTrapTokenAddress) {
        RPTP = RapTrappers(_RapTrappersAddress);
        RTTK = RapTrapToken(_RapTrapTokenAddress);
    }

    /**
     * @notice Records RTTK sent to the bridge when users transfer tokens to purchase NFTs.
     * @dev Only callable by the RapTrapToken contract. Increments the user's tracked RTTK balance.
     * @param _user The address whose RTTK balance is being updated.
     * @param _amount The amount of RTTK transferred into the bridge.
     */
    function updateRTTKFromToBridgeMapping(
        address _user,
        uint256 _amount
    ) external {
        if (msg.sender != address(RTTK)) {
            revert RapTrapBridge__SenderIsNotContractRTTK();
        }
        s_RTTKFromToBridge[_user] += _amount;
    }

    /**
     * @notice Allows a user to purchase a specified NFT using RTTK previously transferred to the bridge.
     * @dev NFT must already be owned by bridge. User must have at least 10 RTTK recorded in mapping.
     * @param _user The address receiving the NFT.
     * @param _tokenId The ID of the NFT being purchased.
     */
    function purchaseNFT(address _user, uint256 _tokenId) public {
        uint256 amount = 10 * (10 ** uint256(RTTK.decimals()));
        if (s_RTTKFromToBridge[_user] < amount) {
            revert RapTrapBridge__AppovalFailed();
        }
        s_RTTKFromToBridge[_user] -= amount;
        RPTP.transferFrom(address(this), _user, _tokenId);
    }

    /**
     * @notice Stakes an NFT into the bridge accumulating RTTK rewards.
     * @dev User must own the NFT and may only stake the same token once every 24 hours.
     * @param _tokenId  The ID of the NFT being staked.
     */
    function stakeNft(uint256 _tokenId) public {
        if (msg.sender != RPTP.ownerOf(_tokenId)) {
            revert RapTrapBridge__IsNotTokenOwner();
        }
        if (
            block.timestamp <
            (s_lastStakedTokenId[msg.sender][_tokenId]) + 1 days
        ) {
            revert RapTrapBridge__OnlyStakeTokenIdOnceDaily();
        }
        s_lastStakedTokenId[msg.sender][_tokenId] = block.timestamp;
        RPTP.transferFrom(msg.sender, address(this), _tokenId);
    }

    /**
     * @notice Claims the daily RTTK staking reward for previously staked NFT.
     * @dev Requires the NFT to have been staked for 24 hours and the bridge to hold sufficient RTTK.
     * @param _tokenId The ID of the staked NFT.
     */
    function tokenWithdrawalStakingReward(uint256 _tokenId) public {
        uint256 stakedTime = s_lastStakedTokenId[msg.sender][_tokenId];
        if (stakedTime == 0) {
            revert RapTrapBridge__StakedTokenNotFound();
        }
        if (block.timestamp < stakedTime + 1 days) {
            revert RapTrapBridge__MinimumTimestampNotMet();
        }
        uint256 amount = 10 * (10 ** uint256(RTTK.decimals())); // If address(this).balanceOf(RTTK) < amount
        RTTK.transfer(msg.sender, amount); // reverts with ERC20InsufficientBalance
        s_lastStakedTokenId[msg.sender][_tokenId] = block.timestamp;
    }

    /**
     * @notice Withdraws a previously staked NFT back to the user.
     * @dev The user must have staked the NFT and the bridge must currently own the NFT.
     * @param _tokenId the ID of the NFT to be withdrawn.
     */
    function withdrawStakedNft(uint256 _tokenId) public {
        // Ensure the user has this token staked
        if (s_lastStakedTokenId[msg.sender][_tokenId] == 0) {
            revert RapTrapBridge__StakedTokenNotFound();
        }
        // Bridge currently owns NFT, send it back to the user
        RPTP.transferFrom(address(this), msg.sender, _tokenId);

        // Clear staking record
        delete s_lastStakedTokenId[msg.sender][_tokenId];
    }

    /**
     * @notice Handles safe ERC-721 transfers into the bridge contract.
     * @dev Required for the bridge to receive NFTs via safeTransferFrom.
     * @param operator The address that initiated the transfer.
     * @param from The previous owner of the NFT.
     * @param tokenId The ID of the NFT being transferred.
     * @param data The ERC-721 selector confirming safe receipt.
     */
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external override returns (bytes4) {
        return this.onERC721Received.selector;
    }
}
