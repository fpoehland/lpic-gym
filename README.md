# LPIC-Gym & Arcade

Kleine CLI-Übungen für LPIC-1 im Stil von CLMystery & Terminal-Arcade.

## 1. Lektionen (`gym.sh`)
- `./gym.sh` – Alle Lektionen anzeigen
- `./gym.sh 01` – Lektion starten oder zurücksetzen (`hint` / `solve` als 2. Argument)
- `cd arena` – In den Übungsordner wechseln

## 2. Process Invaders (`arcade.sh`)
- Links starten: `./arcade.sh`
- Rechts im 2. Linux-Fenster (`wsl`) bekämpfen:
  - **Kompakt suchen:** `ps -eo pid,ni,args | grep [i]nvader`
  - **Drohne (SIGTERM):** `kill <PID>`
  - **Boss (SIGKILL):** `kill -9 <PID>`
  - **Hog (Priorität senken):** `renice 19 -p <PID>`

## 3. LPIC-103.5 Mini-Spickzettel: `ps` & `[i]nvader`
- **`ps aux`** (BSD-Stil): Zeigt *alle* Prozesse mit vielen Details (User, CPU, RAM) – ideal im Vollbild.
- **`ps -eo pid,ni,args`** (UNIX-Stil): Zeigt alle Prozesse (`-e`), aber nur deine Wunsch-Spalten (`-o`):
  - `pid` = Prozess-ID (für `kill` und `renice`)
  - `ni` = Nice-Wert (`-20` bis `+19`, wichtig um `HOG` in Level 3 zu prüfen!)
  - `args` = Programmname + Argumente (passt perfekt in den schmalen Split-Screen)
- **Warum `grep [i]nvader`?**
  - `grep` interpretiert `[i]` als Regex (*„suche das Zeichen i“*), sucht also nach dem Wort `invader` **ohne** Klammern.
  - In der Prozessliste steht `grep` selbst aber mit Klammern als `grep [i]nvader` – deshalb filtert es sich selbst heraus!

---

## 📚 LPIC-1 Kommando-Referenz (Dein Lern-Anker)

### 1. Navigation & Dateien (LPIC 103.1 / 103.3)
* `pwd` – Aktuelles Verzeichnis anzeigen
* `ls -la` – Alle Dateien inkl. versteckter Dateien (`.`) und Rechte auflisten
* `cd <ordner>` / `cd ..` – Verzeichnis wechseln / eine Ebene nach oben
* `touch <datei>` – Leere Datei anlegen
* `cp -r <quelle> <ziel>` – Dateien oder ganze Ordner rekursiv kopieren
* `mv <quelle> <ziel>` – Dateien verschieben oder umbenennen
* `rm -rf <ordner>` – Dateien oder Ordner ohne Rückfrage löschen

### 2. Texte lesen, filtern & bearbeiten (LPIC 103.2 / 103.4 / 103.7)
* `cat <datei>` / `less <datei>` – Dateiinhalt ausgeben / seitenweise lesen
* `head -n 10 <datei>` / `tail -n 10 <datei>` – Erste / letzte 10 Zeilen anzeigen
* `grep -rn "muster" <ordner>` – Rekursiv nach Textmustern mit Zeilennummer suchen
* `find . -name "*.log" -size +10M` – Dateien nach Name und Größe (>10 MB) finden
* `find . -perm -4000` – Dateien mit gesetztem SUID-Bit aufspüren
* `sed -i 's/alt/neu/g' <datei>` – Text direkt in der Datei ersetzen (`-i` = in-place)
* `awk '{print $1, $3}' <datei>` – Bestimmte Spalten ausgeben (trennt bei Leerzeichen/Tab)
* `cut -d ':' -f 1 /etc/passwd` – Spalte anhand eines Trennzeichens (`:`) ausschneiden
* `sort | uniq -c | sort -nr` – Zeilen sortieren, zählen und nach Häufigkeit ordnen

### 3. Prozesse & Ressourcen im RAM (LPIC 103.5 / 103.6)
* `ps -eo pid,ppid,ni,args` – Alle Prozesse im RAM mit PID, Nice-Wert und Startbefehl
* `pgrep -af <name>` – PID und Befehlszeile eines laufenden Prozesses finden
* `kill -15 <PID>` / `kill -9 <PID>` – Sauber beenden (`SIGTERM`) / sofort abschießen (`SIGKILL`)
* `pkill -9 -f "A|B"` – Mehrere Prozessmuster gleichzeitig aus dem RAM entfernen
* `renice 19 -p <PID>` – Prozess-Priorität auf das Minimum (`+19`) senken

