;; title: transaction-ledger
;; version: 1.0.0
;; summary: Records all fee distributions immutably for auditing
;; description: Comprehensive transaction ledger for payment distribution tracking and compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u400))
(define-constant err-not-found (err u401))
(define-constant err-unauthorized (err u402))
(define-constant err-invalid-data (err u403))

;; Data variables
(define-data-var total-transactions uint u0)
(define-data-var total-volume uint u0)
(define-data-var total-fees-distributed uint u0)

;; Transaction types
(define-constant TX-TYPE-TUITION u1)
(define-constant TX-TYPE-LAB-FEE u2)
(define-constant TX-TYPE-LIBRARY-FEE u3)
(define-constant TX-TYPE-FACILITY-FEE u4)
(define-constant TX-TYPE-OTHER u5)

;; Transaction record
(define-map transactions
  uint
  {
    payer: principal,
    amount: uint,
    timestamp: uint,
    tx-type: uint,
    reference: (string-ascii 100),
    beneficiary-count: uint,
    status: (string-ascii 20)
  }
)

;; Individual distribution records
(define-map distribution-records
  { transaction-id: uint, index: uint }
  {
    beneficiary: principal,
    amount: uint,
    percentage: uint,
    category: (string-ascii 50)
  }
)

;; Beneficiary transaction history
(define-map beneficiary-transactions
  { beneficiary: principal, tx-index: uint }
  {
    transaction-id: uint,
    amount: uint,
    timestamp: uint
  }
)

;; Beneficiary statistics
(define-map beneficiary-stats
  principal
  {
    total-received: uint,
    transaction-count: uint,
    last-payment: uint,
    first-payment: uint
  }
)

;; Payer statistics
(define-map payer-stats
  principal
  {
    total-paid: uint,
    transaction-count: uint,
    last-payment: uint,
    first-payment: uint
  }
)

;; Daily aggregates
(define-map daily-totals
  uint  ;; block height as day identifier
  {
    total-amount: uint,
    transaction-count: uint
  }
)

;; Public functions

;; Record a new transaction
(define-public (record-transaction
  (payer principal)
  (amount uint)
  (tx-type uint)
  (reference (string-ascii 100))
  (beneficiary-count uint)
)
  (let
    (
      (tx-id (+ (var-get total-transactions) u1))
      (current-block stacks-block-height)
    )
    (asserts! (> amount u0) err-invalid-data)
    (asserts! (> beneficiary-count u0) err-invalid-data)
    
    ;; Record transaction
    (map-set transactions tx-id {
      payer: payer,
      amount: amount,
      timestamp: current-block,
      tx-type: tx-type,
      reference: reference,
      beneficiary-count: beneficiary-count,
      status: "completed"
    })
    
    ;; Update payer stats
    (update-payer-stats payer amount current-block)
    
    ;; Update daily totals
    (update-daily-totals current-block amount)
    
    ;; Update global stats
    (var-set total-transactions tx-id)
    (var-set total-volume (+ (var-get total-volume) amount))
    
    (ok tx-id)
  )
)

;; Record individual distribution
(define-public (record-distribution
  (transaction-id uint)
  (index uint)
  (beneficiary principal)
  (amount uint)
  (percentage uint)
  (category (string-ascii 50))
)
  (begin
    (asserts! (is-some (map-get? transactions transaction-id)) err-not-found)
    (asserts! (> amount u0) err-invalid-data)
    
    ;; Record distribution
    (map-set distribution-records
      { transaction-id: transaction-id, index: index }
      {
        beneficiary: beneficiary,
        amount: amount,
        percentage: percentage,
        category: category
      }
    )
    
    ;; Update beneficiary stats
    (update-beneficiary-stats beneficiary amount (unwrap-panic (get timestamp (map-get? transactions transaction-id))))
    
    ;; Update total fees distributed
    (var-set total-fees-distributed (+ (var-get total-fees-distributed) amount))
    
    (ok true)
  )
)

;; Private functions

;; Update payer statistics
(define-private (update-payer-stats (payer principal) (amount uint) (timestamp uint))
  (match (map-get? payer-stats payer)
    stats
      (map-set payer-stats payer {
        total-paid: (+ (get total-paid stats) amount),
        transaction-count: (+ (get transaction-count stats) u1),
        last-payment: timestamp,
        first-payment: (get first-payment stats)
      })
    (map-set payer-stats payer {
      total-paid: amount,
      transaction-count: u1,
      last-payment: timestamp,
      first-payment: timestamp
    })
  )
)

;; Update beneficiary statistics
(define-private (update-beneficiary-stats (beneficiary principal) (amount uint) (timestamp uint))
  (match (map-get? beneficiary-stats beneficiary)
    stats
      (map-set beneficiary-stats beneficiary {
        total-received: (+ (get total-received stats) amount),
        transaction-count: (+ (get transaction-count stats) u1),
        last-payment: timestamp,
        first-payment: (get first-payment stats)
      })
    (map-set beneficiary-stats beneficiary {
      total-received: amount,
      transaction-count: u1,
      last-payment: timestamp,
      first-payment: timestamp
    })
  )
)

;; Update daily totals
(define-private (update-daily-totals (block uint) (amount uint))
  (match (map-get? daily-totals block)
    totals
      (map-set daily-totals block {
        total-amount: (+ (get total-amount totals) amount),
        transaction-count: (+ (get transaction-count totals) u1)
      })
    (map-set daily-totals block {
      total-amount: amount,
      transaction-count: u1
    })
  )
)

;; Read-only functions

;; Get transaction details
(define-read-only (get-transaction (transaction-id uint))
  (ok (map-get? transactions transaction-id))
)

;; Get distribution record
(define-read-only (get-distribution (transaction-id uint) (index uint))
  (ok (map-get? distribution-records { transaction-id: transaction-id, index: index }))
)

;; Get beneficiary stats
(define-read-only (get-beneficiary-stats (beneficiary principal))
  (ok (map-get? beneficiary-stats beneficiary))
)

;; Get payer stats
(define-read-only (get-payer-stats (payer principal))
  (ok (map-get? payer-stats payer))
)

;; Get daily totals
(define-read-only (get-daily-totals (block uint))
  (ok (map-get? daily-totals block))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-transactions: (var-get total-transactions),
    total-volume: (var-get total-volume),
    total-fees-distributed: (var-get total-fees-distributed)
  })
)

;; Get total transactions
(define-read-only (get-total-transactions)
  (ok (var-get total-transactions))
)

;; Get total volume
(define-read-only (get-total-volume)
  (ok (var-get total-volume))
)

;; Get total fees distributed
(define-read-only (get-total-fees-distributed)
  (ok (var-get total-fees-distributed))
)

;; Check if transaction exists
(define-read-only (transaction-exists (transaction-id uint))
  (is-some (map-get? transactions transaction-id))
)

;; Get transaction status
(define-read-only (get-transaction-status (transaction-id uint))
  (match (map-get? transactions transaction-id)
    tx
      (ok (get status tx))
    (err err-not-found)
  )
)

;; Get beneficiary transaction count
(define-read-only (get-beneficiary-transaction-count (beneficiary principal))
  (match (map-get? beneficiary-stats beneficiary)
    stats
      (ok (get transaction-count stats))
    (ok u0)
  )
)

;; Get payer transaction count
(define-read-only (get-payer-transaction-count (payer principal))
  (match (map-get? payer-stats payer)
    stats
      (ok (get transaction-count stats))
    (ok u0)
  )
)

