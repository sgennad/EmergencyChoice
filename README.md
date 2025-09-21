# EmergencyChoice

EmergencyChoice is a time-sensitive voting system for urgent community decisions and crisis management protocols built on the Stacks blockchain using Clarity smart contracts.

## Overview

EmergencyChoice enables rapid community decision-making for emergency situations with configurable voting periods, quorum requirements, and role-based access control. The system is designed for scenarios where traditional governance processes are too slow for urgent matters requiring immediate community response.

## Features

- **Time-Sensitive Voting**: Configurable voting periods from 24 hours to 1 week
- **Role-Based Access Control**: Authorized voters with different roles (emergency response team, community leaders)
- **Quorum Requirements**: Configurable quorum thresholds to ensure sufficient participation
- **Multiple Proposal Types**: Support for emergency, crisis, and general proposals
- **Emergency Contacts**: Crisis-type specific contact management
- **Vote Tracking**: Complete audit trail of all votes with block height timestamps
- **Proposal Execution**: Automatic execution logic for passed proposals
- **Security Controls**: Owner-only administrative functions with proper authorization checks

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Key Parameters

- **Minimum Voting Period**: 144 blocks (~24 hours)
- **Maximum Voting Period**: 1008 blocks (~1 week)
- **Default Voting Period**: 288 blocks (~48 hours)
- **Default Quorum**: 51%
- **Maximum Proposal Title**: 100 ASCII characters
- **Maximum Proposal Description**: 500 UTF-8 characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a command line tool
- [Node.js](https://nodejs.org/) (version 14 or higher)
- [Stacks CLI](https://docs.stacks.co/build-apps/references/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EmergencyChoice_contract
```

2. Install dependencies:
```bash
npm install
```

3. Initialize Clarinet project (if not already done):
```bash
clarinet new .
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Deploying the Contract

```bash
clarinet deploy --testnet
```

### Interacting with the Contract

#### Initialize Authorized Voters

```clarity
(contract-call? .EmergencyChoice initialize-voters
  (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
        'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5))
```

#### Create an Emergency Proposal

```clarity
(contract-call? .EmergencyChoice create-proposal
  "Network Security Update"
  u"Critical security patch required for network stability"
  u288  ;; 48 hour voting period
  "emergency")
```

#### Vote on a Proposal

```clarity
(contract-call? .EmergencyChoice vote u1 true)  ;; Vote YES on proposal #1
```

#### Execute a Proposal

```clarity
(contract-call? .EmergencyChoice execute-proposal u1)
```

#### Check Proposal Status

```clarity
(contract-call? .EmergencyChoice get-proposal-results u1)
```

## Contract Functions

### Public Functions

#### Administrative Functions

- `initialize-voters(voters)` - Initialize multiple authorized voters (owner only)
- `set-voter-status(voter, authorized, role)` - Add/remove authorized voter (owner only)
- `update-quorum-threshold(new-threshold)` - Update quorum requirement (owner only)
- `set-emergency-contact(crisis-type, contact, backup-contact)` - Set emergency contacts (owner only)

#### Governance Functions

- `create-proposal(title, description, voting-period, proposal-type)` - Create new proposal (authorized voters only)
- `vote(proposal-id, vote-yes)` - Cast vote on proposal (authorized voters only)
- `execute-proposal(proposal-id)` - Execute proposal after voting period ends

### Read-Only Functions

- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Get specific vote details
- `is-authorized-voter(voter)` - Check if address is authorized to vote
- `get-voter-role(voter)` - Get voter's role
- `get-proposal-counter()` - Get current proposal count
- `get-quorum-threshold()` - Get current quorum requirement
- `get-emergency-contact(crisis-type)` - Get emergency contact for crisis type
- `is-proposal-active(proposal-id)` - Check if proposal voting is active
- `get-proposal-results(proposal-id)` - Get proposal voting results

## Error Codes

- `u401` - Unauthorized access
- `u404` - Proposal not found
- `u410` - Voting period has ended
- `u411` - Voting period is still active
- `u412` - User has already voted
- `u413` - Insufficient quorum
- `u414` - Proposal already executed
- `u415` - Invalid voting period

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Initialize authorized voters using `initialize-voters`
2. Set emergency contacts using `set-emergency-contact`
3. Configure quorum threshold if different from default (51%)
4. Test with a sample proposal

## Security Considerations

### Access Control

- Contract owner has exclusive rights to administrative functions
- Only authorized voters can create proposals and vote
- Voter authorization can be revoked by the contract owner

### Voting Integrity

- Each voter can only vote once per proposal
- Votes are recorded with block height for auditability
- Quorum requirements prevent minority-driven decisions

### Time-Based Security

- Minimum voting periods prevent rushed decisions
- Maximum voting periods ensure timely resolution
- Block-height based timing prevents manipulation

### Best Practices

1. **Voter Management**: Regularly review and update authorized voter list
2. **Quorum Settings**: Set appropriate quorum based on community size
3. **Emergency Contacts**: Keep emergency contact lists current
4. **Proposal Types**: Use appropriate proposal types for different scenarios
5. **Regular Audits**: Monitor voting patterns and proposal outcomes

## Development

### Running Tests

```bash
clarinet test
```

### Checking Contract

```bash
clarinet check
```

### Local Console

```bash
clarinet console
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support, please open an issue in the repository or contact the development team through the emergency contacts system.