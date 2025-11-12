;; bookmark-bar-overflow-crisis.clar
;; Measures when bookmark icons become unreadable dots
;; This contract tracks bookmark bar capacity and monitors the critical point
;; where visual overflow makes bookmarks practically unusable

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-params (err u202))
(define-constant err-bar-full (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-already-exists (err u205))

;; Bookmark bar configuration constants
(define-constant default-bar-width u1920) ;; pixels
(define-constant min-readable-icon-width u16) ;; minimum pixels for readable icon
(define-constant optimal-icon-width u32) ;; optimal icon width
(define-constant crisis-threshold u12) ;; icon width at crisis level
(define-constant max-bookmarks-per-bar u200)

;; Data Variables
(define-data-var bookmark-bar-counter uint u0)
(define-data-var total-overflow-events uint u0)
(define-data-var total-crisis-alerts uint u0)

;; User bookmark bar configuration
(define-map user-bar-config
  { user: principal }
  {
    bar-width: uint,
    bookmark-count: uint,
    overflow-events: uint,
    crisis-level: uint,
    last-updated: uint,
    is-in-crisis: bool
  }
)

;; Individual bookmark entries in the bar
(define-map bar-bookmarks
  { user: principal, bookmark-index: uint }
  {
    title: (string-ascii 64),
    url: (string-ascii 256),
    icon-width: uint,
    added-at: uint,
    is-visible: bool
  }
)

;; Overflow analytics by crisis level
(define-map crisis-analytics
  { crisis-level: uint }
  {
    user-count: uint,
    average-bookmark-count: uint,
    total-overflow-events: uint
  }
)

;; User overflow history
(define-map overflow-history
  { user: principal, event-id: uint }
  {
    bookmark-count: uint,
    icon-width: uint,
    timestamp: uint,
    crisis-level: uint
  }
)

;; User overflow event counter
(define-map user-overflow-count
  { user: principal }
  { count: uint }
)

;; Private Functions

;; Calculate icon width based on bookmark count
(define-private (calculate-icon-width (bar-width uint) (bookmark-count uint))
  (if (is-eq bookmark-count u0)
    optimal-icon-width
    (/ bar-width bookmark-count)
  )
)

;; Calculate crisis level (0-5)
;; 0 = healthy, 1 = crowded, 2 = tight, 3 = critical, 4 = severe, 5 = catastrophic
(define-private (calculate-crisis-level (icon-width uint))
  (if (>= icon-width optimal-icon-width)
    u0
    (if (>= icon-width u24)
      u1
      (if (>= icon-width u20)
        u2
        (if (>= icon-width min-readable-icon-width)
          u3
          (if (>= icon-width crisis-threshold)
            u4
            u5
          )
        )
      )
    )
  )
)

;; Calculate readability score (0-100)
(define-private (calculate-readability-score (icon-width uint))
  (if (>= icon-width optimal-icon-width)
    u100
    (if (<= icon-width crisis-threshold)
      u0
      ;; Linear interpolation between crisis-threshold and optimal-icon-width
      (/ (* (- icon-width crisis-threshold) u100) (- optimal-icon-width crisis-threshold))
    )
  )
)

;; Check if overflow occurred
(define-private (is-overflow (icon-width uint))
  (< icon-width min-readable-icon-width)
)

;; Record overflow event
(define-private (record-overflow-event (user principal) (bookmark-count uint) (icon-width uint) (crisis-level uint))
  (let
    (
      (event-count (default-to { count: u0 } (map-get? user-overflow-count { user: user })))
      (event-id (get count event-count))
    )
    (map-set overflow-history
      { user: user, event-id: event-id }
      {
        bookmark-count: bookmark-count,
        icon-width: icon-width,
        timestamp: stacks-block-height,
        crisis-level: crisis-level
      }
    )
    (map-set user-overflow-count
      { user: user }
      { count: (+ event-id u1) }
    )
    (var-set total-overflow-events (+ (var-get total-overflow-events) u1))
  )
)

;; Update crisis analytics
(define-private (update-crisis-analytics (crisis-level uint) (bookmark-count uint))
  (let
    (
      (current-data (default-to
        { user-count: u0, average-bookmark-count: u0, total-overflow-events: u0 }
        (map-get? crisis-analytics { crisis-level: crisis-level })
      ))
      (new-user-count (+ (get user-count current-data) u1))
      (new-average (/ (+ (* (get average-bookmark-count current-data) (get user-count current-data)) bookmark-count) new-user-count))
    )
    (map-set crisis-analytics
      { crisis-level: crisis-level }
      {
        user-count: new-user-count,
        average-bookmark-count: new-average,
        total-overflow-events: (+ (get total-overflow-events current-data) u1)
      }
    )
  )
)

;; Public Functions

;; Initialize user bookmark bar
(define-public (initialize-bar (bar-width uint))
  (let
    (
      (sender tx-sender)
    )
    (asserts! (> bar-width u0) err-invalid-params)
    (asserts! (is-none (map-get? user-bar-config { user: sender })) err-already-exists)
    
    (map-set user-bar-config
      { user: sender }
      {
        bar-width: bar-width,
        bookmark-count: u0,
        overflow-events: u0,
        crisis-level: u0,
        last-updated: stacks-block-height,
        is-in-crisis: false
      }
    )
    
    (ok true)
  )
)

;; Add bookmark to bar
(define-public (add-bookmark (title (string-ascii 64)) (url (string-ascii 256)))
  (let
    (
      (sender tx-sender)
      (bar-config (unwrap! (map-get? user-bar-config { user: sender }) err-not-found))
      (current-count (get bookmark-count bar-config))
      (new-count (+ current-count u1))
    )
    (asserts! (< current-count max-bookmarks-per-bar) err-bar-full)
    
    ;; Calculate new icon width
    (let
      (
        (bar-width (get bar-width bar-config))
        (new-icon-width (calculate-icon-width bar-width new-count))
        (new-crisis-level (calculate-crisis-level new-icon-width))
        (overflow-detected (is-overflow new-icon-width))
      )
      
      ;; Add bookmark entry
      (map-set bar-bookmarks
        { user: sender, bookmark-index: current-count }
        {
          title: title,
          url: url,
          icon-width: new-icon-width,
          added-at: stacks-block-height,
          is-visible: (not overflow-detected)
        }
      )
      
      ;; Update bar configuration
      (map-set user-bar-config
        { user: sender }
        (merge bar-config {
          bookmark-count: new-count,
          crisis-level: new-crisis-level,
          last-updated: stacks-block-height,
          is-in-crisis: (>= new-crisis-level u3),
          overflow-events: (if overflow-detected
            (+ (get overflow-events bar-config) u1)
            (get overflow-events bar-config)
          )
        })
      )
      
      ;; Record overflow event if detected
      (if overflow-detected
        (begin
          (record-overflow-event sender new-count new-icon-width new-crisis-level)
          (update-crisis-analytics new-crisis-level new-count)
          (if (>= new-crisis-level u4)
            (var-set total-crisis-alerts (+ (var-get total-crisis-alerts) u1))
            true
          )
        )
        true
      )
      
      (ok {
        bookmark-index: current-count,
        icon-width: new-icon-width,
        crisis-level: new-crisis-level,
        is-overflow: overflow-detected
      })
    )
  )
)

;; Remove bookmark from bar
(define-public (remove-bookmark (bookmark-index uint))
  (let
    (
      (sender tx-sender)
      (bar-config (unwrap! (map-get? user-bar-config { user: sender }) err-not-found))
      (bookmark (unwrap! (map-get? bar-bookmarks { user: sender, bookmark-index: bookmark-index }) err-not-found))
    )
    (asserts! (> (get bookmark-count bar-config) u0) err-not-found)
    
    ;; Update bookmark to invisible
    (map-set bar-bookmarks
      { user: sender, bookmark-index: bookmark-index }
      (merge bookmark { is-visible: false })
    )
    
    ;; Recalculate bar metrics
    (let
      (
        (new-count (- (get bookmark-count bar-config) u1))
        (new-icon-width (calculate-icon-width (get bar-width bar-config) new-count))
        (new-crisis-level (calculate-crisis-level new-icon-width))
      )
      (map-set user-bar-config
        { user: sender }
        (merge bar-config {
          bookmark-count: new-count,
          crisis-level: new-crisis-level,
          last-updated: stacks-block-height,
          is-in-crisis: (>= new-crisis-level u3)
        })
      )
      
      (ok true)
    )
  )
)

;; Update bar width
(define-public (update-bar-width (new-width uint))
  (let
    (
      (sender tx-sender)
      (bar-config (unwrap! (map-get? user-bar-config { user: sender }) err-not-found))
    )
    (asserts! (> new-width u0) err-invalid-params)
    
    (let
      (
        (new-icon-width (calculate-icon-width new-width (get bookmark-count bar-config)))
        (new-crisis-level (calculate-crisis-level new-icon-width))
      )
      (map-set user-bar-config
        { user: sender }
        (merge bar-config {
          bar-width: new-width,
          crisis-level: new-crisis-level,
          last-updated: stacks-block-height,
          is-in-crisis: (>= new-crisis-level u3)
        })
      )
      
      (ok new-icon-width)
    )
  )
)

;; Read-only Functions

;; Get user bar configuration
(define-read-only (get-bar-config (user principal))
  (ok (map-get? user-bar-config { user: user }))
)

;; Get bookmark details
(define-read-only (get-bookmark (user principal) (bookmark-index uint))
  (ok (map-get? bar-bookmarks { user: user, bookmark-index: bookmark-index }))
)

;; Check overflow status
(define-read-only (check-overflow-status (user principal))
  (match (map-get? user-bar-config { user: user })
    config
      (let
        (
          (icon-width (calculate-icon-width (get bar-width config) (get bookmark-count config)))
        )
        (ok {
          is-overflow: (is-overflow icon-width),
          crisis-level: (get crisis-level config),
          icon-width: icon-width,
          bookmark-count: (get bookmark-count config),
          is-in-crisis: (get is-in-crisis config)
        })
      )
    err-not-found
  )
)

;; Get readability score
(define-read-only (get-readability-score (user principal))
  (match (map-get? user-bar-config { user: user })
    config
      (let
        (
          (icon-width (calculate-icon-width (get bar-width config) (get bookmark-count config)))
        )
        (ok {
          readability-score: (calculate-readability-score icon-width),
          icon-width: icon-width,
          crisis-level: (calculate-crisis-level icon-width)
        })
      )
    err-not-found
  )
)

;; Get crisis analytics
(define-read-only (get-crisis-analytics (crisis-level uint))
  (ok (map-get? crisis-analytics { crisis-level: crisis-level }))
)

;; Get overflow event
(define-read-only (get-overflow-event (user principal) (event-id uint))
  (ok (map-get? overflow-history { user: user, event-id: event-id }))
)

;; Get user overflow event count
(define-read-only (get-user-overflow-count (user principal))
  (ok (map-get? user-overflow-count { user: user }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-overflow-events: (var-get total-overflow-events),
    total-crisis-alerts: (var-get total-crisis-alerts)
  })
)

;; Calculate current icon width for user
(define-read-only (calculate-current-icon-width (user principal))
  (match (map-get? user-bar-config { user: user })
    config
      (ok (calculate-icon-width (get bar-width config) (get bookmark-count config)))
    err-not-found
  )
)

;; title: bookmark-bar-overflow-crisis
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

