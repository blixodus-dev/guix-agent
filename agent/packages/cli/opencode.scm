(define-module (agent packages cli opencode)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages elf))

(define-public opencode-cli
  (package
    (name "opencode-cli")
    (version "2.6.7")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/anomalyco/opencode/releases/download/v"
             version "/opencode-linux-x64.tar.gz"))
       (sha256
        (base32 "05vjm25hnx5ydnsz11h2zma55v3zcckq52d1wc9aqq0j3vrsi32j"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (arguments
     '(#:strip-binaries? #f
       #:validate-runpath? #f
       #:install-plan '(("opencode" "bin/opencode"))
       #:phases
       (modify-phases %standard-phases
         (replace 'unpack
           (lambda* (#:key source #:allow-other-keys)
             (invoke "tar" "xzf" source)))
         (add-after 'install 'fix-interpreter
           (lambda* (#:key inputs outputs #:allow-other-keys)
             (invoke "patchelf" "--set-interpreter"
                     (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                     (string-append (assoc-ref outputs "out")
                                    "/bin/opencode")))))))
    (native-inputs (list patchelf tar))
    (inputs (list glibc))
    (home-page "https://opencode.ai/")
    (synopsis "Open source AI coding agent for the terminal")
    (description
     "OpenCode is an open source AI coding agent that runs in the terminal.")
    (license license:expat)))
