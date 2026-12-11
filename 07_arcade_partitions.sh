#!/bin/bash
# LPIC-ARCADE 07: TRON DISK GRID - PARTITIONING (MBR vs GPT, fdisk, parted - LPIC 102.1)

ARENA="$HOME/lpic-gym/arena"
trap "rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT

SCORE=0
LEVEL=1
TIME_LIMIT=180

clear
cat << 'INTRO'
=============================================
🥏 LPIC-ARCADE 07: TRON DISK GRID (102.1) 🥏
=============================================
STORY & MISSION (LPIC 102.1 - Partitionierung):
Im Raster liegen zwei rohe Speicherblöcke!
Baue live eine klassische MBR-Tabelle (inkl.
Extended & logischer Partition ab Nummer 5)
und danach eine moderne GPT-Tabelle!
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
  mkdir -p "$ARENA"/{dev,hints}

  case $1 in
    1)
      truncate -s 30M "$ARENA/dev/mbr_drive.img"
      MISSION="LEVEL 1 (MBR Parkhaus-Logik): Erstelle auf dev/mbr_drive.img eine DOS/MBR-Tabelle mit: 1. Primär (5M), 2. Extended (Rest), 5. Logisch (5M)! Prüfe danach mit 'fdisk -l' den Sprung auf Nummer 5!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: MBR MIT FDISK ANLEGEN (LPIC 102.1) ===
Starte fdisk auf der Image-Datei:
  /sbin/fdisk ~/lpic-gym/arena/dev/mbr_drive.img
Tastenfolge in fdisk:
  o       -> neue leere DOS/MBR-Tabelle
  n -> p -> 1 -> [Enter] -> +5M   (1. Primäre Partition)
  n -> e -> 2 -> [Enter] -> [Enter] (2. Extended-Container über den Rest)
  n -> [Enter] -> +5M             (Wird automatisch Partition 5 = Logisch!)
  p       -> Tabelle ansehen (1, 2 und 5!)
  w       -> Schreiben & Beenden
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: EINZEILER-ALTERNATIVE MIT SFDISK ===
Falls du es per Skript lösen willst:
  printf "label: dos\n,5M,L\n,,E\n,5M,L\n" | /sbin/sfdisk ~/lpic-gym/arena/dev/mbr_drive.img
Danach ansehen mit: /sbin/fdisk -l ~/lpic-gym/arena/dev/mbr_drive.img
H2
      ;;
    2)
      truncate -s 30M "$ARENA/dev/gpt_drive.img"
      MISSION="LEVEL 2 (GPT ohne Extended-Trick): Erstelle auf dev/gpt_drive.img eine GPT-Tabelle mit 5 primären Partitionen (je 4M)! Hier gibt es kein Parkhaus-Limit bei 4."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: GPT MIT FDISK ANLEGEN (LPIC 102.1) ===
Starte fdisk:
  /sbin/fdisk ~/lpic-gym/arena/dev/gpt_drive.img
Tastenfolge:
  g       -> neue GPT-Partitionstabelle
  n -> 1 -> [Enter] -> +4M  (und das für Partition 2, 3, 4 und 5 wiederholen!)
  p       -> Alle 5 stehen direkt als 1..5 drin!
  w       -> Speichern & Beenden
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: EINZEILER MIT SFDISK ===
  printf "label: gpt\n,4M\n,4M\n,4M\n,4M\n,4M\n" | /sbin/sfdisk ~/lpic-gym/arena/dev/gpt_drive.img
Prüfen mit: /sbin/fdisk -l ~/lpic-gym/arena/dev/gpt_drive.img
H2
      ;;
    3)
      MISSION="LEVEL 3 (Device-Naming-Check): Schreibe den exakten Linux-Gerätenamen für (Zeile 1) die 1. logische Partition auf der 1. SATA-Platte und (Zeile 2) die 2. Partition auf der 1. NVMe-SSD in die Datei 'answer.txt'!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: SATA VS. NVME BENENNUNG ===
- Erste SATA-Platte = /dev/sda | 1. logische Partition = Nummer 5 -> /dev/sda5
- Erste NVMe-SSD = /dev/nvme0n1 | 2. Partition = p2 -> /dev/nvme0n1p2
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: LÖSUNG IN ANSWER.TXT SCHREIBEN ===
  printf "/dev/sda5\n/dev/nvme0n1p2\n" > ~/lpic-gym/arena/answer.txt
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      OUT=$(/sbin/fdisk -l "$ARENA/dev/mbr_drive.img" 2>/dev/null)
      echo "$OUT" | grep -q "mbr_drive.img1" && \
      echo "$OUT" | grep -q "Extended" && \
      echo "$OUT" | grep -q "mbr_drive.img5" && return 0
      ;;
    2)
      OUT=$(/sbin/fdisk -l "$ARENA/dev/gpt_drive.img" 2>/dev/null)
      echo "$OUT" | grep -q "Disklabel type: gpt" && \
      echo "$OUT" | grep -q "gpt_drive.img5" && return 0
      ;;
    3)
      grep -qE "^(/dev/)?sda5$" "$ARENA/answer.txt" 2>/dev/null && \
      grep -qE "^(/dev/)?nvme0n1p2$" "$ARENA/answer.txt" 2>/dev/null && return 0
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
      echo "🥏 LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🥏 LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  fdisk:      /sbin/fdisk dev/mbr_drive.img"
    echo "  Prüfen:     /sbin/fdisk -l dev/mbr_drive.img"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 GRID-SEKTOR SYNCED! (+100 PUNKTE)        "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Warte auf Partitionstabelle...           "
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
echo "🏆 TRON DISK GRID KOMPLETT! (300/300 PUNKTE)"
echo "============================================="
