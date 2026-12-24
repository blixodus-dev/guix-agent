(define-module (agent packages cli omp)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages gcc))

(define-public omp-cli
  (package
    (name "omp-cli")
    (version "19.8.14")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/can1357/oh-my-pi/releases/download/v"
             version "/omp-linux-x64"))
       (sha256
        (base32 "0nkjd9y6718a9vpwaf963r5qr0k62w9a8d449ifgyq7fkfn3qf4i"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list patchelf))
    (inputs (list bash-minimal (list gcc "lib") glibc))
    (arguments
     '(#:strip-binaries? #f
       #:validate-runpath? #f
       #:install-plan '(("omp" "bin/omp"))
       #:phases
       (modify-phases %standard-phases
         (replace 'unpack
           (lambda* (#:key source inputs #:allow-other-keys)
             (copy-file source "omp")
             (chmod "omp" #o755)
             ;; Preserve Bun's embedded payload and dynamic version table.
             (invoke "patchelf" "--set-interpreter"
                     (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                     "omp")))
         (add-after 'install 'wrap-omp
           (lambda* (#:key inputs outputs #:allow-other-keys)
             (let ((omp (string-append (assoc-ref outputs "out") "/bin/omp"))
                   (gcc-lib (dirname
                             (search-input-file inputs "/lib/libstdc++.so.6"))))
               (wrap-program omp
                 #:sh (search-input-file inputs "/bin/bash")
                 `("OMP_NATIVE_LIBRARY_PATH" suffix (,gcc-lib)))
               (setenv "HOME" (getcwd))
               (invoke omp "--version")))))))
    (home-page "https://omp.sh/")
    (synopsis "Oh My Pi terminal coding agent")
    (description
     "Oh My Pi provides the @command{omp} terminal coding agent with built-in
tools for editing and searching code.  This package provides the official
prebuilt Linux distribution.")
    (license license:expat)))
