// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Council.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
    address actor = address(0xA11CE);
    Council dao;

    function setUp() public {
        vm.startPrank(actor);
        address[] memory members = new address[](1);
        members[0] = actor;
        dao = new Council(members);
        vm.stopPrank();
    }

    function testMajority() public {
        address[] memory list = new address[](3);
        list[0] = actor;
        list[1] = address(9);
        list[2] = actor;
        vm.expectRevert();
        new Council(list);
        list[2] = address(10);
        Council group = new Council(list);
        vm.expectRevert();
        group.propose(payable(actor), 1);
        vm.startPrank(actor);
        uint256 id = group.propose(payable(actor), 1);
        group.approve(id);
        vm.warp(block.timestamp + 1 days);
        vm.expectRevert();
        group.execute(id);
        assertEq(group.quorum(), 2);
    }
}
