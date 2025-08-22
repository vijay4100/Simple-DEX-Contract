# Simple DEX Contract

## Project Description

The Simple DEX Contract is a decentralized exchange implementation built on Clarity that uses an Automated Market Maker (AMM) model with the constant product formula (x * y = k). This DEX enables users to trade tokens without relying on traditional order books, instead using algorithmic pricing based on supply and demand dynamics.

Key features include:
- **Constant Product Formula**: Implements the proven x * y = k formula used by Uniswap
- **Liquidity Provision**: Users can provide liquidity and earn fees from trades
- **LP Tokens**: Liquidity providers receive LP tokens representing their share of the pool
- **Trading Fees**: 0.3% trading fee distributed to liquidity providers
- **Slippage Protection**: Built-in minimum output guarantees for trades
- **Atomic Swaps**: All trades execute atomically within single transactions

The contract manages a two-token liquidity pool where the product of reserves remains constant, ensuring continuous liquidity and automatic price discovery based on trading activity.

## Project Vision

Our vision is to democratize decentralized trading on the Stacks blockchain by providing:

**Permissionless Trading**: Anyone can trade without KYC, intermediaries, or centralized control
**Continuous Liquidity**: 24/7 trading availability through algorithmic market making  
**Fair Price Discovery**: Transparent, mathematical pricing based on supply and demand
**Yield Generation**: Passive income opportunities for liquidity providers through trading fees

We aim to build the foundational trading infrastructure that enables a thriving DeFi ecosystem on Bitcoin through Stacks, where users maintain complete control over their assets while accessing sophisticated financial primitives.

The Simple DEX serves as a building block for more complex DeFi protocols including yield farming, lending platforms, and synthetic assets, creating a robust financial layer on Bitcoin.

## Future Scope

### Phase 1 (Current Implementation)
- ✅ Basic AMM with constant product formula
- ✅ Single token pair trading (STX/Token)
- ✅ Liquidity provision and LP tokens
- ✅ Trading fee collection (0.3%)

### Phase 2 (Next Quarter)
- **Multi-Token Support**: Support for multiple SIP-010 token pairs
- **Price Oracles**: Integration with external price feeds for better accuracy
- **Advanced Pool Types**: Stable coin pools with different formulas (x + y = k)
- **Liquidity Mining**: Reward programs for early liquidity providers
- **Enhanced UI**: Web interface for easy interaction with the DEX

### Phase 3 (Mid-term Goals)
- **Concentrated Liquidity**: Capital-efficient liquidity provision like Uniswap V3
- **Flash Swaps**: Temporarily borrow tokens for arbitrage within single transaction
- **Multi-hop Routing**: Optimal routing through multiple pools for best prices
- **Governance Token**: Community governance for fee adjustments and upgrades
- **Analytics Dashboard**: Real-time trading metrics and pool performance data

### Phase 4 (Advanced Features)
- **Cross-Chain Trading**: Bridge integration for Bitcoin and other blockchain assets
- **Perpetual Contracts**: Leverage trading with synthetic exposure
- **Options Trading**: Decentralized options markets
- **Insurance Protocols**: Protection against smart contract risks and impermanent loss
- **Institutional Tools**: High-volume trading interfaces and API access

### Phase 5 (Ecosystem Integration)
- **DeFi Composability**: Deep integration with lending, borrowing, and yield protocols
- **NFT Marketplace**: NFT trading with token pair settlements
- **Payment Rails**: Direct merchant integration for crypto payments
- **Mobile SDK**: Native mobile app development toolkit
- **Enterprise Solutions**: White-label DEX solutions for businesses

## Contract Address

**Testnet**: `ST23H4NAHTBH8SRJVCC5T5TPVMFW480Y4R9ED5452.SimpleDEXContract`

### Core Functions

1. **`add-liquidity(amount-a: uint, amount-b: uint, min-lp-tokens: uint)`**
   - Add liquidity to the trading pool
   - Receives LP tokens representing pool ownership
   - Maintains constant ratio for existing pools
   - Parameters:
     - `amount-a`: Amount of token A to deposit
     - `amount-b`: Amount of token B to deposit  
     - `min-lp-tokens`: Minimum LP tokens to receive (slippage protection)

2. **`swap-a-for-b(amount-in: uint, min-amount-out: uint)`**
   - Exchange token A for token B using AMM formula
   - Applies 0.3% trading fee to benefit liquidity providers
   - Parameters:
     - `amount-in`: Amount of token A to swap
     - `min-amount-out`: Minimum token B to receive (slippage protection)

### Read-Only Functions
- `get-reserves()`: Get current pool reserves for both tokens
- `get-lp-token-supply()`: Get total supply of LP tokens
- `calculate-swap-amount()`: Preview swap output amount
- `get-trading-fee()`: Get current trading fee rate
- `get-lp-balance(account)`: Get LP token balance for specific account

### Usage Examples

**Adding Liquidity:**
```clarity
;; Add 1000 token A and 2000 token B, expect at least 100 LP tokens
(contract-call? .simple-dex add-liquidity u1000 u2000 u100)
```

**Swapping Tokens:**
```clarity
;; Swap 100 token A for token B, expect at least 190 token B
(contract-call? .simple-dex swap-a-for-b u100 u190)
```

**Check Pool Status:**
```clarity
;; Get current reserves
(contract-call? .simple-dex get-reserves)
;; Returns: {reserve-a: u10000, reserve-b: u20000}
```

### Mathematical Formula

The DEX uses the constant product formula: **x * y = k**

Where:
- `x` = Reserve of token A
- `y` = Reserve of token B  
- `k` = Constant product (invariant)

**Price Calculation:**
- Price of A in terms of B = `reserve-b / reserve-a`
- Price of B in terms of A = `reserve-a / reserve-b`

**Swap Calculation (with 0.3% fee):**
```
amount_out = (amount_in * 997 * reserve_out) / (reserve_in * 1000 + amount_in * 997)
```

### Security Features

- **Slippage Protection**: Minimum output requirements prevent sandwich attacks
- **Constant Product Validation**: Ensures k never decreases during swaps
- **Atomic Transactions**: All operations complete or fail entirely
- **Access Controls**: Protected functions for critical operations
- **Balance Validation**: Comprehensive checks prevent double-spending
