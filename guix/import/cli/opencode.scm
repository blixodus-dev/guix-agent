(define-module (guix import cli opencode)
  #:use-module (guix import cli common)
  #:use-module (guix import json)
  #:use-module ((guix import utils) #:select (find-version))
  #:use-module (guix packages)
  #:use-module (guix upstream)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-2))

(define %opencode-base
  "https://github.com/anomalyco/opencode/releases/download/")

(define* (import-opencode-release package #:key version partial-version?)
  (define api "https://api.github.com/repos/anomalyco/opencode/releases/")
  ;; Partial versions (--target-version) only check the latest release.
  ;; Use opencode-cli=VERSION for an older exact version.
  (and-let* ((path (if (and version (not partial-version?))
                       (string-append "tags/v" version)
                       "latest"))
             (metadata (json-fetch (string-append api path)))
             ((not (assoc-ref metadata "prerelease")))
             ((not (assoc-ref metadata "draft")))
             (tag (assoc-ref metadata "tag_name"))
             (tag-match (string-match "^v([0-9]+[.][0-9]+[.][0-9]+)$" tag))
             (release (match:substring tag-match 1))
             ((find-version (list release) version partial-version?))
             (filename (basename (origin-uri (package-source package))))
             (assets (assoc-ref metadata "assets"))
             (asset (find (lambda (item)
                            (equal? filename (assoc-ref item "name")))
                          (vector->list assets)))
             (url (assoc-ref asset "browser_download_url")))
    (upstream-source
     (package (package-name package))
     (version release)
     (urls (list url)))))

(define-public %opencode-cli-updater
  (upstream-updater
   (name 'opencode-cli)
   (description "Refresh OpenCode CLI from GitHub releases")
   (pred (binary-package? "opencode-cli" %opencode-base))
   (import import-opencode-release)))
