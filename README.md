# Bonsai Nursery Tree Age Provenance Tracking

A blockchain-based horticultural specialty platform built on the Stacks blockchain using Clarity smart contracts. This system documents tree history, tracks styling techniques, manages rare specimen inventory, and provides authentic provenance verification for bonsai collectors and enthusiasts.

## Overview

This decentralized platform provides comprehensive bonsai tree lifecycle management, from seedling documentation to mature specimen authentication. All historical records are stored immutably on-chain, ensuring provenance authenticity and facilitating transparent transactions in the rare bonsai marketplace.

## Features

### Tree Provenance Documentation
- Record complete tree age and origin history
- Track species information and genetics
- Document acquisition and ownership transfers
- Maintain verifiable chain of custody
- Authenticate rare specimen origins

### Styling History Tracking
- Log all styling interventions and techniques
- Record wire training periods and adjustments
- Document pruning schedules and methods
- Track branch development and reshaping
- Maintain historical photographs and notes

### Care Schedule Management
- Create customized watering schedules
- Plan fertilization and feeding programs
- Schedule repotting and root maintenance
- Track soil composition changes
- Monitor seasonal care adjustments

### Sales Coordination
- List trees for sale with complete provenance
- Facilitate secure ownership transfers
- Maintain pricing and valuation history
- Coordinate buyer-seller communications
- Record transaction authenticity

### Specimen Authentication
- Verify rare species authenticity
- Validate age claims and documentation
- Certify styling master attributions
- Prevent fraud and misrepresentation
- Build trust in the bonsai marketplace

## Smart Contracts

### bonsai-provenance-tracker
The main contract coordinating all nursery operations including:
- Tree age and origin documentation
- Styling history and technique tracking
- Care schedule management
- Sales and ownership transfers
- Provenance authentication

## Technical Architecture

### Built With
- **Clarity Language**: Smart contract development
- **Stacks Blockchain**: Layer-1 blockchain for Bitcoin
- **Clarinet**: Development and testing framework

### Data Structures
- Tree provenance records
- Styling intervention logs
- Care schedule entries
- Ownership transfer history
- Authentication certificates

## Getting Started

### Prerequisites
```bash
# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
```

### Installation
```bash
# Clone the repository
git clone https://github.com/yasminfaruk30/Bonsai-nursery-tree-age-provenance-tracking.git

# Navigate to project directory
cd Bonsai-nursery-tree-age-provenance-tracking

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development Workflow
```bash
# Create new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run console
clarinet console

# Deploy contracts
clarinet deploy
```

## Project Structure
```
Bonsai-nursery-tree-age-provenance-tracking/
├── contracts/
│   └── bonsai-provenance-tracker.clar
├── tests/
│   └── bonsai-provenance-tracker.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

## Bonsai Expertise

This platform supports horticultural professionals including:
- Bonsai nursery operators
- Master styling practitioners
- Rare specimen collectors
- Authentication specialists
- Marketplace facilitators

## Use Cases

1. **Specialty Nurseries**: Professional bonsai cultivation and sales
2. **Collector Networks**: Rare specimen authentication and trading
3. **Master Studios**: Styling documentation and attribution
4. **Show Organizations**: Exhibition provenance verification
5. **Educational Institutions**: Teaching history and technique preservation

## Authentication Benefits

- Immutable provenance records
- Transparent ownership history
- Verifiable age documentation
- Styling master attribution
- Fraud prevention and trust

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

Project Repository: [https://github.com/yasminfaruk30/Bonsai-nursery-tree-age-provenance-tracking](https://github.com/yasminfaruk30/Bonsai-nursery-tree-age-provenance-tracking)

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarity language documentation and community
- Clarinet development team
- International bonsai community and styling masters
