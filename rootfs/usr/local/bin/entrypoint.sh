#!/bin/bash
# Läuft als root: legt den Benutzer an, richtet /config ein und gibt dann die Rechte ab.
set -euo pipefail

PUID="${PUID:-500}"
PGID="${PGID:-500}"

if [[ ! "$PUID" =~ ^[0-9]+$ || ! "$PGID" =~ ^[0-9]+$ || "$PUID" == 0 ]]; then
    echo "FEHLER: PUID und PGID müssen Zahlen sein, PUID darf nicht 0 sein (PUID=$PUID, PGID=$PGID)." >&2
    exit 1
fi

if ! getent group "$PGID" >/dev/null; then
    groupadd -g "$PGID" kdrive
fi
if ! getent passwd "$PUID" >/dev/null; then
    useradd -u "$PUID" -g "$PGID" -d /config -s /bin/bash -M kdrive
fi

mkdir -p /config
if [[ "$(stat -c '%u:%g' /config)" != "$PUID:$PGID" ]]; then
    echo "Setze den Besitzer von /config auf $PUID:$PGID ..."
    chown -R "$PUID:$PGID" /config
fi

# Altlasten eines früheren Laufs: sonst startet der X-Server nicht, und der
# Schlüsselbund-Dienst stolpert über einen verwaisten Socket.
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
rm -rf "/tmp/runtime-$PUID"
mkdir -p /tmp/.X11-unix
chown root:root /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

exec gosu "$PUID:$PGID" /usr/local/bin/kdrive-session
