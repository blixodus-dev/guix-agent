(define-module (agent packages desktop)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system copy)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages cups)
  #:use-module (gnu packages debian)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages hardware)
  #:use-module (gnu packages libusb)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages nss)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages python)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg))

(define %codex-desktop-libraries
  (list alsa-lib at-spi2-core cairo cups-minimal dbus eudev expat
        fontconfig gdk-pixbuf glib glibc gtk+ libnotify libsecret
        libusb libx11 libxcb libxcomposite libxdamage libxext libxfixes
        libxkbcommon libxrandr libxscrnsaver mesa nspr nss openssl pango
        pipewire pulseaudio tpm2-tss))

(define-public codex-desktop
  (package
    (name "codex-desktop")
    (version "26.1218.51550")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://persistent.oaistatic.com/codex-app-prod/linux/deb/"
             "pool/main/c/chatgpt/chatgpt_" version "_amd64.deb"))
       (sha256
        (base32 "00a28h09m29nsgzl3jb97v9f3mdypvqwbwvva3sp2z2fz2cn68yb"))))
    (supported-systems '("x86_64-linux"))
    (build-system copy-build-system)
    (arguments
     (list
      #:strip-binaries? #f
      ;; The bundle includes optional Qt shims and upstream-signed plugins.
      #:validate-runpath? #f
      #:patch-shebangs? #f
      #:modules '((guix build copy-build-system)
                  (guix build utils)
                  (ice-9 popen)
                  (ice-9 textual-ports))
      #:install-plan
      #~'(("usr/lib/chatgpt" "lib/chatgpt")
          ("usr/share/applications" "share/applications")
          ("usr/share/pixmaps" "share/pixmaps")
          ("usr/share/metainfo" "share/metainfo")
          ("usr/share/doc/chatgpt" "share/doc/codex-desktop"))
      #:phases
      #~(modify-phases %standard-phases
          (delete 'patch-source-shebangs)
          (delete 'patch-generated-file-shebangs)
          (delete 'patch-usr-bin-file)
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (invoke "dpkg-deb" "--extract" source ".")))
          (add-after 'install 'patch-runtime
            (lambda _
              (let* ((app (string-append #$output "/lib/chatgpt"))
                     (resources (string-append app "/resources"))
                     (interpreter
                      (string-append #$glibc "/lib/ld-linux-x86-64.so.2"))
                     (runpath
                      (string-join
                       (cons (string-append #$nss "/lib/nss")
                             (search-path-as-list
                              '("lib")
                              (list #$gcc:lib #$@%codex-desktop-libraries)))
                       ":"))
                     (interpreters
                      (list (string-append resources "/cua_node/bin")
                            (string-append #$bash-minimal "/bin")
                            (string-append #$python "/bin"))))
                (define (runtime-file? file info)
                  (and (eq? (stat:type info) 'regular)
                       (not (string-prefix? (string-append resources "/plugins/")
                                            file))
                       (not (string-prefix?
                             (string-append resources "/plugin-signatures/")
                             file))))
                (for-each
                 (lambda (file)
                   (cond
                    ((elf-file? file)
                     (let* ((port (open-pipe* OPEN_READ "readelf" "-ldW" file))
                            (headers (get-string-all port)))
                       (unless (zero? (close-pipe port))
                         (error "could not read ELF headers" file))
                       ;; Static PIEs also have a dynamic segment.
                       (when (string-contains headers "(NEEDED)")
                         ;; Reordering sections breaks the bundled Node binary.
                         (apply invoke "patchelf" "--no-sort"
                                "--add-rpath" runpath
                                (append
                                 (if (string-contains headers " INTERP ")
                                     (list "--set-interpreter" interpreter)
                                     '())
                                 (list file))))))
                    ((executable-file? file)
                     (patch-shebang file interpreters))))
                 (find-files app runtime-file?)))))
          (add-after 'patch-runtime 'install-launcher
            (lambda _
              (let* ((app (string-append #$output "/lib/chatgpt"))
                     (bin (string-append #$output "/bin")))
                (wrap-program (string-append app "/codex-launcher")
                  #:sh (string-append #$bash-minimal "/bin/bash")
                  `("PATH" suffix
                    (,(string-append #$bash-minimal "/bin")
                     ,(string-append #$coreutils "/bin")
                     ,(string-append #$git-minimal "/bin")
                     ,(string-append #$glib:bin "/bin")
                     ,(string-append #$pipewire "/bin")
                     ,(string-append #$xdg-utils "/bin")
                     ,(string-append #$xz "/bin")))
                  `("FONTCONFIG_PATH" suffix
                    ("/etc/fonts" ,(string-append #$fontconfig "/etc/fonts")))
                  `("XDG_DATA_DIRS" prefix
                    (,(string-append #$output "/share")
                     ,(string-append #$mesa "/share"))))
                (mkdir-p bin)
                (symlink "../lib/chatgpt/codex-launcher"
                         (string-append bin "/chatgpt"))
                (symlink "chatgpt" (string-append bin "/codex-desktop")))))
          (add-after 'install-launcher 'check-runtime
            (lambda _
              (let* ((app (string-append #$output "/lib/chatgpt"))
                     (resources (string-append app "/resources")))
                (setenv "HOME" (getcwd))
                (setenv "TMPDIR" (string-append (getcwd) "/runtime-tmp"))
                (setenv "CODEX_HOME" (string-append (getcwd) "/.codex"))
                (mkdir-p (getenv "TMPDIR"))
                (mkdir-p (getenv "CODEX_HOME"))
                (invoke (string-append #$glibc "/lib/ld-linux-x86-64.so.2")
                        "--list" (string-append app "/ChatGPT"))
                (invoke (string-append resources "/codex") "--version")
                (invoke (string-append resources "/node") "--version")
                (invoke (string-append resources "/rg") "--version")))))))
    (native-inputs (list binutils dpkg patchelf))
    (inputs
     (append (list bash-minimal coreutils git-minimal (list glib "bin")
                   (list gcc "lib") python xdg-utils xz)
             %codex-desktop-libraries))
    (home-page "https://learn.chatgpt.com/docs/linux/linux-app")
    (synopsis "OpenAI ChatGPT desktop app with Codex")
    (description
     "This package installs OpenAI's precompiled ChatGPT desktop app for
Linux, including Codex, ChatGPT Work, and the bundled Codex agent and resources.")
    (license #f))) ; Proprietary OpenAI binary.
