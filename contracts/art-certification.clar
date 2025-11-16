;; Art Gallery Certification System
;; Manages blockchain-backed authenticity certificates for artworks with exhibition tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-certificate (err u104))
(define-constant err-not-current-owner (err u105))
(define-constant err-not-authorized-verifier (err u106))
(define-constant err-invalid-data (err u107))
(define-constant err-exhibition-not-found (err u108))
(define-constant err-duplicate-exhibition (err u109))
(define-constant err-verification-exists (err u110))
(define-constant err-invalid-timestamp (err u111))

;; Data Variables
(define-data-var certificate-counter uint u0)
(define-data-var exhibition-counter uint u0)
(define-data-var verification-counter uint u0)

;; Data Maps

;; Certificate storage with comprehensive artwork metadata
(define-map certificates
  { certificate-id: uint }
  {
    artist-name: (string-ascii 100),
    artwork-title: (string-ascii 200),
    creation-year: uint,
    medium: (string-ascii 100),
    dimensions: (string-ascii 50),
    edition-info: (string-ascii 100),
    current-owner: principal,
    original-owner: principal,
    minted-at: uint,
    estimated-value: uint,
    description: (string-utf8 500),
    active: bool
  }
)

;; Exhibition history records
(define-map exhibitions
  { exhibition-id: uint }
  {
    certificate-id: uint,
    gallery-name: (string-ascii 150),
    exhibition-title: (string-ascii 200),
    start-date: uint,
    end-date: uint,
    curator: (string-ascii 100),
    location: (string-ascii 150),
    recorded-at: uint,
    notes: (string-utf8 300)
  }
)

;; Track exhibitions per certificate
(define-map certificate-exhibitions
  { certificate-id: uint, exhibition-index: uint }
  { exhibition-id: uint }
)

;; Count exhibitions for each certificate
(define-map certificate-exhibition-count
  { certificate-id: uint }
  { count: uint }
)

;; Authenticity verifications from experts
(define-map verifications
  { verification-id: uint }
  {
    certificate-id: uint,
    verifier: principal,
    verified-at: uint,
    verification-method: (string-ascii 100),
    condition-report: (string-utf8 400),
    appraised-value: uint,
    confidence-level: uint,
    notes: (string-utf8 300)
  }
)

;; Track verifications per certificate
(define-map certificate-verifications
  { certificate-id: uint, verification-index: uint }
  { verification-id: uint }
)

;; Count verifications for each certificate
(define-map certificate-verification-count
  { certificate-id: uint }
  { count: uint }
)

;; Ownership transfer history
(define-map ownership-transfers
  { certificate-id: uint, transfer-index: uint }
  {
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    transfer-price: uint,
    notes: (string-utf8 200)
  }
)

;; Count transfers for each certificate
(define-map transfer-count
  { certificate-id: uint }
  { count: uint }
)

;; Authorized gallery operators
(define-map gallery-operators
  { operator: principal }
  { authorized: bool, authorized-at: uint }
)

;; Authorized verifiers (experts, appraisers)
(define-map authorized-verifiers
  { verifier: principal }
  { authorized: bool, specialization: (string-ascii 100), authorized-at: uint }
)

;; Certificate ownership index
(define-map owner-certificates
  { owner: principal, certificate-index: uint }
  { certificate-id: uint }
)

;; Count certificates per owner
(define-map owner-certificate-count
  { owner: principal }
  { count: uint }
)

;; Read-only functions

(define-read-only (get-certificate (certificate-id uint))
  (map-get? certificates { certificate-id: certificate-id })
)

(define-read-only (get-exhibition (exhibition-id uint))
  (map-get? exhibitions { exhibition-id: exhibition-id })
)

(define-read-only (get-verification (verification-id uint))
  (map-get? verifications { verification-id: verification-id })
)

(define-read-only (get-certificate-exhibition (certificate-id uint) (exhibition-index uint))
  (let
    (
      (exhibition-mapping (map-get? certificate-exhibitions 
        { certificate-id: certificate-id, exhibition-index: exhibition-index }))
    )
    (match exhibition-mapping
      mapping (map-get? exhibitions { exhibition-id: (get exhibition-id mapping) })
      none
    )
  )
)

(define-read-only (get-certificate-verification (certificate-id uint) (verification-index uint))
  (let
    (
      (verification-mapping (map-get? certificate-verifications 
        { certificate-id: certificate-id, verification-index: verification-index }))
    )
    (match verification-mapping
      mapping (map-get? verifications { verification-id: (get verification-id mapping) })
      none
    )
  )
)

