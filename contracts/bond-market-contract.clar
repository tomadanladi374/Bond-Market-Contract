(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-bond-not-mature (err u103))
(define-constant err-bond-already-redeemed (err u104))
(define-constant err-invalid-maturity (err u105))
(define-constant err-invalid-face-value (err u106))
(define-constant err-invalid-purchase-price (err u107))
(define-constant err-unauthorized (err u108))
(define-constant err-invalid-coupon-rate (err u109))
(define-constant err-no-coupon-due (err u110))
(define-constant err-coupon-already-claimed (err u111))
(define-constant err-listing-not-found (err u112))
(define-constant err-invalid-price (err u113))

(define-data-var next-bond-id uint u1)
(define-data-var total-bonds-issued uint u0)
(define-data-var total-value-locked uint u0)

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

(define-map user-bond-count
  { user: principal }
  { count: uint }
)

(define-map issuer-stats
  { issuer: principal }
  {
    total-issued: uint,
    total-face-value: uint,
    bonds-redeemed: uint
  }
)

(define-map operator-approvals
  { owner: principal, operator: principal }
  { approved: bool }
)

(define-map market-listings
  { bond-id: uint }
  { price: uint, seller: principal }
)

(define-read-only (get-bond (bond-id uint))
  (map-get? bonds { bond-id: bond-id })
)

(define-read-only (get-next-bond-id)
  (var-get next-bond-id)
)

(define-read-only (get-total-bonds-issued)
  (var-get total-bonds-issued)
)

(define-read-only (get-total-value-locked)
  (var-get total-value-locked)
)

(define-read-only (get-user-bond-count (user principal))
  (default-to { count: u0 } (map-get? user-bond-count { user: user }))
)

(define-read-only (get-issuer-stats (issuer principal))
  (default-to 
    { total-issued: u0, total-face-value: u0, bonds-redeemed: u0 }
    (map-get? issuer-stats { issuer: issuer })
  )
)

(define-read-only (is-bond-mature (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data (>= stacks-block-height (get maturity-block bond-data))
    false
  )
)

(define-read-only (calculate-yield (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data 
    (let 
      (
        (face-val (get face-value bond-data))
        (purchase-val (get purchase-price bond-data))
      )
      (if (> face-val purchase-val)
        (some (- face-val purchase-val))
        (some u0)
      )
    )
    none
  )
)

(define-read-only (get-bond-status (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (is-mature (>= stacks-block-height (get maturity-block bond-data)))
        (is-redeemed (get is-redeemed bond-data))
      )
      (if is-redeemed
        "redeemed"
        (if is-mature
          "mature"
          "active"
        )
      )
    )
    "not-found"
  )
)

(define-private (update-user-bond-count (user principal) (increment int))
  (let
    (
      (current-count (get count (get-user-bond-count user)))
      (new-count (if (> increment 0)
                   (+ current-count (to-uint increment))
                   (- current-count (to-uint (* increment -1)))))
    )
    (map-set user-bond-count { user: user } { count: new-count })
  )
)

(define-private (update-issuer-stats (issuer principal) (face-value uint) (is-redemption bool))
  (let
    (
      (current-stats (get-issuer-stats issuer))
      (new-total-issued (if is-redemption 
                         (get total-issued current-stats)
                         (+ (get total-issued current-stats) u1)))
      (new-total-face-value (if is-redemption
                             (get total-face-value current-stats)
                             (+ (get total-face-value current-stats) face-value)))
      (new-bonds-redeemed (if is-redemption
                           (+ (get bonds-redeemed current-stats) u1)
                           (get bonds-redeemed current-stats)))
    )
    (map-set issuer-stats 
      { issuer: issuer }
      {
        total-issued: new-total-issued,
        total-face-value: new-total-face-value,
        bonds-redeemed: new-bonds-redeemed
      }
    )
  )
)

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

(define-public (purchase-bond (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (issuer (get issuer bond-data))
        (current-holder (get holder bond-data))
        (purchase-price (get purchase-price bond-data))
      )
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      (asserts! (not (is-eq tx-sender current-holder)) err-unauthorized)
      
      (try! (stx-transfer? purchase-price tx-sender current-holder))
      
      (map-set bonds
        { bond-id: bond-id }
        (merge bond-data { holder: tx-sender })
      )
      
      (update-user-bond-count current-holder -1)
      (update-user-bond-count tx-sender 1)
      
      (ok true)
    )
    err-not-found
  )
)

