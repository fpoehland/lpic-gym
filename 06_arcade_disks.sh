#!/bin/bash
# LPIC-ARCADE 06: BLADE RUNNER - TYRELL STORAGE (mkfs, blkid, fstab, du - LPIC 104)

ARENA="$HOME/lpic-gym/arena"
trap "rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT

SCORE=0
LEVEL=1
TIME_LIMIT=150

clear
cat << 'INTRO'
=============================================
🏙️ LPIC-ARCADE 06: TYRELL STORAGE LABS 🏙️
=============================================
STORY & MISSION (LPIC 104 - Dateisysteme):
Deckard hat im Archiv der Tyrell Corp ein
rohes Speicher-Image (nexus6.img) gesichert!
Formatiere das Laufwerk, trage seine UUID in
die fstab ein und bereinige den Speicher!
- Rechts ist dein Terminal:
    cd ~/lpic-gym/arena
- Tipps jederzeit unter:
    cat hints/hint1  (oder hint2)
=============================================
INTRO

read -p "Zeitdruck aktivieren? (j/n) [Standard: n]: " TIMER_CHOICE
if [[ "$TIMER_CHOICE" =~ ^[JjYy]$ ]]; then
  USE_TIMER=1
else
  USE_TIMER=0
fi

setup_level() {
  rm -rf "$ARENA"
  mkdir -p "$ARENA"/{dev,etc,mnt/nexus,logs,hints}

  case $1 in
    1)
      # 20 MB leeres virtuelles Laufwerk anlegen
      truncate -s 20M "$ARENA/dev/nexus6.img"
      MISSION="LEVEL 1 (Dateisystem erstellen): Das virtuelle Laufwerk dev/nexus6.img ist noch unformatiert! Formatiere es mit ext4 (mkfs.ext4)."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: DATEISYSTEM MIT MKFS ANLEGEN (LPIC 104.1) ===
In Linux erstellst du ein Dateisystem mit 'mkfs.<typ>' oder 'mkfs -t <typ>'.
Für ext4 lautet der Befehl:
  /sbin/mkfs.ext4 ~/lpic-gym/arena/dev/nexus6.img
(Bestätige die Nachfrage 'Proceed anyway? (y,N)' mit 'y'!)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: OHNE RÜCKFRAGE FORMATIEREN ===
Mit dem Flag -F (Force) formatiert mkfs.ext4 Image-Dateien direkt:
  /sbin/mkfs.ext4 -F ~/lpic-gym/arena/dev/nexus6.img
Prüfen kannst du das Ergebnis mit: /sbin/blkid ~/lpic-gym/arena/dev/nexus6.img
H2
      ;;
    2)
      truncate -s 20M "$ARENA/dev/nexus6.img"
      /sbin/mkfs.ext4 -F "$ARENA/dev/nexus6.img" >/dev/null 2>&1
      DISK_UUID=$(/sbin/blkid -s UUID -o value "$ARENA/dev/nexus6.img")

      cat << 'FSTAB' > "$ARENA/etc/fstab"
# <file system>                           <mount point>   <type>  <options>       <dump>  <pass>
UUID=1111-2222-3333-4444                  /               ext4    errors=remount-ro 0     1
FSTAB

      MISSION="LEVEL 2 (UUID & fstab): Lies mit blkid die UUID von dev/nexus6.img aus und hänge eine Zeile für '/mnt/nexus' (Typ: ext4, defaults 0 2) an etc/fstab an!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: UUID AUSLESEN MIT BLKID (LPIC 104.3) ===
Jede formatierte Partition hat eine eindeutige UUID:
  /sbin/blkid ~/lpic-gym/arena/dev/nexus6.img
Kopiere den Wert hinter UUID="..." (ohne Anführungszeichen für die fstab).
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: IN ETC/FSTAB EINTRAGEN ===
Eine gültige fstab-Zeile besteht aus 6 Spalten:
  UUID=<DEINE_UUID> /mnt/nexus ext4 defaults 0 2
Hänge sie an arena/etc/fstab an (mit >>):
  echo "UUID=DEINE_UUID /mnt/nexus ext4 defaults 0 2" >> ~/lpic-gym/arena/etc/fstab
H2
      ;;
    3)
      # Mehrere kleine Dateien + 1 riesiger Speicherfresser in logs/
      for i in {1..5}; do
        dd if=/dev/zero bs=100K count=1 of="$ARENA/logs/sector_0$i.log" 2>/dev/null
      done
      dd if=/dev/zero bs=15M count=1 of="$ARENA/logs/replicant_core_dump.bin" 2>/dev/null

      MISSION="LEVEL 3 (Speicherfresser mit du): Im Ordner arena/logs/ blockiert eine riesige Datei (> 10 MB) den Speicher! Finde sie mit 'du -sh logs/*' und lösche sie."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: ORDNER- & DATEIGRÖSSEN MIT DU (LPIC 104.2) ===
Während 'df -h' ganze Laufwerke prüft, zeigt 'du' (Disk Usage) die Größe von Dateien/Ordnern:
  du -sh ~/lpic-gym/arena/logs/*
(-s = summary / Zusammenfassung | -h = human-readable in KB/MB/GB)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: SPEICHERFRESSER LÖSCHEN ===
Die 15 MB große Datei ist 'logs/replicant_core_dump.bin'. Lösche sie mit:
  rm ~/lpic-gym/arena/logs/replicant_core_dump.bin
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      FS_TYPE=$(/sbin/blkid -s TYPE -o value "$ARENA/dev/nexus6.img" 2>/dev/null)
      [ "$FS_TYPE" == "ext4" ] && return 0
      ;;
    2)
      grep -q "UUID=${DISK_UUID}[[:space:]]\+/mnt/nexus[[:space:]]\+ext4" "$ARENA/etc/fstab" 2>/dev/null && return 0
      ;;
    3)
      [ ! -f "$ARENA/logs/replicant_core_dump.bin" ] && [ -f "$ARENA/logs/sector_01.log" ] && return 0
      ;;
  esac
  return 1
}

while [ "$LEVEL" -le 3 ]; do
  setup_level "$LEVEL"
  ELAPSED=0
  clear

  while true; do
    tput cup 0 0
    echo "============================================="
    if [ "$USE_TIMER" -eq 1 ]; then
      REM=$((TIME_LIMIT - ELAPSED))
      echo "🏙️ LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🏙️ LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Format:     /sbin/mkfs.ext4 dev/nexus6.img"
    echo "  UUID:       /sbin/blkid dev/nexus6.img"
    echo "  Platz:      du -sh logs/*  /  df -h"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 TYRELL-ARCHIV GESICHERT! (+100 PUNKTE)    "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Speichermodul noch nicht bereit...        "
      echo "   Hilfe nötig? cat ~/lpic-gym/arena/hints/hint1"
    fi
    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Score: $SCORE"
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done

clear
echo "============================================="
echo "🏆 NEXUS-6 ARCHIV KOMPLETT! (300/300 PUNKTE)"
echo "============================================="
