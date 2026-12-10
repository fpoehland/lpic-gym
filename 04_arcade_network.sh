#!/bin/bash
# LPIC-ARCADE 04: MITNICK IN LITTLE CHINA v2 (ss -tulpn, netstat, ip, DNS - LPIC 109)

ARENA="$HOME/lpic-gym/arena"
trap "pkill -f 'mitnick_port_|mitnick_udp_' 2>/dev/null; rm -rf '$ARENA'; exit" SIGINT SIGTERM EXIT
pkill -f 'mitnick_port_|mitnick_udp_' 2>/dev/null

SCORE=0
LEVEL=1
TIME_LIMIT=150

clear
cat << 'INTRO'
=============================================
🐉 LPIC-ARCADE 04: MITNICK IN LITTLE CHINA 🐉
=============================================
STORY & MISSION (LPIC 109 - Netzwerk):
Kevin Mitnick hat sich ins Subnetz von Little
China eingeklinkt, einen UDP-Beacon geöffnet
und Netzwerk-Routen sowie DNS manipuliert!
- Rechts ist dein Netzwerk-Cockpit:
    cd ~/lpic-gym/arena
- Tipps jederzeit von überall abrufen:
    hint1    (Hinweis 1 / Erklärung)
    hint2    (Hinweis 2 / Lösungsweg)
=============================================
INTRO

read -p "Zeitdruck aktivieren? (j/n) [Standard: n]: " TIMER_CHOICE
if [[ "$TIMER_CHOICE" =~ ^[JjYy]$ ]]; then
  USE_TIMER=1
else
  USE_TIMER=0
fi

setup_level() {
  pkill -f 'mitnick_port_|mitnick_udp_' 2>/dev/null
  rm -rf "$ARENA"
  mkdir -p "$ARENA"/{etc,logs,hints}

  case $1 in
    1)
      # Zufälligen TCP-Köder und geheimen UDP-Port öffnen (31000 - 39999)
      TCP_DECOY=$((RANDOM % 4000 + 31000))
      SECRET_UDP=$((RANDOM % 4000 + 35001))

      python3 -c "
import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', $TCP_DECOY))
s.listen(1)
while True: time.sleep(1)
" "mitnick_port_$TCP_DECOY" >/dev/null 2>&1 &

      python3 -c "
import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(('127.0.0.1', $SECRET_UDP))
while True: time.sleep(1)
" "mitnick_udp_$SECRET_UDP" >/dev/null 2>&1 &

      ANSWER="$SECRET_UDP"
      TARGET_FILE="$ARENA/udp_beacon.port"
      MISSION="LEVEL 1 (Tulpen-Scan): Mitnick hat einen versteckten UDP-Beacon (> 35000) geöffnet! Finde den UDP-Port mit 'ss -tulpn' und speichere ihn in arena/udp_beacon.port"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: DIE ESELSBRÜCKE "TULPEN" (ss -tulpn vs. netstat) ===
Mit 'ss -tln' siehst du nur TCP-Ports – der UDP-Beacon bleibt unsichtbar!
Nutze die LPIC-Eselsbrücke "TULPEN" für ALLE Ports inkl. Prozessname:

  ss -tulpn

  -t = TCP-Sockets
  -u = UDP-Sockets (wichtig für DNS, DHCP, NTP & versteckte Beacons!)
  -l = Listening (alle lauschenden Ports)
  -p = Program / PID (zeigt den Prozessnamen, z. B. python3)
  -n = Numerisch (zeigt Portnummern statt Dienstnamen)

(Klassiker-Info: Früher nutzte man 'netstat -tulpn' – die Flags sind identisch!)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: UDP-PORT FILTEREN & SPEICHERN ===
1. Alle offenen UDP-Ports anzeigen:
   ss -ulpn
   (Suche auf 127.0.0.1:<PORT> nach einem Port über 35000 mit python3!)

2. Schreibe NUR die 5-stellige Portnummer in die Zieldatei:
   echo "DEIN_UDP_PORT" > ~/lpic-gym/arena/udp_beacon.port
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
      echo "Dec 10 20:11:04 router kernel: MITNICK_SPOOF_ALERT: jade-palace.chinatown.local real_ip=$REAL_IP" > "$ARENA/logs/net.log"
      echo "Dec 10 20:11:09 router kernel: ARP_CACHE_POISONED on eth0" >> "$ARENA/logs/net.log"

      MISSION="LEVEL 2 (DNS/Hosts-Spoofing): In etc/hosts zeigt 'jade-palace.chinatown.local' auf eine falsche IP! Lies die echte IP in logs/net.log und korrigiere etc/hosts."

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: ECHTE IP IN DEN LOGS FINDEN & DNS-REIHENFOLGE ===
Schau in die Netzwerk-Logs:
  cat ~/lpic-gym/arena/logs/net.log

