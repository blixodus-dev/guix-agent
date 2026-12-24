(define-module (guix import cli antigravity)
  #:use-module (guix import cli common)
  #:use-module (guix import json)
  #:use-module ((guix import utils) #:select (find-version))
  #:use-module (guix packages)
  #:use-module (guix upstream)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-2))

(define %antigravity-base
  "https://storage.googleapis.com/antigravity-public/antigravity-cli/")

(define* (import-antigravity-release package #:key version partial-version?)
  ;; The manifest uses the release number.  The archive path and Guix
  ;; version also include the numeric build ID.
  (define archive-path
    "/linux-x64-musl/cli_linux_x64_musl.tar.gz")
  (define requested-release
    (and version (not partial-version?) (car (string-split version #\-))))
  (and-let* ((manifest (fetch-manifest %antigravity-base requested-release))
             (release (assoc-ref manifest "version"))
             (platforms (assoc-ref manifest "platforms"))
             (asset (assoc-ref platforms "linux-x64-musl"))
             (url (assoc-ref asset "url"))
             (build-version (basename (dirname (dirname url))))
             ((string-match (string-append "^" (regexp-quote release) "-[0-9]+$")
                            build-version))
             ((equal? url (string-append %antigravity-base
                                         build-version archive-path)))
             ((or (equal? version release)
                  (find-version (list build-version) version partial-version?))))
    (upstream-source
     (package (package-name package))
     (version build-version)
     (urls (list url)))))

(define-public %antigravity-cli-updater
  (upstream-updater
   (name 'antigravity-cli)
   (description "Refresh Antigravity CLI from Google's release manifest")
   (pred (binary-package? "antigravity-cli" %antigravity-base))
   (import import-antigravity-release)))
