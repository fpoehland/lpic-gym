#!/bin/bash
# LPIC-ARCADE 04: MITNICK IN LITTLE CHINA (Netzwerk, Ports, DNS/Hosts, Sockets - LPIC 109)

ARENA="$HOME/lpic-gym/arena"
trap "pkill -f 'mitnick_port_' 2>/dev/null; rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT
pkill -f 'mitnick_port_' 2>/dev/null

SCORE=0
LEVEL=1
TIME_LIMIT=120

clear
cat << 'INTRO'
=============================================
🐉 LPIC-ARCADE 04: MITNICK IN LITTLE CHINA 🐉
=============================================
STORY & MISSION:
Kevin Mitnick hat sich ins Subnetz von Little
China eingeklinkt, Backdoor-Ports geöffnet
und lokale Host-Einträge manipuliert!
- Rechts ist dein Netzwerk-Cockpit:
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
  pkill -f 'mitnick_port_' 2>/dev/null
  rm -rf "$ARENA"
  mkdir -p "$ARENA"/{etc,logs,hints}

  case $1 in
    1)
      # Zufälligen hohen Port öffnen (31000 - 39999)
      SECRET_PORT=$((RANDOM % 8999 + 31000))
      python3 -c "
import socket, time
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', $SECRET_PORT))
s.listen(1)
while True: time.sleep(1)
" "mitnick_port_$SECRET_PORT" >/dev/null 2>&1 &

      ANSWER="$SECRET_PORT"
      TARGET_FILE="$ARENA/backdoor.port"
      MISSION="LEVEL 1 (Port-Scan): Mitnick hat lokal einen TCP-Port (> 30000) geöffnet! Finde ihn mit 'ss' und speichere die Portnummer in arena/backdoor.port"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: OFFENE PORTS MIT SS (SOCKET STATISTICS) ===
Der moderne Nachfolger von netstat ist 'ss'.
Mit diesen Optionen siehst du alle lauschenden TCP-Ports als Zahlen:
  ss -tln
(-t = TCP | -l = listening/lauschend | -n = numerisch, keine Dienstnamen)
Schau auf 127.0.0.1:<PORT> nach einem Port über 30000!
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: PORTNUMMER SPEICHERN ===
Du kannst den Port auch direkt herausfiltern:
  ss -tln | grep "127.0.0.1:3"
Schreibe NUR die 5-stellige Portnummer in die Zieldatei:
  echo "DEIN_PORT" > ~/lpic-gym/arena/backdoor.port
H2
      ;;
    2)
      REAL_IP="10.88.42.$((RANDOM % 200 + 10))"
      cat << 'HOSTS' > "$ARENA/etc/hosts"
127.0.0.1       localhost
192.168.1.10    noodle-bar.chinatown.local
10.0.0.99       jade-palace.chinatown.local
192.168.1.55    dragon-gate.chinatown.local
HOSTS
      echo "Dec 06 23:11:04 router kernel: MITNICK_SPOOF_ALERT: jade-palace.chinatown.local real_ip=$REAL_IP" > "$ARENA/logs/net.log"
      echo "Dec 06 23:11:09 router kernel: ARP_CACHE_POISONED on eth0" >> "$ARENA/logs/net.log"

      MISSION="LEVEL 2 (DNS/Hosts-Spoofing): In etc/hosts zeigt 'jade-palace.chinatown.local' auf eine falsche IP! Lies die echte IP in logs/net.log und korrigiere etc/hosts."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: ECHTE IP IN DEN LOGS FINDEN ===
Schau in die Netzwerk-Logs:
  cat ~/lpic-gym/arena/logs/net.log
Dort steht hinter 'real_ip=' die echte IP-Adresse für jade-palace.chinatown.local.
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: ETC/HOSTS MIT SED KORRIGIEREN ===
Mit dem Stream-Editor 'sed' ersetzt du Text direkt in einer Datei:
  sed -i 's/10.0.0.99/ECHTE_IP/' ~/lpic-gym/arena/etc/hosts

Aufbau des Befehls (LPIC 103.7):
  -i          = in-place (speichert direkt in der Datei)
  s/ALT/NEU/  = substitute (ersetzt ALT durch NEU; ein 'g' am Ende = global/alle)

Prüfe danach mit: cat ~/lpic-gym/arena/etc/hosts
H2
      ;;
    3)
      KNOCK_PORT=$((RANDOM % 8999 + 41000))
      KNOCK_TOKEN="LO-PAN-$((RANDOM % 899 + 100))"
      echo "PORT=$KNOCK_PORT | SECRET_HANDSHAKE=$KNOCK_TOKEN" > "$ARENA/logs/intercept.txt"

      python3 -c "
import socket
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', $KNOCK_PORT))
s.listen(1)
conn, _ = s.accept()
data = conn.recv(1024).decode().strip()
if data == '$KNOCK_TOKEN':
    open('$ARENA/firewall.sealed', 'w').write('OK')
conn.close()
s.close()
" "mitnick_port_$KNOCK_PORT" >/dev/null 2>&1 &

      MISSION="LEVEL 3 (Packet-Injection): Lies Port & Secret-Handshake aus logs/intercept.txt und sende das Passwort per TCP an 127.0.0.1:<PORT>!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: DATEN AUSLESEN ===
Lies die abgefangene Nachricht:
  cat ~/lpic-gym/arena/logs/intercept.txt
Du brauchst den PORT (über 41000) und den Code hinter SECRET_HANDSHAKE= (z.B. LO-PAN-123).
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: TCP-PAKET SENDEN (OHNE EXTRA TOOLS) ===
Du kannst in der Bash direkt über /dev/tcp oder nc/python senden:
  echo "LO-PAN-XXX" > /dev/tcp/127.0.0.1/PORT
(Alternativ: echo "LO-PAN-XXX" | nc 127.0.0.1 PORT)
Sobald der Server das richtige Passwort empfängt, schließt er die Firewall!
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      if [ -f "$TARGET_FILE" ]; then
        USER_VAL=$(tr -d ' \r\n' < "$TARGET_FILE")
        [ "$USER_VAL" == "$ANSWER" ] && return 0
      fi
      ;;
    2)
      grep -q "^${REAL_IP}[[:space:]]\+jade-palace.chinatown.local" "$ARENA/etc/hosts" 2>/dev/null && return 0
      ;;
    3)
      [ -f "$ARENA/firewall.sealed" ] && return 0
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
      echo "🐉 LEVEL: $LEVEL/3 | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🐉 LEVEL: $LEVEL/3 | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Ports:      ss -tln"
    echo "  IP/Netz:    ip a  /  ip r"
    echo "  TCP-Send:   echo 'CODE' > /dev/tcp/127.0.0.1/PORT"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 VERBINDUNG GESICHERT! (+100 PUNKTE)       "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Drücke [ENTER] für das nächste Level! <<<"
      break
    else
      echo "⏳ Mitnick ist noch im Netz...               "
      echo "   Hilfe nötig? cat ~/lpic-gym/arena/hints/hint1"
    fi
    tput ed

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Mitnick entkommt. Score: $SCORE"
      pkill -f 'mitnick_port_' 2>/dev/null
      exit 0
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done

  LEVEL=$((LEVEL + 1))
done

clear
echo "============================================="
echo "🏆 LITTLE CHINA IST SICHER! MITNICK GESTOPPT!"
echo "   Endstand: $SCORE / 300 Punkte"
echo "============================================="
