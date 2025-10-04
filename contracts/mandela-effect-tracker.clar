;; title: mandela-effect-tracker
;; version: 1.0.0
;; summary: Track and catalog Mandela Effect occurrences across timelines
;; description: Comprehensive smart contract system for documenting, analyzing, and validating
;;              Mandela Effect instances with memory discrepancy tracking and collective consensus

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_INVALID_EFFECT_ID (err u201))
(define-constant ERR_EFFECT_ALREADY_EXISTS (err u202))
(define-constant ERR_INVALID_CONFIDENCE (err u203))
(define-constant ERR_INVALID_MEMORY_DATA (err u204))
(define-constant ERR_INSUFFICIENT_REPORTS (err u205))
(define-constant ERR_MEMORY_VALIDATION_FAILED (err u206))
(define-constant ERR_EFFECT_NOT_FOUND (err u207))
(define-constant ERR_ALREADY_REPORTED (err u208))
(define-constant ERR_TIMELINE_CORRUPTION (err u209))
(define-constant ERR_REALITY_ANCHOR_MISSING (err u210))

(define-constant CONFIDENCE_LOW u1)
(define-constant CONFIDENCE_MEDIUM u2)
(define-constant CONFIDENCE_HIGH u3)
(define-constant CONFIDENCE_ABSOLUTE u4)

(define-constant MEMORY_TYPE_PERSONAL u1)
(define-constant MEMORY_TYPE_COLLECTIVE u2)
(define-constant MEMORY_TYPE_CULTURAL u3)
(define-constant MEMORY_TYPE_HISTORICAL u4)

(define-constant MIN_REPORTS_THRESHOLD u5)
(define-constant VALIDATION_CONSENSUS u3)
(define-constant REALITY_ANCHOR_STRENGTH u100)

;; data vars
(define-data-var effect-counter uint u0)
(define-data-var total-effects uint u0)
(define-data-var active-observers uint u0)
(define-data-var reality-coherence-index uint u100)
(define-data-var memory-drift-coefficient uint u0)
(define-data-var collective-memory-anchor uint u100)
(define-data-var timeline-stability-rating uint u100)
(define-data-var system-alert-level (string-ascii 20) "normal")

;; data maps
(define-map mandela-effects
  uint
  {
    reporter: principal,
    timestamp: uint,
    effect-category: (string-ascii 50),
    original-memory: (string-ascii 500),
    current-reality: (string-ascii 500),
    confidence-level: uint,
    memory-type: uint,
    geographical-region: (string-ascii 100),
    affected-population: uint,
    verification-status: (string-ascii 20),
    consensus-strength: uint,
    reality-anchor-id: uint,
    timeline-deviation: uint
  }
)

(define-map memory-reports
  { effect-id: uint, observer: principal }
  {
    report-timestamp: uint,
    memory-clarity: uint,
    emotional-impact: uint,
    supporting-evidence: (string-ascii 300),
    witness-accounts: uint,
    memory-consistency: uint,
    timeline-reference: uint
  }
)

(define-map observer-registry
  principal
  {
    registration-date: uint,
    total-reports: uint,
    verified-reports: uint,
    memory-accuracy-score: uint,
    observer-reliability: uint,
    specialization-areas: (list 5 (string-ascii 50)),
    status: (string-ascii 20)
  }
)

(define-map reality-anchors
  uint
  {
    anchor-type: (string-ascii 50),
    reference-data: (string-ascii 500),
    creation-timestamp: uint,
    stability-score: uint,
    verification-count: uint,
    associated-effects: (list 20 uint),
    timeline-coordinates: { x: uint, y: uint, z: uint, t: uint }
  }
)

(define-map memory-snapshots
  uint
  {
    snapshot-timestamp: uint,
    collective-memory-state: (string-ascii 1000),
    consensus-metrics: uint,
    deviation-indicators: (list 10 uint),
    reality-constants: (list 15 uint),
    temporal-markers: { start: uint, end: uint }
  }
)

(define-map timeline-variants
  uint
  {
    variant-id: uint,
    description: (string-ascii 300),
    probability-weight: uint,
    supporting-memories: (list 50 uint),
    conflicting-evidence: (list 20 uint),
    emergence-timestamp: uint
  }
)

