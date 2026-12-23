(define-module (agent packages cli)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages musl))

(define-public vibe-app-server
  (package
    (name "vibe-app-server")
    (version "3.2.9")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/mistralai/mistral-vibe/releases/download/v"
             version "/vibe-app-server-linux-x86_64-" version ".zip"))
       (sha256
        (base32 "1xvl5wdqkfn4ypabyi1brmzhhs8d1vi1jb6nzphdp67xsk4py1hc"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list patchelf unzip))
    (inputs (list glibc zlib))
    (arguments
     (list
      ;; PyInstaller loads its private libraries relative to the executable.
      #:strip-binaries? #f
      #:validate-runpath? #f
      #:phases
      #~(modify-phases %standard-phases
          (delete 'unpack)
          (replace 'install
            (lambda* (#:key source inputs #:allow-other-keys)
              (let* ((dir (string-append #$output "/libexec/vibe"))
                     (server (string-append dir "/vibe-app-server")))
                (mkdir-p dir)
                (invoke "unzip" "-q" source "-d" dir)
                (chmod server #o755)
                (invoke "patchelf" "--set-interpreter"
                        (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                        "--set-rpath" (string-append #$glibc "/lib:" #$zlib "/lib")
                        server)
                (mkdir-p (string-append #$output "/bin"))
                (symlink server (string-append #$output "/bin/vibe-app-server"))))))))
    (properties '((upstream-name . "mistral-vibe")))
    (home-page "https://github.com/mistralai/mistral-vibe")
    (synopsis "Prebuilt Mistral Vibe application server")
    (description "This package provides the standalone app server for Mistral Vibe.")
    (license license:asl2.0)))

(define-public vibe-cli
  (package
    (name "vibe-cli")
    (version "3.2.9")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/mistralai/mistral-vibe/releases/download/v"
             version "/vibe-acp-linux-x86_64-" version ".zip"))
       (sha256
        (base32 "11n9s6ks1f8gad4fggmppyblaz7ryllsnyv8lay8wwpqn7ylnxwi"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list patchelf unzip))
    (inputs (list bash-minimal glibc vibe-app-server))
    (arguments
     (list
      #:strip-binaries? #f
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              ;; Only the Rust client is needed from the ACP bundle.
              (invoke "unzip" "-qj" source "_internal/vibe/_bin/vibe-rs")))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (unless (string=? #$version #$(package-version vibe-app-server))
                (error "Refresh vibe-cli and vibe-app-server together"))
              (let* ((bin (string-append #$output "/bin"))
                     (client (string-append bin "/vibe"))
                     (libexec (string-append #$vibe-app-server "/libexec/vibe"))
                     (server (string-append libexec "/vibe-app-server")))
                (mkdir-p bin)
                (copy-file "vibe-rs" client)
                (chmod client #o755)
                (invoke "patchelf" "--set-interpreter"
                        (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                        "--set-rpath" (string-append #$glibc "/lib:" libexec "/_internal")
                        client)
                (wrap-program client
                  `("VIBE_APP_SERVER_BIN" = (,server))
                  `("VIBE_INVOCATION_BIN" = (,client))))))
          (add-after 'install 'check-vibe
            (lambda _
              (define vibe (string-append #$output "/bin/vibe"))
              (setenv "HOME" (getcwd))
              (invoke vibe "--version")
              ;; This exercises the client/server handshake without an API key.
              (with-output-to-file "schema.json"
                (lambda () (invoke vibe "config" "schema"))))))))
    (properties '((upstream-name . "mistral-vibe")))
    (home-page "https://github.com/mistralai/mistral-vibe")
    (synopsis "Prebuilt Mistral Vibe terminal client and app server")
    (description
     "This package pairs the Rust Vibe client from Mistral's ACP distribution
with its standalone application server.")
    (license license:asl2.0)))

(define-public codex-cli
  (package
    (name "codex-cli")
    (version "0.180.0")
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
         "1chcnw8dqcxgpaknnpd2mncx925x1wsxgfv7wwc5lzdbjb1vrf1c"))))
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
    (version "2.1.357")
    ;; Check linux-x64-musl in VERSION/manifest.json when updating.
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://downloads.claude.ai/claude-code-releases/"
                           version "/linux-x64-musl/claude"))
       (file-name (string-append "claude-" version))
       (sha256
        (base32 "0y84pa7hs3sh8xnjrb3mf4bq0bm1j8a57268mwga1jnvhkq4gcvr"))))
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
