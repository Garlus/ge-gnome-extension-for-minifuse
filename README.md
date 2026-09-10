# MINIFUSE 48V AUTOMATION

## 1. FUNCTION

GNOME Shell 50 extension. Controls +48V phantom power on ARTURIA MINIFUSE 1/2
(USB VID 1C75, PID AF80/AF90). Input: Gvc source-output state. Output: control
transfer via `/dev/minifuse_cmd` (kernel module) or direct USB (fallback).
Deactivation delayed 2000 ms. Status indicated in top bar and Quick Settings.

## 2. REQUIREMENTS

- GNOME Shell 50
- Linux kernel headers (module operation only)
- Secure Boot: disabled, or module signed by local MOK

## 3. INSTALLATION

Full procedure, repository retrieval through system configuration:

```bash
git clone https://github.com/Garlus/ge-gnome-extension-for-minifuse.git \
  ~/.local/src/minifuse-48v-automation \
&& cd ~/.local/src/minifuse-48v-automation \
&& mkdir -p ~/.local/share/gnome-shell/extensions \
&& ln -sfn "$PWD" ~/.local/share/gnome-shell/extensions/minifuse-48v-automation@local \
&& sudo ./install.sh
```

`install.sh` executes:

1. `bin/mf-cli` to `/usr/local/bin/mf-cli`
2. `99-minifuse.rules` to `/etc/udev/rules.d/`
3. `minifuse_mod.ko` to `/lib/modules/$(uname -r)/extra/`, `depmod -a`,
   registration in `/etc/modules-load.d/minifuse.conf`, `modprobe`

Restart shell. Enable extension. No interactive authentication occurs at login.

## 4. OPERATION

- Source output present: +48V ON
- No source output for 2000 ms: +48V OFF
- Manual override: Quick Settings toggle
- `org.gnome.VolumeControl`, `org.PulseAudio.pavucontrol` excluded from detection

## 5. BUILD

```bash
./build.sh
```

Generates `bin/mf-cli` and `kmod/minifuse_mod.ko` from vendored source.
Prebuilt binaries in repository. Execution required only if binaries absent.
