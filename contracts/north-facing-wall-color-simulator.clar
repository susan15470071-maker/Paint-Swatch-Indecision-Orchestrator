;; North Facing Wall Color Simulator
;; Predicts how your beige becomes sorrow at 3pm
;; This contract simulates lighting conditions and color transformations for north-facing walls

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-color (err u101))
(define-constant err-invalid-time (err u102))
(define-constant err-color-not-found (err u103))
(define-constant err-invalid-season (err u104))

;; Maximum RGB value
(define-constant max-color-value u255)

;; Time constants (hours in 24h format)
(define-constant morning-start u6)
(define-constant afternoon-peak u15)
(define-constant evening-end u20)

;; Light intensity modifiers (scaled by 100 for precision)
(define-constant morning-light u70)
(define-constant afternoon-light u45)
(define-constant evening-light u60)

;; Season modifiers (scaled by 100)
(define-constant winter-modifier u80)
(define-constant spring-modifier u95)
(define-constant summer-modifier u110)
(define-constant fall-modifier u90)

;; Data Variables
(define-data-var simulation-count uint u0)
(define-data-var total-assessments uint u0)

;; Data Maps
(define-map color-simulations
  { simulation-id: uint }
  {
    owner: principal,
    base-red: uint,
    base-green: uint,
    base-blue: uint,
    time-hour: uint,
    season: (string-ascii 10),
    result-red: uint,
    result-green: uint,
    result-blue: uint,
    emotional-impact: (string-ascii 20),
    timestamp: uint
  }
)

(define-map user-color-history
  { user: principal, color-id: uint }
  {
    simulation-id: uint,
    assessment-count: uint
  }
)

(define-map gradient-palette
  { palette-id: uint, shade-index: uint }
  {
    red: uint,
    green: uint,
    blue: uint,
    created-by: principal
  }
)

;; Private Functions

;; Validate RGB color values
(define-private (is-valid-rgb (r uint) (g uint) (b uint))
  (and 
    (<= r max-color-value)
    (<= g max-color-value)
    (<= b max-color-value)
  )
)

;; Validate time hour (0-23)
(define-private (is-valid-time (hour uint))
  (< hour u24)
)

;; Calculate light intensity modifier based on time
(define-private (get-time-modifier (hour uint))
  (if (and (>= hour morning-start) (< hour u12))
    morning-light
    (if (and (>= hour u12) (< hour afternoon-peak))
      afternoon-light
      (if (and (>= hour afternoon-peak) (<= hour evening-end))
        evening-light
        u50
      )
    )
  )
)

;; Get season modifier
(define-private (get-season-modifier (season (string-ascii 10)))
  (if (is-eq season "winter")
    winter-modifier
    (if (is-eq season "spring")
      spring-modifier
      (if (is-eq season "summer")
        summer-modifier
        (if (is-eq season "fall")
          fall-modifier
          u100
        )
      )
    )
  )
)

;; Apply lighting transformation to color component
(define-private (apply-light-transform (color-value uint) (time-mod uint) (season-mod uint))
  (let
    (
      (combined-mod (/ (* time-mod season-mod) u100))
      (transformed (/ (* color-value combined-mod) u100))
    )
    (if (> transformed max-color-value)
      max-color-value
      transformed
    )
  )
)

;; Determine emotional impact based on color shift
(define-private (calculate-emotional-impact (original-r uint) (result-r uint) (original-g uint) (result-g uint))
  (let
    (
      (red-shift (if (> result-r original-r) (- result-r original-r) (- original-r result-r)))
      (green-shift (if (> result-g original-g) (- result-g original-g) (- original-g result-g)))
      (total-shift (+ red-shift green-shift))
    )
    (if (> total-shift u100)
      "severe-sorrow"
      (if (> total-shift u50)
        "moderate-regret"
        (if (> total-shift u20)
          "mild-concern"
          "acceptable"
        )
      )
    )
  )
)

;; Generate gradient shade between two colors
(define-private (interpolate-color (c1 uint) (c2 uint) (step uint) (total-steps uint))
  (let
    (
      (range (if (> c2 c1) (- c2 c1) (- c1 c2)))
      (increment (/ (* range step) total-steps))
    )
    (if (> c2 c1)
      (+ c1 increment)
      (if (> increment c1)
        u0
        (- c1 increment)
      )
    )
  )
)

;; Public Functions

;; Simulate color transformation based on time and season
(define-public (simulate-wall-color (red uint) (green uint) (blue uint) (hour uint) (season (string-ascii 10)))
  (let
    (
      (simulation-id (+ (var-get simulation-count) u1))
      (time-mod (get-time-modifier hour))
      (season-mod (get-season-modifier season))
      (result-r (apply-light-transform red time-mod season-mod))
      (result-g (apply-light-transform green time-mod season-mod))
      (result-b (apply-light-transform blue time-mod season-mod))
      (impact (calculate-emotional-impact red result-r green result-g))
    )
    (asserts! (is-valid-rgb red green blue) err-invalid-color)
    (asserts! (is-valid-time hour) err-invalid-time)
    
    (map-set color-simulations
      { simulation-id: simulation-id }
      {
        owner: tx-sender,
        base-red: red,
        base-green: green,
        base-blue: blue,
        time-hour: hour,
        season: season,
        result-red: result-r,
        result-green: result-g,
        result-blue: result-b,
        emotional-impact: impact,
        timestamp: stacks-block-height
      }
    )
    
    (var-set simulation-count simulation-id)
    (var-set total-assessments (+ (var-get total-assessments) u1))
    
    (ok {
      simulation-id: simulation-id,
      result-red: result-r,
      result-green: result-g,
      result-blue: result-b,
      emotional-impact: impact
    })
  )
)

