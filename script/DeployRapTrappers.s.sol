// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "lib/forge-std/src/Script.sol";
import {RapTrappers} from "../src/RapTrappers.sol";

contract DeployRapTrappers is Script {
    function run() external returns (RapTrappers) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerKey);
        RapTrappers RPTP = new RapTrappers(
            0x7e8922C6fb822233d95C006E5B2a19891596B6Ac
        );
        vm.stopBroadcast();
        return RPTP;
    }
}
