;; Mandate - Stacks-Powered Democratic Consensus Protocol
;; A smart contract for decentralized community governance with proposal voting and shared treasury management

;; Constants
(define-constant MANDATE-AUTHORITY tx-sender)
(define-constant CONSENSUS-WINDOW u1008) ;; ~7 days in blocks
(define-constant MIN-VOTER-DEPOSIT u1000000) ;; Minimum tokens to create proposal
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-INVALID-PROPOSAL (err u101))
(define-constant ERR-VOTING-CLOSED (err u102))
(define-constant ERR-VOTER-PARTICIPATED (err u103))
(define-constant ERR-INSUFFICIENT-DEPOSIT (err u104))
(define-constant ERR-INVALID-PROPOSAL-TYPE (err u105))

;; Data Maps
(define-map active-proposals
  { proposal-id: uint }
  {
    creator: principal,
    proposal-title: (string-ascii 256),
    proposal-body: (string-ascii 1024),
    support-tally: uint,
    oppose-tally: uint,
    created-at: uint,
    expires-at: uint,
    result-status: (string-ascii 16),
    proposal-type: (string-ascii 32),
    extra-data: (optional (buff 256))
  }
)

(define-map vote-ledger
  { proposal-id: uint, voter: principal }
  { vote-direction: (string-ascii 8), vote-weight: uint }
)

(define-map voter-deposits
  { voter: principal }
  { deposit-total: uint, deposit-timestamp: uint }
)

(define-map treasury-accounts
  { account: principal }
  { balance: uint }
)

;; Data Variables
(define-data-var proposal-sequencer uint u0)
(define-data-var total-voter-deposits uint u0)

;; Get next proposal ID
(define-private (get-next-proposal-id)
  (let ((seq (var-get proposal-sequencer)))
    (var-set proposal-sequencer (+ seq u1))
    seq
  )
)

;; Submit a new proposal
(define-public (submit-proposal (title (string-ascii 256)) (body (string-ascii 1024)) (ptype (string-ascii 32)))
  (let (
    (creator-deposit (default-to u0 (get deposit-total (map-get? voter-deposits { voter: tx-sender }))))
    (pid (get-next-proposal-id))
    (expiry (+ burn-block-height CONSENSUS-WINDOW))
  )
    (asserts! (>= creator-deposit MIN-VOTER-DEPOSIT) ERR-INSUFFICIENT-DEPOSIT)
    (asserts! (or (is-eq ptype "fund-allocation") (is-eq ptype "rule-amendment") (is-eq ptype "capability-expansion")) ERR-INVALID-PROPOSAL-TYPE)
    (map-insert active-proposals
      { proposal-id: pid }
      {
        creator: tx-sender,
        proposal-title: title,
        proposal-body: body,
        support-tally: u0,
        oppose-tally: u0,
        created-at: burn-block-height,
        expires-at: expiry,
        result-status: "active",
        proposal-type: ptype,
        extra-data: none
      }
    )
    (ok pid)
  )
)

;; Deposit tokens to become a voter
(define-public (register-voter-deposit (amount uint))
  (let ((current-deposit (default-to u0 (get deposit-total (map-get? voter-deposits { voter: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set voter-deposits
      { voter: tx-sender }
      { deposit-total: (+ current-deposit amount), deposit-timestamp: burn-block-height }
    )
    (var-set total-voter-deposits (+ (var-get total-voter-deposits) amount))
    (ok true)
  )
)

;; Cast a vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (direction (string-ascii 8)))
  (let (
    (proposal (unwrap! (map-get? active-proposals { proposal-id: proposal-id }) ERR-INVALID-PROPOSAL))
    (voter-deposit (default-to u0 (get deposit-total (map-get? voter-deposits { voter: tx-sender }))))
    (prior-vote (map-get? vote-ledger { proposal-id: proposal-id, voter: tx-sender }))
  )
    (asserts! (is-eq (get result-status proposal) "active") ERR-VOTING-CLOSED)
    (asserts! (< burn-block-height (get expires-at proposal)) ERR-VOTING-CLOSED)
    (asserts! (is-none prior-vote) ERR-VOTER-PARTICIPATED)
    (asserts! (> voter-deposit u0) ERR-INSUFFICIENT-DEPOSIT)
    (asserts! (or (is-eq direction "approve") (is-eq direction "reject")) ERR-INVALID-PROPOSAL)
    
    (if (is-eq direction "approve")
      (map-set active-proposals
        { proposal-id: proposal-id }
        (merge proposal { support-tally: (+ (get support-tally proposal) voter-deposit) })
      )
      (map-set active-proposals
        { proposal-id: proposal-id }
        (merge proposal { oppose-tally: (+ (get oppose-tally proposal) voter-deposit) })
      )
    )
    
    (map-insert vote-ledger
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-direction: direction, vote-weight: voter-deposit }
    )
    (ok true)
  )
)

;; Finalize proposal voting
(define-public (finalize-proposal-voting (proposal-id uint))
  (let ((proposal (unwrap! (map-get? active-proposals { proposal-id: proposal-id }) ERR-INVALID-PROPOSAL)))
    (asserts! (>= burn-block-height (get expires-at proposal)) ERR-VOTING-CLOSED)
    (asserts! (is-eq (get result-status proposal) "active") ERR-INVALID-PROPOSAL)
    
    (if (> (get support-tally proposal) (get oppose-tally proposal))
      (map-set active-proposals
        { proposal-id: proposal-id }
        (merge proposal { result-status: "passed" })
      )
      (map-set active-proposals
        { proposal-id: proposal-id }
        (merge proposal { result-status: "failed" })
      )
    )
    (ok true)
  )
)

;; Withdraw voter deposit
(define-public (withdraw-voter-deposit (amount uint))
  (let ((deposit-record (unwrap! (map-get? voter-deposits { voter: tx-sender }) ERR-INSUFFICIENT-DEPOSIT)))
    (asserts! (>= (get deposit-total deposit-record) amount) ERR-INSUFFICIENT-DEPOSIT)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set voter-deposits
      { voter: tx-sender }
      { deposit-total: (- (get deposit-total deposit-record) amount), deposit-timestamp: (get deposit-timestamp deposit-record) }
    )
    (var-set total-voter-deposits (- (var-get total-voter-deposits) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (fetch-proposal (proposal-id uint))
  (map-get? active-proposals { proposal-id: proposal-id })
)

(define-read-only (fetch-vote-info (proposal-id uint) (voter principal))
  (map-get? vote-ledger { proposal-id: proposal-id, voter: voter })
)

(define-read-only (fetch-voter-info (voter principal))
  (map-get? voter-deposits { voter: voter })
)

(define-read-only (fetch-total-deposits)
  (var-get total-voter-deposits)
)

(define-read-only (fetch-proposal-count)
  (var-get proposal-sequencer)
)