// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/Council.sol";
import "forge-std/Test.sol";

contract Suite is Test {
    address actor = address(0xA11CE);
    Council dao;

    function setUp() public {
        vm.startPrank(actor);
        address[] memory members = new address[](1);
        members[0] = actor;
        dao = new Council(members);
        vm.stopPrank();
    }

    function testWorkflow() public {
        vm.startPrank(actor);
        uint256 id = dao.propose(payable(address(77)), 100);
        dao.approve(id);
        vm.deal(address(dao), 100);
        vm.expectRevert();
        dao.approve(id);
        vm.warp(block.timestamp + 1 days);
        dao.execute(id);
        assertEq(address(77).balance, 100);
        vm.expectRevert();
        dao.execute(id);
        vm.stopPrank();
    }

    function testFuzzVote(uint96 n) public {
        vm.startPrank(actor);
        uint256 id = dao.propose(payable(actor), uint256(n) + 1);
        dao.approve(id);
        assertTrue(dao.voted(id, actor));
    }

    function invariantAccounting() public view {
        assertTrue(dao.quorum() == 1);
    }
}
