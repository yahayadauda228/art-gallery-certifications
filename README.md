
A blockchain-based authentication system for artwork that provides immutable certificates of authenticity and maintains complete exhibition histories on the Stacks blockchain.

## Overview

This smart contract enables art galleries, collectors, and artists to establish verifiable provenance records for artworks. Each piece receives a permanent on-chain certificate that tracks ownership transfers, exhibition appearances, authenticity validations, and condition assessments throughout its lifetime.

## Core Capabilities

### Certificate Management
- Mint unique authenticity certificates for artworks with comprehensive metadata
- Store artist information, creation details, medium, dimensions, and initial valuation
- Generate tamper-proof records that remain accessible indefinitely

### Exhibition History Tracking
- Record every gallery showing with venue details, dates, and curator information
- Build transparent exhibition lineage visible to potential buyers
- Validate artwork participation in prestigious collections

### Ownership Registry
- Transfer certificates between verified parties with complete audit trails
- Maintain chronological ownership records with timestamps
- Enable galleries and collectors to prove legitimate possession

### Authenticity Verification
- Allow authorized experts to add verification stamps to certificates
- Support multiple independent authentication confirmations
- Store detailed appraisal information and condition reports

### Access Control
- Designate trusted verifiers who can validate authenticity
- Maintain gallery operator permissions for certificate management
- Implement role-based authorization for sensitive operations

## Technical Structure

**Data Types:**
- Artwork certificates with complete descriptive metadata
- Exhibition records linked to specific certificates
- Verification entries from authorized experts
- Ownership transfer logs with historical context

**Primary Functions:**
- Certificate creation and initialization
- Exhibition history additions
- Ownership transfers with validation
- Expert verification submissions
- Gallery operator management

## Use Cases

**For Galleries:**
- Establish credibility through blockchain-backed certifications
- Provide buyers with transparent provenance documentation
- Maintain permanent records of works passing through collections

**For Collectors:**
- Verify authenticity before purchasing valuable pieces
- Access complete exhibition and ownership histories
- Prove legitimate ownership when reselling

**For Artists:**
- Protect work integrity with immutable authentication
- Track how pieces move through the art world
- Build documented exhibition credentials

## Contract Architecture

The system uses a single consolidated contract that manages all certification operations. Maps store certificate data, exhibition records, verification entries, and ownership transitions keyed by unique certificate identifiers. The contract enforces strict validation rules to ensure data integrity and proper authorization.

## Getting Started

```bash
# Verify contract syntax
clarinet check

# Run test suite
npm test

# Deploy to devnet
clarinet integrate
```

## Security Considerations

- Only designated gallery operators can mint certificates
- Ownership transfers require current owner authorization
- Verification additions restricted to approved experts
- All state changes recorded with block timestamps
- Certificate data immutable once created

## License

MIT License - Open source for transparent provenance tracking
