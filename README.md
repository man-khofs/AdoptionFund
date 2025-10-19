# AdoptionFund

A multi-signature wallet smart contract for managing adoption expenses on the Stacks blockchain. AdoptionFund requires dual approval from both adoptive parents and the adoption agency before any funds can be withdrawn, ensuring transparency and accountability in the adoption funding process.

## Overview

AdoptionFund is a Clarity smart contract that implements a secure escrow system for adoption-related expenses. The contract enforces a two-party approval mechanism where both the adoptive parents and the adoption agency must approve withdrawal requests before funds can be disbursed. This approach protects all parties involved and ensures that funds are used appropriately for legitimate adoption expenses.

## Features

- **Multi-Signature Approval**: Requires approval from both adoptive parents and adoption agency before fund disbursement
- **Secure Fund Management**: Deposits are held in the contract until properly authorized withdrawals are executed
- **Transparent Request System**: All withdrawal requests are tracked with detailed descriptions and approval status
- **Role-Based Access Control**: Separate permissions for contract owner, parents, and agency
- **Immutable Transaction History**: All requests and approvals are permanently recorded on the blockchain
- **Balance Verification**: Automatic validation to ensure sufficient funds before withdrawal execution
- **Request Tracking**: Sequential nonce-based system for managing multiple withdrawal requests

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Contract Architecture

The contract utilizes the following data structures:

- **Data Variables**:
  - `parent-address`: Principal address of the adoptive parents
  - `agency-address`: Principal address of the adoption agency
  - `wallet-balance`: Current STX balance held in the contract
  - `request-nonce`: Counter for tracking withdrawal requests
  - `initialized`: Boolean flag indicating contract initialization status

- **Data Maps**:
  - `withdrawal-requests`: Maps request IDs to withdrawal request details including recipient, amount, description, approval status, and execution status

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-authorized | Caller lacks required permissions |
| u102 | err-already-initialized | Contract has already been initialized |
| u103 | err-not-initialized | Contract must be initialized first |
| u104 | err-insufficient-balance | Insufficient funds in the contract |
| u105 | err-request-not-found | Withdrawal request does not exist |
| u106 | err-already-approved | Request already approved by this party |
| u107 | err-not-approved | Request lacks required approvals |
| u108 | err-invalid-amount | Amount must be greater than zero |
| u109 | err-request-already-executed | Request has already been executed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AdoptionFund
```

2. Navigate to the contract directory:
```bash
cd AdoptionFund_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Verify installation:
```bash
clarinet --version
```

### Project Structure

```
AdoptionFund/
├── AdoptionFund_contract/
│   ├── contracts/
│   │   └── AdoptionFund.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml
│   ├── package.json
│   └── tsconfig.json
└── README.md
```

## Usage Examples

### Testing with Clarinet Console

Start the Clarinet console:
```bash
clarinet console
```

### 1. Initialize the Contract

The contract owner must initialize the contract with parent and agency addresses:

```clarity
(contract-call? .AdoptionFund initialize 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### 2. Deposit Funds

Anyone can deposit STX into the adoption fund:

```clarity
(contract-call? .AdoptionFund deposit u1000000)
```

### 3. Create a Withdrawal Request

Either the parent or agency can create a withdrawal request:

```clarity
(contract-call? .AdoptionFund create-withdrawal-request
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    u500000
    "Legal fees for adoption processing")
```

This returns the request ID (starting from u0).

### 4. Approve as Parent

The parent approves the withdrawal request:

```clarity
(contract-call? .AdoptionFund approve-as-parent u0)
```

### 5. Approve as Agency

The agency approves the withdrawal request:

```clarity
(contract-call? .AdoptionFund approve-as-agency u0)
```

### 6. Execute Withdrawal

Once both parties have approved, either can execute the withdrawal:

```clarity
(contract-call? .AdoptionFund execute-withdrawal u0)
```

### 7. Query Contract State

Check the current balance:
```clarity
(contract-call? .AdoptionFund get-balance)
```

View a withdrawal request:
```clarity
(contract-call? .AdoptionFund get-withdrawal-request u0)
```

Check if a request is fully approved:
```clarity
(contract-call? .AdoptionFund is-request-approved u0)
```

Get the current request nonce:
```clarity
(contract-call? .AdoptionFund get-request-nonce)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
```clarity
(define-public (initialize (parent principal) (agency principal)))
```
Initializes the contract with parent and agency addresses. Can only be called once by the contract owner.

