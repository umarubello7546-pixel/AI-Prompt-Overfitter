;; title: temperature-mood-ring
;; version: 1.0.0
;; summary: Maps model temperature to seasonal affective vibes
;; description: A smart contract for managing AI model temperature configurations
;;              with mood-based parameter adjustments and historical tracking.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-temperature (err u201))
(define-constant err-invalid-mood (err u202))
(define-constant err-not-found (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-already-exists (err u205))
(define-constant err-invalid-range (err u206))

;; Temperature ranges (0-100 scale)
(define-constant min-temperature u0)
(define-constant max-temperature u100)

;; Mood presets
(define-constant mood-conservative u20)
(define-constant mood-balanced u50)
(define-constant mood-creative u75)
(define-constant mood-chaotic u95)

;; data vars
;;
(define-data-var total-configurations uint u0)
(define-data-var total-mood-presets uint u4)
(define-data-var contract-active bool true)
(define-data-var default-temperature uint u50)

;; data maps
;;
;; User temperature configurations
(define-map user-configs
  principal
  {
    current-temperature: uint,
    current-mood: (string-ascii 20),
    total-adjustments: uint,
    last-update-block: uint,
    created-at-block: uint,
    active: bool
  }
)

;; Temperature history
(define-map temperature-history
  { user: principal, config-id: uint }
  {
    temperature: uint,
    mood: (string-ascii 20),
    block-height: uint,
    reason: (string-ascii 50)
  }
)

;; Mood preset definitions
(define-map mood-presets
  (string-ascii 20)
  {
    temperature: uint,
    description: (string-ascii 100),
    usage-count: uint,
    created-by: principal
  }
)

;; User mood statistics
(define-map user-mood-stats
  { user: principal, mood: (string-ascii 20) }
  {
    usage-count: uint,
    total-duration-blocks: uint,
    last-used-block: uint,
    average-temperature: uint
  }
)

;; Session tracking
(define-map active-sessions
  principal
  {
    session-start-block: uint,
    session-temperature: uint,
    session-mood: (string-ascii 20),
    interactions: uint
  }
)

;; public functions
;;

;; Initialize user configuration
(define-public (initialize-config)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-none (map-get? user-configs caller)) err-already-exists)
    
    (map-set user-configs
      caller
      {
        current-temperature: (var-get default-temperature),
        current-mood: "balanced",
        total-adjustments: u0,
        last-update-block: stacks-block-height,
        created-at-block: stacks-block-height,
        active: true
      }
    )
    
    (var-set total-configurations (+ (var-get total-configurations) u1))
    (ok true)
  )
)

;; Set temperature with mood
(define-public (set-temperature (temp uint) (mood (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? user-configs caller) err-not-found))
      (config-id (get total-adjustments user-data))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (and (>= temp min-temperature) (<= temp max-temperature)) err-invalid-temperature)
    
    ;; Update user configuration
    (map-set user-configs
      caller
      {
        current-temperature: temp,
        current-mood: mood,
        total-adjustments: (+ config-id u1),
        last-update-block: stacks-block-height,
        created-at-block: (get created-at-block user-data),
        active: true
      }
    )
    
    ;; Record in history
    (map-set temperature-history
      { user: caller, config-id: config-id }
      {
        temperature: temp,
        mood: mood,
        block-height: stacks-block-height,
        reason: "manual-adjustment"
      }
    )
    
    ;; Update mood statistics
    (unwrap! (update-mood-statistics caller mood temp) err-unauthorized)
    
    (ok config-id)
  )
)

