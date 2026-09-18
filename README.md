# MINIFUSE 48V AUTOMATION

## 1. FUNCTION

GNOME Shell 50/51 extension. Controls +48V phantom power on ARTURIA MINIFUSE 1/2
(USB VID 1C75, PID AF80/AF90). Input: Gvc source-output state. Output: control
transfer via `/dev/minifuse_cmd` (kernel module) or direct USB (fallback).
Deactivation delayed 2000 ms. Status indicated in top bar and Quick Settings.

## 2. REQUIREMENTS

- GNOME Shell 50 or 51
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

## 6. GNOME 51 COMPATIBILITY (1.2)

GNOME Shell 51 is now included in `metadata.json`; support for 50 is retained.
Reviewed against the [GNOME Shell 51 porting guide](https://gjs.guide/extensions/upgrading/gnome-shell-51.html)
and the GNOME Shell 51.0 Quick Settings and panel sources:

- `disable()` is already synchronous, as required by GNOME 51.
- No removed `St` `vertical` property, `pointerWatcher`, `Shell.GLSLEffect`,
  or `Clutter.get_default_backend()` is used.
- No calls use the old popup-menu animation argument or DBus proxy factory.
- The toggle uses the supported `clicked` signal, not deprecated actor input
  events. `QuickToggle`, `SystemIndicator`, and `addExternalIndicator()` remain
  compatible with the existing implementation.

No changes to `extension.js` are needed for these API changes. Static checks
do not replace testing in a GNOME session with a connected MiniFuse.

Before release, test on both GNOME Shell 50 and 51:

1. Enable the extension; verify that Quick Settings contains one MiniFuse toggle.
2. Toggle +48V manually and check the hardware, subtitle, and top-bar indicator.
3. Start microphone recording; verify +48V turns on. Stop recording; verify it
   turns off after two seconds. Resume within two seconds to check cancellation.
4. Open Volume Control or pavucontrol alone; verify it does not trigger +48V.
5. Disable and re-enable the extension; check for duplicate items and errors in
   `journalctl --user -b -f -o cat`.
