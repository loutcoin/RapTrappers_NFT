// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {
    ERC20
} from "lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {RapTrapBridge} from "../src/RapTrapBridge.sol";

contract RapTrapToken is ERC20 {
    event RapTrapBridgeAssigned(address indexed _rapTrapBridgeAddr);

    error RapTrapToken__RapTrapBridgeZeroAddress();
    error RapTrapToken__AccessNotPermitted();

    address public RPTBAddr;
    address private immutable i_owner;

    /**
     * @notice Deploys the RapTrapToken ERC-20 contract.
     * @dev Mints an initial supply of 10,000 RTTK to the contract owner.
     */
    constructor() ERC20("RapTrapToken", "RTTK") {
        i_owner = msg.sender;
        _mint(i_owner, 10000 * (10 ** uint256(decimals())));
    }

    /**
     * @notice Assigns the RapTrapBridge contract address
     * @dev Only callable by the owner. Address input cannot be zero.
     * @param _rapTrapBridgeAddr The deployed address of the RapTrapBridge contract.
     */
    function setBridgeAddress(address _rapTrapBridgeAddr) external {
        onlyOwner();
        if (_rapTrapBridgeAddr == address(0)) {
            revert RapTrapToken__RapTrapBridgeZeroAddress();
        }
        RPTBAddr = _rapTrapBridgeAddr;
        emit RapTrapBridgeAssigned(_rapTrapBridgeAddr);
    }

    /**
     * @notice Restricts function access to the contract owner.
     * @dev Reverts with custom error if the caller is not the owner address.
     */
    function onlyOwner() private view {
        if (msg.sender != i_owner) {
            revert RapTrapToken__AccessNotPermitted();
        }
    }

    /**
     * @notice Transfers RTTK tokens. Updates s_RTTKFromToBridge if RTTK is sent to RapTrapBridge.
     * @dev Implementation overrides ERC20.transfer.
     * @param to Recipient address.
     * @param value Quantity of RTTK to transfer.
     */
    function transfer(
        address to,
        uint256 value
    ) public override returns (bool) {
        if (RPTBAddr == address(0)) {
            revert RapTrapToken__RapTrapBridgeZeroAddress();
        }
        bool success = super.transfer(to, value);
        if (success && to == RPTBAddr) {
            RapTrapBridge(RPTBAddr).updateRTTKFromToBridgeMapping(
                msg.sender,
                value
            );
        }
        return success;
    }

    /**
     * @notice Transfers RTTK on behalf of another address. Updates s_RTTKFromToBridge if RTTK is sent to RapTrapBridge.
     * @dev Implementation overrides ERC20.transferFrom.
     * @param from The address whose RTTK is being transferred.
     * @param to Recipient address.
     * @param value Quantity of RTTK to transfer.
     */
    function transferFrom(
        address from,
        address to,
        uint256 value
    ) public override returns (bool) {
        if (RPTBAddr == address(0)) {
            revert RapTrapToken__RapTrapBridgeZeroAddress();
        }
        bool success = super.transferFrom(from, to, value);
        if (success && to == RPTBAddr) {
            RapTrapBridge(RPTBAddr).updateRTTKFromToBridgeMapping(from, value);
        }
        return success;
    }
}
