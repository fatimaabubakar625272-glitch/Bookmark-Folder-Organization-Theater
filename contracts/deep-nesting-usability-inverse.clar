;; deep-nesting-usability-inverse.clar
;; Correlates folder depth with retrieval impossibility
;; This contract tracks bookmark folder structures and measures the inverse relationship
;; between organizational complexity (folder depth) and actual usability (retrieval success)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-depth (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-id (err u104))
(define-constant err-unauthorized (err u105))

;; Maximum folder depth allowed
(define-constant max-folder-depth u50)

;; Minimum retrieval attempts for statistical significance
(define-constant min-attempts-threshold u5)

;; Data Variables
(define-data-var bookmark-counter uint u0)
(define-data-var total-bookmarks uint u0)
(define-data-var total-retrieval-attempts uint u0)
(define-data-var total-successful-retrievals uint u0)

;; Bookmark structure with folder depth tracking
(define-map bookmarks
  { bookmark-id: uint }
  {
    owner: principal,
    url: (string-ascii 256),
    folder-depth: uint,
    created-at: uint,
    retrieval-attempts: uint,
    successful-retrievals: uint,
    last-accessed: uint,
    is-active: bool
  }
)

;; User statistics tracking
(define-map user-stats
  { user: principal }
  {
    total-bookmarks: uint,
    average-depth: uint,
    total-attempts: uint,
    successful-attempts: uint,
    deepest-folder: uint
  }
)

;; Folder depth analytics
(define-map depth-analytics
  { depth-level: uint }
  {
    bookmark-count: uint,
    total-attempts: uint,
    successful-attempts: uint,
    impossibility-score: uint
  }
)

;; User bookmark index
(define-map user-bookmark-index
  { user: principal, index: uint }
  { bookmark-id: uint }
)

;; User bookmark count
(define-map user-bookmark-count
  { user: principal }
  { count: uint }
)

;; Private Functions

;; Calculate impossibility score (0-100) based on depth
;; Higher depth = higher impossibility
(define-private (calculate-impossibility-score (depth uint))
  (if (<= depth u1)
    u0
    (if (<= depth u3)
      u20
      (if (<= depth u5)
        u40
        (if (<= depth u8)
          u60
          (if (<= depth u12)
            u80
            u95
          )
        )
      )
    )
  )
)

;; Calculate success rate (0-100)
(define-private (calculate-success-rate (attempts uint) (successes uint))
  (if (is-eq attempts u0)
    u0
    (/ (* successes u100) attempts)
  )
)

;; Update depth analytics
(define-private (update-depth-analytics (depth uint) (attempt-success bool))
  (let
    (
      (current-data (default-to
        { bookmark-count: u0, total-attempts: u0, successful-attempts: u0, impossibility-score: u0 }
        (map-get? depth-analytics { depth-level: depth })
      ))
    )
    (map-set depth-analytics
      { depth-level: depth }
      {
        bookmark-count: (get bookmark-count current-data),
        total-attempts: (+ (get total-attempts current-data) u1),
        successful-attempts: (if attempt-success
          (+ (get successful-attempts current-data) u1)
          (get successful-attempts current-data)
        ),
        impossibility-score: (calculate-impossibility-score depth)
      }
    )
  )
)

;; Public Functions

;; Register a new bookmark with folder depth
(define-public (register-bookmark (url (string-ascii 256)) (folder-depth uint))
  (let
    (
      (bookmark-id (+ (var-get bookmark-counter) u1))
      (sender tx-sender)
      (current-user-count (default-to { count: u0 } (map-get? user-bookmark-count { user: sender })))
      (user-index (get count current-user-count))
    )
    (asserts! (<= folder-depth max-folder-depth) err-invalid-depth)
    
    ;; Create bookmark entry
    (map-set bookmarks
      { bookmark-id: bookmark-id }
      {
        owner: sender,
        url: url,
        folder-depth: folder-depth,
        created-at: stacks-block-height,
        retrieval-attempts: u0,
        successful-retrievals: u0,
        last-accessed: u0,
        is-active: true
      }
    )
    
    ;; Update user bookmark index
    (map-set user-bookmark-index
      { user: sender, index: user-index }
      { bookmark-id: bookmark-id }
    )
    
    ;; Update user bookmark count
    (map-set user-bookmark-count
      { user: sender }
      { count: (+ user-index u1) }
    )
    
    ;; Update user stats
    (let
      (
        (current-stats (default-to
          { total-bookmarks: u0, average-depth: u0, total-attempts: u0, successful-attempts: u0, deepest-folder: u0 }
          (map-get? user-stats { user: sender })
        ))
        (new-total (+ (get total-bookmarks current-stats) u1))
        (new-average (/ (+ (* (get average-depth current-stats) (get total-bookmarks current-stats)) folder-depth) new-total))
      )
      (map-set user-stats
        { user: sender }
        {
          total-bookmarks: new-total,
          average-depth: new-average,
          total-attempts: (get total-attempts current-stats),
          successful-attempts: (get successful-attempts current-stats),
          deepest-folder: (if (> folder-depth (get deepest-folder current-stats))
            folder-depth
            (get deepest-folder current-stats)
          )
        }
      )
    )
    
    ;; Update depth analytics
    (let
      (
        (depth-data (default-to
          { bookmark-count: u0, total-attempts: u0, successful-attempts: u0, impossibility-score: u0 }
          (map-get? depth-analytics { depth-level: folder-depth })
        ))
      )
      (map-set depth-analytics
        { depth-level: folder-depth }
        {
          bookmark-count: (+ (get bookmark-count depth-data) u1),
          total-attempts: (get total-attempts depth-data),
          successful-attempts: (get successful-attempts depth-data),
          impossibility-score: (calculate-impossibility-score folder-depth)
        }
      )
    )
    
    ;; Update counters
    (var-set bookmark-counter bookmark-id)
    (var-set total-bookmarks (+ (var-get total-bookmarks) u1))
    
    (ok bookmark-id)
  )
)