(define-public (transfer-bond (bond-id uint) (recipient principal))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (begin
      (asserts! (is-eq tx-sender (get holder bond-data)) err-unauthorized)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      
      (map-set bonds
        { bond-id: bond-id }
        (merge bond-data { holder: recipient })
      )
      
      (update-user-bond-count tx-sender -1)
      (update-user-bond-count recipient 1)
      
      (ok true)
    )
    err-not-found
  )
)

(define-public (redeem-bond (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (holder (get holder bond-data))
        (issuer (get issuer bond-data))
        (face-value (get face-value bond-data))
        (maturity-block (get maturity-block bond-data))
      )
      (asserts! (is-eq tx-sender holder) err-unauthorized)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      (asserts! (>= stacks-block-height maturity-block) err-bond-not-mature)
      
      (try! (stx-transfer? face-value issuer holder))
      
      (map-set bonds
        { bond-id: bond-id }
        (merge bond-data { is-redeemed: true })
      )
      
      (var-set total-value-locked (- (var-get total-value-locked) face-value))
      (update-user-bond-count holder -1)
      (update-issuer-stats issuer face-value true)
      
      (ok face-value)
    )
    err-not-found
  )
)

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

(define-public (emergency-redeem (bond-id uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (holder (get holder bond-data))
        (issuer (get issuer bond-data))
        (purchase-price (get purchase-price bond-data))
      )
      (asserts! (is-eq tx-sender contract-owner) err-owner-only)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      
      (try! (stx-transfer? purchase-price issuer holder))
      
      (map-set bonds
        { bond-id: bond-id }
        (merge bond-data { is-redeemed: true })
      )
      
      (var-set total-value-locked (- (var-get total-value-locked) (get face-value bond-data)))
      (update-user-bond-count holder -1)
      
      (ok purchase-price)
    )
    err-not-found
  )
)

(define-read-only (get-bond-ids-for-holder (holder principal))
  (let
    (
      (max-id (var-get next-bond-id))
      (result (fold check-bond-ownership 
                    (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) 
                    { holder: holder, bonds: (list), max-id: max-id }))
    )
    (get bonds result)
  )
)

(define-private (check-bond-ownership (bond-id uint) (state { holder: principal, bonds: (list 20 uint), max-id: uint }))
  (let
    (
      (current-holder (get holder state))
      (current-bonds (get bonds state))
      (max-bond-id (get max-id state))
    )
    (if (> bond-id max-bond-id)
      state
      (match (map-get? bonds { bond-id: bond-id })
        bond-data
        (if (is-eq (get holder bond-data) current-holder)
          { 
            holder: current-holder, 
            bonds: (unwrap-panic (as-max-len? (append current-bonds bond-id) u20)),
            max-id: max-bond-id
          }
          state
        )
        state
      )
    )
  )
)

(define-read-only (is-approved-for-all (owner principal) (operator principal))
  (match (map-get? operator-approvals { owner: owner, operator: operator })
    data (get approved data)
    false
  )
)

(define-public (set-approval-for-all (operator principal) (approved bool))
  (begin
    (map-set operator-approvals { owner: tx-sender, operator: operator } { approved: approved })
    (ok true)
  )
)

(define-public (transfer-from (bond-id uint) (from principal) (to principal))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (holder (get holder bond-data))
        (approved (is-approved-for-all from tx-sender))
        (can-transfer (or (is-eq tx-sender from) approved))
      )
      (asserts! (is-eq holder from) err-unauthorized)
      (asserts! can-transfer err-unauthorized)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      (map-set bonds { bond-id: bond-id } (merge bond-data { holder: to }))
      (update-user-bond-count from -1)
      (update-user-bond-count to 1)
      (ok true)
    )
    err-not-found
  )
)

(define-read-only (get-bonds-page (start-id uint) (limit uint))
  (let
    (
      (max-id (var-get next-bond-id))
      (cap (if (> limit u20) u20 limit))
      (state { bonds: (list), start: start-id, max-id: max-id, count: u0, cap: cap })
      (indices (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19))
      (result (fold collect-bond-page indices state))
    )
    (get bonds result)
  )
)

