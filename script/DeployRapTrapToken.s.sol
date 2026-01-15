// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "lib/forge-std/src/Script.sol";
import {RapTrapToken} from "../src/RapTrapToken.sol";

contract DeployRapTrapToken is Script {
    function run() external returns (RapTrapToken) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerKey);
        RapTrapToken RTTK = new RapTrapToken();
        vm.stopBroadcast();
        return RTTK;
    }
}
