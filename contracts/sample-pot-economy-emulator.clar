;; Sample Pot Economy Emulator
;; Models the macroeconomics of buying 11 tiny cans to avoid buying 1 big can
;; This contract analyzes paint sample purchasing behavior and economic efficiency

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-price (err u201))
(define-constant err-invalid-volume (err u202))
(define-constant err-purchase-not-found (err u203))
(define-constant err-invalid-quantity (err u204))

;; Economic constants (prices in cents, volumes in ml)
(define-constant sample-pot-volume u100)
(define-constant full-size-volume u1000)
(define-constant typical-sample-price u500)
(define-constant typical-full-price u2000)

;; Decision paralysis thresholds
(define-constant low-paralysis-threshold u3)
(define-constant medium-paralysis-threshold u7)
(define-constant high-paralysis-threshold u11)

;; Waste factors (percentage scaled by 100)
(define-constant low-waste-factor u10)
(define-constant medium-waste-factor u30)
(define-constant high-waste-factor u60)

;; Data Variables
(define-data-var total-purchases uint u0)
(define-data-var total-sample-pots-sold uint u0)
(define-data-var total-full-cans-sold uint u0)
(define-data-var total-revenue uint u0)

;; Data Maps
(define-map purchase-records
  { purchase-id: uint }
  {
    buyer: principal,
    sample-quantity: uint,
    full-quantity: uint,
    sample-price: uint,
    full-price: uint,
    total-cost: uint,
    efficiency-ratio: uint,
    paralysis-score: uint,
    waste-factor: uint,
    timestamp: uint
  }
)

(define-map user-purchase-history
  { user: principal }
  {
    total-purchases: uint,
    total-samples-bought: uint,
    total-full-cans-bought: uint,
    total-spent: uint,
    average-paralysis-score: uint
  }
)

(define-map economic-analysis
  { analysis-id: uint }
  {
    sample-count: uint,
    cost-per-ml-sample: uint,
    cost-per-ml-full: uint,
    savings-potential: uint,
    optimal-strategy: (string-ascii 30),
    created-by: principal
  }
)

(define-map product-pricing
  { product-type: (string-ascii 20) }
  {
    base-price: uint,
    volume: uint,
    price-per-ml: uint
  }
)

;; Private Functions

;; Validate price (must be positive)
(define-private (is-valid-price (price uint))
  (> price u0)
)

;; Validate volume (must be positive)
(define-private (is-valid-volume (volume uint))
  (> volume u0)
)

;; Validate quantity (must be positive and reasonable)
(define-private (is-valid-quantity (quantity uint))
  (and (> quantity u0) (<= quantity u100))
)

;; Calculate cost efficiency ratio (scaled by 100)
(define-private (calculate-efficiency-ratio (sample-qty uint) (sample-price uint) (full-qty uint) (full-price uint))
  (let
    (
      (sample-total-ml (* sample-qty sample-pot-volume))
      (full-total-ml (* full-qty full-size-volume))
      (sample-total-cost (* sample-qty sample-price))
      (full-total-cost (* full-qty full-price))
      (sample-cost-per-ml (if (> sample-total-ml u0) (/ (* sample-total-cost u100) sample-total-ml) u0))
      (full-cost-per-ml (if (> full-total-ml u0) (/ (* full-total-cost u100) full-total-ml) u0))
    )
    (if (> full-cost-per-ml u0)
      (/ (* sample-cost-per-ml u100) full-cost-per-ml)
      u100
    )
  )
)

;; Calculate decision paralysis score based on sample quantity
(define-private (calculate-paralysis-score (sample-qty uint))
  (if (<= sample-qty low-paralysis-threshold)
    u20
    (if (<= sample-qty medium-paralysis-threshold)
      u50
      (if (<= sample-qty high-paralysis-threshold)
        u80
        u100
      )
    )
  )
)

