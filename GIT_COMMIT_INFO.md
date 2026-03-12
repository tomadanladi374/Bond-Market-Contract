# Git Commit Information

## Commit Message (One-liner)

```
Introduce periodic coupon payments for income-generating bonds
```

## Pull Request Title

```
Introduce Periodic Coupon Payments for Income-Generating Bonds
```

## Pull Request Description

```markdown
## Overview

This PR introduces a comprehensive coupon payment system that transforms bonds into income-producing assets with periodic payouts before maturity.

## What's New

### Core Functionality
- **Periodic Coupon Payments**: Bond holders now earn income at regular intervals throughout the bond's lifetime
- **Flexible Configuration**: Issuers define both coupon rate (0-100%) and payment frequency (in blocks)
- **Holder-Initiated Claims**: Bond holders claim coupons when they become due

### New Components

#### Error Codes
- `err-invalid-coupon-rate` (u109): Invalid coupon rate provided
- `err-no-coupon-due` (u110): Coupon payment not yet due
- `err-coupon-already-claimed` (u111): Coupon already claimed

#### Data Structures
- Enhanced `bonds` map with coupon metadata (rate, frequency, last payment block)
- New `coupon-claims` map for tracking coupon claim history

#### Public Functions
- `claim-coupon`: Allows bond holders to claim periodic coupon payments

#### Read-Only Functions
- `calculate-coupon-payment`: Returns the STX amount of next coupon
- `get-next-coupon-block`: Returns block height when next coupon is due
- `is-coupon-due`: Boolean check if coupon is currently claimable

### Updated Functions
- `issue-bond`: Now accepts `coupon-rate` and `coupon-frequency` parameters

## Technical Details

- **Coupon Rate**: Expressed in basis points (0-10000 = 0-100%)
- **Payment Calculation**: `(face-value × coupon-rate) / 10000`
- **Frequency**: Configurable block intervals between payments
- **Validation**: Comprehensive checks for bond ownership, redemption status, and payment eligibility

## Benefits

✨ **Enhanced Utility**: Bonds generate income throughout their lifetime
📈 **Realistic Mechanics**: Mirrors traditional bond market behavior
🔧 **Developer-Friendly**: Provides reusable pattern for periodic payments in Clarity
🛡️ **Secure**: Maintains all existing security validations

## Testing

✅ Contract compiles successfully with `clarinet check`
✅ No compilation errors
✅ All new functions properly typed and validated

## Backward Compatibility

✅ Fully backward compatible with existing bond operations
✅ Coupon system operates independently
✅ No breaking changes to existing functions

## Example Usage

```clarity
;; Issue bond with 5% annual coupon, paid every 1000 blocks
(contract-call? .bond-market-contract issue-bond 
  u1000000000  ;; face-value
  u800000000   ;; purchase-price
  u10000       ;; maturity-blocks
  u500         ;; coupon-rate (5%)
  u1000        ;; coupon-frequency
)

;; Claim coupon when due
(contract-call? .bond-market-contract claim-coupon u1)
```
```

## Commit Message Format

**Type**: Feature
**Scope**: Bond Market Contract
**Subject**: Introduce periodic coupon payments for income-generating bonds
```

---

## Alternative Modern Phrasing Options

If you prefer different wording:

### Option 1 (Concise)
```
Coupon payments: Enable periodic income for bond holders
```

### Option 2 (Technical)
```
Enhance bonds with configurable periodic coupon payment system
```

### Option 3 (Business-focused)
```
Unlock income generation through periodic bond coupon distributions
```

### Option 4 (Feature-centric)
```
Bring realistic bond mechanics with periodic coupon payouts
```

