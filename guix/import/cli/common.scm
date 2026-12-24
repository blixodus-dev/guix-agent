(define-module (guix import cli common)
  #:use-module (guix http-client)
  #:use-module (guix import json)
  #:use-module ((guix import utils) #:select (find-version))
  #:use-module (guix packages)
  #:use-module (guix upstream)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-2)
  #:export (binary-package? fetch-manifest))

(define (binary-package? name base)
  (lambda (package)
    (let ((source (package-source package)))
      (and (string=? name (package-name package))
           (origin? source)
           (string? (origin-uri source))
           (string-prefix? base (origin-uri source))))))

(define (fetch-manifest base version)
  ;; Both vendors publish a plain-text latest version and a JSON manifest
  ;; per release.  Only exact requests can select an older release.
  (and-let* ((release (or version
                          (call-with-port
                              (http-fetch (string-append base "latest"))
                            read-line)))
             ((string? release))
             ((string-match "^[0-9]+[.][0-9]+[.][0-9]+$" release))
             (manifest (json-fetch (string-append base release "/manifest.json")))
             ((equal? release (assoc-ref manifest "version"))))
    manifest))