(define-read-only (get-ownership-transfer (certificate-id uint) (transfer-index uint))
  (map-get? ownership-transfers { certificate-id: certificate-id, transfer-index: transfer-index })
)

(define-read-only (get-exhibition-count (certificate-id uint))
  (default-to { count: u0 } 
    (map-get? certificate-exhibition-count { certificate-id: certificate-id }))
)

(define-read-only (get-verification-count (certificate-id uint))
  (default-to { count: u0 } 
    (map-get? certificate-verification-count { certificate-id: certificate-id }))
)

(define-read-only (get-transfer-count (certificate-id uint))
  (default-to { count: u0 } 
    (map-get? transfer-count { certificate-id: certificate-id }))
)

(define-read-only (is-gallery-operator (operator principal))
  (default-to false
    (get authorized (map-get? gallery-operators { operator: operator })))
)

(define-read-only (is-authorized-verifier (verifier principal))
  (default-to false
    (get authorized (map-get? authorized-verifiers { verifier: verifier })))
)

(define-read-only (get-owner-certificate-count (owner principal))
  (default-to { count: u0 }
    (map-get? owner-certificate-count { owner: owner }))
)

(define-read-only (get-owner-certificate (owner principal) (certificate-index uint))
  (let
    (
      (cert-mapping (map-get? owner-certificates 
        { owner: owner, certificate-index: certificate-index }))
    )
    (match cert-mapping
      mapping (map-get? certificates { certificate-id: (get certificate-id mapping) })
      none
    )
  )
)

(define-read-only (get-current-certificate-id)
  (var-get certificate-counter)
)

;; Private functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (add-certificate-to-owner (owner principal) (certificate-id uint))
  (let
    (
      (current-count (get count (get-owner-certificate-count owner)))
    )
    (map-set owner-certificates
      { owner: owner, certificate-index: current-count }
      { certificate-id: certificate-id }
    )
    (map-set owner-certificate-count
      { owner: owner }
      { count: (+ current-count u1) }
    )
    (ok true)
  )
)

;; Public functions

;; Authorize gallery operator
(define-public (add-gallery-operator (operator principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set gallery-operators
      { operator: operator }
      { authorized: true, authorized-at: stacks-block-height }
    ))
  )
)

;; Remove gallery operator
(define-public (remove-gallery-operator (operator principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set gallery-operators
      { operator: operator }
      { authorized: false, authorized-at: stacks-block-height }
    ))
  )
)

;; Authorize verifier
(define-public (add-authorized-verifier (verifier principal) (specialization (string-ascii 100)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: true, specialization: specialization, authorized-at: stacks-block-height }
    ))
  )
)

;; Remove verifier
(define-public (remove-authorized-verifier (verifier principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: false, specialization: "", authorized-at: stacks-block-height }
    ))
  )
)

;; Mint new certificate
(define-public (mint-certificate
    (artist-name (string-ascii 100))
    (artwork-title (string-ascii 200))
    (creation-year uint)
    (medium (string-ascii 100))
    (dimensions (string-ascii 50))
    (edition-info (string-ascii 100))
    (estimated-value uint)
    (description (string-utf8 500))
    (initial-owner principal)
  )
  (let
    (
      (new-certificate-id (+ (var-get certificate-counter) u1))
    )
    (asserts! (or (is-contract-owner) (is-gallery-operator tx-sender)) err-unauthorized)
    (asserts! (> (len artist-name) u0) err-invalid-data)
    (asserts! (> (len artwork-title) u0) err-invalid-data)
    (asserts! (> creation-year u0) err-invalid-data)
    
    (map-set certificates
      { certificate-id: new-certificate-id }
      {
        artist-name: artist-name,
        artwork-title: artwork-title,
        creation-year: creation-year,
        medium: medium,
        dimensions: dimensions,
        edition-info: edition-info,
        current-owner: initial-owner,
        original-owner: initial-owner,
        minted-at: stacks-block-height,
        estimated-value: estimated-value,
        description: description,
        active: true
      }
    )
    
    (var-set certificate-counter new-certificate-id)
    (unwrap! (add-certificate-to-owner initial-owner new-certificate-id) err-invalid-data)
    (ok new-certificate-id)
  )
)

