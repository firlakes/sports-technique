# Sports Technique IP Registry

A blockchain-based intellectual property registry smart contract for athletic training techniques and sports innovation protection. Built on the Stacks blockchain using Clarity smart contract language, this system allows athletes, coaches, and sports innovators to register, protect, and manage their training methodologies and innovations.

## Overview

The Sports Technique IP Registry provides a decentralized platform for registering and protecting intellectual property rights for sports-related innovations. Each registered technique receives a unique identifier and is permanently recorded on the blockchain with cryptographic proof of ownership and registration date.

## Features

- **Technique Registration**: Register training techniques and sports innovations with unique identifiers
- **Ownership Management**: Transfer ownership of registered techniques to other principals
- **Hash-Based Verification**: Prevent duplicate registrations using cryptographic hashes
- **Activity Control**: Deactivate and reactivate techniques as needed
- **Multi-Technique Support**: Track multiple techniques per owner with indexed lookups
- **Fee Management**: Configurable registration fees (owner-controlled)
- **Immutable Records**: Blockchain-backed proof of registration with timestamp
- **Query System**: Read-only functions for retrieving technique information

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Default Registration Fee**: 1 STX (1,000,000 microSTX)
- **Contract Version**: 1.0.0

### Data Structures

The contract utilizes the following data storage:

- **techniques**: Maps technique IDs to complete technique details
- **owner-techniques**: Indexed mapping of owners to their technique IDs
- **owner-technique-count**: Tracks the number of techniques per owner
- **technique-hash-registry**: Maps technique hashes to IDs for duplicate prevention

### Technique Properties

Each registered technique stores:
- `owner`: Principal address of the technique owner
- `name`: ASCII string (max 100 characters)
- `description`: UTF-8 string (max 500 characters)
- `category`: ASCII string (max 50 characters)
- `registration-date`: Block height at registration
- `is-active`: Boolean status flag

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd sports-technique
```

2. Navigate to the contract directory:
```bash
cd sports-technique_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Registering a Technique

```clarity
(contract-call? .sports-technique register-technique
  "High-Intensity Interval Protocol"
  "A specialized training methodology for improving cardiovascular endurance through structured interval patterns"
  "Cardiovascular Training"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Transferring Ownership

```clarity
(contract-call? .sports-technique transfer-technique
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

### Deactivating a Technique

```clarity
(contract-call? .sports-technique deactivate-technique u1)
```

### Reactivating a Technique

```clarity
(contract-call? .sports-technique reactivate-technique u1)
```

### Querying Technique Information

```clarity
;; Get technique by ID
(contract-call? .sports-technique get-technique u1)

;; Get technique by hash
(contract-call? .sports-technique get-technique-by-hash
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)

;; Get owner's technique count
(contract-call? .sports-technique get-owner-technique-count
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)

;; Get registration fee
(contract-call? .sports-technique get-registration-fee)

;; Get total techniques registered
(contract-call? .sports-technique get-total-techniques)
```

## Contract Functions Documentation

### Public Functions

#### `register-technique`
Registers a new training technique or sports innovation.

**Parameters:**
- `name` (string-ascii 100): Name of the technique
- `description` (string-utf8 500): Detailed description
- `category` (string-ascii 50): Category classification
- `technique-hash` (buff 32): Cryptographic hash for duplicate prevention

**Returns:** `(response uint uint)` - The new technique ID on success

**Requires:** Payment of registration fee in STX

**Errors:**
- `u104`: Invalid input (empty fields)
- `u102`: Technique hash already registered

#### `transfer-technique`
Transfers ownership of a technique to a new principal.

**Parameters:**
- `technique-id` (uint): ID of the technique to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Technique not found
- `u103`: Unauthorized (caller is not owner)

#### `deactivate-technique`
Deactivates a technique (soft delete).

**Parameters:**
- `technique-id` (uint): ID of the technique to deactivate

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Technique not found
- `u103`: Unauthorized (caller is not owner)

#### `reactivate-technique`
Reactivates a previously deactivated technique.

**Parameters:**
- `technique-id` (uint): ID of the technique to reactivate

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Technique not found
- `u103`: Unauthorized (caller is not owner)

#### `update-registration-fee`
Updates the registration fee (contract owner only).

**Parameters:**
- `new-fee` (uint): New fee amount in microSTX

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Owner only operation

### Read-Only Functions

#### `get-technique`
Retrieves technique details by ID.

**Parameters:**
- `technique-id` (uint): ID of the technique

**Returns:** `(response (optional {...}) uint)`

#### `get-technique-by-hash`
Retrieves technique by its cryptographic hash.

**Parameters:**
- `technique-hash` (buff 32): Hash of the technique

**Returns:** `(response (optional {...}) uint)`

#### `get-owner-technique`
Gets a specific technique owned by an address using an index.

**Parameters:**
- `owner` (principal): Address of the owner
- `index` (uint): Index position in owner's technique list

**Returns:** `(response (optional {...}) uint)`

#### `get-owner-technique-count`
Returns the number of techniques owned by an address.

**Parameters:**
- `owner` (principal): Address to query

**Returns:** `(response uint uint)`

#### `get-registration-fee`
Returns the current registration fee.

**Returns:** `(response uint uint)`

#### `get-total-techniques`
Returns the total number of registered techniques.

**Returns:** `(response uint uint)`

#### `is-technique-owner`
Verifies if a principal is the owner of a technique.

**Parameters:**
- `technique-id` (uint): ID of the technique
- `caller` (principal): Address to verify

**Returns:** `(response bool uint)`

## Testing

The project includes a comprehensive test suite using Vitest and Clarinet SDK.

### Run Tests

```bash
cd sports-technique_contract
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode

```bash
npm run test:watch
```

## Deployment Guide

### Local Development (Clarinet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .sports-technique get-total-techniques)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the contract deployment on a Stacks blockchain explorer

## Security Notes

### Best Practices

- **Hash Generation**: Always generate technique hashes off-chain using cryptographic algorithms (SHA-256 recommended)
- **Fee Payments**: Ensure sufficient STX balance before registering techniques
- **Ownership Verification**: Always verify ownership before attempting transfers or status changes
- **Input Validation**: The contract validates input lengths, but ensure data quality before submission
- **Duplicate Prevention**: The contract prevents duplicate hash registrations automatically

### Known Limitations

- Once registered, technique details (name, description, category) cannot be modified
- Deactivation is reversible; there is no permanent deletion
- Registration fee is paid to the contract owner (deployer address)
- Technique hashes must be exactly 32 bytes

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Technique not found
- `u102`: Technique hash already registered (duplicate)
- `u103`: Unauthorized action (not technique owner)
- `u104`: Invalid input (empty required fields)

### Recommendations

1. **Before Registration**:
   - Verify technique hash uniqueness
   - Ensure all required fields are populated
   - Confirm sufficient STX balance for fee

2. **After Registration**:
   - Store the returned technique ID securely
   - Keep records of technique hashes for future reference
   - Monitor ownership status periodically

3. **For Contract Owner**:
   - Set appropriate registration fees based on network conditions
   - Monitor contract usage and fee collection
   - Consider community governance for fee adjustments

## License

This project's license should be specified by the project maintainers.

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the project repository.
