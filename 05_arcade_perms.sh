#!/bin/bash
# LPIC-ARCADE 05: ALIEN - MU/TH/UR & SPECIAL ORDER 937 (KISS: nur chmod / LPIC 104.5)

ARENA="$HOME/lpic-gym/arena"
trap "rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT

SCORE=0
LEVEL=1
TIME_LIMIT=120

clear
cat << 'INTRO'
=============================================
👽 LPIC-ARCADE 05: NOSTROMO / ORDER 937 👽
=============================================
STORY & MISSION (KISS - Nur chmod / LPIC 104.5):
Ash bricht die Quarantäne, lässt das Team mit
dem Facehugger an Bord und versteckt geheime
Weyland-Yutani-Befehle vor Ripley!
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
  mkdir -p "$ARENA"/{airlock,muthur,crew_logs,medbay,hints}

  case $1 in
    1)
      echo -e "#!/bin/bash\necho INNER_HATCH_OPEN" > "$ARENA/airlock/inner_hatch.sh"
      chmod 777 "$ARENA/airlock/inner_hatch.sh"

      MISSION="LEVEL 1 (Quarantäne-Bruch): Ash hat airlock/inner_hatch.sh auf 777 gesetzt! Verriegle die Schleuse wieder: Nur der Besitzer darf lesen & schreiben (600)."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: QUARANTÄNE-SCHLEUSE VERRIEGELN ===
Ripley überstimmt Ashs offenen Zugriff (777 = rwxrwxrwx):
600 bedeutet: Besitzer = Lesen+Schreiben (4+2=6), Gruppe = 0, Andere = 0.
Prüfe die aktuellen Rechte mit: ls -l airlock/
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: DER EXAKTE CHMOD-BEFEHL ===
  chmod 600 ~/lpic-gym/arena/airlock/inner_hatch.sh
Prüfe danach mit 'ls -l airlock/': Dort steht jetzt -rw-------.
H2
      ;;
    2)
      cat << 'ORDER' > "$ARENA/muthur/order_937.txt"
PRIORITY ONE: INSURE RETURN OF ORGANISM FOR ANALYSIS.
ALL OTHER CONSIDERATIONS SECONDARY. CREW EXPENDABLE.
ORDER
      chmod 000 "$ARENA/muthur/order_937.txt"

      MISSION="LEVEL 2 (Special Order 937): Ripley ist im MU/TH/UR-Raum! Ash hat muthur/order_937.txt auf 000 gesperrt. Gib dir Leserechte (600), um die Datei freizuschalten!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: GESPERRTE WEYLAND-DATEI ÖFFNEN ===
Mit Berechtigung 000 (----------) darf niemand die Datei lesen.
Als Besitzer der Datei kannst du dir mit chmod selbst wieder Rechte geben:
  chmod 600 <DATEI>   (oder symbolisch: chmod u+rw <DATEI>)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: SPECIAL ORDER 937 LESEN ===
Führe aus:
  chmod 600 ~/lpic-gym/arena/muthur/order_937.txt
Lies danach Ashs geheimen Befehl mit: cat ~/lpic-gym/arena/muthur/order_937.txt
H2
      ;;
    3)
      chmod 777 "$ARENA/crew_logs"
      touch "$ARENA/medbay/cryo_unit" "$ARENA/medbay/ash_override_tool"
      chmod 755 "$ARENA/medbay/cryo_unit"
      chmod 4755 "$ARENA/medbay/ash_override_tool"

      MISSION="LEVEL 3 (Ash entlarvt!): 1) Setze auf crew_logs/ das Sticky Bit (1777), damit Ash keine Beweise löscht. 2) Finde Ashs SUID-Falle (4000) in medbay/ und setze sie auf 755!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: STICKY BIT (1777) & SUID-FALLE (4000) ===
- Sticky Bit auf Ordner: chmod 1777 crew_logs  (oder chmod +t crew_logs)
- SUID-Falle finden: 'ls -l medbay/' zeigt ein 's' (-rwsr-xr-x)
  oder per find: find ~/lpic-gym/arena/medbay -perm -4000
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: BEIDE BEFEHLE AUSFÜHREN ===
  chmod 1777 ~/lpic-gym/arena/crew_logs
  chmod 755 ~/lpic-gym/arena/medbay/ash_override_tool
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      P1=$(stat -c %a "$ARENA/airlock/inner_hatch.sh" 2>/dev/null)
      [ "$P1" == "600" ] && return 0
      ;;
    2)
      P2=$(stat -c %a "$ARENA/muthur/order_937.txt" 2>/dev/null)
      [ "$P2" == "600" ] || [ "$P2" == "400" ] && return 0
      ;;
    3)
      P_DIR=$(stat -c %a "$ARENA/crew_logs" 2>/dev/null)
      P_SUID=$(stat -c %a "$ARENA/medbay/ash_override_tool" 2>/dev/null)
      [ "$P_DIR" == "1777" ] && [ "$P_SUID" == "755" ] && return 0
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
      echo "👽 LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "👽 LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Prüfen:     ls -la  /  stat -c '%a %n' *"
    echo "  Rechte:     chmod 600 / 1777 / 755"
    echo "  SUID-Suche: find . -perm -4000"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 SEKTOR GESICHERT! (+100 PUNKTE)           "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Ashs Sabotage ist noch aktiv...           "
      echo "   Hilfe nötig? cat ~/lpic-gym/arena/hints/hint1"
    fi
    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Ash übernimmt. Score: $SCORE"
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done

clear
echo "============================================="
echo "🏆 ASH ENTLARVT! ORDER 937 AUFGEDECKT! (300)"
echo "============================================="
