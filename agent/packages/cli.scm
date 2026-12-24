(define-module (agent packages cli)
  #:use-module (agent packages cli antigravity)
  #:use-module (agent packages cli claude)
  #:use-module (agent packages cli codex)
  #:use-module (agent packages cli omp)
  #:use-module (agent packages cli opencode)
  #:use-module (agent packages cli pi)
  #:use-module (agent packages cli vibe)
  #:re-export (antigravity-cli
               claude-code-cli
               codex-cli
               omp-cli
               opencode-cli
               pi-cli
               vibe-app-server
               vibe-cli))
