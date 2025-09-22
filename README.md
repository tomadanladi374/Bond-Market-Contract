# 🏦 Bond Market Contract

A Clarity smart contract that enables issuing and trading time-locked bonds with future redemption value. Perfect for learning debt instruments and DeFi mechanics! 📈

## 🚀 Features

- 🎫 **Issue Bonds**: Create time-locked bonds with custom maturity periods
- 💰 **Purchase Bonds**: Buy bonds at discount prices for future profit
- 🔄 **Transfer Bonds**: Trade bond ownership between users
- ⏰ **Redeem Bonds**: Claim full face value after maturity
- 📊 **Analytics**: Track bond statistics and user portfolios
- 🛡️ **Security**: Built-in safety checks and emergency functions

## 🛠️ Contract Functions

### Core Functions

#### `issue-bond`
Issues a new bond with specified parameters.
```clarity
(contract-call? .bond-market-contract issue-bond face-value purchase-price maturity-blocks)
```
- `face-value`: Amount paid at maturity (uint)
- `purchase-price`: Cost to buy the bond (uint) 
- `maturity-blocks`: Number of blocks until maturity (uint)

#### `purchase-bond`
Purchase an existing bond from current holder.
```clarity
(contract-call? .bond-market-contract purchase-bond bond-id)
```
- `bond-id`: ID of bond to purchase (uint)

#### `transfer-bond`
Transfer bond ownership to another user.
```clarity
(contract-call? .bond-market-contract transfer-bond bond-id recipient)
```
- `bond-id`: ID of bond to transfer (uint)
- `recipient`: New owner's principal address

#### `redeem-bond`
Redeem a mature bond for its face value.
```clarity
(contract-call? .bond-market-contract redeem-bond bond-id)
```
- `bond-id`: ID of bond to redeem (uint)

### Read-Only Functions

#### `get-bond`
Retrieve bond details by ID.
```clarity
(contract-call? .bond-market-contract get-bond bond-id)
```

#### `get-bond-status`
Check if bond is "active", "mature", or "redeemed".
```clarity
(contract-call? .bond-market-contract get-bond-status bond-id)
```

#### `calculate-yield`
Calculate potential profit from a bond.
```clarity
(contract-call? .bond-market-contract calculate-yield bond-id)
```

#### `is-bond-mature`
Check if bond has reached maturity.
```clarity
(contract-call? .bond-market-contract is-bond-mature bond-id)
```

#### `get-user-bond-count`
Get number of bonds owned by a user.
```clarity
(contract-call? .bond-market-contract get-user-bond-count user-principal)
```

#### `get-issuer-stats`
Get statistics for bond issuer.
```clarity
(contract-call? .bond-market-contract get-issuer-stats issuer-principal)
```

## 💡 Usage Examples

### 1. Issue a Bond 📝
```clarity
;; Issue a 1000 STX bond for 800 STX, maturing in 1000 blocks
(contract-call? .bond-market-contract issue-bond u1000000000 u800000000 u1000)
```

### 2. Purchase a Bond 🛒
```clarity
;; Buy bond ID 1
(contract-call? .bond-market-contract purchase-bond u1)
```

### 3. Check Bond Status 🔍
```clarity
;; Check if bond 1 is mature
(contract-call? .bond-market-contract is-bond-mature u1)
```

### 4. Redeem Mature Bond 💎
```clarity
;; Redeem bond 1 for face value
(contract-call? .bond-market-contract redeem-bond u1)
```

## 📈 Investment Strategy

1. **Bond Issuers**: Create bonds at attractive discount rates
2. **Bond Buyers**: Purchase undervalued bonds for future profit
3. **Traders**: Buy and sell bonds before maturity
4. **Yield Farmers**: Hold bonds to maturity for guaranteed returns

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Stacks CLI

### Installation
```bash
# Clone repository
git clone <repository-url>
cd Bond-Market-Contract

# Install dependencies
npm install

# Run tests
clarinet test
```

### Testing
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Console testing
clarinet console
```

## 🏗️ Contract Architecture

### Data Structures
- **Bonds Map**: Stores bond details (issuer, holder, values, maturity)
- **User Stats**: Tracks bond counts per user
- **Issuer Stats**: Analytics for bond issuers
- **Global Stats**: Total bonds issued and value locked

### Security Features
- ✅ Maturity date validation
- ✅ Ownership verification
- ✅ Double-spending prevention
- ✅ Emergency redemption (owner only)
- ✅ Input parameter validation

## 📊 Error Codes

| Code | Error | Description |
|------|--------|-------------|
| 100 | `err-owner-only` | Function restricted to contract owner |
| 101 | `err-not-found` | Bond ID does not exist |
| 102 | `err-insufficient-balance` | Not enough STX for transaction |
| 103 | `err-bond-not-mature` | Bond hasn't reached maturity |
| 104 | `err-bond-already-redeemed` | Bond was already redeemed |
| 105 | `err-invalid-maturity` | Invalid maturity period |
| 106 | `err-invalid-face-value` | Invalid face value amount |
| 107 | `err-invalid-purchase-price` | Invalid purchase price |
| 108 | `err-unauthorized` | User not authorized for action |

## 🤝 Contributing

1. Fork the repository 🍴
2. Create feature branch (`git checkout -b feature/amazing-feature`) 🌟
3. Commit changes (`git commit -m 'Add amazing feature'`) 💫
4. Push to branch (`git push origin feature/amazing-feature`) 🚀
5. Open Pull Request 📥

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🎯 Educational Value

This contract teaches:
- **Time-locked assets** and maturity concepts
- **Debt instruments** and bond mechanics  
- **Yield calculation** and investment returns
- **Market dynamics** of buying/selling bonds
- **Risk management** in DeFi protocols

Perfect for developers learning DeFi fundamentals! 🎓✨
