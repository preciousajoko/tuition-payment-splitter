;; title: fee-split-engine
;; version: 1.0.0
;; summary: Automatically divides incoming payments based on preset ratios
;; description: Automated tuition payment distribution engine with configurable split ratios

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-invalid-percentage (err u302))
(define-constant err-paused (err u303))
(define-constant err-below-minimum (err u304))
(define-constant err-invalid-beneficiary (err u305))
(define-constant err-distribution-failed (err u306))
(define-constant err-already-exists (err u307))
(define-constant err-invalid-amount (err u308))

;; Percentage multiplier (10000 = 100.00%)
(define-constant PERCENTAGE-MULTIPLIER u10000)
(define-constant MAX-BENEFICIARIES u10)

;; Data variables
(define-data-var paused bool false)
(define-data-var total-beneficiaries uint u0)
(define-data-var total-distributions uint u0)
(define-data-var total-amount-processed uint u0)
(define-data-var minimum-payment uint u100000) ;; 0.1 STX minimum

;; Beneficiary structure
(define-map beneficiaries
  uint
  {
    wallet: principal,
    percentage: uint,
    name: (string-ascii 50),
    is-active: bool,
    total-received: uint,
    payment-count: uint
  }
)

;; Payment distribution records
(define-map distributions
  uint
  {
    payer: principal,
    total-amount: uint,
    timestamp: uint,
    distribution-count: uint
  }
)

;; Individual beneficiary payment records
(define-map beneficiary-payments
  { distribution-id: uint, beneficiary-id: uint }
  {
    amount: uint,
    percentage: uint,
    wallet: principal
  }
)

;; Wallet to beneficiary ID lookup
(define-map wallet-to-beneficiary principal uint)

;; Public functions

