# KipuBank

KipuBank is a simple ETH vault with:
- Per-address balances (personal vault per user).
- Per-transaction withdrawal limit via immutable constant MAX_WITHDRAW.
- Global deposit cap (bankCap) set at deployment.
- Security via modifiers, custom errors, and events on successful operations.
- Operation counters for deposits and withdrawals.

Main contract: KiputBank
- Functions:
  - deposit(): external, payable — deposits ETH into the sender’s vault.
  - withdraw(uint256 quantity): external — withdraws up to MAX_WITHDRAW and up to available balance.
  - verifyBalance(): view — returns the sender’s balance.
- Relevant variables:
  - maxDepositGlobal: global deposit cap set on deployment.
  - MAX_WITHDRAW: 10 wei (immutable in current code).
  - totalDeposited: historical total deposited (in wei), used for bankCap.
  - depositCount / totalWithdrawn: operation counters.

Note: Withdrawals above MAX_WITHDRAW or above balance revert with WithoutBalance. Deposits that exceed the bankCap revert with ExceedMaxDeposit.


## Remix IDE

### Deploy with Remix
1) Open https://remix.ethereum.org in your browser.
2) In the File Explorer, create a new file, for example: contracts/kipubank.sol, and paste the contents of your local file:
   - Preferred: /home/pedro/Documents/openbank/openbank/contracts/kipubank.sol
   - Alternatively: /home/pedro/Documents/openbank/openbank/src/Counter.sol
3) Go to the “Solidity Compiler” tab:
   - Compiler version: 0.8.13
   - Enable “Auto compile” (optional).
   - Click “Compile contracts/kipubank.sol”.
4) Go to the “Deploy & Run Transactions” tab:
   - Environment: Remix VM (local) or Injected Provider - MetaMask (testnet/mainnet).
   - Account: select a funded account.
   - Contract: choose KiputBank.
   - Constructor argument: _maxDeposit (e.g., 100 ether). You can use units like “ether” in Remix.
   - Value: keep 0 for deployment.
   - Click “Deploy” and confirm the transaction.
5) After deployment, copy the deployed contract address from the Deployed Contracts panel.

### Interact with Remix
1) In “Deployed Contracts”, expand your KiputBank instance.
2) Deposit:
   - In the Value field at the top of the Deploy & Run panel, set an amount (e.g., 0.01 ether) using the units dropdown.
   - Click the deposit() button. Check the console/logs for the Deposit event.
3) Withdraw:
   - Enter a quantity (in wei) in withdraw(uint256). It must be <= MAX_WITHDRAW (10 wei in current code) and <= your balance.
   - Click withdraw(uint256). Check the logs for the WithdrawEvent.
4) Read state:
   - verifyBalance(): returns your balance (uses msg.sender).
   - accountAndValues(address): read any address balance.
   - maxDepositGlobal(), totalDeposited(), depositCount(), totalWithdrawn(), MAX_WITHDRAW(): inspect contract variables.
5) Common revert reasons:
   - WithoutBalance(available, required): withdrawing above balance or MAX_WITHDRAW.
   - ExceedMaxDeposit(maxDeposit, attemptedDeposit): depositing beyond bankCap.
   - NativeTransferFailed(to, amount): low-level transfer failure (rare with Remix VM).

Tips:
- If you see “gas estimation failed” in Remix, you likely hit one of the custom error conditions above.
- MAX_WITHDRAW is very small (10 wei) for demonstration; adjust in code if you need a higher limit.

## Tips
- MAX_WITHDRAW is 10 wei in the current contract. Adjust in code if another limit is desired.