(define-private (collect-bond-page (index uint) (state { bonds: (list 20 { bond-id: uint, issuer: principal, holder: principal, face-value: uint, purchase-price: uint, maturity-block: uint, is-redeemed: bool, coupon-rate: uint, coupon-frequency: uint, last-coupon-block: uint }), start: uint, max-id: uint, count: uint, cap: uint }))
  (let
    (
      (current-bonds (get bonds state))
      (start (get start state))
      (max-id (get max-id state))
      (count (get count state))
      (cap (get cap state))
      (candidate-id (+ start index))
    )
    (if (or (>= candidate-id max-id) (>= count cap))
      state
      (match (map-get? bonds { bond-id: candidate-id })
        bond-data
        (let
          (
            (summary {
              bond-id: candidate-id,
              issuer: (get issuer bond-data),
              holder: (get holder bond-data),
              face-value: (get face-value bond-data),
              purchase-price: (get purchase-price bond-data),
              maturity-block: (get maturity-block bond-data),
              is-redeemed: (get is-redeemed bond-data),
              coupon-rate: (get coupon-rate bond-data),
              coupon-frequency: (get coupon-frequency bond-data),
              last-coupon-block: (get last-coupon-block bond-data)
            })
            (next-bonds (unwrap-panic (as-max-len? (append current-bonds summary) u20)))
            (next-count (+ count u1))
          )
          { bonds: next-bonds, start: start, max-id: max-id, count: next-count, cap: cap }
        )
        state
      )
    )
  )
)

(define-read-only (get-market-listings-page (start-id uint) (limit uint))
  (let
    (
      (max-id (var-get next-bond-id))
      (cap (if (> limit u20) u20 limit))
      (state { listings: (list), start: start-id, max-id: max-id, count: u0, cap: cap })
      (indices (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19))
      (result (fold collect-market-listing-page indices state))
    )
    (get listings result)
  )
)

(define-private (collect-market-listing-page (index uint) (state { listings: (list 20 { bond-id: uint, price: uint, seller: principal, holder: principal, face-value: uint, purchase-price: uint, maturity-block: uint, is-redeemed: bool }), start: uint, max-id: uint, count: uint, cap: uint }))
  (let
    (
      (current-listings (get listings state))
      (start (get start state))
      (max-id (get max-id state))
      (count (get count state))
      (cap (get cap state))
      (candidate-id (+ start index))
    )
    (if (or (>= candidate-id max-id) (>= count cap))
      state
      (match (map-get? market-listings { bond-id: candidate-id })
        listing
        (match (map-get? bonds { bond-id: candidate-id })
          bond-data
          (let
            (
              (summary {
                bond-id: candidate-id,
                price: (get price listing),
                seller: (get seller listing),
                holder: (get holder bond-data),
                face-value: (get face-value bond-data),
                purchase-price: (get purchase-price bond-data),
                maturity-block: (get maturity-block bond-data),
                is-redeemed: (get is-redeemed bond-data)
              })
              (next-listings (unwrap-panic (as-max-len? (append current-listings summary) u20)))
              (next-count (+ count u1))
            )
            { listings: next-listings, start: start, max-id: max-id, count: next-count, cap: cap }
          )
          state
        )
        state
      )
    )
  )
)

(define-public (list-bond (bond-id uint) (price uint))
  (match (map-get? bonds { bond-id: bond-id })
    bond-data
    (let
      (
        (holder (get holder bond-data))
      )
      (asserts! (is-eq tx-sender holder) err-unauthorized)
      (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
      (asserts! (> price u0) err-invalid-price)
      (map-set market-listings { bond-id: bond-id } { price: price, seller: tx-sender })
      (ok true)
    )
    err-not-found
  )
)

(define-public (unlist-bond (bond-id uint))
  (match (map-get? market-listings { bond-id: bond-id })
    listing
    (begin
      (asserts! (is-eq tx-sender (get seller listing)) err-unauthorized)
      (map-delete market-listings { bond-id: bond-id })
      (ok true)
    )
    err-listing-not-found
  )
)

(define-public (buy-listed-bond (bond-id uint))
  (match (map-get? market-listings { bond-id: bond-id })
    listing
    (let
      (
        (price (get price listing))
        (seller (get seller listing))
      )
      (match (map-get? bonds { bond-id: bond-id })
        bond-data
        (let
          (
            (holder (get holder bond-data))
          )
          (asserts! (is-eq seller holder) err-listing-not-found)
          (asserts! (not (get is-redeemed bond-data)) err-bond-already-redeemed)
          (asserts! (not (is-eq tx-sender holder)) err-unauthorized)
          
          (try! (stx-transfer? price tx-sender seller))
          
          (map-set bonds { bond-id: bond-id } (merge bond-data { holder: tx-sender }))
          (map-delete market-listings { bond-id: bond-id })
          
          (update-user-bond-count seller -1)
          (update-user-bond-count tx-sender 1)
          
          (ok true)
        )
        err-not-found
      )
    )
    err-listing-not-found
  )
)
