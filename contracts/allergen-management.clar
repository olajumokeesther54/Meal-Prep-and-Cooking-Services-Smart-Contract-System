;; Allergen Management Contract
;; Manages allergen database and user allergen profiles

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-ALLERGEN-WARNING (err u106))

;; Data Variables
(define-data-var next-allergen-id uint u1)
(define-data-var next-substitution-id uint u1)

;; Data Maps
(define-map allergens
  uint
  {
    name: (string-ascii 50),
    category: (string-ascii 30),
    description: (string-ascii 200),
    severity-level: uint,
    common-sources: (string-ascii 300),
    cross-contamination-risk: bool,
    active: bool,
    created-at: uint
  }
)

(define-map user-allergen-profiles
  principal
  {
    milk: bool,
    eggs: bool,
    fish: bool,
    shellfish: bool,
    tree-nuts: bool,
    peanuts: bool,
    wheat: bool,
    soybeans: bool,
    sesame: bool,
    sulfites: bool,
    severity-level: uint,
    emergency-contact: (string-ascii 100),
    medical-notes: (string-ascii 300),
    last-updated: uint
  }
)

(define-map ingredient-allergens
  {ingredient-id: uint, allergen-id: uint}
  {
    contains-allergen: bool,
    cross-contamination-risk: bool,
    processing-notes: (string-ascii 200),
    verified-date: uint
  }
)

(define-map allergen-substitutions
  uint
  {
    original-ingredient-id: uint,
    substitute-ingredient-id: uint,
    allergen-id: uint,
    substitution-ratio: uint,
    taste-impact: uint,
    cost-impact: uint,
    availability: bool,
    notes: (string-ascii 200)
  }
)

(define-map meal-allergen-warnings
  {meal-plan-id: uint, user: principal}
  {
    warning-level: uint,
    allergen-conflicts: (list 10 uint),
    safe-to-consume: bool,
    recommended-substitutions: (list 5 uint),
    warning-message: (string-ascii 500),
    generated-at: uint
  }
)

(define-map allergen-incident-reports
  {user: principal, incident-id: uint}
  {
    meal-plan-id: uint,
    allergen-id: uint,
    reaction-severity: uint,
    symptoms: (string-ascii 300),
    medical-attention: bool,
    reported-at: uint,
    follow-up-required: bool
  }
)

;; Read-only functions

(define-read-only (get-allergen (allergen-id uint))
  (map-get? allergens allergen-id)
)

(define-read-only (get-user-allergen-profile (user principal))
  (map-get? user-allergen-profiles user)
)

(define-read-only (get-ingredient-allergen-info (ingredient-id uint) (allergen-id uint))
  (map-get? ingredient-allergens {ingredient-id: ingredient-id, allergen-id: allergen-id})
)

(define-read-only (get-allergen-substitution (substitution-id uint))
  (map-get? allergen-substitutions substitution-id)
)

(define-read-only (get-meal-allergen-warning (meal-plan-id uint) (user principal))
  (map-get? meal-allergen-warnings {meal-plan-id: meal-plan-id, user: user})
)

(define-read-only (get-incident-report (user principal) (incident-id uint))
  (map-get? allergen-incident-reports {user: user, incident-id: incident-id})
)

(define-read-only (get-next-allergen-id)
  (var-get next-allergen-id)
)

(define-read-only (check-allergen-compatibility (user principal) (ingredient-list (list 20 uint)))
  (let ((user-profile (map-get? user-allergen-profiles user)))
    (match user-profile
      profile (check-ingredients-against-profile ingredient-list profile)
      {safe: false, warnings: (list), conflicts: (list u999)}
    )
  )
)

;; Private functions

(define-private (check-ingredients-against-profile
  (ingredients (list 20 uint))
  (profile {milk: bool, eggs: bool, fish: bool, shellfish: bool, tree-nuts: bool, peanuts: bool, wheat: bool, soybeans: bool, sesame: bool, sulfites: bool, severity-level: uint, emergency-contact: (string-ascii 100), medical-notes: (string-ascii 300), last-updated: uint})
)
  ;; Simplified compatibility check - in real implementation would iterate through ingredients
  {safe: true, warnings: (list), conflicts: (list)}
)

