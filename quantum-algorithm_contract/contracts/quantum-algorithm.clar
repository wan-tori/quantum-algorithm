
;; title: quantum-algorithm
;; version: 1.0.0
;; summary: IP registry for quantum computing algorithms and quantum circuit designs
;; description: A smart contract that enables registration and management of intellectual property
;;              rights for quantum algorithms and quantum circuit designs on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var algorithm-counter uint u0)

;; data maps
;;

;; Map to store quantum algorithm metadata
(define-map algorithms
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        algorithm-type: (string-ascii 50),  ;; e.g., "optimization", "cryptography", "simulation"
        circuit-hash: (string-ascii 64),    ;; Hash of the quantum circuit design
        registration-date: uint,
        patent-pending: bool,
        public-access: bool
    }
)

;; Map to track algorithm ownership
(define-map owner-algorithms
    principal
    (list 100 uint)
)

;; Map to store algorithm names for uniqueness checking
(define-map algorithm-names
    (string-ascii 100)
    uint
)

;; Map to store licensing information
(define-map licenses
    uint
    {
        license-type: (string-ascii 50),    ;; e.g., "MIT", "Apache", "Proprietary"
        royalty-percentage: uint,            ;; Percentage (0-10000, representing 0.00% - 100.00%)
        transferable: bool
    }
)

;; Map to track license grants
(define-map granted-licenses
    { algorithm-id: uint, licensee: principal }
    {
        granted-date: uint,
        expiry-date: (optional uint),
        active: bool
    }
)

;; public functions
;;

;; Register a new quantum algorithm
(define-public (register-algorithm
    (name (string-ascii 100))
    (description (string-utf8 500))
    (algorithm-type (string-ascii 50))
    (circuit-hash (string-ascii 64))
    (patent-pending bool)
    (public-access bool)
    (license-type (string-ascii 50))
    (royalty-percentage uint)
    (transferable bool))
    (let
        (
            (algorithm-id (+ (var-get algorithm-counter) u1))
            (existing-name (map-get? algorithm-names name))
        )
        ;; Check if name is already registered
        (asserts! (is-none existing-name) err-already-registered)

        ;; Validate royalty percentage (max 100.00%)
        (asserts! (<= royalty-percentage u10000) err-invalid-input)

        ;; Register the algorithm
        (map-set algorithms algorithm-id {
            owner: tx-sender,
            name: name,
            description: description,
            algorithm-type: algorithm-type,
            circuit-hash: circuit-hash,
            registration-date: block-height,
            patent-pending: patent-pending,
            public-access: public-access
        })

        ;; Store license information
        (map-set licenses algorithm-id {
            license-type: license-type,
            royalty-percentage: royalty-percentage,
            transferable: transferable
        })

        ;; Map name to ID
        (map-set algorithm-names name algorithm-id)

        ;; Update owner's algorithm list
        (map-set owner-algorithms tx-sender
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? owner-algorithms tx-sender)) algorithm-id)
                u100)))

        ;; Increment counter
        (var-set algorithm-counter algorithm-id)

        (ok algorithm-id)
    )
)

;; Transfer algorithm ownership
(define-public (transfer-ownership (algorithm-id uint) (new-owner principal))
    (let
        (
            (algorithm (unwrap! (map-get? algorithms algorithm-id) err-not-found))
            (current-owner (get owner algorithm))
        )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update algorithm owner
        (map-set algorithms algorithm-id (merge algorithm { owner: new-owner }))

        ;; Update new owner's algorithm list
        (map-set owner-algorithms new-owner
            (unwrap-panic (as-max-len?
                (append (default-to (list) (map-get? owner-algorithms new-owner)) algorithm-id)
                u100)))

        (ok true)
    )
)

