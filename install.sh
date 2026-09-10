#!/usr/bin/env bash
# Einmaliges Setup für MiniFuse 48V Automation.
# Muss EINMALIG mit sudo ausgeführt werden:
#     sudo ./install.sh
# Danach erscheint bei der Anmeldung KEIN Auth-Fenster mehr.
#
# Was es tut:
#  1. mf-cli nach /usr/local/bin installieren (Userspace-Fallback ohne Root)
#  2. udev-Regel installieren (USB-Zugriff ohne Root)
#  3. Kernel-Modul persistent installieren (Autoload bei jedem Boot,
#     statt transientem `pkexec insmod` bei jedem Login)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
KVER="$(uname -r)"
EXTRA_DIR="/lib/modules/${KVER}/extra"

if [ "$(id -u)" -ne 0 ]; then
    echo "Bitte mit sudo ausführen: sudo ./install.sh" >&2
    exit 1
fi

echo "==> Installiere mf-cli ..."
install -m 0755 "$ROOT/bin/mf-cli" /usr/local/bin/mf-cli
if [ ! -e /usr/bin/mf-cli ]; then
    ln -sf /usr/local/bin/mf-cli /usr/bin/mf-cli || true
fi

echo "==> Installiere udev-Regel ..."
install -m 0644 "$ROOT/vendor/mf-cli/99-minifuse.rules" /etc/udev/rules.d/99-minifuse.rules
udevadm control --reload-rules || true
udevadm trigger --subsystem-match=usb || true

if [ -f "$ROOT/kmod/minifuse_mod.ko" ]; then
    echo "==> Installiere Kernel-Modul persistent (KVER=$KVER) ..."
    mkdir -p "$EXTRA_DIR"
    cp -f "$ROOT/kmod/minifuse_mod.ko" "$EXTRA_DIR/minifuse_mod.ko"
    depmod -a
    echo "minifuse_mod" > /etc/modules-load.d/minifuse.conf
    if ! modprobe minifuse_mod; then
        echo "!!> modprobe fehlgeschlagen – evtl. Secure Boot aktiv." >&2
        echo "    Entweder Secure Boot deaktivieren oder Modul mit MOK signieren." >&2
        echo "    Die Extension nutzt bis dahin den Userspace-Fallback (kurzes Audio-Hickup möglich)." >&2
    fi
else
    echo "!!> kmod/minifuse_mod.ko nicht gefunden – überspringe Kernel-Modul."
    echo "    Nur Userspace-Modus (udev-Regel) wird verwendet."
fi

echo "==> Fertig. Kein Auth-Fenster mehr beim Login."
echo "    Modul-Status: $(test -e /dev/minifuse_cmd && echo 'geladen (seamless)' || echo 'nicht geladen (userspace-fallback)')"
