;; medikey.clar
;; A simple Clarity smart contract for patient-controlled medical data

(define-data-var records (map principal (string-ascii 256))) ;; patient → data URI/hash
(define-map access-control ((patient principal) (grantee principal)) bool)

;; -----------------------------
;; Set or update medical record
;; Only the patient can set their own data pointer
;; -----------------------------
(define-public (set-record (data-uri (string-ascii 256)))
  (begin
    (map-set records {key tx-sender} data-uri)
    (ok "Record updated")))

;; -----------------------------
;; Grant access to a provider/researcher
;; -----------------------------
(define-public (grant-access (grantee principal))
  (begin
    (map-set access-control {patient: tx-sender, grantee: grantee} true)
    (ok "Access granted")))

;; -----------------------------
;; Revoke access
;; -----------------------------
(define-public (revoke-access (grantee principal))
  (begin
    (map-delete access-control {patient: tx-sender, grantee: grantee})
    (ok "Access revoked")))

;; -----------------------------
;; Read record (if allowed)
;; -----------------------------
(define-read-only (get-record (patient principal))
  (if (or (is-eq tx-sender patient)
          (default-to false (map-get? access-control {patient: patient, grantee: tx-sender})))
      (ok (default-to "" (map-get? records {key patient})))
      (err "Access denied")))

