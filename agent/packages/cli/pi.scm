(define-module (agent packages cli pi)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages rust-apps))

(define-public pi-cli
  (package
    (name "pi-cli")
    (version "1.11.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/earendil-works/pi/releases/download/v"
             version "/pi-linux-x64.tar.gz"))
       (sha256
        (base32 "1fmnpk9gfcgwnylhhirl3yzp49r6m5z24zjqc25s1v1k5agjyzil"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (native-inputs (list tar))
    (inputs (list bash-minimal fd glibc tar))
    (arguments
     (list
      #:strip-binaries? #f
      #:validate-runpath? #f
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (invoke "tar" "xzf" source)))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((libexec (string-append #$output "/libexec/pi"))
                     (binary (string-append libexec "/pi"))
                     (bin (string-append #$output "/bin"))
                     (wrapper (string-append bin "/pi")))
                ;; The binary loads its bundled assets relative to itself.
                (copy-recursively "pi" libexec)
                (mkdir-p bin)
                ;; Run through glibc's loader; patchelf corrupts this Bun binary.
                ;; Pi expects fd and tar on PATH and tries to download fd when
                ;; it is missing, which does not work in a container.
                (call-with-output-file wrapper
                  (lambda (port)
                    (display (string-append
                              "#!" (search-input-file inputs "/bin/bash")
                              "\nexport PATH=\""
                              #$(file-append fd "/bin") ":"
                              #$(file-append tar "/bin")
                              ":$PATH\"\n"
                              "exec "
                              (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                              " --library-path " #$glibc "/lib "
                              binary " \"$@\"\n")
                             port)))
                (chmod wrapper #o755))))
          (add-after 'install 'check-pi
            (lambda _
              (setenv "HOME" (getcwd))
              (invoke (string-append #$output "/bin/pi")
                      "--version"))))))
    (home-page "https://pi.dev/")
    (synopsis "Minimal, extensible AI coding agent for the terminal")
    (description
     "Pi is a minimal, extensible agent harness for the terminal.  This
package provides the official prebuilt Linux distribution.")
    (license license:expat)))