LPIC-Wissen (Namensauflösung / NSS):
In /etc/nsswitch.conf steht meist 'hosts: files dns'.
Deshalb wird /etc/hosts ('files') VOR jedem DNS-Server ('dig'/'host') geprüft!
(Mit 'getent hosts <name>' prüft Linux genau diese System-Reihenfolge.)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: ETC/HOSTS MIT SED KORRIGIEREN ===
Ersetze die falsche IP (10.0.0.99) durch die echte IP aus logs/net.log:
  sed -i 's/10.0.0.99/ECHTE_IP/' ~/lpic-gym/arena/etc/hosts

Prüfe danach mit:
  cat ~/lpic-gym/arena/etc/hosts
H2
      ;;
    3)
      GW_IP="172.16.99.1"
      cat << 'NETINFO' > "$ARENA/logs/ip_snapshot.txt"
=== AUSGABE VON: ip -br a ===
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             172.16.99.42/24 fe80::20c:29ff:fe1a:2b3c/64
wg0              DOWN           10.200.0.2/24

=== AUSGABE VON: ip route ===
default via 172.16.99.1 dev eth0 proto static
172.16.99.0/24 dev eth0 proto kernel scope link src 172.16.99.42
NETINFO

      ANSWER="$GW_IP"
      TARGET_FILE="$ARENA/gateway.ip"
      MISSION="LEVEL 3 (Routing & Interfaces): Analysiere logs/ip_snapshot.txt ('ip -br a' & 'ip route'). Speichere die IP des Standard-Gateways in arena/gateway.ip!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: INTERFACES & ROUTING VERSTEHEN (ip-Suite) ===
Die modernen Nachfolger von 'ifconfig' und 'route' sind:
  ip -br a          -> Zeigt alle Interfaces & IP-Adressen kompakt (-br = brief)
  ip route (ip r)   -> Zeigt die Routing-Tabelle

Suche in logs/ip_snapshot.txt nach der Zeile, die mit 'default via' beginnt!
Die IP direkt nach 'default via' ist dein Standard-Gateway (Router).
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: GATEWAY-IP EXTRAHIEREN & SPEICHERN ===
Lies die Datei aus:
  cat ~/lpic-gym/arena/logs/ip_snapshot.txt

Oder filtere die Zeile direkt mit grep/awk:
  grep "^default" ~/lpic-gym/arena/logs/ip_snapshot.txt | awk '{print $3}'

Speichere die IP in ~/lpic-gym/arena/gateway.ip:
  echo "172.16.99.1" > ~/lpic-gym/arena/gateway.ip
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      [ -f "$TARGET_FILE" ] && [ "$(tr -d ' \n\r' < "$TARGET_FILE")" == "$ANSWER" ]
      ;;
    2)
      grep -q "$REAL_IP[[:space:]]\+jade-palace.chinatown.local" "$ARENA/etc/hosts" 2>/dev/null && ! grep -q "10.0.0.99" "$ARENA/etc/hosts" 2>/dev/null
      ;;
    3)
      [ -f "$TARGET_FILE" ] && [ "$(tr -d ' \n\r' < "$TARGET_FILE")" == "$ANSWER" ]
      ;;
  esac
}

while [ $LEVEL -le 3 ]; do
  setup_level $LEVEL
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
    echo "SPICKZETTEL (rechts im 2. Fenster tippen):"
    echo "  Ports/PIDs: ss -tulpn   (alt: netstat -tulpn)"
    echo "  Interfaces: ip -br a    | Routing: ip route"
    echo "  DNS-Check:  dig +short  | getent hosts <name>"
    echo "  Hilfe:      hint1       | hint2"
    echo "============================================="

    if check_level $LEVEL; then
      echo ""
      echo "✅ LEVEL $LEVEL GELÖST! (+100 Punkte)"
      SCORE=$((SCORE + 100))
      sleep 2
      LEVEL=$((LEVEL + 1))
      break
    fi

    if [ "$USE_TIMER" -eq 1 ] && [ "$ELAPSED" -ge "$TIME_LIMIT" ]; then
      echo ""
      echo "💥 ZEIT ABGELAUFEN! Mitnick ist entkommen."
      exit 1
    fi

    sleep 1
    ELAPSED=$((ELAPSED + 1))
  done
done

clear
echo "============================================="
echo "🏆 ALLE 3 NETZWERK-LEVEL ABGESCHLOSSEN! 🏆"
echo "   Endstand: $SCORE Punkte"
echo "============================================="
