(define-module (agent packages cli claude)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages musl))

(define-public claude-code-cli
  (package
    (name "claude-code-cli")
    (version "2.1.358")
    ;; Check linux-x64-musl in VERSION/manifest.json when updating.
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://downloads.claude.ai/claude-code-releases/"
                           version "/linux-x64-musl/claude"))
       (file-name (string-append "claude-" version))
       (sha256
        (base32 "1b63qk9hx9p9ax0bc38k5qqi1bbzaq3sdx1rrllf3kxij155fk7g"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list patchelf))
    (inputs (list musl))
    (propagated-inputs (list bash))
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
