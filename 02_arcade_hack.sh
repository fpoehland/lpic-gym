#!/bin/bash
# LPIC-ARCADE 02: SERVER-HACK v2 (Flackerfrei + CLMystery-Hints)

ARENA="$HOME/lpic-gym/arena"
trap "rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT

SCORE=0
LEVEL=1
TIME_LIMIT=120

clear
cat << 'INTRO'
=============================================
🕵️ LPIC-ARCADE 02: SERVER-HACK DEFENDER 🕵️
=============================================
SO LÄUFT ES:
- Rechts ist dein Ermittlungs-Terminal:
    cd ~/lpic-gym/arena
- Wenn du hängst, lies die Hinweise im Ordner:
    cat hints/hint1
    cat hints/hint2
- Sobald die Lösungsdatei in arena/ liegt,
  schaltet links das Level auf GRÜN!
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
  mkdir -p "$ARENA"/{logs,etc,var/tmp,home/admin,hints}

  case $1 in
    1)
      BAD_IP="185.220.101.$((RANDOM % 200 + 10))"
      for i in {1..60}; do
        echo "Dec 06 01:$((RANDOM%59)):11 srv sshd[$i]: Failed password for user from 192.168.1.$((RANDOM%15+2)) port 44$i ssh2" >> "$ARENA/logs/auth.log"
      done
      for i in {1..18}; do
        echo "Dec 06 02:1$((i%9)):05 srv sshd[9$i]: Failed password for root from $BAD_IP port 51$i ssh2" >> "$ARENA/logs/auth.log"
      done
      ANSWER="$BAD_IP"
      TARGET_FILE="$ARENA/attacker.ip"
      MISSION="LEVEL 1 (Brute-Force): Finde die IP mit den meisten 'Failed password' in logs/auth.log -> speichere NUR die IP in arena/attacker.ip"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: SPALTEN AUSSCHNEIDEN MIT CUT ===
Schau dir erst eine Zeile an: head -n 1 logs/auth.log
Zähle die Wörter (getrennt durch Leerzeichen):
1=Dec 2=06 3=01:.. 4=srv 5=sshd 6=Failed 7=password 8=for 9=user 10=from 11=IP!
Mit cut schneidest du genau Feld 11 heraus:
  grep "Failed password" logs/auth.log | cut -d ' ' -f 11
(-d ' ' = Trennzeichen Leerzeichen | -f 11 = 11. Feld)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: ZÄHLEN & RICHTIG SPEICHERN ===
1. Sortieren & zählen:
   grep "Failed password" logs/auth.log | cut -d ' ' -f 11 | sort | uniq -c | sort -nr
2. Pfad-Falle vermeiden:
   Bist du in arena/logs/, liegt arena/ eine Ebene HÖHER (..):
   echo "DEINE_IP" > ../attacker.ip
   (Oder von überall sicher mit Tilde: > ~/lpic-gym/arena/attacker.ip)
H2
      ;;
    2)
      HACK_USER="ghost_admin_$((RANDOM % 90 + 10))"
      cat << 'PASSWD' > "$ARENA/etc/passwd"
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
frank:x:1000:1000:Frank:/home/frank:/bin/bash
PASSWD
      echo "$HACK_USER:x:0:0:Backdoor:/tmp:/bin/bash" >> "$ARENA/etc/passwd"
      ANSWER="$HACK_USER"
      TARGET_FILE="$ARENA/backdoor.user"
      MISSION="LEVEL 2 (Backdoor): In etc/passwd hat sich ein 2. User mit UID 0 (Root) versteckt -> schreibe den Namen in arena/backdoor.user"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: /etc/passwd & CUT MIT DOPPELPUNKT ===
In etc/passwd sind die Felder durch Doppelpunkt (:) getrennt:
Feld 1 = Benutzername | Feld 2 = x | Feld 3 = UID (0 = Root!)
Suche nach ':0:' in etc/passwd:
  grep ":0:" etc/passwd
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: NUR DEN NAMEN AUSSCHNEIDEN ===
Mit cut -d ':' -f 1 holst du dir das 1. Feld vor dem Doppelpunkt:
  grep ":0:" etc/passwd | cut -d ':' -f 1
Speichere den Backdoor-Namen in ~/lpic-gym/arena/backdoor.user!
H2
      ;;
    3)
      SECRET_KEY="KEY-$((RANDOM % 8999 + 1000))-LPIC"
      echo "KEY=FAKE-1111" > "$ARENA/home/admin/.bashrc_bak"
      dd if=/dev/zero bs=2500 count=1 2>/dev/null | tr '\0' 'A' > "$ARENA/var/tmp/.sys_cache_x"
      echo -e "\n$SECRET_KEY" >> "$ARENA/var/tmp/.sys_cache_x"
      ANSWER="$SECRET_KEY"
      TARGET_FILE="$ARENA/secret.key"
      MISSION="LEVEL 3 (Rootkit-Suche): Finde in arena/ die versteckte Datei (> 2 KB) und schreibe den KEY-... in arena/secret.key"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: VERSTECKTE DATEIEN & GRÖSSE MIT FIND ===
Versteckte Dateien beginnen in Linux mit einem Punkt (.).
Suche ab ~/lpic-gym/arena nach Dateien (-type f) größer als 2 KB (-size +2k):
  find ~/lpic-gym/arena -type f -name ".*" -size +2k
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: KEY AUSLESEN & SPEICHERN ===
Lies die gefundene Datei mit cat oder grep "KEY-" aus:
  grep "KEY-" ~/lpic-gym/arena/var/tmp/.sys_cache_x
Und speichere den reinen Key in ~/lpic-gym/arena/secret.key!
H2
      ;;
  esac
}

while [ "$LEVEL" -le 3 ]; do
  setup_level "$LEVEL"
  ELAPSED=0
  clear

  while true; do
    # Flackerfrei nach oben links springen statt clear!
    tput cup 0 0
    echo "============================================="
    if [ "$USE_TIMER" -eq 1 ]; then
      REM=$((TIME_LIMIT - ELAPSED))
      echo "🕵️ LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🕵️ LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Filtern:    grep 'Muster' datei"
    echo "  Spalten:    cut -d ' ' -f 11  /  cut -d ':' -f 1"
    echo "  Zählen:     sort | uniq -c | sort -nr"
    echo "  Abgeben:    echo 'WERT' > ~/lpic-gym/arena/..."
    echo "============================================="

    if [ -f "$TARGET_FILE" ]; then
      USER_VAL=$(tr -d ' \r\n' < "$TARGET_FILE")
      if [ "$USER_VAL" == "$ANSWER" ]; then
        echo ""
        echo "🟢 TREFFER! '$ANSWER' ist korrekt! (+100)    "
        tput ed
        SCORE=$((SCORE + 100))
        read -p ">>> Drücke [ENTER] für die nächste Stufe! <<<"
        break
      else
        echo "🔴 Datei da, aber Inhalt falsch: '$USER_VAL'   "
        echo "   Schau in: cat ~/lpic-gym/arena/hints/hint2"
      fi
    else
      echo "⏳ Warte auf: $(basename "$TARGET_FILE")          "
      echo "   Hilfe nötig? cat ~/lpic-gym/arena/hints/hint1"
    fi
    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Gesucht war: $ANSWER"
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done

clear
echo "============================================="
echo "🏆 SERVER GERETTET! ALLE 3 LEVEL GELÖST!"
echo "   Endstand: $SCORE / 300 Punkte"
echo "============================================="
