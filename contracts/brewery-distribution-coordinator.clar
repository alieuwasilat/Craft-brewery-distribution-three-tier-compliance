;; Brewery Distribution Coordinator Contract
;; Manages three-tier alcohol distribution compliance, distributor relationships, and shipment tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-params (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-license (err u105))
(define-constant err-shipment-not-pending (err u106))
(define-constant err-territory-conflict (err u107))

;; Data Variables
(define-data-var distributor-id-nonce uint u0)
(define-data-var shipment-id-nonce uint u0)
(define-data-var territory-id-nonce uint u0)
(define-data-var compliance-record-nonce uint u0)

;; Status Constants
(define-constant distributor-active u1)
(define-constant distributor-suspended u2)
(define-constant distributor-inactive u3)

(define-constant shipment-pending u1)
(define-constant shipment-in-transit u2)
(define-constant shipment-delivered u3)
(define-constant shipment-cancelled u4)

;; Data Maps

;; Distributor Registry
(define-map distributors
  { distributor-id: uint }
  {
    owner: principal,
    business-name: (string-ascii 100),
    license-number: (string-ascii 50),
    license-state: (string-ascii 2),
    license-expiry: uint,
    status: uint,
    registration-date: uint,
    territory-count: uint,
    total-shipments: uint,
    performance-score: uint
  }
)

;; Shipment Records
(define-map shipments
  { shipment-id: uint }
  {
    brewery: principal,
    distributor-id: uint,
    product-type: (string-ascii 50),
    quantity-cases: uint,
    batch-number: (string-ascii 50),
    production-date: uint,
    shipment-date: uint,
    delivery-date: uint,
    status: uint,
    compliance-verified: bool,
    notes: (string-ascii 200)
  }
)

;; Territory Assignments
(define-map territories
  { territory-id: uint }
  {
    distributor-id: uint,
    state: (string-ascii 2),
    region: (string-ascii 50),
    exclusive: bool,
    assignment-date: uint,
    active: bool
  }
)

;; Compliance Records
(define-map compliance-records
  { record-id: uint }
  {
    shipment-id: uint,
    state-jurisdiction: (string-ascii 2),
    license-validated: bool,
    three-tier-compliant: bool,
    audit-date: uint,
    auditor: principal,
    notes: (string-ascii 200)
  }
)

;; Distributor ownership tracking
(define-map distributor-owners
  { owner: principal, distributor-id: uint }
  { exists: bool }
)

;; State territory tracking for conflict prevention
(define-map state-territories
  { state: (string-ascii 2), distributor-id: uint }
  { exclusive: bool }
)

;; Read-only functions

(define-read-only (get-distributor (distributor-id uint))
  (map-get? distributors { distributor-id: distributor-id })
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-territory (territory-id uint))
  (map-get? territories { territory-id: territory-id })
)

(define-read-only (get-compliance-record (record-id uint))
  (map-get? compliance-records { record-id: record-id })
)

(define-read-only (get-distributor-count)
  (var-get distributor-id-nonce)
)

(define-read-only (get-shipment-count)
  (var-get shipment-id-nonce)
)

(define-read-only (get-territory-count)
  (var-get territory-id-nonce)
)

(define-read-only (get-compliance-record-count)
  (var-get compliance-record-nonce)
)

(define-read-only (is-distributor-owner (distributor-id uint) (user principal))
  (match (map-get? distributors { distributor-id: distributor-id })
    distributor (is-eq (get owner distributor) user)
    false
  )
)

(define-read-only (is-license-valid (distributor-id uint))
  (match (map-get? distributors { distributor-id: distributor-id })
    distributor (> (get license-expiry distributor) block-height)
    false
  )
)

;; Public functions

;; Register a new distributor
(define-public (register-distributor
  (business-name (string-ascii 100))
  (license-number (string-ascii 50))
  (license-state (string-ascii 2))
  (license-expiry uint)
  (performance-score uint))
  (let
    (
      (distributor-id (+ (var-get distributor-id-nonce) u1))
    )
    (asserts! (> license-expiry block-height) err-invalid-license)
    (asserts! (<= performance-score u100) err-invalid-params)
    
    (map-set distributors
      { distributor-id: distributor-id }
      {
        owner: tx-sender,
        business-name: business-name,
        license-number: license-number,
        license-state: license-state,
        license-expiry: license-expiry,
        status: distributor-active,
        registration-date: block-height,
        territory-count: u0,
        total-shipments: u0,
        performance-score: performance-score
      }
    )
    
    (map-set distributor-owners
      { owner: tx-sender, distributor-id: distributor-id }
      { exists: true }
    )
    
    (var-set distributor-id-nonce distributor-id)
    (ok distributor-id)
  )
)

;; Assign territory to distributor
(define-public (assign-territory
  (distributor-id uint)
  (state (string-ascii 2))
  (region (string-ascii 50))
  (exclusive bool))
  (let
    (
      (territory-id (+ (var-get territory-id-nonce) u1))
      (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) err-not-found))
    )
    (asserts! (is-eq (get owner distributor) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status distributor) distributor-active) err-invalid-params)
    
    ;; Check for territory conflicts if exclusive
    (if exclusive
      (asserts! (is-none (map-get? state-territories { state: state, distributor-id: distributor-id }))
                err-territory-conflict)
      true
    )
    
    (map-set territories
      { territory-id: territory-id }
      {
        distributor-id: distributor-id,
        state: state,
        region: region,
        exclusive: exclusive,
        assignment-date: block-height,
        active: true
      }
    )
    
    (if exclusive
      (map-set state-territories
        { state: state, distributor-id: distributor-id }
        { exclusive: true }
      )
      true
    )
    
    ;; Update distributor territory count
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { territory-count: (+ (get territory-count distributor) u1) })
    )
    
    (var-set territory-id-nonce territory-id)
    (ok territory-id)
  )
)

