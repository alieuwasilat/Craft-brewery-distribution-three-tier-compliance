# Craft Brewery Distribution Three-Tier Compliance

A blockchain-based platform for managing craft brewery distribution operations while ensuring compliance with three-tier alcohol beverage regulations.

## Overview

This smart contract system provides transparent management of wholesaler relationships, inventory shipment tracking, and regulatory compliance for craft breweries operating within the three-tier distribution system. The platform ensures adherence to state and federal alcohol beverage regulations while optimizing distribution logistics.

## Features

### Distributor Contract Management
- Register licensed distributors with state compliance data
- Document contract terms and territory assignments
- Track distributor licenses and renewal dates
- Maintain distributor performance metrics
- Manage multi-state distribution networks

### Shipment Tracking
- Record brewery-to-distributor shipments
- Track inventory quantities and product types
- Monitor shipment status and delivery confirmation
- Document batch numbers and production dates
- Enable chain-of-custody verification

### Regulatory Compliance
- Enforce three-tier system requirements
- Validate distributor licenses before shipments
- Track state-specific compliance requirements
- Document regulatory reporting data
- Maintain audit trails for compliance verification

### Territory Management
- Define distributor territories by state/region
- Prevent territory conflicts
- Track market coverage and gaps
- Coordinate multi-distributor regions
- Optimize distribution network efficiency

### Delivery Coordination
- Schedule shipment deliveries
- Track delivery windows and confirmations
- Document receiving signatures
- Monitor on-time delivery performance
- Enable real-time logistics visibility

## Smart Contract Architecture

The system implements a single comprehensive contract:

- **brewery-distribution-coordinator**: Core contract managing distributor relationships, shipment tracking, compliance validation, territory assignments, and delivery coordination for three-tier compliant operations.

## Data Structures

### Distributor Record
- Distributor ID
- Legal business name
- License numbers (by state)
- Territory assignments
- Contract terms and dates
- Performance metrics

### Shipment Record
- Shipment ID
- Origin brewery location
- Destination distributor
- Product manifest
- Quantities and batch numbers
- Shipment and delivery dates
- Compliance validation status

### Compliance Record
- State jurisdiction
- License validation
- Regulatory requirements met
- Reporting documentation
- Audit trail entries

### Territory Assignment
- State/region definition
- Assigned distributor
- Exclusivity terms
- Territory boundaries
- Coverage status

## Benefits

- **Regulatory Compliance**: Automated three-tier system enforcement
- **Transparency**: Immutable record of all distribution activities
- **Efficiency**: Streamlined distributor coordination and shipment tracking
- **Auditability**: Complete compliance documentation for regulators
- **Market Coverage**: Optimized territory management and distribution reach
- **Traceability**: Full chain-of-custody from brewery to distributor

## Technology Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for contract deployment
- Node.js for testing environment

### Installation
```bash
# Clone the repository
git clone https://github.com/alieuwasilat/Craft-brewery-distribution-three-tier-compliance.git

# Navigate to project directory
cd Craft-brewery-distribution-three-tier-compliance

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Usage Examples

### Register Distributor
Register a licensed distributor with state compliance credentials and territory assignment.

### Create Shipment
Document a brewery-to-distributor shipment with product manifest and compliance validation.

### Validate Compliance
Verify distributor licenses and regulatory requirements before authorizing shipment.

### Confirm Delivery
Record delivery confirmation with receiving documentation and signature verification.

## Three-Tier Compliance

This platform supports alcohol beverage regulatory compliance by:
- Maintaining separation between production, distribution, and retail tiers
- Validating distributor licenses before shipments
- Documenting all transactions for regulatory reporting
- Preventing direct-to-retail sales from breweries
- Supporting state-specific compliance requirements
- Enabling audit trails for regulatory authorities

## Security Considerations

- Access control for distributor registration
- License validation before shipment authorization
- Immutable compliance documentation
- Protected business relationship data
- Tamper-proof audit trails

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built to support craft breweries in maintaining regulatory compliance while efficiently managing distribution operations within the three-tier system.
