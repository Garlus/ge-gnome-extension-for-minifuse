# MiniFuse 48V Automation

GNOME Shell extension that automatically enables MiniFuse phantom power (+48V) when a microphone stream starts, and turns it off when the stream ends.

It is self-contained and includes the required `mf-cli` binary and kernel module. No external installation is needed.

## Features

* Automatic +48V toggling based on microphone activity.
* Top bar indicator showing current 48V status.
* Quick Settings toggle.
* No auth dialog at login (no automatic `pkexec insmod` anymore).

## Installation

1. Clone or download this repository.
2. Link or move the directory to your local GNOME Shell extensions folder:

```bash
ln -s "$PWD" ~/.local/share/gnome-shell/extensions/minifuse-48v-automation@local

```

3. Restart GNOME Shell and enable in the Extensions app.

### One-time system setup (recommended)

Run once – afterwards no login popup, module loads automatically at every boot:

```bash
sudo ./install.sh
```

This installs `mf-cli`, the udev rule (USB without root) and the
kernel module persistently (`/etc/modules-load.d/minifuse.conf`).
Without this step the extension uses the userspace USB fallback
(may briefly interrupt active audio).

## Build (optional)

```bash
./build.sh
```

Builds `bin/mf-cli` (Rust binary) and `kmod/minifuse_mod.ko` (kernel module)
from the vendored sources. Only needed if the binaries are not in the repo yet.

## Kernel module

For seamless toggling without audio interruption, install persistently once:

```bash
sudo ./install.sh
```

This copies the module to `/lib/modules/$(uname -r)/extra/`,
runs `depmod -a` and registers it in `/etc/modules-load.d/minifuse.conf`
– it then loads automatically at every boot, without any auth dialog.
(With Secure Boot, disable it or sign the module with MOK.)

## Notes

- The extension finds `mf-cli` automatically via `this.path/bin/mf-cli`.
- Without the kernel module it falls back to userspace USB (may fail with active audio).
- `bin/` and `kmod/*.ko` are included in the repo – no external build needed.