;; Calculate waste factor based on purchase patterns
(define-private (calculate-waste-factor (sample-qty uint) (full-qty uint))
  (let
    (
      (ratio (if (> full-qty u0) (/ sample-qty full-qty) sample-qty))
    )
    (if (>= ratio u10)
      high-waste-factor
      (if (>= ratio u5)
        medium-waste-factor
        low-waste-factor
      )
    )
  )
)

;; Determine optimal purchase strategy
(define-private (determine-optimal-strategy (sample-qty uint) (efficiency-ratio uint) (waste-factor uint))
  (if (and (> efficiency-ratio u150) (> waste-factor u40))
    "buy-full-can-immediately"
    (if (and (<= sample-qty u3) (< efficiency-ratio u180))
      "limited-samples-then-decide"
      (if (> sample-qty u8)
        "excessive-sampling-crisis"
        "moderate-sampling-acceptable"
      )
    )
  )
)

;; Calculate total cost
(define-private (calculate-total-cost (sample-qty uint) (sample-price uint) (full-qty uint) (full-price uint))
  (+ (* sample-qty sample-price) (* full-qty full-price))
)

;; Calculate cost per ml
(define-private (calculate-cost-per-ml (total-cost uint) (total-volume uint))
  (if (> total-volume u0)
    (/ (* total-cost u100) total-volume)
    u0
  )
)

;; Public Functions

