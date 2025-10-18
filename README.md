# Quantum Algorithm IP Registry

A decentralized intellectual property registry smart contract for quantum computing algorithms and quantum circuit designs built on the Stacks blockchain using Clarity.

## Overview

The Quantum Algorithm IP Registry enables researchers, developers, and organizations to register, manage, and license their quantum computing algorithms and circuit designs on the blockchain. This contract provides a transparent, immutable record of ownership and licensing for quantum computing intellectual property.

## Features

- **Algorithm Registration**: Register quantum algorithms and circuit designs with comprehensive metadata
- **Ownership Management**: Transfer ownership of registered algorithms between principals
- **License Management**: Grant, revoke, and track licenses for algorithm usage
- **Patent Tracking**: Track patent-pending status for algorithms
- **Public Access Control**: Configure algorithms as public or private
- **Royalty Configuration**: Set royalty percentages for algorithm licensing (0-100%)
- **Name Uniqueness**: Ensure unique algorithm names across the registry
- **License Expiration**: Support for time-limited licenses with expiry dates
- **Ownership Tracking**: Query all algorithms owned by a specific principal

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Maximum Algorithms per Owner**: 100
- **Name Length**: Up to 100 ASCII characters
- **Description Length**: Up to 500 UTF-8 characters
- **Algorithm Type Length**: Up to 50 ASCII characters
- **Circuit Hash Length**: 64 ASCII characters (suitable for SHA-256 hashes)
- **Royalty Range**: 0-10000 (representing 0.00% to 100.00%)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd quantum-algorithm
```

2. Navigate to the contract directory:
```bash
cd quantum-algorithm_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Register a Quantum Algorithm

```clarity
(contract-call? .quantum-algorithm register-algorithm
    "Shor-Algorithm-Variant"
    u"Optimized implementation of Shor's algorithm for integer factorization"
    "cryptography"
    "a7b3c4d5e6f7890abcdef1234567890abcdef1234567890abcdef1234567890"
    true    ;; patent-pending
    false   ;; public-access
    "Proprietary"
    u500    ;; 5.00% royalty
    true    ;; transferable
)
```

### Transfer Ownership

```clarity
(contract-call? .quantum-algorithm transfer-ownership
    u1    ;; algorithm-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC
)
```

### Grant a License

```clarity
(contract-call? .quantum-algorithm grant-license
    u1    ;; algorithm-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC    ;; licensee
    (some u144000)    ;; expiry-date (block height)
)
```

### Query Algorithm Information

```clarity
;; Get algorithm details
(contract-call? .quantum-algorithm get-algorithm u1)

;; Get license information
(contract-call? .quantum-algorithm get-license-info u1)

;; Check if user has active license
(contract-call? .quantum-algorithm has-active-license
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC
)

;; Get all algorithms owned by a principal
(contract-call? .quantum-algorithm get-owner-algorithms
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

## Contract Functions Documentation

### Public Functions

#### register-algorithm

Registers a new quantum algorithm in the registry.

**Parameters:**
- `name` (string-ascii 100): Unique algorithm name
- `description` (string-utf8 500): Algorithm description
- `algorithm-type` (string-ascii 50): Type (e.g., "optimization", "cryptography", "simulation")
- `circuit-hash` (string-ascii 64): Hash of the quantum circuit design
- `patent-pending` (bool): Patent application status
- `public-access` (bool): Whether the algorithm is publicly accessible
- `license-type` (string-ascii 50): License type (e.g., "MIT", "Apache", "Proprietary")
- `royalty-percentage` (uint): Royalty percentage (0-10000)
- `transferable` (bool): Whether licenses can be transferred

**Returns:** `(ok uint)` - The algorithm ID

**Errors:**
- `err-already-registered (u102)`: Algorithm name already exists
- `err-invalid-input (u104)`: Invalid royalty percentage (>100%)

#### transfer-ownership

Transfers algorithm ownership to a new principal.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `new-owner` (principal): New owner's principal

**Returns:** `(ok true)`

**Errors:**
- `err-not-found (u101)`: Algorithm not found
- `err-unauthorized (u103)`: Caller is not the owner

#### grant-license

Grants a license to use an algorithm.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `licensee` (principal): License recipient
- `expiry-date` (optional uint): License expiration block height

**Returns:** `(ok true)`

**Errors:**
- `err-not-found (u101)`: Algorithm not found
- `err-unauthorized (u103)`: Caller is not the owner or license is not transferable

#### revoke-license

Revokes a previously granted license.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `licensee` (principal): Licensee whose license should be revoked

**Returns:** `(ok true)`

**Errors:**
- `err-not-found (u101)`: Algorithm or license not found
- `err-unauthorized (u103)`: Caller is not the owner

#### update-algorithm-metadata

Updates algorithm description and public access settings.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `description` (string-utf8 500): New description
- `public-access` (bool): Public access setting

**Returns:** `(ok true)`

**Errors:**
- `err-not-found (u101)`: Algorithm not found
- `err-unauthorized (u103)`: Caller is not the owner

#### update-patent-status

Updates the patent-pending status of an algorithm.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `patent-pending` (bool): New patent status

**Returns:** `(ok true)`

**Errors:**
- `err-not-found (u101)`: Algorithm not found
- `err-unauthorized (u103)`: Caller is not the owner

### Read-Only Functions

#### get-algorithm

Retrieves algorithm details.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier

**Returns:** `(ok (optional {...}))` - Algorithm data or none

#### get-license-info

Retrieves license information for an algorithm.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier

**Returns:** `(ok (optional {...}))` - License data or none

#### get-granted-license

Retrieves details of a granted license.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `licensee` (principal): Licensee principal

**Returns:** `(ok (optional {...}))` - Granted license data or none

#### get-owner-algorithms

Retrieves all algorithm IDs owned by a principal.

**Parameters:**
- `owner` (principal): Owner's principal

**Returns:** `(ok (optional (list 100 uint)))` - List of algorithm IDs or none

#### get-algorithm-by-name

Retrieves algorithm ID by name.

**Parameters:**
- `name` (string-ascii 100): Algorithm name

**Returns:** `(ok (optional uint))` - Algorithm ID or none

#### get-algorithm-count

Returns the total number of registered algorithms.

**Returns:** `(ok uint)` - Total algorithm count

#### has-active-license

Checks if a principal has an active license for an algorithm.

**Parameters:**
- `algorithm-id` (uint): Algorithm identifier
- `user` (principal): User to check

**Returns:** `(ok bool)` - True if user has active license, is the owner, or algorithm is public

#### is-name-available

Checks if an algorithm name is available for registration.

**Parameters:**
- `name` (string-ascii 100): Algorithm name to check

**Returns:** `(ok bool)` - True if name is available

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. The contract is automatically deployed in the console environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --mainnet
```

