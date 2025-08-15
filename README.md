# StakeFair

**Automated Royalty Distribution for Creators and Stakeholders**

## Overview

StakeFair is a Clarity-based smart contract designed to automate royalty distribution for creative works, intellectual property, and collaborative projects. It ensures that stakeholders receive their fair share of earnings transparently and securely, based on predefined percentages. The system supports registering works, assigning stakeholders, collecting royalties, and withdrawing earnings without manual intervention.

## Key Features

* **Work Registration**: Creators can register their works with a title and royalty rate.
* **Stakeholder Assignment**: Multiple stakeholders can be linked to a work, each with a specific share percentage.
* **Automated Royalty Distribution**: Royalties are proportionally allocated to all registered stakeholders.
* **Secure Earnings Withdrawal**: Stakeholders can withdraw their accumulated earnings directly from the contract.
* **Share Validation**: Prevents total stakeholder shares from exceeding 100 percent.
* **Permission Control**: Only the work creator can assign stakeholders.

## Contract Components

1. **Data Maps**

   * `works`: Stores registered works with creator, title, royalty rate, and total earnings.
   * `work-stakeholders`: Tracks stakeholder share percentages for each work.
   * `earnings`: Records pending payouts for each stakeholder.

2. **Contract Variables**

   * `work-counter`: Tracks the total number of works registered.
   * `contract-owner`: Stores the address of the contract deployer.

3. **Functions**

   * **Public Functions**:

     * `register-work`: Registers a new work with royalty details.
     * `add-stakeholder`: Assigns a stakeholder to a work with a share percentage.
     * `distribute-royalty`: Distributes earnings among stakeholders based on shares.
     * `withdraw-earnings`: Allows stakeholders to claim their earnings.
   * **Read-only Functions**:

     * `get-work-details`: Fetches details of a specific work.
     * `get-stakeholder-share`: Retrieves a stakeholder’s share for a specific work.
     * `get-earnings`: Returns the pending earnings of a stakeholder.
   * **Private Functions**:

     * Handles stakeholder listing, total share calculations, and royalty splitting logic.

## Error Handling

The contract uses predefined error codes for:

* Unauthorized access
* Invalid work or stakeholder data
* Share values exceeding limits
* Insufficient balance for transactions
* Failed STX transfers

## Example Use Case

1. A music producer registers a song on StakeFair with a 15 percent royalty rate.
2. They add two stakeholders — a singer (60 percent share) and a lyricist (40 percent share).
3. Whenever royalties are earned, the producer calls `distribute-royalty` with the amount.
4. The contract automatically allocates STX to each stakeholder’s earnings balance.
5. Stakeholders call `withdraw-earnings` to receive their share.