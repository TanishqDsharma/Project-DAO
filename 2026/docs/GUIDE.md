# Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        address[] memory members = new address[](1);
        members[0] = actor;
        Council dao = new Council(members);
        uint256 id = dao.propose(payable(address(77)), 100);
        dao.approve(id);
        
~~~

## Interface notes

@notice A fixed membership treasury with one vote per member. Proposals reserve no cash. Execution after one day requires an absolute majority and sufficient ETH. Failed transfers leave the proposal executable.
contract Council {
@notice Open a one-day vote for a payment in wei.

- function propose(address payable to, uint256 amount) external returns (uint256 id) {
@notice Cast a single irrevocable approval. Abstention counts against passage.

- function approve(uint256 id) external {
@notice Anyone can settle a passed proposal. Record execution before sending funds.

- function execute(uint256 id) external {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
