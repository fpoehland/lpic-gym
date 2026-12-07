#!/bin/bash
# LPIC-ARCADE 03: SKYNET & NOSTROMO (Hard- & Softlinks, Inodes - LPIC 104.6)

ARENA="$HOME/lpic-gym/arena"
trap "rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT

SCORE=0
LEVEL=1
TIME_LIMIT=120

clear
cat << 'INTRO'
=============================================
🤖 LPIC-ARCADE 03: SKYNET & NOSTROMO 👽
=============================================
STORY & MISSION:
Skynet hat den Hauptspeicher der USCSS
Nostromo sabotiert und Referenzen gekappt!
- Rechts ist dein Terminal:
    cd ~/lpic-gym/arena
- Tipps jederzeit unter:
    cat hints/hint1  (oder hint2)
- Sobald die Links stehen, schaltet es links
  automatisch auf GRÜN!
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
  mkdir -p "$ARENA"/{core,nav,reactor,backup,airlock,hints}

  case $1 in
    1)
      echo "MOTHER_AI_ONLINE=TRUE" > "$ARENA/core/mother.cfg"
      MISSION="LEVEL 1 (Softlink): Der Bordcomputer sucht unter arena/nav/boot.cfg nach arena/core/mother.cfg. Erstelle einen SYMBOLISCHEN Link!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: SYMBOLISCHE LINKS (SOFTLINKS) ===
Ein Softlink (Symlink) ist wie eine Verknüpfung auf ein Ziel:
  ln -s <ZIEL> <LINK_NAME>
Wichtig: Gib den Pfad zum Ziel am besten absolut an (mit ~/lpic-gym/...),
damit der Link aus jedem Ordner heraus funktioniert!
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: DER EXAKTE BEFEHL ===
Führe aus:
  ln -s ~/lpic-gym/arena/core/mother.cfg ~/lpic-gym/arena/nav/boot.cfg
Prüfe danach mit: ls -l ~/lpic-gym/arena/nav/
H2
      ;;
    2)
      echo "REACTOR_OVERRIDE_CODE_800" > "$ARENA/reactor/key.dat"
      MISSION="LEVEL 2 (Hardlink): Sichert den Reaktor-Key! Erstelle einen HARDLINK von reactor/key.dat nach backup/key.bak (gleiche Inode!)."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: HARDLINKS & INODES ===
Ein Hardlink (ohne -s) verweist direkt auf denselben Datenblock (Inode)
auf der Festplatte. Selbst wenn das Original gelöscht wird, bleiben die Daten!
  ln <QUELLE> <ZIEL_HARDLINK>
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: HARDLINK ERSTELLEN & INODE PRÜFEN ===
Führe aus:
  ln ~/lpic-gym/arena/reactor/key.dat ~/lpic-gym/arena/backup/key.bak
Prüfe mit 'ls -li reactor/key.dat backup/key.bak':
Die erste Zahl ganz links (die Inode-Nummer) muss bei beiden identisch sein!
H2
      ;;
    3)
      echo "AIRLOCK_SEALED" > "$ARENA/core/seal.ok"
      ln -s "$ARENA/core/seal.ok" "$ARENA/airlock/gate_north.link"
      ln -s "$ARENA/core/seal.ok" "$ARENA/airlock/gate_south.link"
      # 3 defekte (dangling) Links anlegen
      ln -s "$ARENA/core/ghost_1.missing" "$ARENA/airlock/xenomorph_vent1.link"
      ln -s "$ARENA/core/ghost_2.missing" "$ARENA/airlock/skynet_backdoor.link"
      ln -s "$ARENA/core/ghost_3.missing" "$ARENA/airlock/corrupt_sector.link"
      MISSION="LEVEL 3 (Dangling Links): In arena/airlock/ liegen 3 kaputte Symlinks (Ziel fehlt!). Lösche NUR die defekten Links!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: DEFEKTE SYMLINKS FINDEN ===
Mit 'find -L' folgt Linux symbolischen Links. Zeigt ein Link ins Leere,
bleibt er als Typ 'l' (Link) übrig:
  find -L ~/lpic-gym/arena/airlock -type l
Oder schau dir mit 'ls -l airlock/' an, welche Ziele gar nicht existieren!
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: DEFEKTE LINKS LÖSCHEN ===
Lösche die 3 kaputten Links einzeln mit 'rm' oder direkt per find:
  find -L ~/lpic-gym/arena/airlock -type l -delete
(Achtung: gate_north.link und gate_south.link müssen erhalten bleiben!)
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      # Prüfen ob nav/boot.cfg ein Symlink ist und auf core/mother.cfg zeigt
      if [ -L "$ARENA/nav/boot.cfg" ] && [ "$(readlink -f "$ARENA/nav/boot.cfg")" == "$(readlink -f "$ARENA/core/mother.cfg")" ]; then
        return 0
      fi
      ;;
    2)
      # Prüfen ob backup/key.bak existiert, KEIN Symlink ist, und dieselbe Inode hat
      if [ -f "$ARENA/backup/key.bak" ] && [ ! -L "$ARENA/backup/key.bak" ]; then
        INODE_SRC=$(stat -c %i "$ARENA/reactor/key.dat" 2>/dev/null)
        INODE_DST=$(stat -c %i "$ARENA/backup/key.bak" 2>/dev/null)
        [ -n "$INODE_SRC" ] && [ "$INODE_SRC" == "$INODE_DST" ] && return 0
      fi
      ;;
    3)
      # Prüfen ob 0 defekte Links übrig sind und die 2 intakten noch leben
      BROKEN=$(find -L "$ARENA/airlock" -type l 2>/dev/null | wc -l)
      VALID=$(find "$ARENA/airlock" -type l 2>/dev/null | wc -l)
      [ "$BROKEN" -eq 0 ] && [ "$VALID" -eq 2 ] && return 0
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
      echo "🤖 LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🤖 LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Softlink:   ln -s <ZIEL> <LINK>"
    echo "  Hardlink:   ln <QUELLE> <ZIEL>"
    echo "  Inodes:     ls -li"
    echo "  Broken:     find -L airlock/ -type l"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 SYSTEM WIEDERHERGESTELLT! (+100 PUNKTE)    "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Warte auf intakte Verbindung...            "
      echo "   Hilfe nötig? cat ~/lpic-gym/arena/hints/hint1"
    fi
    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Skynet übernimmt. Score: $SCORE"
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done

clear
echo "============================================="
echo "🏆 NOSTROMO GESICHERT & SKYNET GESTOPPT!"
echo "   Endstand: $SCORE / 300 Punkte"
echo "============================================="
