#!/bin/bash
# LPIC-ARCADE 01: PROCESS MISSIONEN (Flackerfrei)

trap "pkill -f 'invader_|friendly_' 2>/dev/null; exit" SIGINT SIGTERM EXIT
pkill -f 'invader_|friendly_' 2>/dev/null

SCORE=0
LEVEL=1
TIME_LIMIT=60

clear
cat << 'INTRO'
=============================================
👾 LPIC-ARCADE 01: PROCESS MISSIONEN 👾
=============================================
SO LÄUFT ES:
- Rechts ist dein Linux-Cockpit (2. Fenster).
- Links siehst du deine aktuelle Mission +
  einen Spickzettel mit den LPIC-Befehlen.
- Das nächste Level startet erst, wenn das
  aktuelle komplett gelöst ist!
=============================================
INTRO

read -p "Zeitdruck aktivieren? (j/n) [Standard: n]: " TIMER_CHOICE
if [[ "$TIMER_CHOICE" =~ ^[JjYy]$ ]]; then
  USE_TIMER=1
else
  USE_TIMER=0
fi

spawn_friendly() { bash -c "exec -a friendly_worker sleep 600" & }
spawn_drone()    { bash -c "exec -a invader_drone sleep 600" & }
spawn_boss()     { bash -c "trap '' TERM; exec -a invader_BOSS sleep 600" & }
spawn_hog()      { bash -c "trap '' TERM; exec -a invader_HOG sleep 600" & }

while true; do
  case $LEVEL in
    1)
      MISSION="LEVEL 1 (Einstieg): Beende alle 'invader_drone' Prozesse. Verschone 'friendly_worker'!"
      spawn_friendly; spawn_friendly
      spawn_drone; spawn_drone
      ;;
    2)
      MISSION="LEVEL 2 (Gepanzert): Ein 'invader_BOSS' blockiert normales kill! Nutze Signal -9 (SIGKILL)."
      spawn_friendly; spawn_friendly
      spawn_drone; spawn_boss
      ;;
    3)
      MISSION="LEVEL 3 (Priorität): Setze den Nice-Wert von 'invader_HOG' mit renice auf +19!"
      spawn_friendly; spawn_friendly
      spawn_hog
      ;;
    *)
      MISSION="LEVEL $LEVEL (Endlos-Mix): Räume alle Invader-Typen gleichzeitig aus dem RAM!"
      spawn_friendly; spawn_friendly; spawn_friendly
      spawn_drone; spawn_drone; spawn_boss; spawn_hog
      ;;
  esac

  ELAPSED=0
  clear

  while true; do
    for pid in $(pgrep -f "invader_HOG"); do
      ni=$(ps -o ni= -p "$pid" 2>/dev/null | tr -d ' ')
      [ -n "$ni" ] && [ "$ni" -ge 15 ] && kill -9 "$pid" 2>/dev/null
    done

    ALIVE=$(pgrep -f "invader_" | wc -l)
    FRIENDLY=$(pgrep -f "friendly_" | wc -l)

    tput cup 0 0
    echo "============================================="
    if [ "$USE_TIMER" -eq 1 ]; then
      REM=$((TIME_LIMIT - ELAPSED))
      echo "👾 LEVEL: $LEVEL | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "👾 LEVEL: $LEVEL | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "STATUS:"
    echo "  Übrige Gegner:       $ALIVE   "
    echo "  Freundliche Dienste: $FRIENDLY (müssen leben!)"
    echo "============================================="
    echo "SPICKZETTEL (rechts im 2. Fenster tippen):"
    echo "  Suchen:  ps -eo pid,ni,args | grep [i]nvader"
    echo "  Drohne:  kill <PID>  /  pkill -f drone"
    echo "  Boss:    kill -9 <PID> / pkill -9 -f BOSS"
    echo "  Hog:     renice 19 -p <PID>"
    echo "============================================="

    if [ "$ALIVE" -eq 0 ]; then
      echo ""
      if [ "$FRIENDLY" -lt 2 ]; then
        echo "⚠️  LEVEL GESCHAFFT, ABER FRIENDLY GETROFFEN!"
        echo "    (+50 Punkte statt 100)"
        SCORE=$((SCORE + 50))
      else
        echo "🎉 PERFEKT! LEVEL $LEVEL GELÖST! (+100 Punkte)"
        SCORE=$((SCORE + 100))
      fi
      tput ed
      pkill -f "friendly_" 2>/dev/null
      read -p ">>> Drücke [ENTER] für Level $((LEVEL + 1))! <<<"
      break
    fi

    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Game Over. Score: $SCORE"
      pkill -f "invader_|friendly_" 2>/dev/null
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done
