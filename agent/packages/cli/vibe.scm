(define-module (agent packages cli vibe)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages nss))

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
    (inputs (list bash-minimal glibc nss-certs vibe-app-server))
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
