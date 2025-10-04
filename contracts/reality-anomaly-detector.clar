;; title: reality-anomaly-detector
;; version: 1.0.0
;; summary: Detect anomalies indicating dimensional shifts or timeline alterations
;; description: Advanced smart contract system for monitoring and detecting reality anomalies,
;;              dimensional shifts, and timeline alterations with comprehensive validation and logging

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_ANOMALY_ID (err u101))
(define-constant ERR_ANOMALY_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_SEVERITY (err u103))
(define-constant ERR_INVALID_COORDINATES (err u104))
(define-constant ERR_INSUFFICIENT_VALIDATORS (err u105))
(define-constant ERR_VALIDATION_FAILED (err u106))
(define-constant ERR_ANOMALY_NOT_FOUND (err u107))
(define-constant ERR_ALREADY_VALIDATED (err u108))
(define-constant ERR_TIMELINE_LOCKED (err u109))

(define-constant SEVERITY_LOW u1)
(define-constant SEVERITY_MEDIUM u2)
(define-constant SEVERITY_HIGH u3)
(define-constant SEVERITY_CRITICAL u4)
(define-constant SEVERITY_CATASTROPHIC u5)

(define-constant MIN_VALIDATORS u3)
(define-constant VALIDATION_THRESHOLD u2)

;; data vars
(define-data-var anomaly-counter uint u0)
(define-data-var total-anomalies uint u0)
(define-data-var active-validators uint u0)
(define-data-var dimensional-stability-index uint u100)
(define-data-var system-status (string-ascii 20) "operational")
(define-data-var timeline-lock-status bool false)
(define-data-var last-anomaly-timestamp uint u0)

;; data maps
(define-map anomaly-records
  uint
  {
    reporter: principal,
    timestamp: uint,
    severity: uint,
    temporal-coordinates: { x: uint, y: uint, z: uint, t: uint },
    signature: (buff 64),
    description: (string-ascii 256),
    validation-count: uint,
    consensus-score: uint,
    status: (string-ascii 20),
    reality-index: uint,
    affected-timeline: uint
  }
)

(define-map validator-registry
  principal
  {
    reputation-score: uint,
    total-validations: uint,
    correct-validations: uint,
    registration-block: uint,
    status: (string-ascii 20),
    specialization: (string-ascii 50)
  }
)

(define-map anomaly-validations
  { anomaly-id: uint, validator: principal }
  {
    validation-timestamp: uint,
    confidence-level: uint,
    validation-signature: (buff 64),
    additional-data: (string-ascii 128)
  }
)

(define-map dimensional-patterns
  uint
  {
    pattern-type: (string-ascii 30),
    occurrence-frequency: uint,
    associated-anomalies: (list 10 uint),
    stability-impact: uint,
    discovery-timestamp: uint
  }
)

(define-map timeline-snapshots
  uint
  {
    snapshot-timestamp: uint,
    reality-constants: (list 20 uint),
    dimensional-coordinates: { x: uint, y: uint, z: uint, t: uint },
    stability-metrics: uint,
    previous-snapshot: (optional uint)
  }
)

;; public functions

;; Register a new validator with specialized credentials
(define-public (register-validator (specialization (string-ascii 50)))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-none (map-get? validator-registry caller)) ERR_NOT_AUTHORIZED)
    (map-set validator-registry
      caller
      {
        reputation-score: u50,
        total-validations: u0,
        correct-validations: u0,
        registration-block: current-block,
        status: "active",
        specialization: specialization
      }
    )
    (var-set active-validators (+ (var-get active-validators) u1))
    (ok true)
  )
)

;; Report a new dimensional anomaly with comprehensive data
(define-public (report-anomaly
  (severity uint)
  (coordinates { x: uint, y: uint, z: uint, t: uint })
  (signature (buff 64))
  (description (string-ascii 256))
  (reality-index uint)
  (affected-timeline uint)
)
  (let
    (
      (anomaly-id (+ (var-get anomaly-counter) u1))
      (caller tx-sender)
      (current-time stacks-block-height)
    )
    (asserts! (<= severity SEVERITY_CATASTROPHIC) ERR_INVALID_SEVERITY)
    (asserts! (>= severity SEVERITY_LOW) ERR_INVALID_SEVERITY)
    (asserts! (is-valid-coordinates coordinates) ERR_INVALID_COORDINATES)
    (asserts! (not (var-get timeline-lock-status)) ERR_TIMELINE_LOCKED)
    
    (map-set anomaly-records
      anomaly-id
      {
        reporter: caller,
        timestamp: current-time,
        severity: severity,
        temporal-coordinates: coordinates,
        signature: signature,
        description: description,
        validation-count: u0,
        consensus-score: u0,
        status: "pending",
        reality-index: reality-index,
        affected-timeline: affected-timeline
      }
    )
    
    (var-set anomaly-counter anomaly-id)
    (var-set total-anomalies (+ (var-get total-anomalies) u1))
    (var-set last-anomaly-timestamp current-time)
    
    ;; Update dimensional stability based on severity
    (update-stability-index severity)
    
    ;; Create timeline snapshot for critical anomalies
    (if (>= severity SEVERITY_HIGH)
      (create-timeline-snapshot anomaly-id coordinates)
      true
    )
    
    (ok anomaly-id)
  )
)

