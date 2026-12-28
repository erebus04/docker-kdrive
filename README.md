# kDrive im Container

Der Desktop-Client von Infomaniak kDrive in einem Container, bedient über den Browser (noVNC).
Er gleicht einen Ordner auf dem Server in beide Richtungen mit kDrive ab.

Die Idee stammt von [fimholz/docker-kdrive](https://github.com/fimholz/docker-kdrive). Dieses
Repository ist neu aufgebaut und übernimmt daraus keinen Code.

## Was anders ist als beim Vorbild

| | fimholz/docker-kdrive | dieses Image |
|---|---|---|
| Basis | Debian 11 | Debian 13 |
| kDrive | 3.3.7, fest im Image | aktuelle Version, wird beim Start von Infomaniak geladen und gegen deren Prüfsumme geprüft |
| Oberfläche | ohne Passwort | mit Passwort, VNC-Port nicht von außen erreichbar |
| Rechte | SYS_ADMIN, /dev/fuse, AppArmor aus | keine Sonderrechte |
| Benutzer | fest 1000 | einstellbar, Standard 500 (MOS) |
| Daten | Docker-Volume nötig | ein normaler Ordner an /config |
| Anmeldung | eingebautes Fenster | eingebautes Fenster (kDrive 3) oder Firefox im Container (kDrive 4) |

## Start

```
docker run -d --name kdrive \
  --restart unless-stopped --shm-size=512m \
  -p 6901:6901 \
  -e VNC_PASSWORD=geheim12 \
  -v /mnt/cache/appdata/kdrive:/config \
  -v /mnt/cache/kDrive:/kdrive \
  ghcr.io/erebus04/docker-kdrive:latest
```

Danach `http://SERVER:6901/vnc.html?autoconnect=1&resize=remote` öffnen, das Passwort eingeben,
im kDrive-Fenster anmelden und als lokalen Ordner `/kdrive` wählen.

Ein Rechtsklick auf den Hintergrund öffnet ein Menü: kDrive-Fenster, Einstellungen, Firefox, Terminal.

## Einstellungen

| Variable | Standard | Bedeutung |
|---|---|---|
| `VNC_PASSWORD` | leer | Passwort der Oberfläche. VNC wertet nur die ersten 8 Zeichen aus. Bleibt es leer, wird einmalig eines erzeugt; es steht im Container-Protokoll und in `/config/.vnc/passwort.txt`. |
| `PUID`, `PGID` | 500 | Benutzer und Gruppe, unter denen kDrive läuft und Dateien schreibt. |
| `VNC_RESOLUTION` | 1280x800 | Größe der Oberfläche beim Start. |
| `KDRIVE_URL` | leer | Feste kDrive-Version: Adresse einer AppImage auf `download.storage.infomaniak.com`. Leer heißt: die Version, die Infomaniak als aktuell meldet. |
| `KDRIVE_AUTO_UPDATE` | 1 | Bei jedem Start des Containers nach einer neueren Version sehen. `0` schaltet das ab. |
| `KDRIVE_COMPOSITOR` | 1 | Compositor für die Fensterränder. `0` schaltet ihn ab, falls die Oberfläche schwarz bleibt; die kDrive-Fenster haben dann einen schwarzen Rand. |
| `LANG` | de_DE.UTF-8 | Sprache der Oberfläche. |

## Ordner

- `/config`: alles, was einen Neustart überleben muss. Die kDrive-App (`app/`), ihre Konfiguration
  und Abgleich-Datenbanken, der Schlüsselbund mit der Anmeldung, das Firefox-Profil.
- `/kdrive` (oder ein anderer Pfad): der Ordner, der abgeglichen wird. Er muss für `PUID` beschreibbar sein.

## Was man wissen sollte

- **Schlüsselbund:** kDrive legt die Anmeldung im Gnome-Schlüsselbund ab. Damit beim Start niemand
  ein Passwort eintippen muss, hat der Schlüsselbund im Container keines. Der Dienst arbeitet auf
  Dateien im Container, weil er auf manchen Speicher-Dateisystemen abstürzt; eine Kopie liegt
  unverschlüsselt in `/config/keyring`, damit die Anmeldung ein neues Image überlebt. Wer `/config`
  lesen kann, kommt damit an die Anmeldung. Den Ordner entsprechend schützen.
- **Oberfläche:** Die Verbindung zur Oberfläche ist nicht verschlüsselt und nur durch das
  VNC-Passwort geschützt. Den Port nicht ins Internet freigeben; von außen über VPN zugreifen.
- **Viele Dateien:** kDrive überwacht den Ordner über inotify. Bei sehr großen Ordnern muss auf dem
  Server `fs.inotify.max_user_watches` hoch genug sein.
- **Start ohne FUSE:** Die AppImage wird beim ersten Start des Containers einmal nach `/tmp`
  entpackt und von dort gestartet. Das spart die Sonderrechte.
- **kDrive von Hand tauschen:** Eine AppImage in `/config/app` ablegen; es wird die mit der höchsten
  Versionsnummer gestartet.

## Stand

Im Einsatz erprobt mit kDrive 3.8.9.2: Anmeldung über Firefox im Container, Abgleich in beide
Richtungen, Neustart des Containers ohne erneute Anmeldung. Die Startskripte sind zusätzlich
gegen einen nachgestellten Server geprüft (Laden, Prüfen, Entpacken, Aktualisieren der App).
kDrive 4 ist vorbereitet, aber noch nicht erprobt.
