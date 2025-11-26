# LoyaltyRewards - Decentralized Customer Loyalty Platform

A blockchain-based rewards program for earning and redeeming loyalty points built on the Stacks blockchain using Clarity smart contracts.

## Overview

LoyaltyRewards transforms customer loyalty programs by providing a transparent, decentralized platform where members can earn and redeem points across multiple partners while maintaining complete control over their rewards on-chain.

## Features

### For Loyalty Partners
- **Partner Registration**: Register as a verified loyalty program partner
- **Points Distribution**: Set point values for three membership tiers (starter, regular, elite)
- **Rewards Tracking**: Monitor the number of rewards issued to members
- **Engagement Metrics**: Include engagement rates (0-100) with each points distribution

### For Members
- **Tiered Membership**: Earn rewards across three levels (basic, standard, premium)
- **Account Customization**: Set points balance limits, enable auto-redemption, and choose membership tiers
- **Rewards Management**: Earn and redeem rewards with complete on-chain records
- **Transparent Pricing**: Access real-time point values for all membership tiers

### For Program Administrators
- **Points Management**: Update base point values as program evolves
- **Engagement Controls**: Adjust engagement booster multipliers
- **Partner Management**: Suspend partner verification when necessary

## Membership Tiers

1. **Basic (Starter)**: Entry-level membership for new customers
2. **Standard (Regular)**: Mid-tier membership for active customers (2x base points)
3. **Premium (Elite)**: Top-tier membership for VIP customers (3x base points)

## Smart Contract Functions

### Read-Only Functions

- `get-current-points-history`: Retrieve current point values across all membership tiers
- `get-points-by-tier`: Get point value for a specific membership tier
- `get-member-account`: View member account settings and preferences
- `calculate-total-points`: Calculate total points for given quantity and tier
- `get-engagement-rate`: Get the current engagement rate
- `check-partner-status`: Verify if an address is a verified partner

### Public Functions

- `register-as-partner`: Register as a loyalty program partner
- `submit-points-distribution`: Submit point values and engagement rate (partners only)
- `configure-member-preferences`: Set up member account preferences
- `earn-rewards`: Record earning of new loyalty rewards
- `redeem-rewards`: Redeem earned loyalty rewards

### Admin Functions

- `update-base-points-value`: Update the base point value
- `update-engagement-booster`: Adjust engagement booster multiplier
- `suspend-partner-verification`: Remove partner verification status

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarity CLI (for development/testing)

### Deployment

1. Deploy the contract to Stacks blockchain:
```bash
clarinet contract deploy loyalty-rewards
```

2. Initialize as program manager (automatic upon deployment - deployer becomes manager)

### Usage Examples

**Register as a Partner:**
```clarity
(contract-call? .loyalty-rewards register-as-partner)
```

**Configure Member Preferences:**
```clarity
(contract-call? .loyalty-rewards configure-member-preferences u5000000 true "premium")
```

**Earn Rewards:**
```clarity
(contract-call? .loyalty-rewards earn-rewards 0x1234... "standard")
```

**Redeem Rewards:**
```clarity
(contract-call? .loyalty-rewards redeem-rewards 0x1234...)
```

## Security Considerations

- Only verified partners can submit points distributions
- Partners must submit points in ascending order (starter < regular < elite)
- Engagement rates are capped at 100
- Only reward recipients can redeem their own rewards
- Admin functions are restricted to contract deployer
- Prevention of duplicate partner registrations

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development

Start a local Stacks node:
```bash
clarinet integrate
```

## Error Codes

- `u1000`: Manager-only function called by non-manager
- `u1001`: Invalid points amount provided
- `u1002`: Invalid engagement rate (must be ≤ 100)
- `u1003`: Access restricted - unauthorized attempt
- `u1004`: Already registered as partner
- `u1005`: Partner not registered

## Use Cases

### Retail Programs
- Multi-store loyalty points system
- Cross-brand reward redemption
- Seasonal points bonuses
- Birthday and milestone rewards

### Hospitality Industry
- Hotel chain rewards programs
- Restaurant loyalty systems
- Travel rewards aggregation
- VIP guest recognition

### E-Commerce Platforms
- Online shopping rewards
- Referral bonus programs
- Purchase milestone incentives
- Member-exclusive deals

### Service Industries
- Subscription service rewards
- Professional service points
- Educational program incentives
- Wellness and fitness rewards

### Financial Services
- Credit card rewards integration
- Banking loyalty programs
- Investment milestone bonuses
- Financial literacy incentives

## Architecture

### Data Structure
- **Points History**: Block-height indexed point value records
- **Loyalty Partners**: Registry of verified program partners
- **Member Accounts**: Customizable member preferences and balances
- **Rewards History**: Complete history of earned and redeemed rewards

### Access Control
- **Program Manager**: Full administrative control
- **Partners**: Points distribution submission rights
- **Members**: Rewards earning and redemption rights

### Rewards Flow
```
1. Member calls earn-rewards()
   └─> Reward record created (redeemed: false)
   └─> Points calculated based on tier
   
2. Member calls redeem-rewards()
   └─> Reward record updated (redeemed: true)
   └─> Points applied to member balance
   
3. Transaction recorded permanently on-chain
```

## Security Features

- Role-based access control
- Ascending points validation
- Recipient-only redemption rights
- Duplicate registration prevention
- Block-height timestamping
- Immutable rewards audit trail
- Two-phase earn and redeem process

## Points Economics

### Point Value Structure
```
Starter Points:  1000 (base value)
Regular Points:  2000 (2x multiplier)
Elite Points:    3000 (3x multiplier)
```

### Engagement Booster
- Base: 150% (1.5x)
- Applied to rewards calculations
- Adjustable by program manager
- Reflects program health and activity

## Roadmap

- [ ] Multi-partner reward pooling
- [ ] Points expiration system
- [ ] Tiered redemption options
- [ ] NFT-based membership cards
- [ ] Cross-chain loyalty integration
- [ ] Partner reputation scoring
- [ ] Automated tier upgrades
- [ ] Social sharing rewards

## Performance Metrics

- Average reward earning: 1 block (~10 minutes)
- Maximum rewards per member: Unlimited
- Points distribution updates: Real-time
- Query latency: <100ms (read-only functions)
- Partner verification time: Instant

## Best Practices

### For Partners
- Submit points distributions regularly
- Maintain consistent engagement rates
- Monitor reward redemption patterns
- Communicate program changes to members

### For Members
- Redeem rewards promptly
- Set realistic points balance limits
- Choose appropriate membership tier
- Track reward earning history

### For Program Managers
- Monitor partner activity levels
- Adjust base points based on program growth
- Review engagement booster effectiveness
- Maintain partner diversity

## Partner Integration

### API Integration
Partners can integrate the loyalty program into their systems:

```javascript
// Example: Earn rewards on purchase
async function awardPurchaseRewards(memberId, purchaseAmount) {
  const tier = determineTier(purchaseAmount);
  const rewardId = generateRewardId(memberId, purchaseAmount);
  
  await contractCall('earn-rewards', [rewardId, tier]);
}
```

### Webhook Support
Real-time notifications for:
- New reward earnings
- Reward redemptions
- Tier upgrades
- Balance milestones

## Analytics Dashboard

### Key Metrics
- Total points distributed
- Active member count
- Redemption rate
- Average member lifetime value
- Partner engagement scores
- Tier distribution analysis

### Reporting
- Monthly activity reports
- Partner performance analytics
- Member engagement trends
- Points liability tracking

