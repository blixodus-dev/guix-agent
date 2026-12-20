;; What follows is a "manifest" equivalent to the command line you gave.
;; You can store it in a file that you may then pass to any 'guix' command
;; that accepts a '--manifest' (or '-m') option.

(use-modules (guix packages))

(specifications->manifest
 (list "codex-cli"
       "antigravity-cli"
       "claude-code-cli"
       "bubblewrap"
       "guix"
       "git"
       "gitea-cli-blix"
       "github-cli"
       "openssh"
       "typst"
       "poppler"
       "tesseract-ocr"
       "python"
       "python-pip"
       "bash"
       "coreutils"
       "findutils"
       "grep"
       "sed"
       "gawk"
       "ripgrep"
       "diffutils"
       "nss-certs"
       "tzdata"))