(define-map consensus-tracking
  { effect-id: uint, memory-version: (string-ascii 100) }
  {
    supporter-count: uint,
    confidence-aggregate: uint,
    geographical-distribution: (list 20 uint),
    temporal-consistency: uint,
    validation-score: uint
  }
)

;; public functions

;; Register as a memory observer with specialized focus areas
(define-public (register-observer (specialization-areas (list 5 (string-ascii 50))))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-none (map-get? observer-registry caller)) ERR_NOT_AUTHORIZED)
    (map-set observer-registry
      caller
      {
        registration-date: current-block,
        total-reports: u0,
        verified-reports: u0,
        memory-accuracy-score: u50,
        observer-reliability: u50,
        specialization-areas: specialization-areas,
        status: "active"
      }
    )
    (var-set active-observers (+ (var-get active-observers) u1))
    (ok true)
  )
)

;; Report a new Mandela Effect with detailed memory comparison
(define-public (report-mandela-effect
  (effect-category (string-ascii 50))
  (original-memory (string-ascii 500))
  (current-reality (string-ascii 500))
  (confidence-level uint)
  (memory-type uint)
  (geographical-region (string-ascii 100))
  (affected-population uint)
  (timeline-deviation uint)
)
  (let
    (
      (effect-id (+ (var-get effect-counter) u1))
      (caller tx-sender)
      (current-time stacks-block-height)
      (reality-anchor-id (create-reality-anchor effect-category current-reality current-time))
    )
    (asserts! (<= confidence-level CONFIDENCE_ABSOLUTE) ERR_INVALID_CONFIDENCE)
    (asserts! (>= confidence-level CONFIDENCE_LOW) ERR_INVALID_CONFIDENCE)
    (asserts! (<= memory-type MEMORY_TYPE_HISTORICAL) ERR_INVALID_MEMORY_DATA)
    (asserts! (>= memory-type MEMORY_TYPE_PERSONAL) ERR_INVALID_MEMORY_DATA)
    (asserts! (> (len original-memory) u10) ERR_INVALID_MEMORY_DATA)
    (asserts! (> (len current-reality) u10) ERR_INVALID_MEMORY_DATA)
    
    (map-set mandela-effects
      effect-id
      {
        reporter: caller,
        timestamp: current-time,
        effect-category: effect-category,
        original-memory: original-memory,
        current-reality: current-reality,
        confidence-level: confidence-level,
        memory-type: memory-type,
        geographical-region: geographical-region,
        affected-population: affected-population,
        verification-status: "pending",
        consensus-strength: u0,
        reality-anchor-id: reality-anchor-id,
        timeline-deviation: timeline-deviation
      }
    )
    
    ;; Create initial memory snapshot
    (create-memory-snapshot effect-id original-memory current-time)
    
    (var-set effect-counter effect-id)
    (var-set total-effects (+ (var-get total-effects) u1))
    
    ;; Update reality coherence metrics
    (update-reality-coherence confidence-level timeline-deviation)
    
    ;; Check for critical timeline deviation
    (if (> timeline-deviation u50)
      (var-set system-alert-level "critical")
      (var-set system-alert-level "elevated")
    )
    
    (ok effect-id)
  )
)

