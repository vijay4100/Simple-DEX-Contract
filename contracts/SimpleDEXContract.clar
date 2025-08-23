;; Simple DEX Contract
;; Automated Market Maker with constant product formula (x * y = k)

;; Define liquidity pool token
(define-fungible-token lp-token)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-slippage-too-high (err u103))
(define-constant err-insufficient-liquidity (err u104))
(define-constant err-zero-liquidity (err u105))

;; Pool reserves tracking
(define-data-var reserve-token-a uint u0)
(define-data-var reserve-token-b uint u0)
(define-data-var total-lp-supply uint u0)

;; Trading fee (0.3% = 30 basis points)
(define-constant trading-fee u30)
(define-constant fee-denominator u10000)

;; Token references (assuming we're trading between STX and a custom token)
(define-data-var token-a-contract principal tx-sender)
(define-data-var token-b-contract principal tx-sender)

;; Add liquidity to the pool - creates LP tokens for liquidity providers
(define-public (add-liquidity (amount-a uint) (amount-b uint) (min-lp-tokens uint))
  (let ((current-reserve-a (var-get reserve-token-a))
        (current-reserve-b (var-get reserve-token-b))
        (current-lp-supply (var-get total-lp-supply))
        (liquidity-provider tx-sender))
    (begin
      ;; Validate input amounts
      (asserts! (> amount-a u0) err-invalid-amount)
      (asserts! (> amount-b u0) err-invalid-amount)
      
      (if (is-eq current-lp-supply u0)
        ;; Initial liquidity provision
        (let ((initial-lp-tokens (pow (+ (* amount-a amount-b) u1) u1)))
          (begin
            ;; For initial liquidity, mint LP tokens based on geometric mean
            (try! (stx-transfer? amount-a liquidity-provider (as-contract tx-sender)))
            ;; Assuming token-b is STX for simplicity, in real implementation would use ft-transfer
            (try! (stx-transfer? amount-b liquidity-provider (as-contract tx-sender)))
            
            ;; Update reserves
            (var-set reserve-token-a (+ current-reserve-a amount-a))
            (var-set reserve-token-b (+ current-reserve-b amount-b))
            
            ;; Mint LP tokens
            (try! (ft-mint? lp-token initial-lp-tokens liquidity-provider))
            (var-set total-lp-supply initial-lp-tokens)
            
            (ok initial-lp-tokens)))
        ;; Subsequent liquidity provision - maintain ratio
        (let ((lp-tokens-a (/ (* amount-a current-lp-supply) current-reserve-a))
              (lp-tokens-b (/ (* amount-b current-lp-supply) current-reserve-b))
              (lp-tokens-to-mint (if (< lp-tokens-a lp-tokens-b) lp-tokens-a lp-tokens-b)))
          (begin
            ;; Check minimum LP tokens requirement
            (asserts! (>= lp-tokens-to-mint min-lp-tokens) err-slippage-too-high)
            
            ;; Calculate actual amounts based on current ratio
            (let ((actual-amount-a (/ (* lp-tokens-to-mint current-reserve-a) current-lp-supply))
                  (actual-amount-b (/ (* lp-tokens-to-mint current-reserve-b) current-lp-supply)))
              
              ;; Transfer tokens to contract
              (try! (stx-transfer? actual-amount-a liquidity-provider (as-contract tx-sender)))
              (try! (stx-transfer? actual-amount-b liquidity-provider (as-contract tx-sender)))
              
              ;; Update reserves
              (var-set reserve-token-a (+ current-reserve-a actual-amount-a))
              (var-set reserve-token-b (+ current-reserve-b actual-amount-b))
              
              ;; Mint LP tokens
              (try! (ft-mint? lp-token lp-tokens-to-mint liquidity-provider))
              (var-set total-lp-supply (+ current-lp-supply lp-tokens-to-mint))
              
              (ok lp-tokens-to-mint))))))))

;; Swap tokens using constant product formula (x * y = k)
(define-public (swap-a-for-b (amount-in uint) (min-amount-out uint))
  (let ((reserve-a (var-get reserve-token-a))
        (reserve-b (var-get reserve-token-b))
        (trader tx-sender))
    (begin
      ;; Validate inputs
      (asserts! (> amount-in u0) err-invalid-amount)
      (asserts! (> reserve-a u0) err-insufficient-liquidity)
      (asserts! (> reserve-b u0) err-insufficient-liquidity)
      
      ;; Calculate amount out using constant product formula
      ;; amount_out = (amount_in * fee_adjusted * reserve_b) / (reserve_a * fee_denominator + amount_in * fee_adjusted)
      (let ((fee-adjusted (- fee-denominator trading-fee)) ;; 9970 for 0.3% fee
            (amount-in-with-fee (* amount-in fee-adjusted))
            (numerator (* amount-in-with-fee reserve-b))
            (denominator (+ (* reserve-a fee-denominator) amount-in-with-fee))
            (amount-out (/ numerator denominator)))
        
        (begin
          ;; Check slippage protection
          (asserts! (>= amount-out min-amount-out) err-slippage-too-high)
          (asserts! (< amount-out reserve-b) err-insufficient-liquidity)
          
          ;; Execute swap
          (try! (stx-transfer? amount-in trader (as-contract tx-sender)))
          (try! (as-contract (stx-transfer? amount-out tx-sender trader)))
          
          ;; Update reserves
          (var-set reserve-token-a (+ reserve-a amount-in))
          (var-set reserve-token-b (- reserve-b amount-out))
          
          ;; Verify constant product formula (k should not decrease)
          (let ((new-k (* (var-get reserve-token-a) (var-get reserve-token-b)))
                (old-k (* reserve-a reserve-b)))
            (asserts! (>= new-k old-k) err-insufficient-liquidity))
          
          (ok amount-out))))))

;; Read-only functions
(define-read-only (get-reserves)
  (ok {
    reserve-a: (var-get reserve-token-a),
    reserve-b: (var-get reserve-token-b)
  }))

(define-read-only (get-lp-token-supply)
  (ok (var-get total-lp-supply)))

(define-read-only (calculate-swap-amount (amount-in uint) (reserve-in uint) (reserve-out uint))
  (let ((fee-adjusted (- fee-denominator trading-fee))
        (amount-in-with-fee (* amount-in fee-adjusted))
        (numerator (* amount-in-with-fee reserve-out))
        (denominator (+ (* reserve-in fee-denominator) amount-in-with-fee)))
    (ok (/ numerator denominator))))

(define-read-only (get-trading-fee)
  (ok trading-fee))

(define-read-only (get-lp-balance (account principal))
  (ok (ft-get-balance lp-token account)))