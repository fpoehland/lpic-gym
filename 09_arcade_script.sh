#!/bin/bash
# =============================================================================
# LPIC-ARCADE 09: SHELL SCRIPTING DRILL (Shebang, Exit-Codes, If/Else, Loops)
# =============================================================================

ARENA="$HOME/lpic-gym/arena"

# Nur den INHALT von ARENA leeren (Inode-Fix: Terminal bleibt im Ordner!)
clear_arena() {
  mkdir -p "$ARENA"
  rm -rf "${ARENA:?}"/*
}

cleanup() {
  rm -rf "$ARENA"
}
trap "cleanup; exit" SIGINT SIGTERM EXIT
clear_arena

SCORE=0
LEVEL=1
MAX_LEVEL=3
TIME_LIMIT=180

clear
cat << 'INTRO'
=============================================
📜 LPIC-ARCADE 09: SHELL SCRIPTING DRILL 📜
=============================================
STORY & MISSION (LPIC-1 105 / RHCSA):
Automatisierung ist dein bester Freund.
Baue drei kleine Bash-Skripte mit sauberem
Shebang, Exit-Codes, Verzweigungen und
Schleifen!
- Rechts ist dein Terminal:
    cd ~/lpic-gym/arena
- Tipps jederzeit unter:
    cat hints/hint1  (Konzept & Erklärung)
    cat hints/hint2  (Schablone / Grundgerüst)
    cat hints/hint3  (Typische Stolperfallen)
    cat hints/hint4  (Komplettlösung)
=============================================
INTRO

read -p "Zeitdruck aktivieren? (j/n) [Standard: n]: " TIMER_CHOICE
if [[ "$TIMER_CHOICE" =~ ^[JjYy]$ ]]; then
  USE_TIMER=1
else
  USE_TIMER=0
fi

setup_level() {
  clear_arena
  mkdir -p "$ARENA/hints"

  case $1 in
    1)
      printf "echo \"Core stabil\"\nexit 1\n" > "$ARENA/check_core.sh"
      chmod 644 "$ARENA/check_core.sh"
      MISSION="LEVEL 1 (Shebang, Rechte & Exit-Code): Das Skript 'check_core.sh' hat keinen Shebang (#!/bin/bash), ist nicht ausführbar (chmod +x) und liefert Exit-Code 1 statt 0. Repariere es!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: DIE 3 BAUSTEINE EINES SKRIPTS ===
1. SHEBANG (Zeile 1):
   '#!/bin/bash' sagt Linux: "Führe diese Datei mit der Bash aus!"
   Muss ganz oben in der allerersten Zeile stehen.

2. AUSFÜHRBAR MACHEN:
   Neue Textdateien dürfen erstmal nicht gestartet werden (644 = rw-r--r--).
   Mit 'chmod +x datei.sh' gibst du ihr das 'x' (execute / ausführen).

3. EXIT-CODE ($?):
   Jedes Programm meldet am Ende eine Zahl an Linux zurück:
     exit 0 = Alles super / Erfolg!
     exit 1 (bis 255) = Irgendwas ist schiefgelaufen / Fehler!
   Den letzten Exit-Code kannst du im Terminal abfragen mit: echo $?
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: SCHABLONE / GRUNDGERÜST ===
Öffne die Datei z.B. mit: nano ~/lpic-gym/arena/check_core.sh
Sie muss so aufgebaut sein:

#!/bin/bash
echo "Core stabil"
exit <HIER_DIE_RICHTIGE_ZAHL>

Danach im Terminal ausführbar machen:
  chmod +x ~/lpic-gym/arena/check_core.sh
H2

      cat << 'H3' > "$ARENA/hints/hint3"
=== HINT 3: TESTEN & STOLPERFALLEN ===
1. Teste dein Skript selbst im rechten Terminal:
     ./check_core.sh
   Danach sofort prüfen:
     echo $?
   -> Da muss '0' stehen!

2. Falls 'Permission denied' kommt, fehlt noch: chmod +x check_core.sh
3. Falls der Shebang falsch ist: #!/bin/bash (kein Leerzeichen nach #!)
H3

      cat << 'H4' > "$ARENA/hints/hint4"
=== HINT 4: KOMPLETTLÖSUNG ===
cat << 'SCRIPT' > ~/lpic-gym/arena/check_core.sh
#!/bin/bash
echo "Core stabil"
exit 0
SCRIPT
chmod +x ~/lpic-gym/arena/check_core.sh
H4
      ;;

    2)
      MISSION="LEVEL 2 (Parameter & if/else): Erstelle ein ausführbares Skript 'alarm.sh'. Wenn man es mit './alarm.sh critical' aufruft, soll es 'ALARM' ausgeben - bei jedem anderen Wert 'OK'!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: WAS SIND $0, $1, $2 ... IN DER BASH? ===
Wenn du ein Skript mit Wörtern (Argumenten) dahinter aufrufst,
steckt die Bash diese automatisch in nummerierte Variablen:

  ./alarm.sh  critical  test
     $0          $1      $2

  $0 = Der Name des Skripts selbst ('./alarm.sh')
  $1 = Das 1. Wort dahinter ('critical')
  $2 = Das 2. Wort dahinter ('test')
  $# = Anzahl der übergebenen Wörter (hier: 2)

Für unser Level prüfen wir also, was in "$1" steht!
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: SCHABLONE FÜR IF / ELSE ===
In der Bash beginnt ein 'if' und endet rückwärts mit 'fi':

#!/bin/bash
if [ "$1" = "critical" ]; then
  echo "HIER_TEXT_FÜR_ALARM"
else
  echo "HIER_TEXT_FÜR_OK"
fi

Nicht vergessen: chmod +x ~/lpic-gym/arena/alarm.sh
H2

      cat << 'H3' > "$ARENA/hints/hint3"
=== HINT 3: TYPISCHE BASH-STOLPERFALLEN ===
1. LEERZEICHEN IN [ ... ]:
   FALSCH:  if ["$1"="critical"]; then
   RICHTIG: if [ "$1" = "critical" ]; then
   (Nach '[' und vor ']' und um das '=' MUSS ein Leerzeichen!)

2. QUOTES UM "$1":
   Schreibe immer "$1" statt $1. Falls jemand das Skript ohne Wort
   dahinter aufruft, stürzt der Vergleich sonst ab.

3. SELBST TESTEN:
   ./alarm.sh critical   -> muss ALARM ausgeben
   ./alarm.sh normal     -> muss OK ausgeben
H3

      cat << 'H4' > "$ARENA/hints/hint4"
=== HINT 4: KOMPLETTLÖSUNG ===
cat << 'SCRIPT' > ~/lpic-gym/arena/alarm.sh
#!/bin/bash
if [ "$1" = "critical" ]; then
  echo "ALARM"
else
  echo "OK"
fi
SCRIPT
chmod +x ~/lpic-gym/arena/alarm.sh
H4
      ;;

    3)
      touch "$ARENA/sys.log" "$ARENA/auth.log" "$ARENA/kernel.log"
      MISSION="LEVEL 3 (for-Schleife): Im Ordner liegen 3 .log-Dateien. Schreibe ein ausführbares Skript 'backup_logs.sh', das per for-Schleife jede *.log-Datei nach <datei>.bak kopiert (z.B. sys.log.bak)!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: WIE FUNKTIONIERT EINE FOR-SCHLEIFE? ===
Eine for-Schleife geht eine Liste von Dateien nacheinander durch:

  for f in *.log; do
    ... mach etwas mit "$f" ...
  done

- 'f' ist nur ein frei gewählter Variablenname (steht für 'file').
- Beim 1. Durchlauf ist $f = auth.log
- Beim 2. Durchlauf ist $f = kernel.log
- Beim 3. Durchlauf ist $f = sys.log
- 'do' startet den Wiederholungsblock, 'done' beendet ihn.
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: SCHABLONE & WARUM "${f}.bak"? ===
Um an eine Variable direkt Text (.bak) anzuhängen, nutzt man
geschweifte Klammern: "${f}.bak"
(Ohne Klammern sucht Bash sonst nach einer Variable namens $f.bak!)

Grundgerüst für ~/lpic-gym/arena/backup_logs.sh:

#!/bin/bash
for f in *.log; do
  cp "$f" "${f}.bak"
done

Danach ausführbar machen: chmod +x ~/lpic-gym/arena/backup_logs.sh
H2

      cat << 'H3' > "$ARENA/hints/hint3"
=== HINT 3: TESTEN & PRÜFEN ===
1. Erst ausführbar machen:
     chmod +x ~/lpic-gym/arena/backup_logs.sh
2. Im rechten Terminal testen:
     ./backup_logs.sh
3. Mit 'ls -l' prüfen, ob diese 3 Dateien entstanden sind:
     auth.log.bak, kernel.log.bak, sys.log.bak
H3

      cat << 'H4' > "$ARENA/hints/hint4"
=== HINT 4: KOMPLETTLÖSUNG ===
cat << 'SCRIPT' > ~/lpic-gym/arena/backup_logs.sh
#!/bin/bash
for f in *.log; do
  cp "$f" "${f}.bak"
done
SCRIPT
chmod +x ~/lpic-gym/arena/backup_logs.sh
H4
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      F="$ARENA/check_core.sh"
      [ -x "$F" ] || return 1
      head -n 1 "$F" | grep -q "^#!/bin/bash" || return 1
      OUT=$("$F" 2>/dev/null)
      RC=$?
      [ "$RC" -eq 0 ] && [ "$OUT" = "Core stabil" ] && return 0
      ;;
    2)
      F="$ARENA/alarm.sh"
      [ -x "$F" ] || return 1
      head -n 1 "$F" | grep -q "^#!/bin/bash" || return 1
      OUT1=$("$F" critical 2>/dev/null)
      OUT2=$("$F" normal 2>/dev/null)
      [ "$OUT1" = "ALARM" ] && [ "$OUT2" = "OK" ] && return 0
      ;;
    3)
      F="$ARENA/backup_logs.sh"
      [ -x "$F" ] || return 1
      head -n 1 "$F" | grep -q "^#!/bin/bash" || return 1
      (cd "$ARENA" && ./backup_logs.sh >/dev/null 2>&1)
      [ -f "$ARENA/sys.log.bak" ] && [ -f "$ARENA/auth.log.bak" ] && [ -f "$ARENA/kernel.log.bak" ] && return 0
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
      echo "📜 LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "📜 LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1 (bis hint4)"
    echo "  Prüfen:     ls -l | ./skript.sh | echo \$?"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 SKRIPT FUNKTIONIERT SAUBER! (+100 PUNKTE) "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Warte auf lauffähiges Skript...           "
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
echo "🏆 SHELL SCRIPTING DRILL KOMPLETT! (300/300)"
echo "============================================="
