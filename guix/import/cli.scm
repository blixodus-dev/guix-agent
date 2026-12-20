(define-module (guix import cli)
  #:use-module (guix http-client)
  #:use-module (guix import json)
  #:use-module ((guix import utils) #:select (find-version))
  #:use-module (guix packages)
  #:use-module (guix upstream)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-2))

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

(define %vibe-base
  "https://github.com/mistralai/mistral-vibe/releases/download/")

(define* (import-vibe-release package #:key version partial-version?)
  (define api "https://api.github.com/repos/mistralai/mistral-vibe/releases/")
  ;; Only offer releases that provide both halves of the Linux client.
  (define (bundle-url metadata release component)
    (let* ((filename (string-append "vibe-" component "-linux-x86_64-"
                                    release ".zip"))
           (url (string-append %vibe-base "v" release "/" filename)))
      (and (any (lambda (asset)
                  (equal? url (assoc-ref asset "browser_download_url")))
                (vector->list (assoc-ref metadata "assets")))
           url)))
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
             (client (bundle-url metadata release "acp"))
             (server (bundle-url metadata release "app-server"))
             (url (if (string=? (package-name package) "vibe-cli")
                      client server)))
    (upstream-source
     (package (package-name package))
     (version release)
     (urls (list url)))))

(define-public %vibe-cli-updater
  (upstream-updater
   (name 'vibe-cli)
   (description "Refresh the Mistral Vibe client and app server from GitHub releases")
   (pred (let ((client? (binary-package? "vibe-cli" %vibe-base))
               (server? (binary-package? "vibe-app-server" %vibe-base)))
           (lambda (package)
             (or (client? package) (server? package)))))
   (import import-vibe-release)))

(define %codex-base
  "https://github.com/openai/codex/releases/download/")

(define* (import-codex-release package #:key version partial-version?)
  (define api "https://api.github.com/repos/openai/codex/releases/")
  ;; Partial versions (--target-version) only check the latest release.
  ;; Use codex-cli=VERSION for an older exact version.
  (and-let* ((path (if (and version (not partial-version?))
                       (string-append "tags/rust-v" version)
                       "latest"))
             (metadata (json-fetch (string-append api path)))
             ((not (assoc-ref metadata "prerelease")))
             ((not (assoc-ref metadata "draft")))
             (tag (assoc-ref metadata "tag_name"))
             (tag-match (string-match "^rust-v([0-9]+[.][0-9]+[.][0-9]+)$" tag))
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

(define-public %codex-cli-updater
  (upstream-updater
   (name 'codex-cli)
   (description "Refresh the Codex CLI binary from GitHub releases")
   (pred (binary-package? "codex-cli" %codex-base))
   (import import-codex-release)))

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
