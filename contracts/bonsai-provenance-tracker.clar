;; bonsai-provenance-tracker
;; Document tree age, track styling history, manage care schedules,
;; coordinate sales, and authenticate specimen provenance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-not-for-sale (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-not-authenticated (err u106))

;; Data Variables
(define-data-var tree-id-nonce uint u0)
(define-data-var styling-log-nonce uint u0)
(define-data-var care-schedule-nonce uint u0)
(define-data-var sale-listing-nonce uint u0)
(define-data-var total-trees uint u0)

;; Data Maps

;; Tree Provenance Records
(define-map trees
  { tree-id: uint }
  {
    species: (string-ascii 100),
    origin: (string-ascii 200),
    age-years: uint,
    acquisition-date: uint,
    current-owner: principal,
    is-authenticated: bool,
    authenticator: (optional principal),
    created-at: uint
  }
)

;; Styling History
(define-map styling-logs
  { log-id: uint }
  {
    tree-id: uint,
    technique: (string-ascii 100),
    description: (string-ascii 500),
    stylist: principal,
    date-performed: uint,
    notes: (string-ascii 300)
  }
)

;; Care Schedules
(define-map care-schedules
  { schedule-id: uint }
  {
    tree-id: uint,
    care-type: (string-ascii 50),
    frequency-days: uint,
    last-performed: uint,
    next-due: uint,
    instructions: (string-ascii 300)
  }
)

;; Ownership Transfer History
(define-map ownership-transfers
  { tree-id: uint, transfer-index: uint }
  {
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    price: uint,
    notes: (string-ascii 200)
  }
)

;; Transfer Count Tracker
(define-map transfer-counts
  { tree-id: uint }
  { count: uint }
)

;; Sale Listings
(define-map sale-listings
  { listing-id: uint }
  {
    tree-id: uint,
    seller: principal,
    price: uint,
    is-active: bool,
    listed-at: uint
  }
)

;; Authentication Records
(define-map authentication-records
  { tree-id: uint }
  {
    authenticated-by: principal,
    authentication-date: uint,
    certificate-notes: (string-ascii 500),
    is-valid: bool
  }
)

;; Read-only Functions

(define-read-only (get-tree (tree-id uint))
  (map-get? trees { tree-id: tree-id })
)

(define-read-only (get-styling-log (log-id uint))
  (map-get? styling-logs { log-id: log-id })
)

(define-read-only (get-care-schedule (schedule-id uint))
  (map-get? care-schedules { schedule-id: schedule-id })
)

(define-read-only (get-ownership-transfer (tree-id uint) (transfer-index uint))
  (map-get? ownership-transfers { tree-id: tree-id, transfer-index: transfer-index })
)

(define-read-only (get-transfer-count (tree-id uint))
  (default-to { count: u0 } (map-get? transfer-counts { tree-id: tree-id }))
)

(define-read-only (get-sale-listing (listing-id uint))
  (map-get? sale-listings { listing-id: listing-id })
)

(define-read-only (get-authentication (tree-id uint))
  (map-get? authentication-records { tree-id: tree-id })
)

(define-read-only (is-tree-authenticated (tree-id uint))
  (match (map-get? trees { tree-id: tree-id })
    tree (get is-authenticated tree)
    false
  )
)

(define-read-only (get-total-trees)
  (var-get total-trees)
)

;; Private Functions

(define-private (is-tree-owner (tree-id uint) (caller principal))
  (match (map-get? trees { tree-id: tree-id })
    tree (is-eq (get current-owner tree) caller)
    false
  )
)

;; Public Functions

;; Tree Registration
(define-public (register-tree (species (string-ascii 100)) (origin (string-ascii 200)) (age-years uint))
  (let
    (
      (new-tree-id (+ (var-get tree-id-nonce) u1))
    )
    (map-set trees
      { tree-id: new-tree-id }
      {
        species: species,
        origin: origin,
        age-years: age-years,
        acquisition-date: block-height,
        current-owner: tx-sender,
        is-authenticated: false,
        authenticator: none,
        created-at: block-height
      }
    )
    (map-set transfer-counts { tree-id: new-tree-id } { count: u0 })
    (var-set tree-id-nonce new-tree-id)
    (var-set total-trees (+ (var-get total-trees) u1))
    (ok new-tree-id)
  )
)

