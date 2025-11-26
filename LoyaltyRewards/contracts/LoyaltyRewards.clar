;; LoyaltyRewards - Decentralized Customer Loyalty Platform
;; A decentralized rewards program for earning and redeeming loyalty points on Stacks blockchain

;; Constants
(define-constant program-manager tx-sender)
(define-constant err-manager-only (err u1000))
(define-constant err-invalid-points-amount (err u1001))
(define-constant err-invalid-engagement-rate (err u1002))
(define-constant err-access-restricted (err u1003))
(define-constant err-already-partnered (err u1004))
(define-constant err-not-partnered (err u1005))

;; Data Variables
(define-data-var base-points-value uint u1000) ;; Base loyalty points value in micro-units
(define-data-var engagement-booster uint u150) ;; 1.5x engagement factor (150%)
(define-data-var partner-count uint u0)

;; Data Maps
(define-map points-history
  { history-block: uint }
  {
    starter-points: uint,
    regular-points: uint,
    elite-points: uint,
    engagement-rate: uint,
    logged-at: uint
  }
)

(define-map loyalty-partners
  { partner: principal }
  { is-verified: bool, rewards-issued: uint }
)

(define-map member-accounts
  { member: principal }
  {
    points-balance: uint,
    auto-redeem: bool,
    membership-tier: (string-ascii 10)
  }
)

(define-map rewards-history
  { reward-id: (buff 32) }
  {
    recipient: principal,
    points-earned: uint,
    tier-type: (string-ascii 10),
    earned-block: uint,
    redeemed: bool
  }
)

;; Read-only functions

(define-read-only (get-current-points-history)
  (let ((current-block stacks-block-height))
    (default-to
      {
        starter-points: (var-get base-points-value),
        regular-points: (* (var-get base-points-value) u2),
        elite-points: (* (var-get base-points-value) u3),
        engagement-rate: u50,
        logged-at: u0
      }
      (map-get? points-history { history-block: current-block })
    )
  )
)

(define-read-only (get-points-by-tier (tier-type (string-ascii 10)))
  (let ((points (get-current-points-history)))
    (if (is-eq tier-type "basic")
      (ok (get starter-points points))
      (if (is-eq tier-type "standard")
        (ok (get regular-points points))
        (if (is-eq tier-type "premium")
          (ok (get elite-points points))
          (ok (get regular-points points))
        )
      )
    )
  )
)

(define-read-only (get-member-account (member principal))
  (default-to
    {
      points-balance: u10000000,
      auto-redeem: false,
      membership-tier: "standard"
    }
    (map-get? member-accounts { member: member })
  )
)

(define-read-only (calculate-total-points (tier-type (string-ascii 10)) (quantity uint))
  (let ((points-value (unwrap! (get-points-by-tier tier-type) (err u0))))
    (ok (* points-value quantity))
  )
)

(define-read-only (get-engagement-rate)
  (ok (get engagement-rate (get-current-points-history)))
)

(define-read-only (check-partner-status (partner-address principal))
  (match (map-get? loyalty-partners { partner: partner-address })
    partner-info (ok (get is-verified partner-info))
    (ok false)
  )
)

;; Public functions

(define-public (register-as-partner)
  (let ((existing-partner (map-get? loyalty-partners { partner: tx-sender })))
    (asserts! (is-none existing-partner) err-already-partnered)
    (map-set loyalty-partners
      { partner: tx-sender }
      { is-verified: true, rewards-issued: u0 }
    )
    (var-set partner-count (+ (var-get partner-count) u1))
    (ok true)
  )
)

(define-public (submit-points-distribution 
    (starter uint) 
    (regular uint) 
    (elite uint) 
    (engagement uint))
  (let ((partner-info (unwrap! (map-get? loyalty-partners { partner: tx-sender }) err-access-restricted)))
    (asserts! (get is-verified partner-info) err-access-restricted)
    (asserts! (and (> starter u0) (> regular starter) (> elite regular)) err-invalid-points-amount)
    (asserts! (<= engagement u100) err-invalid-engagement-rate)
    
    (map-set points-history
      { history-block: stacks-block-height }
      {
        starter-points: starter,
        regular-points: regular,
        elite-points: elite,
        engagement-rate: engagement,
        logged-at: stacks-block-height
      }
    )
    
    (map-set loyalty-partners
      { partner: tx-sender }
      { 
        is-verified: true, 
        rewards-issued: (+ (get rewards-issued partner-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-member-preferences 
    (limit uint) 
    (auto-buy bool) 
    (tier-type (string-ascii 10)))
  (begin
    (map-set member-accounts
      { member: tx-sender }
      {
        points-balance: limit,
        auto-redeem: auto-buy,
        membership-tier: tier-type
      }
    )
    (ok true)
  )
)

(define-public (earn-rewards 
    (reward-id (buff 32)) 
    (tier-type (string-ascii 10)))
  (let ((points-value (unwrap! (get-points-by-tier tier-type) err-invalid-points-amount)))
    (map-set rewards-history
      { reward-id: reward-id }
      {
        recipient: tx-sender,
        points-earned: points-value,
        tier-type: tier-type,
        earned-block: stacks-block-height,
        redeemed: false
      }
    )
    (ok points-value)
  )
)

(define-public (redeem-rewards (reward-id (buff 32)))
  (let ((reward-info (unwrap! (map-get? rewards-history { reward-id: reward-id }) err-not-partnered)))
    (asserts! (is-eq (get recipient reward-info) tx-sender) err-access-restricted)
    (map-set rewards-history
      { reward-id: reward-id }
      (merge reward-info { redeemed: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-base-points-value (new-value uint))
  (begin
    (asserts! (is-eq tx-sender program-manager) err-manager-only)
    (asserts! (> new-value u0) err-invalid-points-amount)
    (var-set base-points-value new-value)
    (ok true)
  )
)

(define-public (update-engagement-booster (new-booster uint))
  (begin
    (asserts! (is-eq tx-sender program-manager) err-manager-only)
    (asserts! (> new-booster u100) err-invalid-points-amount)
    (var-set engagement-booster new-booster)
    (ok true)
  )
)

(define-public (suspend-partner-verification (partner principal))
  (begin
    (asserts! (is-eq tx-sender program-manager) err-manager-only)
    (let ((partner-info (unwrap! (map-get? loyalty-partners { partner: partner }) err-not-partnered)))
      (map-set loyalty-partners
        { partner: partner }
        (merge partner-info { is-verified: false })
      )
      (ok true)
    )
  )
)