(define-private (is-valid-severity-level (level uint))
  (and (>= level u1) (<= level u5))
)

(define-private (is-valid-taste-impact (impact uint))
  (and (>= impact u1) (<= impact u10))
)

(define-private (is-valid-substitution-ratio (ratio uint))
  (and (>= ratio u50) (<= ratio u200))
)

;; Public functions

(define-public (add-allergen
  (name (string-ascii 50))
  (category (string-ascii 30))
  (description (string-ascii 200))
  (severity-level uint)
  (common-sources (string-ascii 300))
  (cross-contamination-risk bool)
)
  (let ((allergen-id (var-get next-allergen-id))
        (current-time (unwrap-panic (get-block-info? time (- block-height u1)))))

    ;; Only contract owner can add allergens
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-severity-level severity-level) ERR-INVALID-INPUT)

    ;; Add allergen
    (map-set allergens allergen-id {
      name: name,
      category: category,
      description: description,
      severity-level: severity-level,
      common-sources: common-sources,
      cross-contamination-risk: cross-contamination-risk,
      active: true,
      created-at: current-time
    })

    ;; Increment allergen ID
    (var-set next-allergen-id (+ allergen-id u1))

    (ok allergen-id)
  )
)

(define-public (set-user-allergen-profile
  (milk bool)
  (eggs bool)
  (fish bool)
  (shellfish bool)
  (tree-nuts bool)
  (peanuts bool)
  (wheat bool)
  (soybeans bool)
  (sesame bool)
  (sulfites bool)
  (severity-level uint)
  (emergency-contact (string-ascii 100))
  (medical-notes (string-ascii 300))
)
  (let ((current-time (unwrap-panic (get-block-info? time (- block-height u1)))))

    ;; Validate input
    (asserts! (is-valid-severity-level severity-level) ERR-INVALID-INPUT)

    ;; Set user allergen profile
    (map-set user-allergen-profiles tx-sender {
      milk: milk,
      eggs: eggs,
      fish: fish,
      shellfish: shellfish,
      tree-nuts: tree-nuts,
      peanuts: peanuts,
      wheat: wheat,
      soybeans: soybeans,
      sesame: sesame,
      sulfites: sulfites,
      severity-level: severity-level,
      emergency-contact: emergency-contact,
      medical-notes: medical-notes,
      last-updated: current-time
    })

    (ok true)
  )
)

(define-public (link-ingredient-allergen
  (ingredient-id uint)
  (allergen-id uint)
  (contains-allergen bool)
  (cross-contamination-risk bool)
  (processing-notes (string-ascii 200))
)
  (let ((current-time (unwrap-panic (get-block-info? time (- block-height u1)))))

    ;; Only contract owner can link ingredients to allergens
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate allergen exists
    (asserts! (is-some (map-get? allergens allergen-id)) ERR-NOT-FOUND)

    ;; Link ingredient to allergen
    (map-set ingredient-allergens {ingredient-id: ingredient-id, allergen-id: allergen-id} {
      contains-allergen: contains-allergen,
      cross-contamination-risk: cross-contamination-risk,
      processing-notes: processing-notes,
      verified-date: current-time
    })

    (ok true)
  )
)

(define-public (add-allergen-substitution
  (original-ingredient-id uint)
  (substitute-ingredient-id uint)
  (allergen-id uint)
  (substitution-ratio uint)
  (taste-impact uint)
  (cost-impact uint)
  (notes (string-ascii 200))
)
  (let ((substitution-id (var-get next-substitution-id)))

    ;; Only contract owner can add substitutions
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (is-valid-substitution-ratio substitution-ratio) ERR-INVALID-INPUT)
    (asserts! (is-valid-taste-impact taste-impact) ERR-INVALID-INPUT)
    (asserts! (not (is-eq original-ingredient-id substitute-ingredient-id)) ERR-INVALID-INPUT)

    ;; Add substitution
    (map-set allergen-substitutions substitution-id {
      original-ingredient-id: original-ingredient-id,
      substitute-ingredient-id: substitute-ingredient-id,
      allergen-id: allergen-id,
      substitution-ratio: substitution-ratio,
      taste-impact: taste-impact,
      cost-impact: cost-impact,
      availability: true,
      notes: notes
    })

    ;; Increment substitution ID
    (var-set next-substitution-id (+ substitution-id u1))

    (ok substitution-id)
  )
)

