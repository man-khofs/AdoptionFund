
;; title: AdoptionFund
;; version: 1.0.0
;; summary: Multi-signature wallet for adoption expenses
;; description: A smart contract that manages adoption funds requiring approval from both adoptive parents and the adoption agency

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-initialized (err u102))
(define-constant err-not-initialized (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-request-not-found (err u105))
(define-constant err-already-approved (err u106))
(define-constant err-not-approved (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-request-already-executed (err u109))

;; data vars
;;
(define-data-var parent-address (optional principal) none)
(define-data-var agency-address (optional principal) none)
(define-data-var wallet-balance uint u0)
(define-data-var request-nonce uint u0)
(define-data-var initialized bool false)

;; data maps
;;
;; Map to track withdrawal requests
(define-map withdrawal-requests
    uint
    {
        recipient: principal,
        amount: uint,
        description: (string-ascii 256),
        parent-approved: bool,
        agency-approved: bool,
        executed: bool,
        created-at: uint
    }
)

;; public functions
;;

;; Initialize the wallet with parent and agency addresses
(define-public (initialize (parent principal) (agency principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (var-get initialized)) err-already-initialized)
        (var-set parent-address (some parent))
        (var-set agency-address (some agency))
        (var-set initialized true)
        (ok true)
    )
)

;; Deposit funds into the adoption fund
(define-public (deposit (amount uint))
    (begin
        (asserts! (var-get initialized) err-not-initialized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set wallet-balance (+ (var-get wallet-balance) amount))
        (ok amount)
    )
)

;; Create a withdrawal request
(define-public (create-withdrawal-request (recipient principal) (amount uint) (description (string-ascii 256)))
    (let
        (
            (current-nonce (var-get request-nonce))
            (parent (unwrap! (var-get parent-address) err-not-initialized))
            (agency (unwrap! (var-get agency-address) err-not-initialized))
        )
        (asserts! (var-get initialized) err-not-initialized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (or (is-eq tx-sender parent) (is-eq tx-sender agency)) err-not-authorized)
        (asserts! (<= amount (var-get wallet-balance)) err-insufficient-balance)

        (map-set withdrawal-requests current-nonce
            {
                recipient: recipient,
                amount: amount,
                description: description,
                parent-approved: false,
                agency-approved: false,
                executed: false,
                created-at: block-height
            }
        )
        (var-set request-nonce (+ current-nonce u1))
        (ok current-nonce)
    )
)

;; Approve a withdrawal request (parent)
(define-public (approve-as-parent (request-id uint))
    (let
        (
            (parent (unwrap! (var-get parent-address) err-not-initialized))
            (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
        )
        (asserts! (is-eq tx-sender parent) err-not-authorized)
        (asserts! (not (get parent-approved request)) err-already-approved)
        (asserts! (not (get executed request)) err-request-already-executed)

        (map-set withdrawal-requests request-id
            (merge request { parent-approved: true })
        )
        (ok true)
    )
)

;; Approve a withdrawal request (agency)
(define-public (approve-as-agency (request-id uint))
    (let
        (
            (agency (unwrap! (var-get agency-address) err-not-initialized))
            (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
        )
        (asserts! (is-eq tx-sender agency) err-not-authorized)
        (asserts! (not (get agency-approved request)) err-already-approved)
        (asserts! (not (get executed request)) err-request-already-executed)

        (map-set withdrawal-requests request-id
            (merge request { agency-approved: true })
        )
        (ok true)
    )
)

;; Execute a withdrawal request (requires both approvals)
(define-public (execute-withdrawal (request-id uint))
    (let
        (
            (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
            (parent (unwrap! (var-get parent-address) err-not-initialized))
            (agency (unwrap! (var-get agency-address) err-not-initialized))
        )
        (asserts! (or (is-eq tx-sender parent) (is-eq tx-sender agency)) err-not-authorized)
        (asserts! (get parent-approved request) err-not-approved)
        (asserts! (get agency-approved request) err-not-approved)
        (asserts! (not (get executed request)) err-request-already-executed)
        (asserts! (<= (get amount request) (var-get wallet-balance)) err-insufficient-balance)

        ;; Transfer funds
        (try! (as-contract (stx-transfer? (get amount request) tx-sender (get recipient request))))

        ;; Update balance and mark as executed
        (var-set wallet-balance (- (var-get wallet-balance) (get amount request)))
        (map-set withdrawal-requests request-id
            (merge request { executed: true })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get wallet balance
(define-read-only (get-balance)
    (ok (var-get wallet-balance))
)

;; Get parent address
(define-read-only (get-parent)
    (ok (var-get parent-address))
)

;; Get agency address
(define-read-only (get-agency)
    (ok (var-get agency-address))
)

;; Get withdrawal request details
(define-read-only (get-withdrawal-request (request-id uint))
    (ok (map-get? withdrawal-requests request-id))
)

;; Get current request nonce
(define-read-only (get-request-nonce)
    (ok (var-get request-nonce))
)

;; Check if wallet is initialized
(define-read-only (is-initialized)
    (ok (var-get initialized))
)

;; Check if request is fully approved
(define-read-only (is-request-approved (request-id uint))
    (let
        (
            (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
        )
        (ok (and (get parent-approved request) (get agency-approved request)))
    )
)

;; private functions
;;

