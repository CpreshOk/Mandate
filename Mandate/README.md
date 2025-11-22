# Mandate - Stacks-Powered Democratic Consensus Protocol

Mandate is a decentralized democratic voting framework built on Stacks that enables communities to submit proposals, vote transparently, and reach consensus on collective decisions through immutable, Bitcoin-backed mechanisms.

## Overview

Mandate leverages Stacks' Bitcoin-native architecture to create trustless voting infrastructure for democratic communities. Voters deposit STX tokens to gain voting power, submit proposals for community deliberation, and collectively determine outcomes through transparent voting—all secured by Bitcoin finality.

## Features

**Deposit-Based Voting Power**: Voters deposit STX tokens to gain voting weight proportional to their stake. One token equals one vote on proposals.

**Democratic Proposal System**: Community members with sufficient deposit (1M microSTX minimum) can submit proposals with comprehensive details and classification for community consideration.

**Time-Limited Voting Windows**: Each proposal runs for approximately 7 days (~1008 blocks). Voters approve or reject using their deposited tokens. Results determined by majority vote.

**Immutable Voting Records**: All proposals, votes, and outcomes immutably recorded on the Stacks blockchain, ensuring transparency and preventing manipulation.

**Shared Treasury Management**: Community treasury pools and distributes funds based on passed proposals, with all transactions permanently recorded on-chain.

**Flexible Voter Participation**: Voters maintain full control over their deposits, able to increase and withdraw amounts as needed.

## Contract Functions

### Public Functions

`submit-proposal (title body ptype)` - Submit a new proposal for community voting. Requires minimum deposit threshold.

`register-voter-deposit (amount)` - Deposit STX tokens to gain voting power and participation rights.

`vote-on-proposal (proposal-id direction)` - Vote "approve" or "reject" on an active proposal.

`finalize-proposal-voting (proposal-id)` - Tally votes and determine proposal outcome after voting window expires.

`withdraw-voter-deposit (amount)` - Withdraw deposited STX tokens.

### Read-Only Functions

`fetch-proposal (proposal-id)` - Retrieve proposal details and vote tallies.

`fetch-vote-info (proposal-id voter)` - Check voter's vote and weight on a proposal.

`fetch-voter-info (voter)` - View voter's deposit amount and participation history.

`fetch-total-deposits` - View total STX deposited in governance.

`fetch-proposal-count` - View total number of proposals submitted.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/CpreshOk/mandate.git
cd mandate
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Register as Voter**
```
(contract-call? .mandate register-voter-deposit u1000000)
```

**Step 2: Submit a Proposal**
```
(contract-call? .mandate submit-proposal 
  "Community Treasury Allocation" 
  "Allocate 500 STX to fund community development initiatives" 
  "fund-allocation")
```

**Step 3: Vote**
```
(contract-call? .mandate vote-on-proposal u0 "approve")
```

**Step 4: Finalize**
```
(contract-call? .mandate finalize-proposal-voting u0)
```

## Architecture

**Smart Contract Core**: Voting logic implemented in Clarity, enabling trustless proposal and voting mechanics.

**Bitcoin Settlement**: All voting decisions finalized on Stacks with Bitcoin-backed cryptographic security.

**Transparent Ledger**: Proposals, votes, and deposits permanently stored on-chain for complete auditability.

**Modular Design**: Clean separation of voting, treasury, and deposit management.

## Security Considerations

**Economic Barriers to Spam**: Minimum deposit requirement prevents frivolous proposals and spam voting.

**Immutable Voting Windows**: Fixed voting periods prevent manipulation or surprise voting.

**Complete Audit Trail**: All decisions permanently recorded, enabling full transparency and accountability.

**Access Control**: Only depositing voters can vote or submit proposals.

**Duplicate Vote Prevention**: Vote tracking prevents voters from voting multiple times on single proposals.

## Proposal Types

**fund-allocation**: Community fund distribution and budget decisions

**rule-amendment**: Governance policy updates and amendments

**capability-expansion**: New features and capability additions

## Roadmap

- Vote delegation and proxy voting systems
- Multi-signature treasury controls for high-value operations
- Automated budget planning and allocation schedules
- Bitcoin DeFi ecosystem integrations
- Community voting portal and dashboard
- Advanced voting mechanisms (quadratic voting, weighted voting)

## Contributing

Contributions welcome! Submit issues and pull requests to enhance Mandate.
