// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "lib/forge-std/src/Script.sol";
import {RapTrapBridge} from "../src/RapTrapBridge.sol";

contract DeployRapTrapBridge is Script {
    function run() external returns (RapTrapBridge) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerKey);
        RapTrapBridge RPTB = new RapTrapBridge(
            0xcE86E506431CF1AFC8B7484a2A56EfefDc3FC444,
            0x7e8922C6fb822233d95C006E5B2a19891596B6Ac
        );
        vm.stopBroadcast();
        return RPTB;
    }
}
