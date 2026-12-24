(define-module (agent packages cli antigravity)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash))

(define-public antigravity-cli
  (package
    (name "antigravity-cli")
    ;; Keep the build ID in version so guix refresh updates the entire path.
    (version "1.6.5-6498778992214016")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://storage.googleapis.com/antigravity-public/antigravity-cli/"
             version "/linux-x64/cli_linux_x64.tar.gz"))
       (sha256
        (base32 "0cjj7qhnw6z5wkjlp97cc9g2ccbq7pv8c3f6xk9q254vng3ajh84"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (inputs (list bash-minimal glibc))
    (arguments
     '(#:strip-binaries? #f
       ;; The bundled binary is run through glibc's loader by the wrapper.
       #:validate-runpath? #f
       #:phases
       (modify-phases %standard-phases
         (add-after 'install 'wrap-executable
           (lambda* (#:key inputs outputs #:allow-other-keys)
             (let* ((out (assoc-ref outputs "out"))
                    (binary (string-append out "/libexec/antigravity/antigravity"))
                    (wrapper (string-append out "/bin/agy")))
               (mkdir-p (string-append out "/bin"))
               ;; Patchelf corrupts this Bun binary; invoke it through glibc's
               ;; loader instead.
               (call-with-output-file wrapper
                 (lambda (port)
                   (display (string-append
                             "#!" (search-input-file inputs "/bin/bash")
                             "\nexec "
                             (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                             " --library-path "
                             (string-append (assoc-ref inputs "glibc") "/lib")
                             " " binary " \"$@\"\n")
                            port)))
               (chmod wrapper #o755))))
         (add-after 'wrap-executable 'check-version
           (lambda* (#:key outputs #:allow-other-keys)
             (setenv "HOME" (getcwd))
             (invoke (string-append (assoc-ref outputs "out") "/bin/agy")
                     "--version"))))
       #:install-plan '(("antigravity" "libexec/antigravity/antigravity"))))
    (home-page "https://antigravity.google/")
    (synopsis "Google Antigravity coding agent for the terminal")
    (description
     "The @command{agy} command runs Google Antigravity in a terminal
to help inspect code, edit files and run commands.")
    (license #f))) ; Proprietary Google binary.