### 4. Rechte, Links, Festplatten & Archive (LPIC 104)
* `chmod 600 <datei>` / `chmod 755 <skript>` – Oktale Dateirechte setzen (`chmod +x` für ausführbar)
* `chmod 1777 <ordner>` – Sticky Bit setzen (nur Besitzer darf eigene Dateien löschen)
* `chown user:gruppe <datei>` – Besitzer und Gruppe ändern
* `stat -c "%a %U:%G %n" *` – Oktalrechte, Besitzer und Namen kompakt anzeigen
* `ln -s <ziel> <link>` / `ln <ziel> <link>` – Symbolischen Link (Softlink) / Hardlink erstellen
* `mkfs.ext4 <device>` / `blkid` – ext4-Dateisystem anlegen / UUIDs auslesen
* `df -h` / `du -sh *` – Freien Speicherplatz der Partitionen / Größe von Ordnern prüfen
* `tar -czf archiv.tar.gz <ordner>` – Gzip-Archiv erstellen (`-xzf` entpackt, `-tf` listet Inhalt)

### 5. Netzwerk, Ports & DNS (LPIC 109)
* `ss -tulpn` – **Eselsbrücke „Tulpen“:** Alle lauschenden TCP/UDP-Ports inkl. Prozess & Nummer
* `ip -br a` / `ip route` – Netzwerkschnittstellen kompakt / Routing-Tabelle anzeigen
* `getent hosts <name>` – Namensauflösung über `/etc/nsswitch.conf` (`files` vor `dns`) prüfen
* `dig +short <domain>` / `host <domain>` – Schnelle DNS-Abfrage

## 🗺️ Roadmap & Geplante Erweiterungen (Nostromo Sektor II)
- [ ] **Basis-Durchlauf abschließen:** Decks 02 (Medbay) bis 05 sichern
- [ ] **FHS-Deck (Topic 104.7):** Verirrte Systemdateien (`vmlinuz`, `fstab`, Logs) in die korrekte Verzeichnisstruktur (`/boot`, `/etc`, `/var/log`) einsortieren
- [ ] **Scripting- & Automation-Deck (Topic 105):** Gelöste Decks als eigene Bash-Skripte (`solve_*.sh`) automatisieren
- [ ] **Comms & Network Sektor (Sad-Server-Training):**
  - [ ] **Stufe 1 (Config-Trockenübung):** DNS-Ausfälle (`/etc/resolv.conf`, `/etc/hosts`), SSH-Lockouts (`sshd_config`, Key-Permissions `600`), Routing- & Firewall-Regeln (`ip route`, `ss`, `iptables`/`ufw`) debuggen
  - [ ] **Stufe 2 (Docker Sad Servers):** Isolierte Mini-Container mit kaputten Diensten, Port-Konflikten und getrennten Docker-Netzen/VLANs reparieren (`--force-recreate` Reset)
- [ ] **Terminal-Quiz (`quiz.sh`):** Adaptiver Fill-in-the-Blank-Drill für LPIC-1 Pfade & Flags inkl. Fehler-Log (`quiz_errors.txt`)

### 🐳 Architektur-Notiz: Nostromo Sektor II (`worlds/nostromo_docker/`)
- **Zero-Risk Sandbox:** Isolierte Container-Umgebung (`docker-compose.yml`) für echte Root-Operationen an `/etc/`, `/var/` und Netzwerk-Stacks ohne Risiko für das Host-System
- **Auto-Sabotage via `entrypoint.sh`:** Beim Container-Start werden gezielt typische Admin-Fehler injiziert (kaputte `sshd_config` / falsche Key-Rechte, fehlerhafte `/etc/hosts` & `/etc/resolv.conf`, defekte Cronjobs, blockierte Ports)
- **Reset & Check:** Komplett-Reset in 2 Sekunden via `docker compose up -d --force-recreate`; Systemprüfung über internes `check_ship`-Skript im Container

- **`09_arcade_script.sh`** – Shell-Scripting-Drill (LPIC-1 105): Shebang, `chmod +x`, Exit-Codes (`$?`), Parameter (`$0`, `$1`, `$2`), `if/else` & `for`-Schleifen (mit 4-stufigen Einsteiger-Hints `hint1`–`hint4` und Inode-sicherem `clear_arena`).