;; Add a new beneficiary
(define-public (add-beneficiary (wallet principal) (percentage uint) (name (string-ascii 50)))
  (let
    (
      (beneficiary-id (+ (var-get total-beneficiaries) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= percentage PERCENTAGE-MULTIPLIER) err-invalid-percentage)
    (asserts! (> percentage u0) err-invalid-percentage)
    (asserts! (is-none (map-get? wallet-to-beneficiary wallet)) err-already-exists)
    (asserts! (< (var-get total-beneficiaries) MAX-BENEFICIARIES) err-invalid-beneficiary)
    
    (map-set beneficiaries beneficiary-id {
      wallet: wallet,
      percentage: percentage,
      name: name,
      is-active: true,
      total-received: u0,
      payment-count: u0
    })
    
    (map-set wallet-to-beneficiary wallet beneficiary-id)
    (var-set total-beneficiaries beneficiary-id)
    (ok beneficiary-id)
  )
)

;; Update beneficiary percentage
(define-public (update-beneficiary-percentage (beneficiary-id uint) (new-percentage uint))
  (let
    (
      (beneficiary (unwrap! (map-get? beneficiaries beneficiary-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-percentage PERCENTAGE-MULTIPLIER) err-invalid-percentage)
    (asserts! (> new-percentage u0) err-invalid-percentage)
    
    (map-set beneficiaries beneficiary-id
      (merge beneficiary { percentage: new-percentage })
    )
    (ok true)
  )
)

;; Deactivate beneficiary
(define-public (deactivate-beneficiary (beneficiary-id uint))
  (let
    (
      (beneficiary (unwrap! (map-get? beneficiaries beneficiary-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set beneficiaries beneficiary-id
      (merge beneficiary { is-active: false })
    )
    (ok true)
  )
)

;; Activate beneficiary
(define-public (activate-beneficiary (beneficiary-id uint))
  (let
    (
      (beneficiary (unwrap! (map-get? beneficiaries beneficiary-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set beneficiaries beneficiary-id
      (merge beneficiary { is-active: true })
    )
    (ok true)
  )
)

;; Set minimum payment
(define-public (set-minimum-payment (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set minimum-payment amount)
    (ok true)
  )
)

;; Pause/unpause contract
(define-public (set-paused (pause bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set paused pause)
    (ok true)
  )
)

;; Main payment distribution function
(define-public (distribute-payment (amount uint))
  (let
    (
      (distribution-id (+ (var-get total-distributions) u1))
      (active-beneficiaries (get-active-beneficiary-count))
    )
    (asserts! (not (var-get paused)) err-paused)
    (asserts! (>= amount (var-get minimum-payment)) err-below-minimum)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> active-beneficiaries u0) err-invalid-beneficiary)
    
    ;; Record distribution
    (map-set distributions distribution-id {
      payer: tx-sender,
      total-amount: amount,
      timestamp: stacks-block-height,
      distribution-count: active-beneficiaries
    })
    
    ;; Distribute to all active beneficiaries
    (distribute-to-beneficiaries distribution-id amount)
    
    ;; Update totals
    (var-set total-distributions distribution-id)
    (var-set total-amount-processed (+ (var-get total-amount-processed) amount))
    
    (ok distribution-id)
  )
)

;; Private functions

;; Distribute to all active beneficiaries
(define-private (distribute-to-beneficiaries (distribution-id uint) (total-amount uint))
  (begin
    (fold process-beneficiary-distribution
      (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)
      { distribution-id: distribution-id, total-amount: total-amount, success: true }
    )
    true
  )
)

;; Process single beneficiary distribution
(define-private (process-beneficiary-distribution 
  (beneficiary-id uint)
  (context { distribution-id: uint, total-amount: uint, success: bool })
)
  (if (and (get success context) (<= beneficiary-id (var-get total-beneficiaries)))
    (match (map-get? beneficiaries beneficiary-id)
      beneficiary
        (if (get is-active beneficiary)
          (let
            (
              (amount-to-send (/ (* (get total-amount context) (get percentage beneficiary)) PERCENTAGE-MULTIPLIER))
              (wallet (get wallet beneficiary))
            )
            ;; Record beneficiary payment
            (map-set beneficiary-payments
              { distribution-id: (get distribution-id context), beneficiary-id: beneficiary-id }
              {
                amount: amount-to-send,
                percentage: (get percentage beneficiary),
                wallet: wallet
              }
            )
            
            ;; Update beneficiary totals
            (map-set beneficiaries beneficiary-id
              (merge beneficiary {
                total-received: (+ (get total-received beneficiary) amount-to-send),
                payment-count: (+ (get payment-count beneficiary) u1)
              })
            )
            
            context
          )
          context
        )
      context
    )
    context
  )
)

;; Get count of active beneficiaries
(define-private (get-active-beneficiary-count)
  (let
    (
      (total (var-get total-beneficiaries))
    )
    (fold count-active-beneficiary
      (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)
      u0
    )
  )
)

;; Count active beneficiaries
(define-private (count-active-beneficiary (beneficiary-id uint) (count uint))
  (if (<= beneficiary-id (var-get total-beneficiaries))
    (match (map-get? beneficiaries beneficiary-id)
      beneficiary
        (if (get is-active beneficiary)
          (+ count u1)
          count
        )
      count
    )
    count
  )
)

;; Read-only functions

;; Get beneficiary information
(define-read-only (get-beneficiary (beneficiary-id uint))
  (ok (map-get? beneficiaries beneficiary-id))
)

;; Get beneficiary by wallet
(define-read-only (get-beneficiary-by-wallet (wallet principal))
  (match (map-get? wallet-to-beneficiary wallet)
    beneficiary-id
      (ok (map-get? beneficiaries beneficiary-id))
    (ok none)
  )
)

;; Get distribution details
(define-read-only (get-distribution (distribution-id uint))
  (ok (map-get? distributions distribution-id))
)

;; Get beneficiary payment for specific distribution
(define-read-only (get-beneficiary-payment (distribution-id uint) (beneficiary-id uint))
  (ok (map-get? beneficiary-payments { distribution-id: distribution-id, beneficiary-id: beneficiary-id }))
)

;; Get contract status
(define-read-only (get-contract-status)
  (ok {
    paused: (var-get paused),
    total-beneficiaries: (var-get total-beneficiaries),
    total-distributions: (var-get total-distributions),
    total-amount-processed: (var-get total-amount-processed),
    minimum-payment: (var-get minimum-payment)
  })
)

;; Check if wallet is a beneficiary
(define-read-only (is-beneficiary (wallet principal))
  (is-some (map-get? wallet-to-beneficiary wallet))
)

;; Get total beneficiaries count
(define-read-only (get-total-beneficiaries)
  (ok (var-get total-beneficiaries))
)

;; Get total distributions count
(define-read-only (get-total-distributions)
  (ok (var-get total-distributions))
)

;; Get total amount processed
(define-read-only (get-total-amount-processed)
  (ok (var-get total-amount-processed))
)

;; Calculate distribution preview
(define-read-only (preview-distribution (amount uint) (beneficiary-id uint))
  (match (map-get? beneficiaries beneficiary-id)
    beneficiary
      (if (get is-active beneficiary)
        (ok (/ (* amount (get percentage beneficiary)) PERCENTAGE-MULTIPLIER))
        (err err-invalid-beneficiary)
      )
    (err err-not-found)
  )
)

