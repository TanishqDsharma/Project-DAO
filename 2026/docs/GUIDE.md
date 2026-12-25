# Majority and settlement

Constructor membership is immutable. Voting is unweighted and affirmative only. For N distinct members the threshold is floor(N / 2) + 1. Proposal creation does not add a vote. ETH arrives through receive.

At the deadline, voting closes and execution opens. Approval does not reserve funds. A failed payment rolls back the executed flag. Top up the treasury and retry while the proposal remains valid. There is no expiration after approval.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        address[] memory members = new address[](1);
        members[0] = actor;
        Council dao = new Council(members);
        uint256 id = dao.propose(payable(address(77)), 100);
        dao.approve(id);

~~~

## Contract reference

### `propose`

Open a one-day vote for a payment in wei.

~~~solidity
function propose(address payable to, uint256 amount) external returns (uint256 id)
~~~

### `approve`

Cast a single irrevocable approval. Abstention counts against passage.

~~~solidity
function approve(uint256 id) external
~~~

### `execute`

Anyone can settle a passed proposal. Record execution before sending funds.

~~~solidity
function execute(uint256 id) external
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/Council.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
