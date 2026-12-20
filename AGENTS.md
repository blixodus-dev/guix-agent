# Repository instructions

## Project overview

`guix-agent` is a Guix channel for managing AI agents. It currently provides
CLI packages and experimental scripts for running agents in Guix containers.
The proposed `guix agent` command is still in the design stage.

## Where to start

- For channel setup and the authenticated channel introduction, see
  `README.org`. Channel dependencies live in `.guix-channel` and authorized
  signing keys in `.guix-authorizations`.
- For package versions, download URLs, hashes and installation steps, see
  `agent/packages/cli.scm`. It defines `codex-cli`, `claude-code-cli` and
  `antigravity-cli` for `x86_64-linux`.
- For container mounts, persistent homes and startup commands, inspect the
  corresponding `bin/*-container` launcher. All four use `manifest.scm`,
  which still references external `-blix` packages.
- For the Codex-to-Vibe experiment, start with `ai-prose/comm-exp.org`.
  `bin/vibe-container --serve-codex` starts the consultant.
  `bin/ask-vibe.py` implements both ends of the Unix socket connection.
- For proposed features and isolation policies, see `ai-prose/DESIGN.org`.
  Check the launchers for current behavior.

## Working in this repository

Run launchers from the root of a trusted checkout with `PROJECT_ROOT` unset.
They resolve the manifest and relay script relative to the project root.
Interactive agents can modify the checkout and read mounted credentials.
Keep credentials and runtime state out of Git.

Place all AI-written prose in the top-level `ai-prose/` directory. This
includes documentation, design notes, and experiment write-ups.
