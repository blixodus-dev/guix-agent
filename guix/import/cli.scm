(define-module (guix import cli)
  #:use-module (guix import cli antigravity)
  #:use-module (guix import cli claude)
  #:use-module (guix import cli codex)
  #:use-module (guix import cli omp)
  #:use-module (guix import cli opencode)
  #:use-module (guix import cli pi)
  #:use-module (guix import cli vibe)
  #:re-export (%antigravity-cli-updater
               %claude-code-cli-updater
               %codex-cli-updater
               %omp-cli-updater
               %opencode-cli-updater
               %pi-cli-updater
               %vibe-cli-updater))
