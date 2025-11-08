;; Crypto Collectible Battler NFT Smart Contract

;; Constants for contract errors
(define-constant error-unauthorized (err u100))
(define-constant error-invalid-nft (err u101))
(define-constant error-low-balance (err u102))
(define-constant error-combat-prohibited (err u103))

;; Character traits structure
(define-map character-registry 
  {character-id: uint} 
  {
    character-name: (string-ascii 50),
    attack-power: uint,
    defense-power: uint,
    health-points: uint,
    level: uint,
    character-tier: (string-ascii 20)
  }
)

;; Track character ownership
(define-map character-ownership 
  {character-id: uint} 
  {owner: principal}
)

;; Battle history tracking
(define-map battle-history 
  {battle-id: uint} 
  {
    attacker-id: uint, 
    opponent-id: uint, 
    winner-id: uint,
    recorded-at: uint
  }
)

;; Minting fee and next character ID
(define-data-var minting-fee uint u10000000) ;; 0.1 STX
(define-data-var next-character-id uint u1)
(define-data-var total-supply uint u0)

;; Character Creation Function
(define-public (mint-character 
  (character-name (string-ascii 50)) 
  (character-tier (string-ascii 20))
)
  (let (
    (character-id (var-get next-character-id))
    (base-attack (if (is-eq character-tier "legendary") u50 
                  (if (is-eq character-tier "rare") u30 
                    (if (is-eq character-tier "common") u10 u20))))
    (base-defense (if (is-eq character-tier "legendary") u50 
                   (if (is-eq character-tier "rare") u30 
                     (if (is-eq character-tier "common") u10 u20))))
  )
    ;; Require minting fee
    (try! (stx-transfer? (var-get minting-fee) tx-sender (as-contract tx-sender)))

    ;; Create character in map
    (map-set character-registry 
      {character-id: character-id} 
      {
        character-name: character-name, 
        attack-power: base-attack,
        defense-power: base-defense,
        health-points: u100, 
        level: u1,
        character-tier: character-tier
      }
    )

    ;; Set character owner
    (map-set character-ownership 
      {character-id: character-id} 
      {owner: tx-sender}
    )

    ;; Increment tracking variables
    (var-set next-character-id (+ character-id u1))
    (var-set total-supply (+ (var-get total-supply) u1))

    (ok character-id)
))

;; Battle Function
(define-public (start-battle 
  (attacker-id uint) 
  (opponent-id uint)
)
  (let (
    (attacker-owner (unwrap! 
      (get-character-owner attacker-id) 
      (err error-invalid-nft)
    ))
    (opponent-owner (unwrap! 
      (get-character-owner opponent-id) 
      (err error-invalid-nft)
    ))
    (attacker-stats (unwrap! 
      (get-character-stats attacker-id) 
      (err error-invalid-nft)
    ))
    (opponent-stats (unwrap! 
      (get-character-stats opponent-id) 
      (err error-invalid-nft)
    ))
    (attack-power (get attack-power attacker-stats))
    (defense-power (get defense-power opponent-stats))
    (winner-id (if (> attack-power defense-power) 
                  attacker-id 
                  opponent-id))
  )
    ;; Prevent battling own characters
    (asserts! (not (is-eq attacker-owner opponent-owner)) 
      (err error-combat-prohibited))

    ;; Record battle in history
    (map-set battle-history 
      {battle-id: (var-get next-character-id)} 
      {
        attacker-id: attacker-id, 
        opponent-id: opponent-id, 
        winner-id: winner-id,
        recorded-at: block-height
      }
    )

    (ok winner-id)
))

;; Character Level Up Function
(define-public (level-up-character (character-id uint))
  (let (
    (character (unwrap! 
      (get-character-stats character-id) 
      (err error-invalid-nft)
    ))
    (owner (unwrap! 
      (get-character-owner character-id) 
      (err error-invalid-nft)
    ))
  )
    ;; Only owner can level up
    (asserts! (is-eq tx-sender owner) (err error-unauthorized))

    ;; Increase character stats
    (map-set character-registry 
      {character-id: character-id} 
      (merge character {
        attack-power: (+ (get attack-power character) u5),
        defense-power: (+ (get defense-power character) u5),
        health-points: (+ (get health-points character) u10),
        level: (+ (get level character) u1)
      })
    )

    (ok true)
))

;; Read-only Functions for Character Details
(define-read-only (get-character-stats (character-id uint))
  (map-get? character-registry {character-id: character-id})
)

(define-read-only (get-character-owner (character-id uint))
  (get owner (map-get? character-ownership {character-id: character-id}))
)

;; Initialize the contract
(begin 
  (var-set minting-fee u10000000)  ;; 0.1 STX initial mint fee
  (var-set next-character-id u1)
  (var-set total-supply u0)
)