;; Record a purchase and analyze economics
(define-public (record-purchase (sample-qty uint) (full-qty uint) (sample-price uint) (full-price uint))
  (let
    (
      (purchase-id (+ (var-get total-purchases) u1))
      (total-cost (calculate-total-cost sample-qty sample-price full-qty full-price))
      (efficiency (calculate-efficiency-ratio sample-qty sample-price full-qty full-price))
      (paralysis (calculate-paralysis-score sample-qty))
      (waste (calculate-waste-factor sample-qty full-qty))
      (current-history (default-to 
        { total-purchases: u0, total-samples-bought: u0, total-full-cans-bought: u0, total-spent: u0, average-paralysis-score: u0 }
        (map-get? user-purchase-history { user: tx-sender })
      ))
    )
    (asserts! (is-valid-quantity sample-qty) err-invalid-quantity)
    (asserts! (is-valid-price sample-price) err-invalid-price)
    (asserts! (is-valid-price full-price) err-invalid-price)
    
    (map-set purchase-records
      { purchase-id: purchase-id }
      {
        buyer: tx-sender,
        sample-quantity: sample-qty,
        full-quantity: full-qty,
        sample-price: sample-price,
        full-price: full-price,
        total-cost: total-cost,
        efficiency-ratio: efficiency,
        paralysis-score: paralysis,
        waste-factor: waste,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update user history
    (map-set user-purchase-history
      { user: tx-sender }
      {
        total-purchases: (+ (get total-purchases current-history) u1),
        total-samples-bought: (+ (get total-samples-bought current-history) sample-qty),
        total-full-cans-bought: (+ (get total-full-cans-bought current-history) full-qty),
        total-spent: (+ (get total-spent current-history) total-cost),
        average-paralysis-score: (/ (+ (get average-paralysis-score current-history) paralysis) u2)
      }
    )
    
    ;; Update global statistics
    (var-set total-purchases purchase-id)
    (var-set total-sample-pots-sold (+ (var-get total-sample-pots-sold) sample-qty))
    (var-set total-full-cans-sold (+ (var-get total-full-cans-sold) full-qty))
    (var-set total-revenue (+ (var-get total-revenue) total-cost))
    
    (ok {
      purchase-id: purchase-id,
      total-cost: total-cost,
      efficiency-ratio: efficiency,
      paralysis-score: paralysis,
      waste-factor: waste
    })
  )
)

;; Analyze economic efficiency of sample purchasing
(define-public (analyze-sample-economics (sample-count uint) (sample-price uint) (full-price uint))
  (let
    (
      (analysis-id (+ (var-get total-purchases) u1))
      (total-sample-volume (* sample-count sample-pot-volume))
      (sample-total-cost (* sample-count sample-price))
      (cost-per-ml-sample (calculate-cost-per-ml sample-total-cost total-sample-volume))
      (cost-per-ml-full (calculate-cost-per-ml full-price full-size-volume))
      (efficiency (calculate-efficiency-ratio sample-count sample-price u1 full-price))
      (waste (calculate-waste-factor sample-count u1))
      (strategy (determine-optimal-strategy sample-count efficiency waste))
      (savings (if (> sample-total-cost full-price) (- sample-total-cost full-price) u0))
    )
    (asserts! (is-valid-quantity sample-count) err-invalid-quantity)
    (asserts! (is-valid-price sample-price) err-invalid-price)
    (asserts! (is-valid-price full-price) err-invalid-price)
    
    (map-set economic-analysis
      { analysis-id: analysis-id }
      {
        sample-count: sample-count,
        cost-per-ml-sample: cost-per-ml-sample,
        cost-per-ml-full: cost-per-ml-full,
        savings-potential: savings,
        optimal-strategy: strategy,
        created-by: tx-sender
      }
    )
    
    (ok {
      analysis-id: analysis-id,
      cost-per-ml-sample: cost-per-ml-sample,
      cost-per-ml-full: cost-per-ml-full,
      efficiency-ratio: efficiency,
      optimal-strategy: strategy,
      potential-savings: savings
    })
  )
)

;; Set product pricing
(define-public (set-product-price (product-type (string-ascii 20)) (price uint) (volume uint))
  (let
    (
      (price-per-ml (calculate-cost-per-ml price volume))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-price price) err-invalid-price)
    (asserts! (is-valid-volume volume) err-invalid-volume)
    
    (map-set product-pricing
      { product-type: product-type }
      {
        base-price: price,
        volume: volume,
        price-per-ml: price-per-ml
      }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get purchase record
(define-read-only (get-purchase (purchase-id uint))
  (ok (map-get? purchase-records { purchase-id: purchase-id }))
)

;; Get user purchase history
(define-read-only (get-user-history (user principal))
  (ok (map-get? user-purchase-history { user: user }))
)

;; Get economic analysis
(define-read-only (get-analysis (analysis-id uint))
  (ok (map-get? economic-analysis { analysis-id: analysis-id }))
)

;; Get product pricing
(define-read-only (get-product-price (product-type (string-ascii 20)))
  (ok (map-get? product-pricing { product-type: product-type }))
)

;; Get total purchases
(define-read-only (get-total-purchases)
  (ok (var-get total-purchases))
)

;; Get total sample pots sold
(define-read-only (get-total-sample-pots)
  (ok (var-get total-sample-pots-sold))
)

;; Get total full cans sold
(define-read-only (get-total-full-cans)
  (ok (var-get total-full-cans-sold))
)

;; Get total revenue
(define-read-only (get-total-revenue)
  (ok (var-get total-revenue))
)

;; Calculate break-even point
(define-read-only (calculate-breakeven (sample-price uint) (full-price uint))
  (let
    (
      (sample-cost-per-ml (calculate-cost-per-ml sample-price sample-pot-volume))
      (full-cost-per-ml (calculate-cost-per-ml full-price full-size-volume))
      (breakeven-samples (if (> sample-cost-per-ml u0) (/ full-price sample-price) u0))
    )
    (ok {
      breakeven-point: breakeven-samples,
      sample-cost-per-ml: sample-cost-per-ml,
      full-cost-per-ml: full-cost-per-ml
    })
  )
)

;; Predict decision paralysis for sample count
(define-read-only (predict-paralysis (sample-count uint))
  (ok (calculate-paralysis-score sample-count))
)

;; Calculate optimal purchase recommendation
(define-read-only (get-recommendation (sample-count uint) (sample-price uint) (full-price uint))
  (let
    (
      (efficiency (calculate-efficiency-ratio sample-count sample-price u1 full-price))
      (waste (calculate-waste-factor sample-count u1))
      (strategy (determine-optimal-strategy sample-count efficiency waste))
    )
    (ok {
      efficiency-ratio: efficiency,
      waste-factor: waste,
      recommended-strategy: strategy
    })
  )
)

;; title: sample-pot-economy-emulator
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

