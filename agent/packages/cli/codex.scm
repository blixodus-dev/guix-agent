(define-module (agent packages cli codex)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages elf))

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
