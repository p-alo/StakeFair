;; Automated Royalty Distribution Smart Contract

;; Error Constants
(define-constant ERR-NOT-PERMITTED (err u100))
(define-constant ERR-INVALID-CREATION (err u101))
(define-constant ERR-INVALID-PARTICIPANT (err u102))
(define-constant ERR-INVALID-PORTION (err u103))
(define-constant ERR-PORTIONS-EXCEED-100 (err u104))
(define-constant ERR-INSUFFICIENT-BALANCE (err u105))
(define-constant ERR-PAYMENT-FAILED (err u106))

;; Data Maps
(define-map creations uint 
  { 
    author: principal,
    name: (string-ascii 100),
    commission-rate: uint,
    total-revenue: uint,
    participant-count: uint
  }
)

(define-map creation-participants 
  { creation-id: uint, participant: principal } 
  { portion: uint }
)

(define-map revenue principal uint)

;; Contract Variables
(define-data-var creation-counter uint u0)
(define-data-var contract-admin principal tx-sender)

;; Read-only functions
(define-read-only (get-creation-details (creation-id uint))
  (map-get? creations creation-id)
)

(define-read-only (get-participant-portion (creation-id uint) (participant principal))
  (map-get? creation-participants { creation-id: creation-id, participant: participant })
)

(define-read-only (get-revenue (account principal))
  (default-to u0 (map-get? revenue account))
)

;; Public functions
(define-public (register-work (name (string-ascii 100)) (commission-rate uint))
  (let 
    (
      (creation-id (var-get creation-counter))
    )
    (asserts! (< commission-rate u101) (err ERR-INVALID-PORTION))
    (map-set creations creation-id
      {
        author: tx-sender,
        name: name,
        commission-rate: commission-rate,
        total-revenue: u0,
        participant-count: u1
      }
    )
    ;; Set creator as initial stakeholder
    (map-set creation-participants 
      { creation-id: creation-id, participant: tx-sender }
      { portion: u100 }
    )
    (var-set creation-counter (+ creation-id u1))
    (ok creation-id)
  )
)

(define-public (add-stakeholder (creation-id uint) (participant principal) (portion uint))
  (let
    (
      (creation (unwrap! (map-get? creations creation-id) (err ERR-INVALID-CREATION)))
      (author-portion (unwrap! (get-participant-portion creation-id (get author creation)) (err ERR-INVALID-CREATION)))
    )
    (asserts! (is-eq (get author creation) tx-sender) (err ERR-NOT-PERMITTED))
    (asserts! (< portion u101) (err ERR-INVALID-PORTION))
    (asserts! (>= (get portion author-portion) portion) (err ERR-PORTIONS-EXCEED-100))
    
    ;; Update creator's share
    (map-set creation-participants 
      { creation-id: creation-id, participant: (get author creation) }
      { portion: (- (get portion author-portion) portion) }
    )
    
    ;; Add new stakeholder
    (map-set creation-participants 
      { creation-id: creation-id, participant: participant }
      { portion: portion }
    )
    
    ;; Update work stakeholder count
    (map-set creations creation-id
      (merge creation { participant-count: (+ (get participant-count creation) u1) })
    )
    
    (ok true)
  )
)

(define-public (distribute-royalty (creation-id uint) (value uint))
  (let
    (
      (creation (unwrap! (map-get? creations creation-id) (err ERR-INVALID-CREATION)))
      (commission-value (/ (* value (get commission-rate creation)) u100))
    )
    (asserts! (>= (stx-get-balance tx-sender) commission-value) (err ERR-INSUFFICIENT-BALANCE))
    
    ;; Transfer royalty to contract
    (match (stx-transfer? commission-value tx-sender (as-contract tx-sender))
      success
        (begin
          ;; Update work total earnings
          (map-set creations creation-id
            (merge creation { total-revenue: (+ (get total-revenue creation) commission-value) })
          )
          
          ;; Distribute to stakeholders
          (match (distribute-portion creation-id (get author creation) commission-value)
            portion-success (ok commission-value)
            portion-error (err ERR-PAYMENT-FAILED)
          )
        )
      error (err ERR-PAYMENT-FAILED)
    )
  )
)

(define-public (withdraw-earnings)
  (let
    (
      (member-revenue (get-revenue tx-sender))
    )
    (asserts! (> member-revenue u0) (err ERR-INSUFFICIENT-BALANCE))
    (map-set revenue tx-sender u0)
    (match (as-contract (stx-transfer? member-revenue (as-contract tx-sender) tx-sender))
      success (ok member-revenue)
      error (err ERR-PAYMENT-FAILED)
    )
  )
)

;; Private functions
(define-private (distribute-portion (creation-id uint) (participant principal) (value uint))
  (let
    (
      (stake (unwrap! (get-participant-portion creation-id participant) (err ERR-INVALID-PARTICIPANT)))
      (portion-value (/ (* value (get portion stake)) u100))
    )
    (map-set revenue 
      participant
      (+ (get-revenue participant) portion-value)
    )
    (ok true)
  )
)

;; Initialize contract
(begin
  (var-set creation-counter u0)
  (var-set contract-admin tx-sender)
)