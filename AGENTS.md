# Repository Guidelines

## Project Structure

`flake.nix` uses flake-parts and import-tree to load modules from `modules/`.
The x86_64-linux desktop has flake output `myMachine` and hostname `tranqui`.

- `modules/core/` contains boot, networking, users, audio, backups, and maintenance.
- `modules/desktop/` configures Niri, Noctalia, the greeter, and session services.
- `modules/features/` holds applications, shell settings, and development tools.
- `modules/hosts/desktop/` selects host modules and defines hardware settings.
- `assets/` stores the shared palette and wallpaper. `tests/` contains desktop checks.

## Build and Development

Run commands from the repository root. Use `git add -N <path>` to make new
source files visible to the Git-backed flake before testing.

- `nix flake check --all-systems --no-write-lock-file` runs the CI checks locally.
- `nix build --no-link .#myNiri` builds the wrapped compositor.
- `nix build --no-link .#nixosConfigurations.myMachine.config.system.build.toplevel`
  builds the full system without activating it. Add `--dry-run --no-write-lock-file`
  to match the CI build preview.
- `sudo nixos-rebuild switch --flake .#myMachine` activates the configuration.
  Run it only when deploying to the intended host.

## Style and Naming

Use two spaces for Nix and four for Python. Format changed Nix files with
`nixfmt`. Run `deadnix .` and `statix check .` to inspect lint findings.

Use lowercase, hyphenated filenames. Prefix imported data files with an
underscore, as in `_noctalia-settings.nix`, so import-tree skips them.
Expose reusable modules through `flake.nixosModules` and wrapped packages
through `perSystem`. Add host imports in `configuration.nix`.

## Testing

`modules/checks.nix` validates Niri configuration and Zsh syntax and runs
Python assertions in `tests/desktop.py`. Extend those assertions for wallpaper
or display-mode changes. Register new test scripts explicitly in the checks
module. For session changes, report which behaviors you verified after login.

## Commits and Pull Requests

Follow recent commits with short imperative subjects such as
`Configure Noctalia wallpaper defaults`. Keep dependency updates focused
and explain lockfile changes. Describe affected modules, list checks run,
link relevant issues, and include screenshots for visible desktop changes.
Keep credentials and Restic passwords outside the repository.

## Local Qwen delegation

In cloud Codex sessions, proactively use `scripts/qwen-subagent "task"` from
the repo root when a bounded read-only task would otherwise bring substantial
file contents or tool output into cloud context. Good fits include tracing
module imports, comparing several configurations and reviewing a focused diff.
Give paths, a specific question and the desired evidence. Use one worker at a
time. The helper needs host access to the user systemd bus and loopback, so
request sandbox escalation for the helper when those are blocked.

Skip delegation for quick lookups, sensitive data, or tasks requiring the
full conversation. Keep decisions, edits and final checks in the parent.
Verify key claims against source. If unavailable or inconclusive, proceed
directly. Never delegate from local Qwen or when the user opts out.
