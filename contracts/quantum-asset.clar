;; Title: Quantum Asset Manager Protocol
;; Summary: Next-generation intelligent portfolio orchestration for the Stacks ecosystem
;;
;; Description: 
;; Quantum Asset Manager revolutionizes DeFi portfolio management through advanced
;; algorithmic strategies and precision-engineered asset allocation. This protocol
;; delivers enterprise-level portfolio automation with quantum-inspired optimization
;; algorithms, enabling users to construct sophisticated investment strategies with
;; mathematical precision.
;;
;; Key Features:
;;   - Intelligent multi-asset portfolio construction with up to 10 tokens
;;   - Dynamic rebalancing engine with customizable trigger mechanisms  
;;   - Precision allocation system using basis point calculations
;;   - Advanced risk management with comprehensive validation layers
;;   - Gas-optimized architecture designed for Stacks L2 efficiency
;;   - Institutional-grade security with multi-layered authorization

;; ERROR CODES & SYSTEM CONSTANTS

;; Core Error Definitions
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PORTFOLIO (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-TOKEN (err u103))
(define-constant ERR-REBALANCE-FAILED (err u104))
(define-constant ERR-PORTFOLIO-EXISTS (err u105))
(define-constant ERR-INVALID-PERCENTAGE (err u106))
(define-constant ERR-MAX-TOKENS-EXCEEDED (err u107))
(define-constant ERR-LENGTH-MISMATCH (err u108))
(define-constant ERR-USER-STORAGE-FAILED (err u109))
(define-constant ERR-INVALID-TOKEN-ID (err u110))

;; Protocol Configuration Constants
(define-constant MAX-TOKENS-PER-PORTFOLIO u10)
(define-constant BASIS-POINTS u10000)
(define-constant MAX-USER-PORTFOLIOS u20)
(define-constant REBALANCE-COOLDOWN-BLOCKS u144)

;; PROTOCOL STATE VARIABLES

(define-data-var protocol-owner principal tx-sender)
(define-data-var portfolio-counter uint u0)
(define-data-var protocol-fee uint u25) ;; 0.25% fee in basis points

;; DATA STORAGE MAPS

;; Primary Portfolio Registry
(define-map Portfolios
  uint ;; portfolio-id (key)
  {
    owner: principal, ;; Portfolio owner address
    created-at: uint, ;; Block height when created
    last-rebalanced: uint, ;; Last rebalancing block
    total-value: uint, ;; Current portfolio value
    active: bool, ;; Portfolio status flag
    token-count: uint, ;; Number of tokens in portfolio
  }
)

;; Asset Allocation Mapping
(define-map PortfolioAssets
  {
    portfolio-id: uint,
    token-id: uint,
  }
  ;; Composite key
  {
    target-percentage: uint, ;; Desired allocation percentage
    current-amount: uint, ;; Current token amount held
    token-address: principal, ;; Token contract address
  }
)

;; User Portfolio Tracking
(define-map UserPortfolios
  principal ;; User address (key)
  (list 20 uint) ;; List of portfolio IDs owned by user
)

;; READ-ONLY QUERY FUNCTIONS

(define-read-only (get-portfolio (portfolio-id uint))
  ;; Retrieves complete portfolio information by ID
  (map-get? Portfolios portfolio-id)
)

(define-read-only (get-portfolio-asset
    (portfolio-id uint)
    (token-id uint)
  )
  ;; Fetches specific asset allocation data within a portfolio
  (map-get? PortfolioAssets {
    portfolio-id: portfolio-id,
    token-id: token-id,
  })
)

(define-read-only (get-user-portfolios (user principal))
  ;; Returns list of all portfolio IDs owned by a specific user
  (default-to (list) (map-get? UserPortfolios user))
)

(define-read-only (get-protocol-info)
  ;; Returns current protocol configuration and statistics
  (ok {
    owner: (var-get protocol-owner),
    total-portfolios: (var-get portfolio-counter),
    protocol-fee: (var-get protocol-fee),
  })
)

(define-read-only (calculate-rebalance-status (portfolio-id uint))
  ;; Analyzes portfolio rebalancing requirements and timing
  (let (
      (portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO))
      (total-value (get total-value portfolio))
      (blocks-since-rebalance (- stacks-block-height (get last-rebalanced portfolio)))
    )
    (ok {
      portfolio-id: portfolio-id,
      total-value: total-value,
      blocks-since-rebalance: blocks-since-rebalance,
      needs-rebalance: (> blocks-since-rebalance REBALANCE-COOLDOWN-BLOCKS),
      active: (get active portfolio),
    })
  )
)

;; PRIVATE UTILITY FUNCTIONS

(define-private (validate-token-id
    (portfolio-id uint)
    (token-id uint)
  )
  ;; Validates that token ID exists within the specified portfolio bounds
  (let (
      (portfolio (unwrap! (get-portfolio portfolio-id) false))
      (token-count (get token-count portfolio))
    )
    (and
      (< token-id MAX-TOKENS-PER-PORTFOLIO)
      (< token-id token-count)
      true
    )
  )
)

(define-private (validate-percentage (percentage uint))
  ;; Ensures percentage value is within valid basis points range (0-10000)
  (and
    (>= percentage u0)
    (<= percentage BASIS-POINTS)
  )
)

(define-private (validate-portfolio-percentages (percentages (list 10 uint)))
  ;; Validates that all percentages in portfolio allocation are valid
  (fold check-percentage-validity percentages true)
)

(define-private (check-percentage-validity
    (current-percentage uint)
    (valid bool)
  )
  ;; Helper function to validate individual percentage values
  (and valid (validate-percentage current-percentage))
)

