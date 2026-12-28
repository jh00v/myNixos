# ThinkPad T14 Gen 3 AMD

This targets the installed T14 with user `jaredh`, UEFI systemd-boot and state version `26.05`. The root, EFI and swap UUIDs in `_hardware.nix` come from the laptop installer. Confirm them with `lsblk -f` before deploying. The hostname changes from `nixos` to `t14` and Niri with Noctalia replaces Plasma with SDDM.

Extract the archive into an empty `~/myNixOs` directory on the ThinkPad and run the following there as `jaredh`. No Git initialization is needed.

## Build and boot

```sh
export NIX_CONFIG='experimental-features = nix-command flakes'
nix build --no-link --no-write-lock-file .#nixosConfigurations.t14.config.system.build.toplevel
```

After a successful build, install the next boot generation and reboot.

```sh
sudo env NIX_CONFIG="$NIX_CONFIG" nixos-rebuild boot --flake .#t14
sudo reboot
```

If startup or login fails, hold Space during boot and select the previous
NixOS generation. The original files in /etc/nixos remain available.

## After login

Check the shell, battery and AMD Vulkan device.

```sh
systemctl --user status noctalia niri-idle niri-refresh
powerprofilesctl get
upower -d
vulkaninfo --summary
nix develop .#rust --command rustc --version
nix develop .#rust --command cargo --version
```

Test Wi-Fi, brightness keys, audio, touchpad and lid suspend/resume.
Try `powerprofilesctl set power-saver` on battery and
`powerprofilesctl set balanced` on AC. Bluetooth starts off.
For a Steam game try `gamemoderun %command%` in launch options.
Start at 1280×800 on a 16:10 panel with low settings and a 40 FPS cap.
The desktop Restic job, extra games disk and local Qwen setup are excluded.