- **Parameters**:
  - `parent`: Principal address of the adoptive parents
  - `agency`: Principal address of the adoption agency
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-already-initialized`

#### `deposit`
```clarity
(define-public (deposit (amount uint)))
```
Deposits STX into the adoption fund. Can be called by anyone.

- **Parameters**:
  - `amount`: Amount of STX to deposit (in microSTX)
- **Returns**: `(ok amount)` on success
- **Errors**: `err-not-initialized`, `err-invalid-amount`

#### `create-withdrawal-request`
```clarity
(define-public (create-withdrawal-request (recipient principal) (amount uint) (description (string-ascii 256))))
```
Creates a new withdrawal request. Can only be called by the parent or agency.

- **Parameters**:
  - `recipient`: Principal address to receive the funds
  - `amount`: Amount to withdraw (in microSTX)
  - `description`: Description of the expense (max 256 characters)
- **Returns**: `(ok request-id)` containing the new request ID
- **Errors**: `err-not-initialized`, `err-invalid-amount`, `err-not-authorized`, `err-insufficient-balance`

#### `approve-as-parent`
```clarity
(define-public (approve-as-parent (request-id uint)))
```
Approves a withdrawal request as the parent.

- **Parameters**:
  - `request-id`: ID of the withdrawal request
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-initialized`, `err-not-authorized`, `err-request-not-found`, `err-already-approved`, `err-request-already-executed`

#### `approve-as-agency`
```clarity
(define-public (approve-as-agency (request-id uint)))
```
Approves a withdrawal request as the agency.

- **Parameters**:
  - `request-id`: ID of the withdrawal request
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-initialized`, `err-not-authorized`, `err-request-not-found`, `err-already-approved`, `err-request-already-executed`

#### `execute-withdrawal`
```clarity
(define-public (execute-withdrawal (request-id uint)))
```
Executes a fully approved withdrawal request. Can be called by either the parent or agency.

- **Parameters**:
  - `request-id`: ID of the withdrawal request
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-initialized`, `err-not-authorized`, `err-request-not-found`, `err-not-approved`, `err-request-already-executed`, `err-insufficient-balance`

### Read-Only Functions

#### `get-balance`
Returns the current STX balance held in the contract.
```clarity
(define-read-only (get-balance))
```

#### `get-parent`
Returns the parent's principal address.
```clarity
(define-read-only (get-parent))
```

#### `get-agency`
Returns the agency's principal address.
```clarity
(define-read-only (get-agency))
```

#### `get-withdrawal-request`
Returns the details of a specific withdrawal request.
```clarity
(define-read-only (get-withdrawal-request (request-id uint)))
```

#### `get-request-nonce`
Returns the current request nonce (total number of requests created).
```clarity
(define-read-only (get-request-nonce))
```

#### `is-initialized`
Returns whether the contract has been initialized.
```clarity
(define-read-only (is-initialized))
```

#### `is-request-approved`
Returns whether a request has been approved by both parties.
```clarity
(define-read-only (is-request-approved (request-id uint)))
```

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet development environment:
```bash
clarinet integrate
```

2. Deploy the contract to the local chain and interact with it through the console.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment and initialize the contract with actual parent and agency addresses.

### Mainnet Deployment

**Warning**: Thoroughly test on testnet before mainnet deployment.

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

3. Initialize the contract immediately after deployment with the correct addresses.

### Post-Deployment Steps

1. **Verify Contract**: Confirm the contract is deployed and accessible
2. **Initialize**: Call the `initialize` function with the correct parent and agency addresses
3. **Test Deposit**: Make a small test deposit to verify functionality
4. **Document Addresses**: Record the contract address and authorized principal addresses
5. **Security Audit**: Consider a professional security audit before handling significant funds

## Security Notes

### Best Practices

- **Initialization**: Initialize the contract immediately after deployment to prevent unauthorized access
- **Address Verification**: Double-check parent and agency addresses before initialization - they cannot be changed
- **Approval Workflow**: Both parties must approve each withdrawal request independently
- **Amount Validation**: The contract validates that withdrawal amounts do not exceed the available balance
- **Execution Control**: Only parent or agency can execute withdrawals, and only after both approvals
- **No Self-Approval**: Each party must explicitly approve requests; there is no automatic approval mechanism

### Security Considerations

1. **Irreversible Initialization**: The contract can only be initialized once. Ensure addresses are correct.

2. **No Address Updates**: Parent and agency addresses cannot be changed after initialization. Choose addresses carefully.

3. **Fund Safety**: Funds can only be withdrawn through the dual-approval process. No emergency withdrawal mechanism exists.

4. **Request Immutability**: Once created, withdrawal requests cannot be deleted or modified, only approved and executed.

5. **Balance Tracking**: The contract maintains its own balance tracking. Ensure deposits are properly recorded.

6. **Access Control**: Only authorized addresses (parent and agency) can create requests and approve withdrawals.

7. **Execution Order**: Approvals can occur in any order, but both are required before execution.

### Recommendations

- Conduct thorough testing on devnet and testnet before mainnet deployment
- Consider implementing time-locks or expiry periods for withdrawal requests in future versions
- Maintain off-chain records of all withdrawal requests for accounting purposes
- Use hardware wallets or multi-signature wallets for parent and agency addresses
- Implement monitoring to track all contract interactions
- Consider a professional security audit for production use with significant funds

## License

This project is provided as-is for adoption funding purposes. Please consult with legal counsel regarding licensing and usage rights specific to your jurisdiction and use case.

## Contributing

Contributions are welcome. Please ensure all changes are thoroughly tested and documented.

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the development team.
