// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/utils/Address.sol";
/// @notice A fixed membership treasury with one vote per member. Proposals reserve no cash. Execution after one day requires an absolute majority and sufficient ETH. Failed transfers leave the proposal executable.

contract Council {
    struct Motion {
        address payable recipient;
        uint256 amount;
        uint256 deadline;
        uint256 yes;
        bool executed;
    }

    mapping(address => bool) public member;
    mapping(uint256 => Motion) public motions;
    mapping(uint256 => mapping(address => bool)) public voted;
    uint256 public quorum;
    uint256 public count;

    event Proposed(uint256 indexed id, address recipient, uint256 amount);
    event Approved(uint256 indexed id, address indexed voter);
    event Paid(uint256 indexed id);

    constructor(address[] memory members) {
        require(members.length > 0);
        quorum = members.length / 2 + 1;
        for (uint256 i; i < members.length; i++) {
            address m = members[i];
            require(m != address(0) && !member[m]);
            member[m] = true;
        }
    }

    receive() external payable {}
    /// @notice Open a one-day vote for a payment in wei.

    function propose(address payable to, uint256 amount) external returns (uint256 id) {
        require(member[msg.sender] && to != address(0) && amount > 0);
        id = ++count;
        motions[id] = Motion(to, amount, block.timestamp + 1 days, 0, false);
        emit Proposed(id, to, amount);
    }
    /// @notice Cast a single irrevocable approval. Abstention counts against passage.

    function approve(uint256 id) external {
        Motion storage m = motions[id];
        require(member[msg.sender] && !voted[id][msg.sender] && block.timestamp < m.deadline);
        voted[id][msg.sender] = true;
        m.yes++;
        emit Approved(id, msg.sender);
    }
    /// @notice Anyone can settle a passed proposal. Record execution before sending funds.

    function execute(uint256 id) external {
        Motion storage m = motions[id];
        require(!m.executed && block.timestamp >= m.deadline && m.yes >= quorum);
        m.executed = true;
        Address.sendValue(m.recipient, m.amount);
        emit Paid(id);
    }
}
