(define-module (agent packages cli pi)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages node)
  #:use-module (gnu packages nss)
  #:use-module (gnu packages rust-apps)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg))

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
    (native-inputs (list patchelf tar))
    (inputs (list bash-minimal fd git glibc libxcb node nss-certs ripgrep
                  tar wl-clipboard xclip xsel))
    (arguments
     (list
      #:strip-binaries? #f
      #:validate-runpath? #f
      #:modules '((guix build copy-build-system)
                  (guix build utils)
                  (ice-9 popen)
                  (ice-9 rdelim))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (invoke "tar" "xzf" source)))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((libexec (string-append #$output "/libexec/pi"))
                     (binary (string-append libexec "/pi"))
                     (native-module
                      (string-append
                       libexec
                       "/native/linux/prebuilds/linux-x64/linux-platform-x11.node"))
                     (bin (string-append #$output "/bin"))
                     (wrapper (string-append bin "/pi")))
                ;; The binary loads its bundled assets relative to itself.
                (copy-recursively "pi" libexec)
                ;; Patch only the interpreter.  Setting an RPATH with patchelf
                ;; corrupts this Bun binary.  The wrapper supplies the runtime
                ;; library path through LD_LIBRARY_PATH instead.
                (invoke "patchelf"
                        "--set-interpreter"
                        (search-input-file inputs "/lib/ld-linux-x86-64.so.2")
                        binary)
                ;; The clipboard helper is an ordinary shared object and can be
                ;; patched to find libxcb.
                (invoke "patchelf"
                        "--set-rpath"
                        (string-append #$(file-append libxcb "/lib") ":"
                                       #$(file-append glibc "/lib"))
                        native-module)
                (mkdir-p bin)
                ;; Pi expects fd, rg, tar, bash, git, npm, and clipboard tools on
                ;; PATH.  Prefer its bundled tools and append Node.js so shells
                ;; started by Pi keep the user's own node/npm first.
                (call-with-output-file wrapper
                  (lambda (port)
                    (display (string-append
                              "#!" (search-input-file inputs "/bin/bash")
                              "\nexport PATH=\""
                              #$(file-append fd "/bin") ":"
                              #$(file-append ripgrep "/bin") ":"
                              #$(file-append wl-clipboard "/bin") ":"
                              #$(file-append xclip "/bin") ":"
                              #$(file-append xsel "/bin") ":"
                              #$(file-append bash-minimal "/bin") ":"
                              #$(file-append tar "/bin") ":"
                              #$(file-append git "/bin") ":"
                              "$PATH:"
                              #$(file-append node "/bin")
                              "\"\n"
                              "export SSL_CERT_FILE=\""
                              #$(file-append
                                 nss-certs "/etc/ssl/certs/ca-certificates.crt")
                              "\"\n"
                              "export LD_LIBRARY_PATH=\""
                              #$(file-append glibc "/lib") ":"
                              #$(file-append libxcb "/lib")
                              "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"
                              "exec " binary " \"$@\"\n")
                             port)))
                (chmod wrapper #o755))))
          (add-after 'install 'check-pi
            (lambda* (#:key inputs #:allow-other-keys)
              (setenv "HOME" (getcwd))
              (let ((port (open-pipe* OPEN_READ
                                      (string-append #$output "/bin/pi")
                                      "--version")))
                (let ((actual (read-line port)))
                  (unless (zero? (close-pipe port))
                    (error "pi --version failed"))
                  (unless (string=? actual #$version)
                    (error "pi --version returned unexpected version"
                           actual))))
              ;; Load the native clipboard helper so a missing library fails
              ;; the build instead of silently disabling clipboard support.
              (invoke (search-input-file inputs "/bin/node")
                      "-e"
                      (string-append
                       "require('" #$output
                       "/libexec/pi/native/linux/prebuilds/linux-x64/"
                       "linux-platform-x11.node')")))))))
    (home-page "https://pi.dev/")
    (synopsis "Minimal, extensible AI coding agent for the terminal")
    (description
     "Pi is a minimal, extensible agent harness for the terminal.  This
package provides the official prebuilt Linux distribution.")
    (license license:expat)))
