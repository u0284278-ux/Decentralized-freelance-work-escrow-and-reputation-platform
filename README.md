# Decentralized Freelance Work Escrow and Reputation Platform

## Overview

This project implements a decentralized platform that connects clients and freelancers using escrowed payments, on-chain milestones, and portable reputation. The goal is to reduce reliance on centralized platforms and enable users to carry their reputation between marketplaces.

A global marketplace with 100k freelancers can use this system so that work agreements, milestones, and disputes are reflected on-chain, while crypto payments are released automatically when conditions are met.

## Architecture

The Clarinet workspace is structured as:

- `Clarinet.toml` – Clarinet configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network configuration
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests and scripts

The system is conceptually split into four self-contained contracts (no traits or cross-contract calls):

- `user-identity-and-reputation`
- `job-posting-and-bidding`
- `escrow-and-milestone-release`
- `dispute-resolution-dao`

## Contracts

### `user-identity-and-reputation`

Manages unique user profiles, verified credentials, and an aggregated reputation score based on completed jobs and dispute outcomes.

### `job-posting-and-bidding`

Allows clients to post jobs, define milestones and budgets, and receive bids from freelancers with transparent terms on-chain.

### `escrow-and-milestone-release`

Locks client funds for each milestone and supports conditional release when both parties approve or an arbitrator resolves a dispute.

### `dispute-resolution-dao`

Coordinates decentralized jurors/arbitrators who stake tokens, review evidence, and vote on dispute outcomes with incentives and slashing.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and further changes.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used; each contract operates on its own data.
- Off-chain services handle UX, payments integration, and complex DAO governance.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