;; Apply mood preset
(define-public (apply-mood-preset (mood-name (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (preset (unwrap! (map-get? mood-presets mood-name) err-not-found))
      (preset-temp (get temperature preset))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    
    ;; Update preset usage count
    (map-set mood-presets
      mood-name
      (merge preset { usage-count: (+ (get usage-count preset) u1) })
    )
    
    ;; Apply the temperature
    (set-temperature preset-temp mood-name)
  )
)

;; Create custom mood preset
(define-public (create-mood-preset (name (string-ascii 20)) (temp uint) (desc (string-ascii 100)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-none (map-get? mood-presets name)) err-already-exists)
    (asserts! (and (>= temp min-temperature) (<= temp max-temperature)) err-invalid-temperature)
    
    (map-set mood-presets
      name
      {
        temperature: temp,
        description: desc,
        usage-count: u0,
        created-by: caller
      }
    )
    
    (var-set total-mood-presets (+ (var-get total-mood-presets) u1))
    (ok true)
  )
)

;; Start session
(define-public (start-session (temp uint) (mood (string-ascii 20)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (and (>= temp min-temperature) (<= temp max-temperature)) err-invalid-temperature)
    
    (map-set active-sessions
      caller
      {
        session-start-block: stacks-block-height,
        session-temperature: temp,
        session-mood: mood,
        interactions: u0
      }
    )
    (ok true)
  )
)

;; End session
(define-public (end-session)
  (let
    (
      (caller tx-sender)
      (session (unwrap! (map-get? active-sessions caller) err-not-found))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    
    ;; Update mood statistics with session duration
    (let
      (
        (duration (- stacks-block-height (get session-start-block session)))
        (mood (get session-mood session))
      )
      (match (map-get? user-mood-stats { user: caller, mood: mood })
        existing-stats
          (map-set user-mood-stats
            { user: caller, mood: mood }
            (merge existing-stats 
              { total-duration-blocks: (+ (get total-duration-blocks existing-stats) duration) }
            )
          )
        true
      )
    )
    
    (map-delete active-sessions caller)
    (ok true)
  )
)

;; Toggle contract state (owner only)
(define-public (toggle-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; read only functions
;;

;; Get user configuration
(define-read-only (get-user-config (user principal))
  (ok (map-get? user-configs user))
)

;; Get temperature history
(define-read-only (get-temperature-history (user principal) (config-id uint))
  (ok (map-get? temperature-history { user: user, config-id: config-id }))
)

;; Get mood preset
(define-read-only (get-mood-preset (name (string-ascii 20)))
  (ok (map-get? mood-presets name))
)

;; Get user mood statistics
(define-read-only (get-user-mood-stats (user principal) (mood (string-ascii 20)))
  (ok (map-get? user-mood-stats { user: user, mood: mood }))
)

;; Get active session
(define-read-only (get-active-session (user principal))
  (ok (map-get? active-sessions user))
)

;; Get total configurations
(define-read-only (get-total-configurations)
  (ok (var-get total-configurations))
)

;; Get contract state
(define-read-only (get-contract-state)
  (ok (var-get contract-active))
)

;; Get default temperature
(define-read-only (get-default-temperature)
  (ok (var-get default-temperature))
)

;; Check if temperature is in valid range
(define-read-only (is-valid-temperature (temp uint))
  (ok (and (>= temp min-temperature) (<= temp max-temperature)))
)

;; Get mood category from temperature
(define-read-only (get-mood-category (temp uint))
  (if (<= temp u25)
    (ok "conservative")
    (if (<= temp u60)
      (ok "balanced")
      (if (<= temp u85)
        (ok "creative")
        (ok "chaotic")
      )
    )
  )
)

;; private functions
;;

;; Update mood statistics helper
(define-private (update-mood-statistics (user principal) (mood (string-ascii 20)) (temp uint))
  (let
    (
      (existing-stats (default-to
        { usage-count: u0, total-duration-blocks: u0, last-used-block: u0, average-temperature: u0 }
        (map-get? user-mood-stats { user: user, mood: mood })
      ))
    )
    (map-set user-mood-stats
      { user: user, mood: mood }
      {
        usage-count: (+ (get usage-count existing-stats) u1),
        total-duration-blocks: (get total-duration-blocks existing-stats),
        last-used-block: stacks-block-height,
        average-temperature: (/ (+ (* (get average-temperature existing-stats) (get usage-count existing-stats)) temp)
                                 (+ (get usage-count existing-stats) u1))
      }
    )
    (ok true)
  )
)

