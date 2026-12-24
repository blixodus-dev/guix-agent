(define-module (agent packages cli antigravity)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:))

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
