# kDrive-Desktop-Client von Infomaniak im Container, bedient über noVNC im Browser.
# Die kDrive-App selbst steckt nicht im Image: Sie wird beim ersten Start von Infomaniak
# geladen, gegen die veröffentlichte Prüfsumme geprüft und liegt danach unter /config/app.
FROM debian:13-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl gosu tini procps locales tzdata python3 \
      dbus dbus-x11 gnome-keyring libsecret-1-0 libsecret-tools \
      tigervnc-standalone-server tigervnc-tools novnc websockify \
      openbox tint2 picom hsetroot xterm x11-xserver-utils x11-utils xdg-utils desktop-file-utils \
      firefox-esr \
      fonts-dejavu-core fonts-liberation2 \
      libgl1 libegl1 libopengl0 libgl1-mesa-dri libgbm1 \
      libxcb-cursor0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-randr0 \
      libxcb-render-util0 libxcb-shape0 libxcb-xinerama0 libxcb-xkb1 libxkbcommon-x11-0 \
      libnss3 libxss1 \
 && sed -i -e 's/^# *de_DE.UTF-8 UTF-8/de_DE.UTF-8 UTF-8/' -e 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
 && locale-gen \
 && ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html \
 && grep -l gnome-keyring-daemon /usr/share/dbus-1/services/*.service \
      | xargs -r sed -i 's|^Exec=.*|Exec=/usr/local/bin/kdrive-keyring|' \
 && rm -rf /var/lib/apt/lists/*

COPY rootfs/ /
RUN chmod 755 /usr/local/bin/entrypoint.sh /usr/local/bin/kdrive-session /usr/local/bin/kdrive-desktop /usr/local/bin/kdrive-app /usr/local/bin/kdrive-keyring

ENV PUID=500 \
    PGID=500 \
    LANG=de_DE.UTF-8 \
    VNC_RESOLUTION=1280x800 \
    VNC_PASSWORD="" \
    KDRIVE_URL="" \
    KDRIVE_AUTO_UPDATE=1 \
    KDRIVE_COMPOSITOR=1

VOLUME /config
EXPOSE 6901

HEALTHCHECK --interval=60s --timeout=5s --start-period=300s --retries=3 \
  CMD pgrep -f /tmp/kdrive-entpackt/ >/dev/null || exit 1

ENTRYPOINT ["tini", "-g", "--", "/usr/local/bin/entrypoint.sh"]