(define-public (update-tree-age (tree-id uint) (new-age uint))
  (let
    (
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (map-set trees
      { tree-id: tree-id }
      (merge tree-data { age-years: new-age })
    )
    (ok true)
  )
)

;; Styling History Management
(define-public (log-styling-work (tree-id uint) (technique (string-ascii 100)) 
                                 (description (string-ascii 500)) (notes (string-ascii 300)))
  (let
    (
      (new-log-id (+ (var-get styling-log-nonce) u1))
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (map-set styling-logs
      { log-id: new-log-id }
      {
        tree-id: tree-id,
        technique: technique,
        description: description,
        stylist: tx-sender,
        date-performed: block-height,
        notes: notes
      }
    )
    (var-set styling-log-nonce new-log-id)
    (ok new-log-id)
  )
)

;; Care Schedule Management
(define-public (create-care-schedule (tree-id uint) (care-type (string-ascii 50)) 
                                     (frequency-days uint) (instructions (string-ascii 300)))
  (let
    (
      (new-schedule-id (+ (var-get care-schedule-nonce) u1))
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (map-set care-schedules
      { schedule-id: new-schedule-id }
      {
        tree-id: tree-id,
        care-type: care-type,
        frequency-days: frequency-days,
        last-performed: block-height,
        next-due: (+ block-height frequency-days),
        instructions: instructions
      }
    )
    (var-set care-schedule-nonce new-schedule-id)
    (ok new-schedule-id)
  )
)

(define-public (update-care-performed (schedule-id uint))
  (let
    (
      (schedule-data (unwrap! (map-get? care-schedules { schedule-id: schedule-id }) err-not-found))
      (tree-id (get tree-id schedule-data))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (map-set care-schedules
      { schedule-id: schedule-id }
      (merge schedule-data {
        last-performed: block-height,
        next-due: (+ block-height (get frequency-days schedule-data))
      })
    )
    (ok true)
  )
)

;; Sales and Ownership Transfer
(define-public (list-tree-for-sale (tree-id uint) (price uint))
  (let
    (
      (new-listing-id (+ (var-get sale-listing-nonce) u1))
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (asserts! (> price u0) err-invalid-price)
    (map-set sale-listings
      { listing-id: new-listing-id }
      {
        tree-id: tree-id,
        seller: tx-sender,
        price: price,
        is-active: true,
        listed-at: block-height
      }
    )
    (var-set sale-listing-nonce new-listing-id)
    (ok new-listing-id)
  )
)

(define-public (cancel-sale-listing (listing-id uint))
  (let
    (
      (listing-data (unwrap! (map-get? sale-listings { listing-id: listing-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get seller listing-data)) err-unauthorized)
    (map-set sale-listings
      { listing-id: listing-id }
      (merge listing-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (transfer-ownership (tree-id uint) (new-owner principal) (price uint) (notes (string-ascii 200)))
  (let
    (
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
      (current-count (get count (get-transfer-count tree-id)))
      (new-count (+ current-count u1))
    )
    (asserts! (is-tree-owner tree-id tx-sender) err-unauthorized)
    (map-set ownership-transfers
      { tree-id: tree-id, transfer-index: new-count }
      {
        from-owner: tx-sender,
        to-owner: new-owner,
        transfer-date: block-height,
        price: price,
        notes: notes
      }
    )
    (map-set transfer-counts { tree-id: tree-id } { count: new-count })
    (map-set trees
      { tree-id: tree-id }
      (merge tree-data { current-owner: new-owner })
    )
    (ok true)
  )
)

;; Authentication
(define-public (authenticate-tree (tree-id uint) (certificate-notes (string-ascii 500)))
  (let
    (
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authentication-records
      { tree-id: tree-id }
      {
        authenticated-by: tx-sender,
        authentication-date: block-height,
        certificate-notes: certificate-notes,
        is-valid: true
      }
    )
    (map-set trees
      { tree-id: tree-id }
      (merge tree-data { 
        is-authenticated: true,
        authenticator: (some tx-sender)
      })
    )
    (ok true)
  )
)

(define-public (revoke-authentication (tree-id uint))
  (let
    (
      (tree-data (unwrap! (map-get? trees { tree-id: tree-id }) err-not-found))
      (auth-data (unwrap! (map-get? authentication-records { tree-id: tree-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authentication-records
      { tree-id: tree-id }
      (merge auth-data { is-valid: false })
    )
    (map-set trees
      { tree-id: tree-id }
      (merge tree-data { is-authenticated: false })
    )
    (ok true)
  )
)

