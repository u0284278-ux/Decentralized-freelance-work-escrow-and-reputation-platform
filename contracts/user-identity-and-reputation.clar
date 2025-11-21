;; title: user-identity-and-reputation
;; summary: Manages user profiles, credentials, and reputation scores.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_USER_EXISTS u101)
(define-constant ERR_USER_UNKNOWN u102)

(define-data-var next-user-id uint u1)

(define-map users
  { id: uint }
  { owner: principal,
    handle: (string-ascii 32),
    display-name: (string-ascii 64),
    bio: (string-ascii 140),
    active: bool,
    completed-jobs: uint,
    disputed-jobs: uint,
    reputation: int })

(define-map handle-to-user
  { handle: (string-ascii 32) }
  { id: uint })

(define-map credentials
  { user-id: uint, label: (string-ascii 32) }
  { value: (string-ascii 140) })

(define-public (register-user
    (handle (string-ascii 32))
    (display-name (string-ascii 64))
    (bio (string-ascii 140)))
  (if (is-some (map-get? handle-to-user { handle: handle }))
      (err ERR_USER_EXISTS)
      (let ((uid (var-get next-user-id)))
        (begin
          (map-set users
            { id: uid }
            { owner: tx-sender,
              handle: handle,
              display-name: display-name,
              bio: bio,
              active: true,
              completed-jobs: u0,
              disputed-jobs: u0,
              reputation: 0 })
          (map-set handle-to-user { handle: handle } { id: uid })
          (var-set next-user-id (+ uid u1))
          (ok uid)))))

(define-public (update-profile
    (user-id uint)
    (display-name (string-ascii 64))
    (bio (string-ascii 140)))
  (match (map-get? users { id: user-id })
    user
    (if (not (is-eq (get owner user) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set users
            { id: user-id }
            { owner: (get owner user),
              handle: (get handle user),
              display-name: display-name,
              bio: bio,
              active: (get active user),
              completed-jobs: (get completed-jobs user),
              disputed-jobs: (get disputed-jobs user),
              reputation: (get reputation user) })
          (ok true)))
    (err ERR_USER_UNKNOWN)))

(define-public (set-active
    (user-id uint)
    (active bool))
  (match (map-get? users { id: user-id })
    user
    (if (not (is-eq (get owner user) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set users
            { id: user-id }
            { owner: (get owner user),
              handle: (get handle user),
              display-name: (get display-name user),
              bio: (get bio user),
              active: active,
              completed-jobs: (get completed-jobs user),
              disputed-jobs: (get disputed-jobs user),
              reputation: (get reputation user) })
          (ok true)))
    (err ERR_USER_UNKNOWN)))

(define-public (add-credential
    (user-id uint)
    (label (string-ascii 32))
    (value (string-ascii 140)))
  (match (map-get? users { id: user-id })
    user
    (if (not (is-eq (get owner user) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set credentials
            { user-id: user-id, label: label }
            { value: value })
          (ok true)))
    (err ERR_USER_UNKNOWN)))

(define-public (record-completed-job (user-id uint))
  (match (map-get? users { id: user-id })
    user
    (let
      ((new-completed (+ (get completed-jobs user) u1))
       (new-disputed (get disputed-jobs user))
       (new-rep (- (* 10 (to-int (+ (get completed-jobs user) u1)))
                   (* 20 (to-int (get disputed-jobs user))))))
      (begin
        (map-set users
          { id: user-id }
          { owner: (get owner user),
            handle: (get handle user),
            display-name: (get display-name user),
            bio: (get bio user),
            active: (get active user),
            completed-jobs: new-completed,
            disputed-jobs: new-disputed,
            reputation: new-rep })
        (ok true)))
    (err ERR_USER_UNKNOWN)))

(define-public (record-dispute-outcome
    (user-id uint)
    (penalize bool))
  (match (map-get? users { id: user-id })
    user
    (let
      ((new-completed (get completed-jobs user))
       (new-disputed (if penalize
                          (+ (get disputed-jobs user) u1)
                          (get disputed-jobs user)))
       (new-rep (- (* 10 (to-int (get completed-jobs user)))
                   (* 20 (to-int (if penalize
                                       (+ (get disputed-jobs user) u1)
                                       (get disputed-jobs user)))))))
      (begin
        (map-set users
          { id: user-id }
          { owner: (get owner user),
            handle: (get handle user),
            display-name: (get display-name user),
            bio: (get bio user),
            active: (get active user),
            completed-jobs: new-completed,
            disputed-jobs: new-disputed,
            reputation: new-rep })
        (ok true)))
    (err ERR_USER_UNKNOWN)))

(define-read-only (get-user (user-id uint))
  (map-get? users { id: user-id }))

(define-read-only (get-user-by-handle (handle (string-ascii 32)))
  (match (map-get? handle-to-user { handle: handle })
    entry (map-get? users { id: (get id entry) })
    none))

(define-read-only (get-reputation (user-id uint))
  (match (map-get? users { id: user-id })
    user (get reputation user)
    0))

