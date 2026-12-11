#!/bin/bash
# =============================================================================
# LPIC-ARCADE TEMPLATE: <NUMMER> - <THEMA> (<LPIC-TOPIC>)
# =============================================================================

ARENA="$HOME/lpic-gym/arena"
PROC_PREFIX="arcade_dummy_"

cleanup() {
  rm -rf "$ARENA"
  pkill -f "$PROC_PREFIX" 2>/dev/null
}
trap "cleanup; exit" SIGINT SIGTERM EXIT
cleanup

SCORE=0
LEVEL=1
MAX_LEVEL=3
TIME_LIMIT=120

clear
cat << 'INTRO'
=============================================
🕹️  LPIC-ARCADE XX: <TITEL>  🕹️
=============================================
STORY & MISSION (<LPIC Topic>):
<Kurze Beschreibung in 3-4 Zeilen, max. 45
Zeichen pro Zeile für das Split-Screen-HUD>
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
  cleanup
  mkdir -p "$ARENA/hints"

  case $1 in
    1)
      MISSION="LEVEL 1 (<Unterthema>): <Aufgabenstellung>"
      # Beispiel-Setup: touch "$ARENA/datei.txt"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: <BEFEHL / KONZEPT> ===
<Erklärung + Basis-Syntax>
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: KONKRETER LÖSUNGSWEG ===
<Exakter Befehl zum Nachvollziehen>
H2
      ;;
    2)
      MISSION="LEVEL 2 (<Unterthema>): <Aufgabenstellung>"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1 ===
...
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2 ===
...
H2
      ;;
    3)
      MISSION="LEVEL 3 (<Unterthema>): <Aufgabenstellung>"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1 ===
...
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2 ===
...
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      # Prüfkriterium für Level 1 (0 = gelöst, 1 = noch offen)
      [ -f "$ARENA/solved_1" ] && return 0
      ;;
    2)
      [ -f "$ARENA/solved_2" ] && return 0
      ;;
    3)
      [ -f "$ARENA/solved_3" ] && return 0
      ;;
  esac
  return 1
}

while [ "$LEVEL" -le "$MAX_LEVEL" ]; do
  setup_level "$LEVEL"
  ELAPSED=0
  clear

  while true; do
    tput cup 0 0
    echo "============================================="
    if [ "$USE_TIMER" -eq 1 ]; then
      REM=$((TIME_LIMIT - ELAPSED))
      echo "🕹️  LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🕹️  LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Befehl 1:   <kurzer Syntax-Hinweis>"
    echo "  Befehl 2:   <kurzer Syntax-Hinweis>"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 SEKTOR GESICHERT! (+100 PUNKTE)           "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Warte auf System-Sync...                 "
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
echo "🏆 MISSION KOMPLETT! ($((MAX_LEVEL * 100))/$((MAX_LEVEL * 100)) PUNKTE)"
echo "============================================="