;; Record a retrieval attempt
(define-public (record-retrieval-attempt (bookmark-id uint) (was-successful bool))
  (let
    (
      (bookmark (unwrap! (map-get? bookmarks { bookmark-id: bookmark-id }) err-not-found))
      (sender tx-sender)
    )
    (asserts! (is-eq (get owner bookmark) sender) err-unauthorized)
    (asserts! (get is-active bookmark) err-not-found)
    
    ;; Update bookmark retrieval stats
    (map-set bookmarks
      { bookmark-id: bookmark-id }
      (merge bookmark {
        retrieval-attempts: (+ (get retrieval-attempts bookmark) u1),
        successful-retrievals: (if was-successful
          (+ (get successful-retrievals bookmark) u1)
          (get successful-retrievals bookmark)
        ),
        last-accessed: stacks-block-height
      })
    )
    
    ;; Update user stats
    (let
      (
        (user-data (unwrap! (map-get? user-stats { user: sender }) err-not-found))
      )
      (map-set user-stats
        { user: sender }
        (merge user-data {
          total-attempts: (+ (get total-attempts user-data) u1),
          successful-attempts: (if was-successful
            (+ (get successful-attempts user-data) u1)
            (get successful-attempts user-data)
          )
        })
      )
    )
    
    ;; Update depth analytics
    (update-depth-analytics (get folder-depth bookmark) was-successful)
    
    ;; Update global stats
    (var-set total-retrieval-attempts (+ (var-get total-retrieval-attempts) u1))
    (if was-successful
      (var-set total-successful-retrievals (+ (var-get total-successful-retrievals) u1))
      true
    )
    
    (ok true)
  )
)

;; Deactivate a bookmark
(define-public (deactivate-bookmark (bookmark-id uint))
  (let
    (
      (bookmark (unwrap! (map-get? bookmarks { bookmark-id: bookmark-id }) err-not-found))
    )
    (asserts! (is-eq (get owner bookmark) tx-sender) err-unauthorized)
    
    (map-set bookmarks
      { bookmark-id: bookmark-id }
      (merge bookmark { is-active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get bookmark details
(define-read-only (get-bookmark (bookmark-id uint))
  (ok (map-get? bookmarks { bookmark-id: bookmark-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Get depth analytics for a specific depth level
(define-read-only (get-depth-analytics (depth uint))
  (ok (map-get? depth-analytics { depth-level: depth }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-bookmarks: (var-get total-bookmarks),
    total-attempts: (var-get total-retrieval-attempts),
    successful-retrievals: (var-get total-successful-retrievals),
    global-success-rate: (calculate-success-rate
      (var-get total-retrieval-attempts)
      (var-get total-successful-retrievals)
    )
  })
)

;; Calculate usability score for a bookmark (inverse of impossibility)
(define-read-only (get-usability-score (bookmark-id uint))
  (match (map-get? bookmarks { bookmark-id: bookmark-id })
    bookmark
      (let
        (
          (impossibility (calculate-impossibility-score (get folder-depth bookmark)))
          (success-rate (calculate-success-rate
            (get retrieval-attempts bookmark)
            (get successful-retrievals bookmark)
          ))
        )
        (ok {
          impossibility-score: impossibility,
          usability-score: (- u100 impossibility),
          actual-success-rate: success-rate,
          attempts: (get retrieval-attempts bookmark)
        })
      )
    err-not-found
  )
)

;; Get user bookmark by index
(define-read-only (get-user-bookmark-by-index (user principal) (index uint))
  (ok (map-get? user-bookmark-index { user: user, index: index }))
)

;; Get user bookmark count
(define-read-only (get-user-bookmark-count (user principal))
  (ok (map-get? user-bookmark-count { user: user }))
)

;; title: deep-nesting-usability-inverse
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