;; Submit a corroborating memory report for an existing effect
(define-public (submit-memory-report
  (effect-id uint)
  (memory-clarity uint)
  (emotional-impact uint)
  (supporting-evidence (string-ascii 300))
  (witness-accounts uint)
  (memory-consistency uint)
  (timeline-reference uint)
)
  (let
    (
      (observer tx-sender)
      (effect-data (unwrap! (map-get? mandela-effects effect-id) ERR_EFFECT_NOT_FOUND))
      (observer-data (unwrap! (map-get? observer-registry observer) ERR_NOT_AUTHORIZED))
      (report-key { effect-id: effect-id, observer: observer })
    )
    (asserts! (is-eq (get status observer-data) "active") ERR_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? memory-reports report-key)) ERR_ALREADY_REPORTED)
    (asserts! (<= memory-clarity u100) ERR_MEMORY_VALIDATION_FAILED)
    (asserts! (<= emotional-impact u100) ERR_MEMORY_VALIDATION_FAILED)
    
    ;; Record the memory report
    (map-set memory-reports
      report-key
      {
        report-timestamp: stacks-block-height,
        memory-clarity: memory-clarity,
        emotional-impact: emotional-impact,
        supporting-evidence: supporting-evidence,
        witness-accounts: witness-accounts,
        memory-consistency: memory-consistency,
        timeline-reference: timeline-reference
      }
    )
    
    ;; Update consensus tracking
    (update-consensus-metrics effect-id memory-clarity)
    
    ;; Update observer statistics
    (update-observer-stats observer true)
    
    ;; Check if effect reaches validation threshold
    (let
      (
        (current-consensus (get consensus-strength effect-data))
        (new-consensus (+ current-consensus u1))
      )
      (if (>= new-consensus MIN_REPORTS_THRESHOLD)
        (begin
          (map-set mandela-effects
            effect-id
            (merge effect-data { verification-status: "validated", consensus-strength: new-consensus })
          )
          (update-collective-memory-anchor effect-id memory-consistency)
        )
        (map-set mandela-effects
          effect-id
          (merge effect-data { consensus-strength: new-consensus })
        )
      )
    )
    
    (ok true)
  )
)

;; Create a timeline variant for divergent memory patterns
(define-public (create-timeline-variant
  (effect-id uint)
  (description (string-ascii 300))
  (probability-weight uint)
  (supporting-memories (list 50 uint))
)
  (let
    (
      (variant-id (+ effect-id u1000))
      (caller tx-sender)
      (observer-data (unwrap! (map-get? observer-registry caller) ERR_NOT_AUTHORIZED))
    )
    (asserts! (is-some (map-get? mandela-effects effect-id)) ERR_EFFECT_NOT_FOUND)
    (asserts! (<= probability-weight u100) ERR_INVALID_CONFIDENCE)
    
    (map-set timeline-variants
      variant-id
      {
        variant-id: variant-id,
        description: description,
        probability-weight: probability-weight,
        supporting-memories: supporting-memories,
        conflicting-evidence: (list),
        emergence-timestamp: stacks-block-height
      }
    )
    
    (ok variant-id)
  )
)

;; Emergency function to reset reality anchors during major timeline shifts
(define-public (emergency-anchor-reset)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set collective-memory-anchor REALITY_ANCHOR_STRENGTH)
    (var-set reality-coherence-index u50)
    (var-set system-alert-level "emergency")
    (ok true)
  )
)

;; read only functions

;; Get comprehensive Mandela Effect details
(define-read-only (get-effect-details (effect-id uint))
  (map-get? mandela-effects effect-id)
)

;; Get memory report from specific observer
(define-read-only (get-memory-report (effect-id uint) (observer principal))
  (map-get? memory-reports { effect-id: effect-id, observer: observer })
)

;; Get observer registry information
(define-read-only (get-observer-info (observer principal))
  (map-get? observer-registry observer)
)

;; Get reality coherence and memory drift statistics
(define-read-only (get-reality-metrics)
  {
    reality-coherence-index: (var-get reality-coherence-index),
    memory-drift-coefficient: (var-get memory-drift-coefficient),
    collective-memory-anchor: (var-get collective-memory-anchor),
    timeline-stability-rating: (var-get timeline-stability-rating),
    total-effects: (var-get total-effects),
    active-observers: (var-get active-observers),
    system-alert-level: (var-get system-alert-level)
  }
)

;; Get reality anchor information
(define-read-only (get-reality-anchor (anchor-id uint))
  (map-get? reality-anchors anchor-id)
)

;; Get memory snapshot data
(define-read-only (get-memory-snapshot (snapshot-id uint))
  (map-get? memory-snapshots snapshot-id)
)

;; Get timeline variant details
(define-read-only (get-timeline-variant (variant-id uint))
  (map-get? timeline-variants variant-id)
)

;; Get consensus tracking for specific memory version
(define-read-only (get-consensus-data (effect-id uint) (memory-version (string-ascii 100)))
  (map-get? consensus-tracking { effect-id: effect-id, memory-version: memory-version })
)

