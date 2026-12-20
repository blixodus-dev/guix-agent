(define-module (agent packages cli)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages musl))

(define-public codex-cli
  (package
    (name "codex-cli")
    (version "0.178.0")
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
         "0kd8fy9s60mp93qjfj0w612mvdcas9sz8wyj4a9nqj5s33b2cdj9"))))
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
    (version "2.1.352")
    ;; Check linux-x64-musl in VERSION/manifest.json when updating.
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://downloads.claude.ai/claude-code-releases/"
                           version "/linux-x64-musl/claude"))
       (file-name (string-append "claude-" version))
       (sha256
        (base32 "1jygqpjdwi5ga1s4xig77nawnn34p2d7f7qa8v97asb219az6jxb"))))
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
    (version "1.6.1-5833254750781440")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://storage.googleapis.com/antigravity-public/antigravity-cli/"
             version "/linux-x64-musl/cli_linux_x64_musl.tar.gz"))
       (sha256
        (base32 "1n49rzkfam584g753nx581dkrrpjkb181i04bnm9h4ab5gcj4nqf"))))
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
