# Full Code Additions - Bond Coupon Payments System

## 1. Error Constants (Add to top of contract)

```clarity
(define-constant err-invalid-coupon-rate (err u109))
(define-constant err-no-coupon-due (err u110))
(define-constant err-coupon-already-claimed (err u111))
```

---

## 2. Enhanced Bonds Map

```clarity
(define-map bonds
  { bond-id: uint }
  {
    issuer: principal,
    holder: principal,
    face-value: uint,
    purchase-price: uint,
    maturity-block: uint,
    is-redeemed: bool,
    issued-at-block: uint,
    coupon-rate: uint,
    coupon-frequency: uint,
    last-coupon-block: uint
  }
)

(define-map coupon-claims
  { bond-id: uint, claim-index: uint }
  { claimed: bool, claimed-at-block: uint }
)
```

---

## 3. Updated issue-bond Function

```clarity
(define-public (issue-bond (face-value uint) (purchase-price uint) (maturity-blocks uint) (coupon-rate uint) (coupon-frequency uint))
  (let
    (
      (bond-id (var-get next-bond-id))
      (maturity-block (+ stacks-block-height maturity-blocks))
    )
    (asserts! (> face-value u0) err-invalid-face-value)
    (asserts! (> purchase-price u0) err-invalid-purchase-price)
    (asserts! (> maturity-blocks u0) err-invalid-maturity)
    (asserts! (<= purchase-price face-value) err-invalid-purchase-price)
    (asserts! (<= coupon-rate u10000) err-invalid-coupon-rate)
    (asserts! (> coupon-frequency u0) err-invalid-coupon-rate)
    
    (map-set bonds
      { bond-id: bond-id }
      {
        issuer: tx-sender,
        holder: tx-sender,
        face-value: face-value,
        purchase-price: purchase-price,
        maturity-block: maturity-block,
        is-redeemed: false,
        issued-at-block: stacks-block-height,
        coupon-rate: coupon-rate,
        coupon-frequency: coupon-frequency,
        last-coupon-block: stacks-block-height
      }
    )
    
    (var-set next-bond-id (+ bond-id u1))
    (var-set total-bonds-issued (+ (var-get total-bonds-issued) u1))
    (var-set total-value-locked (+ (var-get total-value-locked) face-value))
    
    (update-user-bond-count tx-sender 1)
    (update-issuer-stats tx-sender face-value false)
    
    (ok bond-id)
  )
)
```

---

## 4. New Read-Only Functions

```clarity
(define-read-only (calculate-coupon-payment (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (face-value (get face-value bond-data))
        (coupon-rate (get coupon-rate bond-data))
        (coupon-payment (/ (* face-value coupon-rate) u10000))
      )
      (some coupon-payment)
    )
    none
  )
)

(define-read-only (get-next-coupon-block (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (last-coupon (get last-coupon-block bond-data))
        (frequency (get coupon-frequency bond-data))
        (next-coupon (+ last-coupon frequency))
      )
      (some next-coupon)
    )
    none
  )
)

(define-read-only (is-coupon-due (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (last-coupon (get last-coupon-block bond-data))
        (frequency (get coupon-frequency bond-data))
        (next-coupon (+ last-coupon frequency))
      )
      (>= stacks-block-height next-coupon)
    )
    false
  )
)
```

---

## 5. New Public Function: claim-coupon

```clarity
(define-public (claim-coupon (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (holder (get holder bond-data))
        (issuer (get issuer bond-data))
        (last-coupon (get last-coupon-block bond-data))
        (frequency (get coupon-frequency bond-data))
        (next-coupon (+ last-coupon frequency))
        (face-value (get face-value bond-data))
        (coupon-rate (get coupon-rate bond-data))
        (coupon-payment (/ (* face-value coupon-rate) u10000))
      )
      (asserts! (is-eq tx-sender holder) err-unauthorized)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      (asserts! (>= stacks-block-height next-coupon) err-no-coupon-due)
      
      (try! (stx-transfer? coupon-payment issuer holder))
      
      (map-set bonds
        { bond-id: bond-id }
        (merge bond-data { last-coupon-block: stacks-block-height })
      )
      
      (ok coupon-payment)
    )
    err-not-found
  )
)
```

---

## Variable Definitions

All variables are defined before use:

| Variable | Type | Defined In | Purpose |
|----------|------|-----------|---------|
| bond-id | uint | Parameter | Bond identifier |
| bond-data | tuple | map-get? | Complete bond record |
| holder | principal | bond-data | Current bond owner |
| issuer | principal | bond-data | Bond creator |
| face-value | uint | bond-data | Redemption amount |
| coupon-rate | uint | bond-data | Annual rate (basis points) |
| coupon-frequency | uint | bond-data | Blocks between payments |
| last-coupon | uint | bond-data | Last payment block |
| frequency | uint | bond-data | Blocks between payments |
| next-coupon | uint | Calculated | Next payment block |
| coupon-payment | uint | Calculated | Payment amount |
| maturity-block | uint | Calculated | Bond maturity block |

---

## Integration Notes

- All new code is self-contained
- No modifications to existing functions except issue-bond
- Backward compatible with existing bonds
- All inputs validated before use
- Clean, simple code with no unnecessary complexity

