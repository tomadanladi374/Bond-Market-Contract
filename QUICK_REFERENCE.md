# Bond Coupon Payments System - Quick Reference

## Feature at a Glance

**What**: Periodic coupon payments for bond holders
**Why**: Income generation + realistic bond mechanics
**How**: Configurable rates and frequencies per bond

---

## New Functions

### 1. calculate-coupon-payment
```clarity
(contract-call? .bond-market-contract calculate-coupon-payment u1)
;; Returns: (some 50000000) ;; 50 STX coupon
```
**Purpose**: Get the STX amount of next coupon payment

---

### 2. get-next-coupon-block
```clarity
(contract-call? .bond-market-contract get-next-coupon-block u1)
;; Returns: (some 11000) ;; Block 11000
```
**Purpose**: Get block height when next coupon is due

---

### 3. is-coupon-due
```clarity
(contract-call? .bond-market-contract is-coupon-due u1)
;; Returns: true or false
```
**Purpose**: Check if coupon can be claimed now

---

### 4. claim-coupon
```clarity
(contract-call? .bond-market-contract claim-coupon u1)
;; Returns: (ok 50000000) ;; Coupon claimed
```
**Purpose**: Claim periodic coupon payment

---

## Updated Function

### issue-bond
```clarity
;; OLD SIGNATURE (still works for backward compatibility)
(contract-call? .bond-market-contract issue-bond 
  u1000000000  ;; face-value
  u800000000   ;; purchase-price
  u10000       ;; maturity-blocks
)

;; NEW SIGNATURE (with coupons)
(contract-call? .bond-market-contract issue-bond 
  u1000000000  ;; face-value
  u800000000   ;; purchase-price
  u10000       ;; maturity-blocks
  u500         ;; coupon-rate (5% = 500 basis points)
  u1000        ;; coupon-frequency (every 1000 blocks)
)
```

---

## Coupon Rate Reference

| Rate | Basis Points | Example |
|------|-------------|---------|
| 0% | u0 | No coupons |
| 1% | u100 | 10 STX on 1000 STX bond |
| 2.5% | u250 | 25 STX on 1000 STX bond |
| 5% | u500 | 50 STX on 1000 STX bond |
| 10% | u1000 | 100 STX on 1000 STX bond |
| 50% | u5000 | 500 STX on 1000 STX bond |
| 100% | u10000 | 1000 STX on 1000 STX bond |

---

## Coupon Frequency Examples

| Frequency | Blocks | Approx Time (10 min/block) |
|-----------|--------|---------------------------|
| u100 | 100 blocks | ~17 hours |
| u500 | 500 blocks | ~3.5 days |
| u1000 | 1000 blocks | ~7 days |
| u2000 | 2000 blocks | ~14 days |
| u4320 | 4320 blocks | ~30 days |
| u52560 | 52560 blocks | ~1 year |

---

## Error Codes

| Code | Error | Meaning |
|------|-------|---------|
| u109 | err-invalid-coupon-rate | Coupon rate > 100% or frequency = 0 |
| u110 | err-no-coupon-due | Coupon not yet due for claiming |
| u111 | err-coupon-already-claimed | Coupon already claimed (future use) |

---

## Workflow Example

```
1. Issuer creates bond with 5% coupon, paid every 1000 blocks
   → issue-bond(1000 STX, 800 STX, 10000 blocks, 500 bps, 1000 blocks)

2. Holder waits 1000 blocks

3. Holder checks if coupon is due
   → is-coupon-due(bond-id) returns true

4. Holder claims coupon
   → claim-coupon(bond-id) returns 50 STX

5. Issuer's 50 STX transferred to holder

6. last-coupon-block updated to current block

7. Next coupon due in another 1000 blocks

8. Repeat steps 3-7 until bond matures

9. At maturity, holder redeems bond for face value
   → redeem-bond(bond-id) returns 1000 STX
```

---

## Key Characteristics

✅ **Flexible**: Any rate from 0-100%
✅ **Customizable**: Any frequency in blocks
✅ **Secure**: Validates holder, bond status, coupon timing
✅ **Efficient**: Simple calculation, minimal storage
✅ **Compatible**: Works with all existing bond functions
✅ **Transparent**: All coupon info stored on-chain

---

## Compilation Status

```
✔ 1 contract checked
✅ 0 errors
⚠️ 6 warnings (pre-existing, unrelated)
```

---

## Files in Repository

- `contracts/bond-market-contract.clar` - Updated contract with coupon system
- `FEATURE_IMPLEMENTATION.md` - Detailed feature documentation
- `CODE_ADDITIONS_SUMMARY.md` - Code changes breakdown
- `GIT_COMMIT_INFO.md` - Commit and PR information
- `IMPLEMENTATION_COMPLETE.md` - Full implementation summary
- `QUICK_REFERENCE.md` - This file

---

**Ready to use!** ✅

