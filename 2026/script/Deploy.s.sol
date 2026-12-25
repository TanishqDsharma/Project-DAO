// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Council.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        address[] memory members = new address[](1);
        members[0] = actor;
        Council dao = new Council(members);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        address[] memory members = new address[](1);
        members[0] = actor;
        Council dao = new Council(members);
        uint256 id = dao.propose(payable(address(77)), 100);
        dao.approve(id);
        vm.stopBroadcast();
    }
}
