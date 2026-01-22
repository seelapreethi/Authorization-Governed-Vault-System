This project implements a secure, two-contract vault system where fund custody and withdrawal authorization are intentionally separated.

The system consists of:
- **SecureVault**: Holds native blockchain funds and executes withdrawals
- **AuthorizationManager**: Validates off-chain generated withdrawal permissions and enforces one-time usage

This architecture mirrors real-world decentralized protocols where trust boundaries are split to reduce risk.


## System Architecture

### Contracts

#### AuthorizationManager
- Verifies off-chain signed authorizations
- Binds permissions to:
  - Vault address
  - Chain ID
  - Recipient address
  - Withdrawal amount
  - Unique authorization ID
- Ensures each authorization can be used exactly once

#### SecureVault
- Accepts native currency deposits
- Requests authorization validation before withdrawals
- Updates internal accounting before transferring value
- Never performs cryptographic verification itself


## Local Setup

### Prerequisites
- Node.js (v18+)
- Docker & Docker Compose
- npm

Install dependencies:
npm install


## Compile Contracts

npx hardhat compile


## Local Deployment (Without Docker)

### Start local blockchain

npx hardhat node


### Deploy contracts

npx hardhat run scripts/deploy.cjs --network localhost


### Deployment Output

The following information will be printed:

* Chain ID
* AuthorizationManager address
* SecureVault address



## Deployment Using Docker


docker-compose up --build


This will:

* Start a local blockchain node
* Compile contracts
* Deploy AuthorizationManager
* Deploy SecureVault
* Output deployed addresses to logs

RPC is exposed at:

http://localhost:8545



## Manual Authorization & Withdrawal Flow

### 1. Deposit Funds into Vault

Send native currency directly to the SecureVault address:


cast send <VAULT_ADDRESS> --value 1ether --rpc-url http://localhost:8545 --private-key <KEY>


Expected result:

* Deposit event emitted
* Vault balance increases



### 2. Generate Authorization Off-Chain

The authorization signer generates a message hash using:

* Chain ID
* Vault address
* Recipient address
* Withdrawal amount
* Unique authorization ID

This message is signed off-chain using the authorized signer’s private key.



### 3. Execute Withdrawal

Call the `withdraw` function on SecureVault with:

* Recipient
* Amount
* Authorization ID
* Signature

If valid:

* Authorization is verified
* Authorization is marked as consumed
* Vault balance decreases
* Funds are transferred
* Withdrawal event emitted


## Failure Scenarios

### Reused Authorization

* Reverts with: `Authorization already used`

### Invalid Signature

* Reverts with: `Invalid authorization`

### Insufficient Vault Balance

* Reverts with: `Insufficient vault balance`

### Unauthorized Caller

* No privileged state can be influenced without valid authorization

All failures revert deterministically.



## System Guarantees

* Authorizations are consumed exactly once
* Vault balance never becomes negative
* Authorization and fund custody are strictly separated
* Initialization functions can only be called once
* Cross-contract calls cannot produce duplicated effects



## Conclusion

This system demonstrates a secure, production-grade authorization flow with strong invariants, deterministic execution, and clear separation of responsibilities suitable for real-world Web3 protocols.