;; Generate 64-shade gradient from three base colors
(define-public (generate-gradient-palette (r1 uint) (g1 uint) (b1 uint) (r2 uint) (g2 uint) (b2 uint) (r3 uint) (g3 uint) (b3 uint))
  (let
    (
      (palette-id (+ (var-get simulation-count) u1))
    )
    (asserts! (is-valid-rgb r1 g1 b1) err-invalid-color)
    (asserts! (is-valid-rgb r2 g2 b2) err-invalid-color)
    (asserts! (is-valid-rgb r3 g3 b3) err-invalid-color)
    
    ;; Generate first 21 shades between color 1 and 2
    (map-set gradient-palette { palette-id: palette-id, shade-index: u0 } { red: r1, green: g1, blue: b1, created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u5 } 
      { red: (interpolate-color r1 r2 u5 u21), green: (interpolate-color g1 g2 u5 u21), blue: (interpolate-color b1 b2 u5 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u10 } 
      { red: (interpolate-color r1 r2 u10 u21), green: (interpolate-color g1 g2 u10 u21), blue: (interpolate-color b1 b2 u10 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u15 } 
      { red: (interpolate-color r1 r2 u15 u21), green: (interpolate-color g1 g2 u15 u21), blue: (interpolate-color b1 b2 u15 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u20 } 
      { red: (interpolate-color r1 r2 u20 u21), green: (interpolate-color g1 g2 u20 u21), blue: (interpolate-color b1 b2 u20 u21), created-by: tx-sender })
    
    ;; Middle color
    (map-set gradient-palette { palette-id: palette-id, shade-index: u21 } { red: r2, green: g2, blue: b2, created-by: tx-sender })
    
    ;; Generate next 21 shades between color 2 and 3
    (map-set gradient-palette { palette-id: palette-id, shade-index: u26 } 
      { red: (interpolate-color r2 r3 u5 u21), green: (interpolate-color g2 g3 u5 u21), blue: (interpolate-color b2 b3 u5 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u31 } 
      { red: (interpolate-color r2 r3 u10 u21), green: (interpolate-color g2 g3 u10 u21), blue: (interpolate-color b2 b3 u10 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u36 } 
      { red: (interpolate-color r2 r3 u15 u21), green: (interpolate-color g2 g3 u15 u21), blue: (interpolate-color b2 b3 u15 u21), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u41 } 
      { red: (interpolate-color r2 r3 u20 u21), green: (interpolate-color g2 g3 u20 u21), blue: (interpolate-color b2 b3 u20 u21), created-by: tx-sender })
    
    ;; Final color and additional shades
    (map-set gradient-palette { palette-id: palette-id, shade-index: u42 } { red: r3, green: g3, blue: b3, created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u50 } 
      { red: (/ (+ r1 r3) u2), green: (/ (+ g1 g3) u2), blue: (/ (+ b1 b3) u2), created-by: tx-sender })
    (map-set gradient-palette { palette-id: palette-id, shade-index: u63 } 
      { red: (/ (+ (+ r1 r2) r3) u3), green: (/ (+ (+ g1 g2) g3) u3), blue: (/ (+ (+ b1 b2) b3) u3), created-by: tx-sender })
    
    (var-set simulation-count palette-id)
    (ok palette-id)
  )
)

;; Read-only Functions

;; Get simulation details
(define-read-only (get-simulation (simulation-id uint))
  (ok (map-get? color-simulations { simulation-id: simulation-id }))
)

;; Get gradient shade
(define-read-only (get-gradient-shade (palette-id uint) (shade-index uint))
  (ok (map-get? gradient-palette { palette-id: palette-id, shade-index: shade-index }))
)

;; Get total simulations
(define-read-only (get-simulation-count)
  (ok (var-get simulation-count))
)

;; Get total assessments
(define-read-only (get-total-assessments)
  (ok (var-get total-assessments))
)

;; Calculate color brightness
(define-read-only (calculate-brightness (red uint) (green uint) (blue uint))
  (ok (/ (+ (+ red green) blue) u3))
)

;; Predict emotional state for specific time
(define-read-only (predict-emotion-at-time (red uint) (green uint) (blue uint) (hour uint))
  (let
    (
      (time-mod (get-time-modifier hour))
      (result-r (apply-light-transform red time-mod u100))
      (result-g (apply-light-transform green time-mod u100))
      (impact (calculate-emotional-impact red result-r green result-g))
    )
    (ok impact)
  )
)

;; title: north-facing-wall-color-simulator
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