;; Create shipment
(define-public (create-shipment
  (distributor-id uint)
  (product-type (string-ascii 50))
  (quantity-cases uint)
  (batch-number (string-ascii 50))
  (production-date uint))
  (let
    (
      (shipment-id (+ (var-get shipment-id-nonce) u1))
      (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) err-not-found))
    )
    (asserts! (> quantity-cases u0) err-invalid-params)
    (asserts! (is-eq (get status distributor) distributor-active) err-invalid-params)
    (asserts! (is-license-valid distributor-id) err-invalid-license)
    
    (map-set shipments
      { shipment-id: shipment-id }
      {
        brewery: tx-sender,
        distributor-id: distributor-id,
        product-type: product-type,
        quantity-cases: quantity-cases,
        batch-number: batch-number,
        production-date: production-date,
        shipment-date: block-height,
        delivery-date: u0,
        status: shipment-pending,
        compliance-verified: false,
        notes: ""
      }
    )
    
    ;; Update distributor shipment count
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { total-shipments: (+ (get total-shipments distributor) u1) })
    )
    
    (var-set shipment-id-nonce shipment-id)
    (ok shipment-id)
  )
)

;; Update shipment status
(define-public (update-shipment-status
  (shipment-id uint)
  (new-status uint)
  (notes (string-ascii 200)))
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
      (distributor (unwrap! (map-get? distributors { distributor-id: (get distributor-id shipment) }) err-not-found))
    )
    (asserts! (or (is-eq (get brewery shipment) tx-sender)
                  (is-eq (get owner distributor) tx-sender))
              err-unauthorized)
    (asserts! (or (is-eq new-status shipment-in-transit)
                  (is-eq new-status shipment-delivered)
                  (is-eq new-status shipment-cancelled))
              err-invalid-params)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { 
        status: new-status,
        delivery-date: (if (is-eq new-status shipment-delivered) block-height (get delivery-date shipment)),
        notes: notes
      })
    )
    
    (ok true)
  )
)

;; Record compliance verification
(define-public (record-compliance-verification
  (shipment-id uint)
  (state-jurisdiction (string-ascii 2))
  (license-validated bool)
  (three-tier-compliant bool)
  (notes (string-ascii 200)))
  (let
    (
      (record-id (+ (var-get compliance-record-nonce) u1))
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
    )
    (asserts! (is-eq (get brewery shipment) tx-sender) err-unauthorized)
    
    (map-set compliance-records
      { record-id: record-id }
      {
        shipment-id: shipment-id,
        state-jurisdiction: state-jurisdiction,
        license-validated: license-validated,
        three-tier-compliant: three-tier-compliant,
        audit-date: block-height,
        auditor: tx-sender,
        notes: notes
      }
    )
    
    ;; Update shipment compliance status
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { compliance-verified: (and license-validated three-tier-compliant) })
    )
    
    (var-set compliance-record-nonce record-id)
    (ok record-id)
  )
)

;; Update distributor status
(define-public (update-distributor-status
  (distributor-id uint)
  (new-status uint))
  (let
    (
      (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) err-not-found))
    )
    (asserts! (is-eq (get owner distributor) tx-sender) err-unauthorized)
    (asserts! (or (is-eq new-status distributor-active)
                  (is-eq new-status distributor-suspended)
                  (is-eq new-status distributor-inactive))
              err-invalid-params)
    
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { status: new-status })
    )
    
    (ok true)
  )
)

;; Renew distributor license
(define-public (renew-license
  (distributor-id uint)
  (new-license-number (string-ascii 50))
  (new-expiry uint))
  (let
    (
      (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) err-not-found))
    )
    (asserts! (is-eq (get owner distributor) tx-sender) err-unauthorized)
    (asserts! (> new-expiry block-height) err-invalid-license)
    
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { 
        license-number: new-license-number,
        license-expiry: new-expiry
      })
    )
    
    (ok true)
  )
)

;; Update distributor performance score
(define-public (update-performance-score
  (distributor-id uint)
  (new-score uint))
  (let
    (
      (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) err-not-found))
    )
    (asserts! (is-eq (get owner distributor) tx-sender) err-unauthorized)
    (asserts! (<= new-score u100) err-invalid-params)
    
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { performance-score: new-score })
    )
    
    (ok true)
  )
)

;; Deactivate territory
(define-public (deactivate-territory (territory-id uint))
  (let
    (
      (territory (unwrap! (map-get? territories { territory-id: territory-id }) err-not-found))
      (distributor (unwrap! (map-get? distributors { distributor-id: (get distributor-id territory) }) err-not-found))
    )
    (asserts! (is-eq (get owner distributor) tx-sender) err-unauthorized)
    
    (map-set territories
      { territory-id: territory-id }
      (merge territory { active: false })
    )
    
    ;; Remove from state-territories if exclusive
    (if (get exclusive territory)
      (map-delete state-territories { 
        state: (get state territory),
        distributor-id: (get distributor-id territory)
      })
      true
    )
    
    (ok true)
  )
)


;; title: brewery-distribution-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