;; Check if effect has sufficient validation
(define-read-only (is-effect-validated (effect-id uint))
  (match (map-get? mandela-effects effect-id)
    effect-data (>= (get consensus-strength effect-data) MIN_REPORTS_THRESHOLD)
    false
  )
)

;; private functions

;; Create a reality anchor for memory reference
(define-private (create-reality-anchor
  (anchor-type (string-ascii 50))
  (reference-data (string-ascii 500))
  (timestamp uint)
)
  (let
    (
      (anchor-id (+ timestamp u1))
    )
    (map-set reality-anchors
      anchor-id
      {
        anchor-type: anchor-type,
        reference-data: reference-data,
        creation-timestamp: timestamp,
        stability-score: REALITY_ANCHOR_STRENGTH,
        verification-count: u0,
        associated-effects: (list),
        timeline-coordinates: { x: u0, y: u0, z: u0, t: timestamp }
      }
    )
    anchor-id
  )
)

;; Create memory snapshot for historical reference
(define-private (create-memory-snapshot
  (effect-id uint)
  (memory-state (string-ascii 500))
  (timestamp uint)
)
  (map-set memory-snapshots
    effect-id
    {
      snapshot-timestamp: timestamp,
      collective-memory-state: memory-state,
      consensus-metrics: u0,
      deviation-indicators: (list u0),
      reality-constants: (list u100 u200 u300),
      temporal-markers: { start: timestamp, end: u0 }
    }
  )
)

;; Update reality coherence index based on new reports
(define-private (update-reality-coherence (confidence uint) (deviation uint))
  (let
    (
      (current-coherence (var-get reality-coherence-index))
      (impact-factor (/ (* confidence deviation) u10))
      (drift-factor (+ (var-get memory-drift-coefficient) impact-factor))
    )
    (var-set memory-drift-coefficient drift-factor)
    (var-set reality-coherence-index
      (if (> current-coherence impact-factor)
        (- current-coherence (/ impact-factor u2))
        u10
      )
    )
  )
)

;; Update consensus metrics for memory validation
(define-private (update-consensus-metrics (effect-id uint) (clarity uint))
  (let
    (
      (consensus-key { effect-id: effect-id, memory-version: "primary" })
      (existing-data (default-to
        { supporter-count: u0, confidence-aggregate: u0, geographical-distribution: (list), temporal-consistency: u50, validation-score: u0 }
        (map-get? consensus-tracking consensus-key)
      ))
    )
    (map-set consensus-tracking
      consensus-key
      {
        supporter-count: (+ (get supporter-count existing-data) u1),
        confidence-aggregate: (+ (get confidence-aggregate existing-data) clarity),
        geographical-distribution: (get geographical-distribution existing-data),
        temporal-consistency: (get temporal-consistency existing-data),
        validation-score: (+ (get validation-score existing-data) (/ clarity u10))
      }
    )
  )
)

;; Update observer statistics and reputation
(define-private (update-observer-stats (observer principal) (accurate-report bool))
  (match (map-get? observer-registry observer)
    observer-data
    (let
      (
        (new-total (+ (get total-reports observer-data) u1))
        (new-verified (if accurate-report
          (+ (get verified-reports observer-data) u1)
          (get verified-reports observer-data)
        ))
        (new-accuracy (if (> new-total u0) (/ (* new-verified u100) new-total) u0))
        (new-reliability (if (> new-accuracy u80) (+ (get observer-reliability observer-data) u1) (get observer-reliability observer-data)))
      )
      (map-set observer-registry
        observer
        (merge observer-data
          {
            total-reports: new-total,
            verified-reports: new-verified,
            memory-accuracy-score: new-accuracy,
            observer-reliability: new-reliability
          }
        )
      )
    )
    false
  )
)

;; Update collective memory anchor strength
(define-private (update-collective-memory-anchor (effect-id uint) (consistency uint))
  (let
    (
      (current-anchor (var-get collective-memory-anchor))
      (adjustment (if (> consistency u70) u5 (- u0 u3)))
    )
    (var-set collective-memory-anchor
      (if (> consistency u70)
        (+ current-anchor adjustment)
        (if (> current-anchor adjustment)
          (- current-anchor adjustment)
          u10
        )
      )
    )
  )
)