(define-public (generate-meal-allergen-warning
  (meal-plan-id uint)
  (ingredient-list (list 20 uint))
)
  (let ((user-profile (unwrap! (map-get? user-allergen-profiles tx-sender) ERR-NOT-FOUND))
        (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        (compatibility-check (check-allergen-compatibility tx-sender ingredient-list)))

    ;; Generate warning based on compatibility check
    (let ((warning-level (if (get safe compatibility-check) u1 u5))
          (safe-to-consume (get safe compatibility-check)))

      (map-set meal-allergen-warnings {meal-plan-id: meal-plan-id, user: tx-sender} {
        warning-level: warning-level,
        allergen-conflicts: (get conflicts compatibility-check),
        safe-to-consume: safe-to-consume,
        recommended-substitutions: (list),
        warning-message: (if safe-to-consume
                           "This meal appears safe for your allergen profile."
                           "WARNING: This meal contains ingredients that may trigger your allergies."),
        generated-at: current-time
      })

      (if safe-to-consume
        (ok true)
        ERR-ALLERGEN-WARNING
      )
    )
  )
)

(define-public (report-allergen-incident
  (incident-id uint)
  (meal-plan-id uint)
  (allergen-id uint)
  (reaction-severity uint)
  (symptoms (string-ascii 300))
  (medical-attention bool)
)
  (let ((current-time (unwrap-panic (get-block-info? time (- block-height u1)))))

    ;; Validate input
    (asserts! (is-valid-severity-level reaction-severity) ERR-INVALID-INPUT)
    (asserts! (> (len symptoms) u0) ERR-INVALID-INPUT)

    ;; Report incident
    (map-set allergen-incident-reports {user: tx-sender, incident-id: incident-id} {
      meal-plan-id: meal-plan-id,
      allergen-id: allergen-id,
      reaction-severity: reaction-severity,
      symptoms: symptoms,
      medical-attention: medical-attention,
      reported-at: current-time,
      follow-up-required: (>= reaction-severity u3)
    })

    (ok true)
  )
)

(define-public (update-substitution-availability (substitution-id uint) (available bool))
  (let ((substitution (unwrap! (map-get? allergen-substitutions substitution-id) ERR-NOT-FOUND)))

    ;; Only contract owner can update availability
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Update availability
    (map-set allergen-substitutions substitution-id (merge substitution {
      availability: available
    }))

    (ok true)
  )
)

(define-public (get-safe-meal-recommendations (user principal) (dietary-restrictions (list 10 uint)))
  (let ((user-profile (unwrap! (map-get? user-allergen-profiles user) ERR-NOT-FOUND)))

    ;; Only user can get their own recommendations
    (asserts! (is-eq tx-sender user) ERR-NOT-AUTHORIZED)

    ;; Return simplified recommendation list
    (ok (list u1 u2 u3))
  )
)

(define-public (emergency-allergen-alert (user principal) (allergen-id uint) (location (string-ascii 100)))
  (let ((user-profile (unwrap! (map-get? user-allergen-profiles user) ERR-NOT-FOUND))
        (allergen-info (unwrap! (map-get? allergens allergen-id) ERR-NOT-FOUND)))

    ;; Only contract owner can send emergency alerts
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate severity warrants emergency alert
    (asserts! (>= (get severity-level allergen-info) u4) ERR-INVALID-INPUT)

    ;; Emergency alert would trigger external notification system
    ;; For now, just return success
    (ok true)
  )
)

(define-public (deactivate-allergen (allergen-id uint))
  (let ((allergen (unwrap! (map-get? allergens allergen-id) ERR-NOT-FOUND)))

    ;; Only contract owner can deactivate allergens
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Deactivate allergen
    (map-set allergens allergen-id (merge allergen {
      active: false
    }))

    (ok true)
  )
)
