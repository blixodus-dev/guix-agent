(define-module (agent packages cli)
  #:use-module (agent packages python-xyz)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix build-system pyproject)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages musl)
  #:use-module (gnu packages build-tools)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages markup)
  #:use-module (gnu packages protobuf)
  #:use-module (gnu packages python-build)
  #:use-module (gnu packages python-compression)
  #:use-module (gnu packages python-crypto)
  #:use-module (gnu packages python-web)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages time)
  #:use-module (gnu packages tree-sitter)
  #:use-module (gnu packages version-control))

(define-public vibe-cli
  (package
    (name "vibe-cli")
    (version "3.2.7")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/mistralai/mistral-vibe")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "05b2ipm3v2716ly6581351s55x8pfwspjb6qjm5bphc11an8bdmf"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-agent-client-protocol
                             python-annotated-types
                             python-anyio
                             python-attrs
                             python-authlib
                             python-beautifulsoup4
                             python-brotli
                             python-cachetools
                             python-certifi
                             python-cffi
                             python-charset-normalizer
                             python-click
                             python-croniter
                             python-cryptography
                             python-eval-type-backport
                             python-filelock
                             python-gitdb
                             python-gitpython
                             python-giturlparse
                             python-google-auth
                             python-googleapis-common-protos
                             python-h11
                             python-httpcore
                             python-httpcore2
                             python-httpx
                             python-httpx2
                             python-humanize
                             python-idna
                             python-jaraco-classes
                             python-jaraco-context
                             python-jaraco-functools
                             python-jeepney
                             python-joserfc
                             python-jsonpatch
                             python-jsonpath
                             python-jsonpointer
                             python-jsonschema
                             python-jsonschema-specifications
                             python-keyring
                             python-markdownify
                             python-mcp
                             python-mcp-types
                             python-miniaudio
                             python-mistralai
                             python-mistralai-otel-observability
                             python-mistralai-vibe-harness
                             python-more-itertools
                             python-opentelemetry-api
                             python-opentelemetry-exporter-http-transport
                             python-opentelemetry-exporter-otlp-common
                             python-opentelemetry-exporter-otlp-proto-common
                             python-opentelemetry-exporter-otlp-proto-http
                             python-opentelemetry-proto
                             python-opentelemetry-sdk
                             python-opentelemetry-semantic-conventions
                             python-packaging
                             python-pexpect
                             python-protobuf-6
                             python-ptyprocess
                             python-pyasn1
                             python-pyasn1-modules
                             python-pycparser
                             python-pydantic
                             python-pydantic-core
                             python-pydantic-settings
                             python-pyjwt
                             python-dateutil
                             python-dotenv
                             python-multipart
                             python-pyyaml
                             python-referencing
                             python-requests
                             python-rfc8785
                             python-rpds-py
                             python-secretstorage
                             python-sentry-sdk
                             python-setproctitle
                             python-six
                             python-smmap
                             python-socksio
                             python-soupsieve
                             python-sse-starlette
                             python-starlette
                             python-structlog
                             python-tenacity
                             python-tomlkit
                             python-tree-sitter
                             python-tree-sitter-bash
                             python-truststore
                             python-typing-extensions
                             python-typing-inspection
                             python-urllib3
                             python-uuid-utils
                             python-uvicorn
                             python-watchfiles
                             python-websockets))
    (native-inputs (list maturin))
    (home-page "https://github.com/mistralai/mistral-vibe")
    (synopsis "Minimal CLI coding agent by Mistral")
    (description "Minimal CLI coding agent by Mistral.")
    (license #f)))

(define-public codex-cli
  (package
    (name "codex-cli")
    (version "0.179.0")
    (source
     (origin
       (method url-fetch)
       (uri
        (string-append
         "https://github.com/openai/codex/releases/download/"
         "rust-v" version "/"
         "codex-package-x86_64-unknown-linux-musl.tar.gz"))
       (file-name
        (string-append name "-" version ".tar.gz"))
       (sha256
        (base32
         "1kxk3v7p6whkyfvfmzfivzb0xkvg1f7zp1k9qda6v6wra88xsns1"))))
    (build-system copy-build-system)
    (supported-systems '("x86_64-linux"))
    (arguments
     (list
      #:install-plan
      #~'(("bin" "bin")
          ("codex-path" "codex-path")
          ("codex-resources" "codex-resources")
          ("codex-package.json" "codex-package.json"))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (invoke "tar" "xzf" source)))

          ;; The voice helper is dynamically linked against glibc.
          (add-before 'install 'patch-voice-interpreter
            (lambda* (#:key inputs #:allow-other-keys)
              (invoke "patchelf"
                      "--set-interpreter"
                      (search-input-file
                       inputs "/lib/ld-linux-x86-64.so.2")
                      "codex-resources/voice/bin/codex-voice-host")))

          (add-after 'install 'check-codex
            (lambda _
              (setenv "HOME" (getcwd))
              (setenv "CODEX_HOME"
                      (string-append (getcwd) "/.codex"))
              (mkdir-p (getenv "CODEX_HOME"))
              (invoke (string-append #$output "/bin/codex")
                      "--version")
              (invoke (string-append #$output "/codex-path/rg")
                      "--version")
              (invoke (string-append #$output "/codex-resources/bwrap")
                      "--version"))))))
    (native-inputs
     (list patchelf))
    (inputs
     (list glibc))
    (home-page "https://github.com/openai/codex")
    (synopsis "OpenAI Codex command-line coding agent")
    (description
     "Codex is a terminal-based AI coding agent capable of reading,
editing and executing code.  This package provides the official
precompiled Linux distribution, including its execution server,
sandbox, search tools and supporting resources.")
    (license license:asl2.0)))

(define-public claude-code-cli
  (package
    (name "claude-code-cli")
    (version "2.1.353")
    ;; Check linux-x64-musl in VERSION/manifest.json when updating.
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://downloads.claude.ai/claude-code-releases/"
                           version "/linux-x64-musl/claude"))
       (file-name (string-append "claude-" version))
       (sha256
        (base32 "10j45a26axr5w1543fprn0lyyjrgpfp4nspfw8sgldxkj85yrn69"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list patchelf))
    (inputs (list musl))
    (arguments
     '(#:strip-binaries? #f
       ;; musl's loader provides libc itself. Test by running the executable.
       #:validate-runpath? #f
       #:install-plan '(("claude" "bin/claude"))
       #:phases
       (modify-phases %standard-phases
         (replace 'unpack
           (lambda* (#:key source inputs #:allow-other-keys)
             (copy-file source "claude")
             (chmod "claude" #o755)
             (invoke "patchelf" "--set-interpreter"
                     (search-input-file inputs "/lib/ld-musl-x86_64.so.1")
                     "claude")))
         (add-after 'install 'check-version
           (lambda* (#:key outputs #:allow-other-keys)
             (setenv "HOME" (getcwd))
             (invoke (string-append (assoc-ref outputs "out") "/bin/claude")
                     "--version"))))))
    (home-page "https://code.claude.com/")
    (synopsis "Anthropic's coding assistant for the terminal")
    (description
     "Claude Code provides the @command{claude} command to explore a
codebase, edit files and run commands from the terminal.")
    ;; Proprietary. See https://github.com/anthropics/claude-code/blob/main/LICENSE.md
    (license #f)))

(define-public antigravity-cli
  (package
    (name "antigravity-cli")
    ;; Keep the build ID in version so guix refresh updates the entire path.
    (version "1.6.2-6330288968695808")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://storage.googleapis.com/antigravity-public/antigravity-cli/"
             version "/linux-x64-musl/cli_linux_x64_musl.tar.gz"))
       (sha256
        (base32 "121cp6mvpmlw3bfbv6sqi9jhkls6axz6v7f3jwpb868h2nzn296g"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (arguments
     '(#:strip-binaries? #f
       #:phases
       (modify-phases %standard-phases
         (add-after 'install 'check-version
           (lambda* (#:key outputs #:allow-other-keys)
             (setenv "HOME" (getcwd))
             (invoke (string-append (assoc-ref outputs "out") "/bin/agy")
                     "--version"))))
       #:install-plan '(("antigravity" "bin/agy"))))
    (home-page "https://antigravity.google/")
    (synopsis "Google Antigravity coding agent for the terminal")
    (description
     "The @command{agy} command runs Google Antigravity in a terminal
to help inspect code, edit files and run commands.")
    (license #f))) ; Proprietary Google binary.
