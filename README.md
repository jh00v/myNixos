# Jared’s NixOS systems

## ThinkPad T14 Gen 3 AMD

Use the [T14 setup guide](modules/hosts/t14/README.md) for the laptop. The desktop commands below select desktop disks.

## tranqui

This flake builds Jared’s x86_64-linux desktop. The flake output is
`myMachine`, while the hostname is `tranqui`. The expected checkout is
`/home/jared/myNixOs`.

## Build and activate

From an existing NixOS installation with flakes enabled, clone the repository
if needed, then run these commands in the checkout.

```sh
cd ~/myNixOs
nix flake check --all-systems --no-write-lock-file
nix build --no-link .#nixosConfigurations.myMachine.config.system.build.toplevel
sudo nixos-rebuild switch --flake .#myMachine
```

Log out and back in after the first switch to start the new Niri user
services without the old startup processes. Check them with
`systemctl --user status noctalia niri-idle niri-refresh`.
To defer the transition until the next boot, use `nixos-rebuild boot`
instead of `switch` with the same flake argument and sudo.

## Development shells

Run `nix develop .#gcc` for GCC and pkg-config or `nix develop .#rust`
for both plus Rust, Cargo, Clippy, rustfmt and rust-analyzer. From another
project directory, use `nix develop ~/myNixOs#rust` and start Neovim
inside the shell for Rust language support.

## Local coding agent on tranqui

Run `qwen-code` from any directory to open Codex in `~/myNixOs` with
Qwen4-35B-A3B. It reads the repository's `AGENTS.md` and keeps local sessions
in `~/.local/state/qwen-code`. For a single read-only question, run

```sh
qwen-code exec --sandbox read-only "Explain how this desktop starts Niri."
```

Cloud Codex sessions in this checkout use `AGENTS.md` to decide when to
delegate larger read-only investigations. Try it from `~/myNixOs` with

```sh
scripts/qwen-subagent "Trace the desktop imports that enable Niri and cite the files."
```

This starts a separate local Codex process with a five-minute timeout.
Only the first 2,400 bytes of its final answer return to the parent.
The parent still spends cloud tokens to plan and verify the work. Ask Codex
to skip Qwen when you want to keep the GPU free.

The first request starts a user service. Use `qwen-code status` to inspect it
and `qwen-code stop` to release GPU memory before gaming. Closing the client
leaves the model loaded. Use `qwen-code start` to preload it.

Strata serves chat completions on `127.0.0.1:11435/v1`. Codex uses the native
Responses API on Strata's llama.cpp process at `127.0.0.1:8099/v1` for tool
calls. The desktop configuration uses Vulkan, six CPU threads, 21 layers
with CPU experts, and a 32,768-token context.

On a fresh install, use `qwen-code fetch` to download and verify the two
UD-Q4_K_M files (about 35 GB) under `~/.local/share/strata/qwen4`.
The model files stay outside Git and the Nix store.

## Maintenance

The Zsh aliases target this checkout, even from another directory.

| Alias | Effect |
| --- | --- |
| `update` | Refresh flake.lock |
| `check` | Evaluate the flake and run desktop checks |
| `rebuild` | Switch to the checkout’s configuration |
| `generations` | List NixOS generations |

Review `git diff flake.lock` after updates. To update only the wrapper input,
run `nix flake update wrapper-modules` in this directory. Add new files to Git
so Nix can see them. Never add passwords or backup keys.

Weekly garbage collection removes eligible generations older than 30 days
and unreferenced store paths. The boot menu lists up to 15 generations.
To roll back, select a previous generation at boot or use
`sudo nixos-rebuild switch --rollback`. Revert the problematic source change
before rebuilding. Keep `system.stateVersion` at 26.05 unless a migration
requires changing it.

## Desktop

- Host imports and machine-specific disks live in `modules/hosts/desktop/`.
  Shared system settings live in `modules/core/`.
- Edit `modules/desktop/_noctalia-settings.nix` for shell defaults.
  The shell and greeter share `assets/wallpapers/default.jpg`.
  Niri, Noctalia and the greeter use `assets/themes/kanagawa-paper.json`.
- Edit `modules/features/p10k.zsh` for the Zsh prompt.
- Niri locks through Noctalia after five idle minutes and powers displays
  off after ten. Adjust the timeouts in `modules/desktop/session.nix`.
- After activation and a fresh login, `nix run .#restart-noctalia` preserves
  GUI overrides. `nix run .#reset-noctalia` moves the settings override
  file to a backup directory and prints its path before restarting.
  To restore it, stop the user service, copy the saved file back to
  `~/.local/state/noctalia/settings.toml`, then start the service.
  Use the corresponding state directory if XDG_STATE_HOME is set.

## Optional daily Restic backups

Backups are disabled initially. Mount a dedicated backup volume at
`/mnt/backup` and verify it with `findmnt --mountpoint /mnt/backup`.
The service skips runs when this mount is absent. It covers Jared’s home
except the cache and Steam game files listed in `modules/core/backups.nix`.

1. Create `/etc/restic/home.password` as root with mode 0600. Keep a separate
   copy of the repository password in a password manager.
2. Set `desktop.backups.enable = true;` inside the host configuration and
   rebuild. For a new repository only, initialize it with
   `mountpoint -q /mnt/backup && sudo restic-home init`.
3. Run `sudo systemctl start restic-backups-home` and confirm the snapshot
   with `sudo restic-home snapshots`. Check the timer with
   `systemctl list-timers restic-backups-home.timer`.
4. Test recovery to a separate directory with
   `sudo restic-home restore latest --target /tmp/restic-test --include /home/jared/myNixOs`.
   Inspect restored files before copying them back. Snapshot pruning is manual.

## Reinstall

Boot the NixOS installer, mount the target root at /mnt and its EFI
partition at /mnt/boot, then run `nixos-generate-config --root /mnt`.
Clone this repository in the installer and reconcile the generated file
systems, swap UUIDs and kernel modules with `modules/hosts/desktop/hardware.nix`.
Preserve the flake module wrapper. Run `nixos-install --flake .#myMachine`
from the checkout, then set Jared’s password with
`nixos-enter --root /mnt -c 'passwd jared'`. Restore the checkout under Jared’s
home and restore personal data separately. Reconnect Tailscale and verify
the backup mount before re-enabling backups.
