;; title: synonym-sweeper
;; version: 1.0.0
;; summary: Eliminates 'just' and 'maybe' with ruthless efficiency
;; description: A smart contract for analyzing and optimizing text by removing unnecessary qualifiers
;;              and tracking optimization metrics for users.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-text (err u101))
(define-constant err-already-optimized (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-score (err u104))
(define-constant err-unauthorized (err u105))

;; Define maximum text length
(define-constant max-text-length u1000)

;; Score thresholds
(define-constant min-optimization-score u0)
(define-constant max-optimization-score u100)

;; data vars
;;
(define-data-var total-optimizations uint u0)
(define-data-var total-users uint u0)
(define-data-var contract-active bool true)

;; data maps
;;
;; User profile tracking
(define-map user-profiles
  principal
  {
    optimizations-count: uint,
    total-score: uint,
    first-optimization-block: uint,
    last-optimization-block: uint,
    active: bool
  }
)

;; Optimization history
(define-map optimization-records
  { user: principal, optimization-id: uint }
  {
    original-length: uint,
    optimized-length: uint,
    efficiency-score: uint,
    block-height: uint
  }
)

;; Text pattern statistics
(define-map pattern-stats
  (string-ascii 20)
  {
    occurrences: uint,
    removals: uint,
    last-seen-block: uint
  }
)

;; User preferences
(define-map user-preferences
  principal
  {
    auto-optimize: bool,
    min-score-threshold: uint,
    notifications-enabled: bool
  }
)

;; public functions
;;

;; Initialize user profile
(define-public (initialize-profile)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-none (map-get? user-profiles caller)) err-already-optimized)
    (map-set user-profiles
      caller
      {
        optimizations-count: u0,
        total-score: u0,
        first-optimization-block: stacks-block-height,
        last-optimization-block: stacks-block-height,
        active: true
      }
    )
    (map-set user-preferences
      caller
      {
        auto-optimize: false,
        min-score-threshold: u50,
        notifications-enabled: true
      }
    )
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Record optimization
(define-public (record-optimization (original-len uint) (optimized-len uint) (score uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-profiles caller) err-not-found))
      (optimization-id (get optimizations-count user-data))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> original-len u0) err-invalid-text)
    (asserts! (<= score max-optimization-score) err-invalid-score)
    
    ;; Update user profile
    (map-set user-profiles
      caller
      {
        optimizations-count: (+ optimization-id u1),
        total-score: (+ (get total-score user-data) score),
        first-optimization-block: (get first-optimization-block user-data),
        last-optimization-block: stacks-block-height,
        active: true
      }
    )
    
    ;; Store optimization record
    (map-set optimization-records
      { user: caller, optimization-id: optimization-id }
      {
        original-length: original-len,
        optimized-length: optimized-len,
        efficiency-score: score,
        block-height: stacks-block-height
      }
    )
    
    ;; Update global counter
    (var-set total-optimizations (+ (var-get total-optimizations) u1))
    
    (ok optimization-id)
  )
)

;; Update user preferences
(define-public (update-preferences (auto-opt bool) (min-score uint) (notifications bool))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-some (map-get? user-profiles caller)) err-not-found)
    (asserts! (<= min-score max-optimization-score) err-invalid-score)
    
    (map-set user-preferences
      caller
      {
        auto-optimize: auto-opt,
        min-score-threshold: min-score,
        notifications-enabled: notifications
      }
    )
    (ok true)
  )
)

;; Record pattern statistics
(define-public (record-pattern (pattern (string-ascii 20)) (removed bool))
  (let
    (
      (existing-stats (default-to 
        { occurrences: u0, removals: u0, last-seen-block: u0 }
        (map-get? pattern-stats pattern)
      ))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    
    (map-set pattern-stats
      pattern
      {
        occurrences: (+ (get occurrences existing-stats) u1),
        removals: (if removed (+ (get removals existing-stats) u1) (get removals existing-stats)),
        last-seen-block: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Toggle contract active state (owner only)
(define-public (toggle-contract-state)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; read only functions
;;

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

;; Get user preferences
(define-read-only (get-user-preferences (user principal))
  (ok (map-get? user-preferences user))
)

;; Get optimization record
(define-read-only (get-optimization-record (user principal) (opt-id uint))
  (ok (map-get? optimization-records { user: user, optimization-id: opt-id }))
)

;; Get pattern statistics
(define-read-only (get-pattern-stats (pattern (string-ascii 20)))
  (ok (map-get? pattern-stats pattern))
)

;; Get total optimizations
(define-read-only (get-total-optimizations)
  (ok (var-get total-optimizations))
)

;; Get total users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Get contract active state
(define-read-only (get-contract-state)
  (ok (var-get contract-active))
)

;; Calculate average score for user
(define-read-only (get-user-average-score (user principal))
  (match (map-get? user-profiles user)
    profile
      (let
        (
          (count (get optimizations-count profile))
          (total (get total-score profile))
        )
        (if (> count u0)
          (ok (some (/ total count)))
          (ok none)
        )
      )
    (ok none)
  )
)

;; Check if user is active
(define-read-only (is-user-active (user principal))
  (match (map-get? user-profiles user)
    profile (ok (get active profile))
    (ok false)
  )
)

;; Get efficiency improvement percentage
(define-read-only (get-efficiency-percentage (original uint) (optimized uint))
  (if (> original u0)
    (ok (/ (* (- original optimized) u100) original))
    (ok u0)
  )
)