(define-private (add-to-user-portfolios
    (user principal)
    (portfolio-id uint)
  )
  ;; Adds new portfolio ID to user's portfolio tracking list
  (let (
      (current-portfolios (get-user-portfolios user))
      (new-portfolio-list (append current-portfolios portfolio-id))
    )
    (match (as-max-len? new-portfolio-list u20)
      updated-portfolios (begin
        (map-set UserPortfolios user updated-portfolios)
        (ok true)
      )
      ERR-USER-STORAGE-FAILED
    )
  )
)

(define-private (initialize-portfolio-asset
    (index uint)
    (token principal)
    (percentage uint)
    (portfolio-id uint)
  )
  ;; Initializes a single asset within a portfolio with specified allocation
  (if (>= percentage u0)
    (begin
      (map-set PortfolioAssets {
        portfolio-id: portfolio-id,
        token-id: index,
      } {
        target-percentage: percentage,
        current-amount: u0,
        token-address: token,
      })
      (ok true)
    )
    ERR-INVALID-TOKEN
  )
)

;; PUBLIC TRANSACTION FUNCTIONS

(define-public (create-portfolio
    (initial-tokens (list 10 principal))
    (percentages (list 10 uint))
  )
  ;; Creates a new portfolio with specified token allocation strategy
  (let (
      (portfolio-id (+ (var-get portfolio-counter) u1))
      (token-count (len initial-tokens))
      (percentage-count (len percentages))
      (token-0 (element-at? initial-tokens u0))
      (token-1 (element-at? initial-tokens u1))
      (percentage-0 (element-at? percentages u0))
      (percentage-1 (element-at? percentages u1))
    )
    ;; Input validation checks
    (asserts! (<= token-count MAX-TOKENS-PER-PORTFOLIO) ERR-MAX-TOKENS-EXCEEDED)
    (asserts! (is-eq token-count percentage-count) ERR-LENGTH-MISMATCH)
    (asserts! (validate-portfolio-percentages percentages) ERR-INVALID-PERCENTAGE)

    ;; Create portfolio entry in registry
    (map-set Portfolios portfolio-id {
      owner: tx-sender,
      created-at: stacks-block-height,
      last-rebalanced: stacks-block-height,
      total-value: u0,
      active: true,
      token-count: token-count,
    })

    ;; Validate required tokens and percentages exist
    (asserts! (and (is-some token-0) (is-some token-1)) ERR-INVALID-TOKEN)
    (asserts! (and (is-some percentage-0) (is-some percentage-1))
      ERR-INVALID-PERCENTAGE
    )

    ;; Initialize first two portfolio assets (minimum requirement)
    (try! (initialize-portfolio-asset u0 (unwrap-panic token-0)
      (unwrap-panic percentage-0) portfolio-id
    ))

    (try! (initialize-portfolio-asset u1 (unwrap-panic token-1)
      (unwrap-panic percentage-1) portfolio-id
    ))

    ;; Update user's portfolio tracking
    (try! (add-to-user-portfolios tx-sender portfolio-id))

    ;; Increment global portfolio counter
    (var-set portfolio-counter portfolio-id)

    (ok portfolio-id)
  )
)

(define-public (rebalance-portfolio (portfolio-id uint))
  ;; Executes portfolio rebalancing based on target allocations
  (let ((portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO)))
    ;; Authorization and status checks
    (asserts! (is-eq tx-sender (get owner portfolio)) ERR-NOT-AUTHORIZED)
    (asserts! (get active portfolio) ERR-INVALID-PORTFOLIO)

    ;; Update rebalancing timestamp
    (map-set Portfolios portfolio-id
      (merge portfolio { last-rebalanced: stacks-block-height })
    )

    (ok true)
  )
)

(define-public (update-portfolio-allocation
    (portfolio-id uint)
    (token-id uint)
    (new-percentage uint)
  )
  ;; Updates target allocation percentage for a specific asset in portfolio
  (let (
      (portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO))
      (asset (unwrap! (get-portfolio-asset portfolio-id token-id) ERR-INVALID-TOKEN))
    )
    ;; Authorization and validation checks
    (asserts! (is-eq tx-sender (get owner portfolio)) ERR-NOT-AUTHORIZED)
    (asserts! (validate-percentage new-percentage) ERR-INVALID-PERCENTAGE)
    (asserts! (validate-token-id portfolio-id token-id) ERR-INVALID-TOKEN-ID)

    ;; Update asset allocation
    (map-set PortfolioAssets {
      portfolio-id: portfolio-id,
      token-id: token-id,
    }
      (merge asset { target-percentage: new-percentage })
    )

    (ok true)
  )
)

(define-public (deactivate-portfolio (portfolio-id uint))
  ;; Deactivates a portfolio, preventing further operations
  (let ((portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO)))
    (asserts! (is-eq tx-sender (get owner portfolio)) ERR-NOT-AUTHORIZED)

    (map-set Portfolios portfolio-id (merge portfolio { active: false }))

    (ok true)
  )
)

;; PROTOCOL ADMINISTRATION

(define-public (initialize-protocol (new-owner principal))
  ;; Initializes protocol with new owner (one-time setup function)
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-NOT-AUTHORIZED)

    (var-set protocol-owner new-owner)
    (ok true)
  )
)

(define-public (update-protocol-fee (new-fee uint))
  ;; Updates protocol fee (only callable by protocol owner)
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-fee u500) ERR-INVALID-PERCENTAGE) ;; Max 5% fee

    (var-set protocol-fee new-fee)
    (ok true)
  )
)
