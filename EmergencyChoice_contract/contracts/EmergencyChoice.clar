
;; title: EmergencyChoice
;; version: 1.0.0
;; summary: A time-sensitive voting system for urgent community decisions and crisis management
;; description: Smart contract enabling rapid community decision-making for emergency situations
;;              with configurable voting periods, quorum requirements, and role-based access control

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u404))
(define-constant ERR_VOTING_PERIOD_ENDED (err u410))
(define-constant ERR_VOTING_PERIOD_ACTIVE (err u411))
(define-constant ERR_ALREADY_VOTED (err u412))
(define-constant ERR_INSUFFICIENT_QUORUM (err u413))
(define-constant ERR_PROPOSAL_EXECUTED (err u414))
(define-constant ERR_INVALID_VOTING_PERIOD (err u415))

;; Minimum and maximum voting periods (in blocks)
(define-constant MIN_VOTING_PERIOD u144)    ;; ~24 hours
(define-constant MAX_VOTING_PERIOD u1008)   ;; ~1 week
(define-constant DEFAULT_VOTING_PERIOD u288) ;; ~48 hours

;; data vars
;;
(define-data-var proposal-counter uint u0)
(define-data-var quorum-threshold uint u51) ;; 51% quorum required

;; data maps
;;
;; Proposal structure
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-utf8 500),
    proposer: principal,
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    executed: bool,
    proposal-type: (string-ascii 20) ;; "emergency", "crisis", "general"
  }
)

;; Track who has voted on each proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, block-height: uint }
)

;; Authorized voters (emergency response team, community leaders, etc.)
(define-map authorized-voters
  { voter: principal }
  { authorized: bool, role: (string-ascii 20) }
)

;; Emergency contacts for different crisis types
(define-map emergency-contacts
  { crisis-type: (string-ascii 20) }
  { contact: principal, backup-contact: principal }
)

;; public functions
;;

;; Initialize the contract with authorized voters
(define-public (initialize-voters (voters (list 50 principal)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map set-voter-authorized voters))
  )
)

;; Add or remove authorized voter
(define-public (set-voter-status (voter principal) (authorized bool) (role (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-voters { voter: voter } { authorized: authorized, role: role }))
  )
)

;; Create a new emergency proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (voting-period uint)
    (proposal-type (string-ascii 20)))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (start-block block-height)
      (end-block (+ block-height voting-period))
    )
    (asserts! (is-authorized-voter tx-sender) ERR_UNAUTHORIZED)
    (asserts! (and (>= voting-period MIN_VOTING_PERIOD) (<= voting-period MAX_VOTING_PERIOD)) ERR_INVALID_VOTING_PERIOD)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        start-block: start-block,
        end-block: end-block,
        yes-votes: u0,
        no-votes: u0,
        executed: false,
        proposal-type: proposal-type
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-yes bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (voter-status (unwrap! (map-get? authorized-voters { voter: tx-sender }) ERR_UNAUTHORIZED))
    )
    (asserts! (get authorized voter-status) ERR_UNAUTHORIZED)
    (asserts! (<= block-height (get end-block proposal)) ERR_VOTING_PERIOD_ENDED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR_ALREADY_VOTED)

    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-yes, block-height: block-height }
    )

    ;; Update vote counts
    (if vote-yes
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { yes-votes: (+ (get yes-votes proposal) u1) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { no-votes: (+ (get no-votes proposal) u1) })
      )
    )
    (ok true)
  )
)

;; Execute a proposal if it has passed
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
      (total-authorized-voters (get-total-authorized-voters))
    )
    (asserts! (> block-height (get end-block proposal)) ERR_VOTING_PERIOD_ACTIVE)
    (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)

    ;; Check if quorum is met
    (asserts! (>= (* total-votes u100) (* total-authorized-voters (var-get quorum-threshold))) ERR_INSUFFICIENT_QUORUM)

    ;; Check if proposal passed (more yes votes than no votes)
    (if (> (get yes-votes proposal) (get no-votes proposal))
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { executed: true })
        )
        (ok true)
      )
      (ok false)
    )
  )
)

;; Emergency function to update quorum threshold (only contract owner)
(define-public (update-quorum-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (and (>= new-threshold u1) (<= new-threshold u100)) (err u400))
    (ok (var-set quorum-threshold new-threshold))
  )
)

;; Set emergency contact for crisis type
(define-public (set-emergency-contact
    (crisis-type (string-ascii 20))
    (contact principal)
    (backup-contact principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set emergency-contacts
      { crisis-type: crisis-type }
      { contact: contact, backup-contact: backup-contact }))
  )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get vote details for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Check if user is authorized voter
(define-read-only (is-authorized-voter (voter principal))
  (match (map-get? authorized-voters { voter: voter })
    voter-data (get authorized voter-data)
    false
  )
)

;; Get voter role
(define-read-only (get-voter-role (voter principal))
  (match (map-get? authorized-voters { voter: voter })
    voter-data (some (get role voter-data))
    none
  )
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Get current quorum threshold
(define-read-only (get-quorum-threshold)
  (var-get quorum-threshold)
)

;; Get emergency contact for crisis type
(define-read-only (get-emergency-contact (crisis-type (string-ascii 20)))
  (map-get? emergency-contacts { crisis-type: crisis-type })
)

;; Check if proposal is active (voting period is ongoing)
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (and
      (<= (get start-block proposal) block-height)
      (< block-height (get end-block proposal))
    )
    false
  )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (some {
      proposal-id: proposal-id,
      yes-votes: (get yes-votes proposal),
      no-votes: (get no-votes proposal),
      total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
      passed: (> (get yes-votes proposal) (get no-votes proposal)),
      executed: (get executed proposal),
      ended: (> block-height (get end-block proposal))
    })
    none
  )
)

;; private functions
;;

;; Helper function to set voter as authorized
(define-private (set-voter-authorized (voter principal))
  (map-set authorized-voters
    { voter: voter }
    { authorized: true, role: "voter" }
  )
)

;; Get total number of authorized voters (simplified implementation)
(define-private (get-total-authorized-voters)
  u100 ;; This would need to be implemented with a counter in a real scenario
)