;; Validate an anomaly report with detailed analysis
(define-public (validate-anomaly
  (anomaly-id uint)
  (confidence-level uint)
  (validation-signature (buff 64))
  (additional-data (string-ascii 128))
)
  (let
    (
      (validator tx-sender)
      (anomaly-data (unwrap! (map-get? anomaly-records anomaly-id) ERR_ANOMALY_NOT_FOUND))
      (validator-data (unwrap! (map-get? validator-registry validator) ERR_NOT_AUTHORIZED))
      (validation-key { anomaly-id: anomaly-id, validator: validator })
    )
    (asserts! (is-eq (get status validator-data) "active") ERR_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? anomaly-validations validation-key)) ERR_ALREADY_VALIDATED)
    (asserts! (<= confidence-level u100) ERR_VALIDATION_FAILED)
    
    ;; Record the validation
    (map-set anomaly-validations
      validation-key
      {
        validation-timestamp: stacks-block-height,
        confidence-level: confidence-level,
        validation-signature: validation-signature,
        additional-data: additional-data
      }
    )
    
    ;; Update anomaly record
    (let
      (
        (new-validation-count (+ (get validation-count anomaly-data) u1))
        (new-consensus-score (calculate-consensus-score anomaly-id new-validation-count))
      )
      (map-set anomaly-records
        anomaly-id
        (merge anomaly-data
          {
            validation-count: new-validation-count,
            consensus-score: new-consensus-score,
            status: (if (>= new-validation-count MIN_VALIDATORS) "validated" "pending")
          }
        )
      )
      
      ;; Update validator statistics
      (update-validator-stats validator true)
      
      (ok true)
    )
  )
)

;; Emergency function to lock timeline monitoring during critical events
(define-public (emergency-timeline-lock)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set timeline-lock-status true)
    (var-set system-status "emergency")
    (ok true)
  )
)

;; Unlock timeline monitoring after emergency resolution
(define-public (unlock-timeline-monitoring)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set timeline-lock-status false)
    (var-set system-status "operational")
    (ok true)
  )
)

;; read only functions

;; Get detailed anomaly information
(define-read-only (get-anomaly-details (anomaly-id uint))
  (map-get? anomaly-records anomaly-id)
)

;; Get validator information and statistics
(define-read-only (get-validator-info (validator principal))
  (map-get? validator-registry validator)
)

;; Get current dimensional stability metrics
(define-read-only (get-stability-metrics)
  {
    dimensional-stability-index: (var-get dimensional-stability-index),
    total-anomalies: (var-get total-anomalies),
    active-validators: (var-get active-validators),
    system-status: (var-get system-status),
    timeline-lock-status: (var-get timeline-lock-status),
    last-anomaly-timestamp: (var-get last-anomaly-timestamp)
  }
)

;; Get validation details for specific anomaly and validator
(define-read-only (get-validation-details (anomaly-id uint) (validator principal))
  (map-get? anomaly-validations { anomaly-id: anomaly-id, validator: validator })
)

;; Get timeline snapshot data
(define-read-only (get-timeline-snapshot (snapshot-id uint))
  (map-get? timeline-snapshots snapshot-id)
)

;; Get dimensional pattern analysis
(define-read-only (get-dimensional-pattern (pattern-id uint))
  (map-get? dimensional-patterns pattern-id)
)

;; Check if anomaly meets validation threshold
(define-read-only (is-anomaly-validated (anomaly-id uint))
  (match (map-get? anomaly-records anomaly-id)
    anomaly-data (>= (get validation-count anomaly-data) VALIDATION_THRESHOLD)
    false
  )
)

;; private functions

;; Validate coordinate system integrity
(define-private (is-valid-coordinates (coords { x: uint, y: uint, z: uint, t: uint }))
  (and
    (<= (get x coords) u999999)
    (<= (get y coords) u999999)
    (<= (get z coords) u999999)
    (<= (get t coords) u999999)
    (> (get t coords) u0)
  )
)

;; Calculate consensus score based on validator inputs
(define-private (calculate-consensus-score (anomaly-id uint) (validation-count uint))
  (if (>= validation-count MIN_VALIDATORS)
    (/ (* validation-count u100) MIN_VALIDATORS)
    u0
  )
)

;; Update dimensional stability index based on anomaly severity
(define-private (update-stability-index (severity uint))
  (let
    (
      (current-stability (var-get dimensional-stability-index))
      (impact-factor (if (is-eq severity u1) u2
        (if (is-eq severity u2) u5
        (if (is-eq severity u3) u10
        (if (is-eq severity u4) u20
        (if (is-eq severity u5) u35
        u1))))))
    )
    (var-set dimensional-stability-index
      (if (> current-stability impact-factor)
        (- current-stability impact-factor)
        u0
      )
    )
  )
)

;; Update validator statistics and reputation
(define-private (update-validator-stats (validator principal) (correct-validation bool))
  (match (map-get? validator-registry validator)
    validator-data
    (let
      (
        (new-total (+ (get total-validations validator-data) u1))
        (new-correct (if correct-validation
          (+ (get correct-validations validator-data) u1)
          (get correct-validations validator-data)
        ))
        (new-reputation (/ (* new-correct u100) new-total))
      )
      (map-set validator-registry
        validator
        (merge validator-data
          {
            total-validations: new-total,
            correct-validations: new-correct,
            reputation-score: new-reputation
          }
        )
      )
    )
    false
  )
)

;; Create timeline snapshot for critical anomalies
(define-private (create-timeline-snapshot
  (anomaly-id uint)
  (coordinates { x: uint, y: uint, z: uint, t: uint })
)
  (let
    (
      (snapshot-id anomaly-id)
      (reality-constants (list u100 u200 u300 u400 u500))
    )
    (map-set timeline-snapshots
      snapshot-id
      {
        snapshot-timestamp: stacks-block-height,
        reality-constants: reality-constants,
        dimensional-coordinates: coordinates,
        stability-metrics: (var-get dimensional-stability-index),
        previous-snapshot: none
      }
    )
    true
  )
)
