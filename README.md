# Tuition Payment Splitter

An automated blockchain system that splits tuition payments into multiple predefined wallets, providing transparent and immutable distribution of educational fees on the Stacks blockchain.

## Overview

The Tuition Payment Splitter provides an automated, trustless solution for educational institutions to distribute incoming tuition payments across various departments and fee categories. By leveraging blockchain technology, this system ensures transparency, accuracy, and immutability in financial distributions.

## Features

### Fee Split Engine Contract
- Automatically divide incoming payments based on preset ratios
- Support for multiple beneficiary wallets
- Configurable percentage allocations
- Real-time payment processing
- Minimum payment thresholds
- Emergency pause functionality
- Owner-controlled configuration updates

### Transaction Ledger Contract
- Record all fee distributions immutably
- Complete audit trail for compliance
- Query historical payment distributions
- Per-wallet distribution tracking
- Aggregated payment statistics
- Time-stamped transaction records
- Transparent financial reporting

## Architecture

The system consists of two interconnected smart contracts:

1. **fee-split-engine**: Handles incoming payments and distributes them according to configured ratios
2. **transaction-ledger**: Maintains immutable records of all payment distributions for auditing

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Suite

## Use Cases

- **School Fees Distribution**: Automatic split between administration, facilities, and operational costs
- **Department Allocations**: Direct funding to academic departments based on enrollment
- **Lab Fees**: Separate tracking and distribution for laboratory and equipment fees
- **Facility Fees**: Dedicated allocation for building maintenance and utilities
- **Technology Fees**: Separate fund for IT infrastructure and digital resources
- **Library Fees**: Direct funding to library operations and acquisitions
- **Activity Fees**: Student services and extracurricular program funding

## Benefits

- **Automation**: Eliminates manual payment distribution processes
- **Transparency**: All stakeholders can verify payment distributions
- **Accuracy**: Mathematical precision in fee splitting
- **Immutability**: Permanent record of all transactions
- **Efficiency**: Instant distribution upon payment receipt
- **Auditability**: Complete financial trail for regulatory compliance
- **Trustless**: No intermediary required for fund distribution

## Financial Management

### Distribution Logic
- Payments automatically split upon receipt
- Percentage-based allocation (supports up to 4 decimal places)
- Remainder handling for indivisible amounts
- Configurable beneficiary wallets
- Dynamic ratio adjustments (owner-only)

### Audit Capabilities
- Per-transaction detailed records
- Wallet-specific distribution history
- Time-based query support
- Aggregate statistics
- Export-ready data format

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/preciousajoko/tuition-payment-splitter.git

# Navigate to project directory
cd tuition-payment-splitter

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run all tests
clarinet test

# Run tests in watch mode
npm run test
```

## Configuration

### Setting Up Payment Distribution

1. Define beneficiary wallets (administration, departments, facilities, etc.)
2. Set percentage allocations for each wallet
3. Configure minimum payment thresholds
4. Enable payment processing

### Example Distribution

```clarity
Administration:  30%
Academic Depts:  25%
Lab Fees:        15%
Facilities:      12%
Technology:      10%
Library:         5%
Activities:      3%
```

## Project Structure

```
tuition-payment-splitter/
├── contracts/
│   ├── fee-split-engine.clar
│   └── transaction-ledger.clar
├── tests/
│   ├── fee-split-engine.test.ts
│   └── transaction-ledger.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Security Features

- Owner-only configuration updates
- Emergency pause mechanism
- Minimum payment validation
- Percentage validation (must sum to 100%)
- Wallet address verification
- Immutable transaction records
- Protected beneficiary management

## Compliance & Reporting

- Real-time distribution tracking
- Historical transaction queries
- Per-wallet allocation reports
- Time-period financial summaries
- Export capabilities for external audits
- Regulatory compliance support

## Integration

The system can integrate with:
- Student information systems
- Payment gateways
- Accounting software
- Financial reporting tools
- Institutional dashboards
- Mobile applications

## Smart Contract Development

### Creating New Contracts
```bash
clarinet contract new <contract-name>
```

### Checking Contract Syntax
```bash
clarinet check
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

## Roadmap

- [ ] Multi-currency support
- [ ] Scheduled distribution adjustments
- [ ] Refund mechanism
- [ ] Partial payment handling
- [ ] Integration with student billing systems
- [ ] Advanced reporting dashboard
- [ ] Email notifications for distributions
- [ ] Mobile app for stakeholder visibility

## Educational Impact

This system modernizes tuition fee management by:
- Reducing administrative overhead
- Increasing financial transparency
- Enabling real-time fund allocation
- Providing stakeholders with verifiable distributions
- Supporting regulatory compliance
- Facilitating faster departmental funding

---

Built with ❤️ for transparent educational finance using Clarity and the Stacks blockchain
