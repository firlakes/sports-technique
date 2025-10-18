;; title: sports-technique
;; version: 1.0.0
;; summary: IP registry for athletic training techniques and sports innovation protection
;; description: A smart contract that allows athletes, coaches, and innovators to register
;; and protect their training techniques, methods, and sports innovations on the blockchain.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
(define-data-var technique-id-nonce uint u0)
(define-data-var registration-fee uint u1000000) ;; 1 STX in microSTX

;; data maps
;; Stores technique details by ID
(define-map techniques
  { technique-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    registration-date: uint,
    is-active: bool
  }
)

;; Maps owner to their technique IDs for easy lookup
(define-map owner-techniques
  { owner: principal, index: uint }
  { technique-id: uint }
)

;; Tracks number of techniques per owner
(define-map owner-technique-count
  { owner: principal }
  { count: uint }
)

;; Maps technique hash to ID to prevent duplicate registrations
(define-map technique-hash-registry
  { technique-hash: (buff 32) }
  { technique-id: uint }
)

;; public functions

;; Register a new training technique or innovation
(define-public (register-technique (name (string-ascii 100))
                                   (description (string-utf8 500))
                                   (category (string-ascii 50))
                                   (technique-hash (buff 32)))
  (let
    (
      (new-id (+ (var-get technique-id-nonce) u1))
      (caller tx-sender)
      (current-count (default-to u0 (get count (map-get? owner-technique-count { owner: caller }))))
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (> (len category) u0) err-invalid-input)

    ;; Check if technique hash already registered
    (asserts! (is-none (map-get? technique-hash-registry { technique-hash: technique-hash }))
              err-already-registered)

    ;; Pay registration fee
    (try! (stx-transfer? (var-get registration-fee) caller contract-owner))

    ;; Store technique
    (map-set techniques
      { technique-id: new-id }
      {
        owner: caller,
        name: name,
        description: description,
        category: category,
        registration-date: block-height,
        is-active: true
      }
    )

    ;; Register technique hash
    (map-set technique-hash-registry
      { technique-hash: technique-hash }
      { technique-id: new-id }
    )

    ;; Update owner's technique list
    (map-set owner-techniques
      { owner: caller, index: current-count }
      { technique-id: new-id }
    )

    ;; Update owner's technique count
    (map-set owner-technique-count
      { owner: caller }
      { count: (+ current-count u1) }
    )

    ;; Increment nonce
    (var-set technique-id-nonce new-id)

    (ok new-id)
  )
)

;; Transfer ownership of a technique
(define-public (transfer-technique (technique-id uint) (new-owner principal))
  (let
    (
      (technique (unwrap! (map-get? techniques { technique-id: technique-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Only current owner can transfer
    (asserts! (is-eq caller (get owner technique)) err-unauthorized)

    ;; Update technique owner
    (map-set techniques
      { technique-id: technique-id }
      (merge technique { owner: new-owner })
    )

    (ok true)
  )
)

;; Deactivate a technique (soft delete)
(define-public (deactivate-technique (technique-id uint))
  (let
    (
      (technique (unwrap! (map-get? techniques { technique-id: technique-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Only owner can deactivate
    (asserts! (is-eq caller (get owner technique)) err-unauthorized)

    ;; Deactivate technique
    (map-set techniques
      { technique-id: technique-id }
      (merge technique { is-active: false })
    )

    (ok true)
  )
)

;; Reactivate a technique
(define-public (reactivate-technique (technique-id uint))
  (let
    (
      (technique (unwrap! (map-get? techniques { technique-id: technique-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Only owner can reactivate
    (asserts! (is-eq caller (get owner technique)) err-unauthorized)

    ;; Reactivate technique
    (map-set techniques
      { technique-id: technique-id }
      (merge technique { is-active: true })
    )

    (ok true)
  )
)

;; Update registration fee (owner only)
(define-public (update-registration-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set registration-fee new-fee)
    (ok true)
  )
)

;; read only functions

;; Get technique details by ID
(define-read-only (get-technique (technique-id uint))
  (ok (map-get? techniques { technique-id: technique-id }))
)

;; Get technique by hash
(define-read-only (get-technique-by-hash (technique-hash (buff 32)))
  (match (map-get? technique-hash-registry { technique-hash: technique-hash })
    registry-entry (get-technique (get technique-id registry-entry))
    err-not-found
  )
)

;; Get owner's technique by index
(define-read-only (get-owner-technique (owner principal) (index uint))
  (match (map-get? owner-techniques { owner: owner, index: index })
    technique-ref (get-technique (get technique-id technique-ref))
    err-not-found
  )
)

;; Get number of techniques owned by an address
(define-read-only (get-owner-technique-count (owner principal))
  (ok (default-to u0 (get count (map-get? owner-technique-count { owner: owner }))))
)

;; Get current registration fee
(define-read-only (get-registration-fee)
  (ok (var-get registration-fee))
)

;; Get total number of registered techniques
(define-read-only (get-total-techniques)
  (ok (var-get technique-id-nonce))
)

;; Verify if caller is the owner of a technique
(define-read-only (is-technique-owner (technique-id uint) (caller principal))
  (match (map-get? techniques { technique-id: technique-id })
    technique (ok (is-eq caller (get owner technique)))
    err-not-found
  )
)