3. Verify the contract on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control

- **Owner-Only Operations**: Only algorithm owners can transfer ownership, grant/revoke licenses, and update metadata
- **License Restrictions**: Licenses can only be granted if the license is marked as transferable or the algorithm has public access enabled
- **Name Uniqueness**: Algorithm names are enforced to be unique across the registry

### Validation

- **Royalty Limits**: Royalty percentages are capped at 100% (10000 basis points)
- **Input Validation**: All user inputs are validated before state changes
- **Existence Checks**: All operations verify that referenced algorithms and licenses exist

### Best Practices

1. **Circuit Hash Verification**: Always verify circuit hashes off-chain before trusting algorithm implementations
2. **License Expiration**: Monitor license expiry dates to ensure compliance
3. **Ownership Transfers**: Verify recipient addresses before transferring ownership
4. **Patent Status**: Regularly update patent-pending status as patent applications progress
5. **Royalty Rates**: Set reasonable royalty percentages to encourage adoption
6. **Name Selection**: Choose descriptive, unique names for your algorithms

### Known Limitations

- **Maximum Ownership**: Each principal can own up to 100 algorithms
- **No Built-in Payments**: Royalty payments must be implemented separately
- **Immutable Registration Data**: Core algorithm data (name, type, circuit-hash) cannot be modified after registration
- **No Multi-Signature Support**: Ownership is single-principal based
- **License Transfer**: Granted licenses cannot be transferred between licensees

## Data Structures

### Algorithm Record
```clarity
{
    owner: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    algorithm-type: (string-ascii 50),
    circuit-hash: (string-ascii 64),
    registration-date: uint,
    patent-pending: bool,
    public-access: bool
}
```

### License Record
```clarity
{
    license-type: (string-ascii 50),
    royalty-percentage: uint,
    transferable: bool
}
```

### Granted License Record
```clarity
{
    granted-date: uint,
    expiry-date: (optional uint),
    active: bool
}
```

## Error Codes

- `u100` - `err-owner-only`: Operation restricted to contract owner
- `u101` - `err-not-found`: Algorithm or license not found
- `u102` - `err-already-registered`: Algorithm name already registered
- `u103` - `err-unauthorized`: Caller not authorized for this operation
- `u104` - `err-invalid-input`: Invalid input parameter
- `u105` - `err-transfer-failed`: Transfer operation failed

## License

This smart contract is provided as-is for quantum algorithm IP registry purposes. Please review and customize according to your specific requirements and legal considerations.

## Contributing

Contributions are welcome. Please ensure all changes include appropriate tests and documentation updates.

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the development team.
