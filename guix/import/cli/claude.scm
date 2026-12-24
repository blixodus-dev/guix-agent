(define-module (guix import cli claude)
  #:use-module (guix import cli common)
  #:use-module (guix import json)
  #:use-module ((guix import utils) #:select (find-version))
  #:use-module (guix packages)
  #:use-module (guix upstream)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-2))

(define %claude-base
  "https://downloads.claude.ai/claude-code-releases/")

(define* (import-claude-release package #:key version partial-version?)
  (and-let* ((manifest (fetch-manifest %claude-base
                                       (and (not partial-version?) version)))
             (release (assoc-ref manifest "version"))
             ((find-version (list release) version partial-version?))
             (platforms (assoc-ref manifest "platforms"))
             (asset (assoc-ref platforms "linux-x64-musl"))
             ((equal? "claude" (assoc-ref asset "binary")))
             (url (string-append %claude-base release "/linux-x64-musl/claude")))
    (upstream-source
     (package (package-name package))
     (version release)
     (urls (list url)))))

(define-public %claude-code-cli-updater
  (upstream-updater
   (name 'claude-code-cli)
   (description "Refresh Claude Code from Anthropic's release manifest")
   (pred (binary-package? "claude-code-cli" %claude-base))
   (import import-claude-release)))