;; Add exhibition record
(define-public (add-exhibition
    (certificate-id uint)
    (gallery-name (string-ascii 150))
    (exhibition-title (string-ascii 200))
    (start-date uint)
    (end-date uint)
    (curator (string-ascii 100))
    (location (string-ascii 150))
    (notes (string-utf8 300))
  )
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
      (new-exhibition-id (+ (var-get exhibition-counter) u1))
      (current-exhibition-count (get count (get-exhibition-count certificate-id)))
    )
    (asserts! (or (is-contract-owner) (is-gallery-operator tx-sender) 
                  (is-eq tx-sender (get current-owner certificate))) err-unauthorized)
    (asserts! (> (len gallery-name) u0) err-invalid-data)
    (asserts! (> (len exhibition-title) u0) err-invalid-data)
    (asserts! (< start-date end-date) err-invalid-timestamp)
    
    (map-set exhibitions
      { exhibition-id: new-exhibition-id }
      {
        certificate-id: certificate-id,
        gallery-name: gallery-name,
        exhibition-title: exhibition-title,
        start-date: start-date,
        end-date: end-date,
        curator: curator,
        location: location,
        recorded-at: stacks-block-height,
        notes: notes
      }
    )
    
    (map-set certificate-exhibitions
      { certificate-id: certificate-id, exhibition-index: current-exhibition-count }
      { exhibition-id: new-exhibition-id }
    )
    
    (map-set certificate-exhibition-count
      { certificate-id: certificate-id }
      { count: (+ current-exhibition-count u1) }
    )
    
    (var-set exhibition-counter new-exhibition-id)
    (ok new-exhibition-id)
  )
)

;; Add verification
(define-public (add-verification
    (certificate-id uint)
    (verification-method (string-ascii 100))
    (condition-report (string-utf8 400))
    (appraised-value uint)
    (confidence-level uint)
    (notes (string-utf8 300))
  )
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
      (new-verification-id (+ (var-get verification-counter) u1))
      (current-verification-count (get count (get-verification-count certificate-id)))
    )
    (asserts! (is-authorized-verifier tx-sender) err-not-authorized-verifier)
    (asserts! (> (len verification-method) u0) err-invalid-data)
    (asserts! (<= confidence-level u100) err-invalid-data)
    
    (map-set verifications
      { verification-id: new-verification-id }
      {
        certificate-id: certificate-id,
        verifier: tx-sender,
        verified-at: stacks-block-height,
        verification-method: verification-method,
        condition-report: condition-report,
        appraised-value: appraised-value,
        confidence-level: confidence-level,
        notes: notes
      }
    )
    
    (map-set certificate-verifications
      { certificate-id: certificate-id, verification-index: current-verification-count }
      { verification-id: new-verification-id }
    )
    
    (map-set certificate-verification-count
      { certificate-id: certificate-id }
      { count: (+ current-verification-count u1) }
    )
    
    (var-set verification-counter new-verification-id)
    (ok new-verification-id)
  )
)

;; Transfer certificate ownership
(define-public (transfer-certificate
    (certificate-id uint)
    (new-owner principal)
    (transfer-price uint)
    (notes (string-utf8 200))
  )
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
      (current-transfer-count (get count (get-transfer-count certificate-id)))
    )
    (asserts! (is-eq tx-sender (get current-owner certificate)) err-not-current-owner)
    (asserts! (not (is-eq tx-sender new-owner)) err-invalid-data)
    (asserts! (get active certificate) err-invalid-certificate)
    
    (map-set ownership-transfers
      { certificate-id: certificate-id, transfer-index: current-transfer-count }
      {
        from-owner: tx-sender,
        to-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-price: transfer-price,
        notes: notes
      }
    )
    
    (map-set transfer-count
      { certificate-id: certificate-id }
      { count: (+ current-transfer-count u1) }
    )
    
    (map-set certificates
      { certificate-id: certificate-id }
      (merge certificate { current-owner: new-owner })
    )
    
    (unwrap! (add-certificate-to-owner new-owner certificate-id) err-invalid-data)
    (ok true)
  )
)

;; Update certificate value
(define-public (update-certificate-value (certificate-id uint) (new-value uint))
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get current-owner certificate)) 
                  (is-authorized-verifier tx-sender)) err-unauthorized)
    (asserts! (> new-value u0) err-invalid-data)
    
    (ok (map-set certificates
      { certificate-id: certificate-id }
      (merge certificate { estimated-value: new-value })
    ))
  )
)

;; Deactivate certificate
(define-public (deactivate-certificate (certificate-id uint))
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get current-owner certificate))) 
              err-unauthorized)
    
    (ok (map-set certificates
      { certificate-id: certificate-id }
      (merge certificate { active: false })
    ))
  )
)

;; Reactivate certificate
(define-public (reactivate-certificate (certificate-id uint))
  (let
    (
      (certificate (unwrap! (get-certificate certificate-id) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get current-owner certificate))) 
              err-unauthorized)
    
    (ok (map-set certificates
      { certificate-id: certificate-id }
      (merge certificate { active: true })
    ))
  )
)

;; title: art-certification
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

