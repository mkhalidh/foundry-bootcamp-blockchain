# Foundry Development, Testing and Deployment

A small Solidity `Counter` project that demonstrates the complete Foundry workflow required by Task 8: build with Forge, test a successful call and a reverting call, deploy locally with Anvil, read contract state with Cast, and run the same deployment script on Sepolia.

## Run the Project Locally

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/) (`forge`, `anvil`, and `cast`)

### 1. Clone with dependencies

```bash
git clone --recurse-submodules https://github.com/mkhalidh/foundry-bootcamp-blockchain.git
cd foundry-bootcamp-blockchain
```

If the repository was cloned without submodules:

```bash
git submodule update --init --recursive
```

### 2. Build the contract

```bash
forge build
```

### 3. Run the tests

```bash
forge test -vv
```

The suite verifies both required paths:

- Successful call: `increment(5)` changes the stored value from `10` to `15`.
- Reverting call: `increment(0)` reverts with `Counter__ZeroIncrement`.

## Deploy Locally with Anvil

### Terminal 1: start Anvil

```bash
anvil
```

### Terminal 2: run the deployment script

```bash
forge script script/DeployCounter.s.sol:DeployCounter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
  --broadcast
```

The private key above is Anvil's publicly known first development key. Never use it on a public network.

Copy the deployed contract address printed by Forge:

```bash
export COUNTER_ADDRESS=0xYOUR_DEPLOYED_CONTRACT_ADDRESS
```

## Read and Update State with Cast

Read the initial state:

```bash
cast call $COUNTER_ADDRESS "getNumber()(uint256)" \
  --rpc-url http://127.0.0.1:8545
```

Expected value: `10`.

Send a successful state-changing call:

```bash
cast send $COUNTER_ADDRESS "increment(uint256)" 5 \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

Read the updated state:

```bash
cast call $COUNTER_ADDRESS "getNumber()(uint256)" \
  --rpc-url http://127.0.0.1:8545
```

Expected value: `15`.

A zero increment demonstrates the revert on-chain:

```bash
cast send $COUNTER_ADDRESS "increment(uint256)" 0 \
  --rpc-url http://127.0.0.1:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

## Deploy on Sepolia

Copy the environment template:

```bash
cp .env.example .env
```

PowerShell:

```powershell
Copy-Item .env.example .env
```

Fill `.env` with a Sepolia RPC URL and a test wallet private key. Never use a wallet containing valuable funds and never commit `.env`.

Load the variables and deploy:

```bash
source .env

forge script script/DeployCounter.s.sol:DeployCounter \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --broadcast \
  -vvvv
```

The deployment script is identical for Anvil and Sepolia; only the RPC endpoint and signer change.

### Verified Sepolia deployment

The deployment script was executed successfully on Sepolia on December 14, 2026.

| Field | Value |
| --- | --- |
| Network | Ethereum Sepolia |
| Chain ID | `11155111` |
| Contract | [`0x399eE8331166FaaF5Cd69B73aD42C2E0a13b8Ff3`](https://sepolia.etherscan.io/address/0x399eE8331166FaaF5Cd69B73aD42C2E0a13b8Ff3) |
| Deployment transaction | [`0x1676df6f708f6ad69d2ccb7f56cb3e6c181c888f370d8b2abe7f62117675383d`](https://sepolia.etherscan.io/tx/0x1676df6f708f6ad69d2ccb7f56cb3e6c181c888f370d8b2abe7f62117675383d) |
| Cast state read | `getNumber()` returned `10` |

## Verified Local Execution

The complete Anvil and Cast workflow was also executed locally:

| Check | Verified result |
| --- | --- |
| Local deployment | `Counter` deployed at `0x5FbDB2315678afecb367f032d93F642f64180aa3` |
| First Cast read | `getNumber()` returned `10` |
| Successful Cast transaction | `increment(5)` succeeded |
| Second Cast read | `getNumber()` returned `15` |
| Reverting Cast transaction | `increment(0)` reverted with `Counter__ZeroIncrement` |

## Technologies Used

| Technology | Purpose |
| --- | --- |
| Solidity `0.8.24` | Counter smart contract |
| Forge | Build, format, test, and deployment script execution |
| Forge Standard Library | `Test`, assertions, cheatcodes, and `Script` |
| Anvil | Local Ethereum JSON-RPC node |
| Cast | Read state and send transactions from the command line |
| Sepolia | Public Ethereum test network deployment |
| GitHub Actions | Automated formatting, build, and test checks |

## Development Flow

```mermaid
flowchart LR
    S[Counter.sol] --> B[forge build]
    B --> T[forge test]
    T --> A[Anvil local node]
    A --> D[DeployCounter script]
    D --> C[Cast reads and writes state]
    D --> E[Same script on Sepolia]
```

## Contract Behavior

```mermaid
flowchart TD
    A[increment amount] --> B{amount equals zero?}
    B -- Yes --> C[Revert Counter__ZeroIncrement]
    B -- No --> D[Add amount to stored number]
    D --> E[Emit NumberIncremented]
    E --> F[getNumber returns new value]
```

## Codebase Guide

```text
foundry-bootcamp-blockchain/
|-- src/
|   `-- Counter.sol                 # Contract and custom revert error
|-- test/
|   `-- Counter.t.sol               # Success and expected-revert tests
|-- script/
|   `-- DeployCounter.s.sol         # Anvil and Sepolia deployment script
|-- .github/workflows/test.yml      # CI build, format, and test workflow
|-- .env.example                    # Safe environment variable template
|-- foundry.toml                    # Compiler, paths, optimizer, and formatter
`-- README.md                       # Run, test, Cast, and deployment guide
```

### `src/Counter.sol`

- Stores one unsigned integer initialized in the constructor.
- `increment(amount)` adds a positive amount.
- A zero amount reverts with the custom error `Counter__ZeroIncrement`.
- A successful update emits `NumberIncremented`.
- `getNumber()` exposes the current value for Cast and applications.

### `test/Counter.t.sol`

| Test | Expected result |
| --- | --- |
| `testIncrementSuccessfullyUpdatesNumber` | `increment(5)` succeeds and returns a final value of `15` |
| `testIncrementRevertsWhenAmountIsZero` | Forge observes the expected custom-error revert |

### `script/DeployCounter.s.sol`

- Reads optional `INITIAL_NUMBER`; defaults to `10`.
- Starts a broadcast using the signer supplied to `forge script`.
- Deploys `Counter` with the selected initial value.
- Works unchanged against Anvil or Sepolia.

## Common Commands

| Command | Description |
| --- | --- |
| `forge build` | Compile the contract and script |
| `forge test -vv` | Run the success and revert tests |
| `forge fmt --check` | Verify Solidity formatting |
| `forge coverage` | Generate test coverage |
| `anvil` | Start the local development chain |
| `cast call ...` | Read contract state without a transaction |
| `cast send ...` | Sign and broadcast a state-changing transaction |

## Task 8 Checklist

- [x] Contract built with Forge
- [x] Successful contract call tested
- [x] Reverting contract call tested
- [x] Deployment script created
- [x] Contract deployed locally with Anvil
- [x] Contract state read and updated with Cast
- [x] Reverting Cast transaction verified
- [x] Deployment script executed on Sepolia
- [x] Sepolia state read verified with Cast

## Security Notes

- `.env` and broadcast artifacts are ignored by Git.
- The included Anvil private key is public and only for local development.
- Sepolia deployments should use a dedicated test wallet.
- The contract uses a custom error to make the revert explicit and gas-efficient.
- This is an educational contract and has not been professionally audited.

## License

MIT