;; Grant a license to use an algorithm
(define-public (grant-license
    (algorithm-id uint)
    (licensee principal)
    (expiry-date (optional uint)))
    (let
        (
            (algorithm (unwrap! (map-get? algorithms algorithm-id) err-not-found))
            (license-info (unwrap! (map-get? licenses algorithm-id) err-not-found))
        )
        ;; Only owner can grant licenses
        (asserts! (is-eq tx-sender (get owner algorithm)) err-unauthorized)

        ;; Check if license is transferable or algorithm is public
        (asserts! (or (get transferable license-info) (get public-access algorithm)) err-unauthorized)

        ;; Grant the license
        (map-set granted-licenses { algorithm-id: algorithm-id, licensee: licensee } {
            granted-date: block-height,
            expiry-date: expiry-date,
            active: true
        })

        (ok true)
    )
)

;; Revoke a license
(define-public (revoke-license (algorithm-id uint) (licensee principal))
    (let
        (
            (algorithm (unwrap! (map-get? algorithms algorithm-id) err-not-found))
            (license (unwrap! (map-get? granted-licenses { algorithm-id: algorithm-id, licensee: licensee }) err-not-found))
        )
        ;; Only owner can revoke licenses
        (asserts! (is-eq tx-sender (get owner algorithm)) err-unauthorized)

        ;; Revoke the license
        (map-set granted-licenses { algorithm-id: algorithm-id, licensee: licensee }
            (merge license { active: false }))

        (ok true)
    )
)

;; Update algorithm metadata
(define-public (update-algorithm-metadata
    (algorithm-id uint)
    (description (string-utf8 500))
    (public-access bool))
    (let
        (
            (algorithm (unwrap! (map-get? algorithms algorithm-id) err-not-found))
        )
        ;; Only owner can update
        (asserts! (is-eq tx-sender (get owner algorithm)) err-unauthorized)

        ;; Update algorithm
        (map-set algorithms algorithm-id
            (merge algorithm {
                description: description,
                public-access: public-access
            }))

        (ok true)
    )
)

;; Update patent status
(define-public (update-patent-status (algorithm-id uint) (patent-pending bool))
    (let
        (
            (algorithm (unwrap! (map-get? algorithms algorithm-id) err-not-found))
        )
        ;; Only owner can update
        (asserts! (is-eq tx-sender (get owner algorithm)) err-unauthorized)

        ;; Update patent status
        (map-set algorithms algorithm-id
            (merge algorithm { patent-pending: patent-pending }))

        (ok true)
    )
)

;; read only functions
;;

;; Get algorithm details
(define-read-only (get-algorithm (algorithm-id uint))
    (ok (map-get? algorithms algorithm-id))
)

;; Get license information
(define-read-only (get-license-info (algorithm-id uint))
    (ok (map-get? licenses algorithm-id))
)

;; Get granted license details
(define-read-only (get-granted-license (algorithm-id uint) (licensee principal))
    (ok (map-get? granted-licenses { algorithm-id: algorithm-id, licensee: licensee }))
)

;; Get algorithms owned by a principal
(define-read-only (get-owner-algorithms (owner principal))
    (ok (map-get? owner-algorithms owner))
)

;; Get algorithm ID by name
(define-read-only (get-algorithm-by-name (name (string-ascii 100)))
    (ok (map-get? algorithm-names name))
)

;; Get total number of registered algorithms
(define-read-only (get-algorithm-count)
    (ok (var-get algorithm-counter))
)

;; Check if a principal has an active license for an algorithm
(define-read-only (has-active-license (algorithm-id uint) (user principal))
    (let
        (
            (algorithm (map-get? algorithms algorithm-id))
            (license (map-get? granted-licenses { algorithm-id: algorithm-id, licensee: user }))
        )
        (ok (or
            ;; Algorithm is public
            (match algorithm algo (get public-access algo) false)
            ;; User is the owner
            (match algorithm algo (is-eq user (get owner algo)) false)
            ;; User has an active, non-expired license
            (match license lic
                (and
                    (get active lic)
                    (match (get expiry-date lic)
                        expiry (<= block-height expiry)
                        true))
                false)))
    )
)

;; Check if an algorithm name is available
(define-read-only (is-name-available (name (string-ascii 100)))
    (ok (is-none (map-get? algorithm-names name)))
)

;; private functions
;;
