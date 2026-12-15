#!/bin/bash
# =============================================================================
# LPIC-ARCADE 08: DOCKER & YAML BASICS (Compose, Einrueckung, Container-CLI)
# =============================================================================

ARENA="$HOME/lpic-gym/arena"

cleanup() {
  rm -rf "$ARENA"
  docker rm -f arcade-nginx 2>/dev/null
}
trap "cleanup; exit" SIGINT SIGTERM EXIT
cleanup

SCORE=0
LEVEL=1
MAX_LEVEL=3
TIME_LIMIT=180

clear
cat << 'INTRO'
=============================================
🐳 LPIC-ARCADE 08: DOCKER & YAML DRILL 🐳
=============================================
STORY & MISSION (Container & YAML Basics):
YAML verzeiht keine Tabs und keine falsche
Einrueckung! Repariere zuerst eine kaputte
Compose-Datei, schreibe danach selbst eine
und starte einen echten Container!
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
      printf "services:\n\tweb:\n    image nginx:alpine\n  ports:\n      - \"8080:80\"\n" > "$ARENA/broken-compose.yml"
      MISSION="LEVEL 1 (YAML-Syntax retten): In 'broken-compose.yml' stecken 3 typische YAML-Fehler (Tab statt Leerzeichen, fehlender Doppelpunkt nach image, falsche Einrueckung von ports). Repariere die Datei!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: MIT NANO OEFFNEN & TABS SICHTBAR MACHEN ===
1. Tabs entlarven:
     cat -A broken-compose.yml
   -> Alles was als '^I' angezeigt wird, ist ein verbotener Tabulator!
   -> Das '$' am Zeilenende zeigt nur das normale Zeilenende (das ist okay).

2. Datei im Editor oeffnen:
     nano broken-compose.yml
   (Speichern in nano: Strg+O -> Enter | Beenden: Strg+X)
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: DIE 3 FIXES IN NANO ===
1. '^I' vor 'web:' loeschen und durch genau 2 Leerzeichen ersetzen.
2. Doppelpunkt ergaenzen: 'image: nginx:alpine'
3. 'ports:' auf genau 4 Leerzeichen einruecken (genau wie 'image:').

So muss ~/lpic-gym/arena/broken-compose.yml am Ende aussehen:
services:
  web:
    image: nginx:alpine
    ports:
      - "8080:80"
H2
      ;;
    2)
      MISSION="LEVEL 2 (YAML selbst schreiben): Erstelle die Datei 'docker-compose.yml' mit einem Service namens 'app', dem Image 'alpine:latest', 'container_name: nostromo-app' und dem Befehl 'command: sleep 300'!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: NEUE DATEI MIT NANO ANLEGEN ===
1. Oeffne eine neue Datei im Editor:
     nano docker-compose.yml
2. Ruecke mit der Leertaste ein (NIEMALS Tab!):
   - 'services:' (0 Leerzeichen)
   - '  app:' (2 Leerzeichen)
   - '    image: ...' / 'container_name: ...' / 'command: ...' (je 4 Leerzeichen)
3. Speichern mit Strg+O -> Enter, schliessen mit Strg+X.
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: FERTIGE VORLAGE ZUM ABTIPPEN ODER EINFUEGEN ===
services:
  app:
    image: alpine:latest
    container_name: nostromo-app
    command: sleep 300
H2
      ;;
    3)
      MISSION="LEVEL 3 (Container-Praxis): Starte im Hintergrund (-d) einen Container namens 'arcade-nginx' aus dem Image 'nginx:alpine' (oder 'alpine:latest' mit 'sleep 300')!"

      cat << 'H1' > "$ARENA/hints/hint1"
=== HINT 1: CONTAINER IM HINTERGRUND STARTEN ===
Mit 'docker run -d --name <NAME> <IMAGE>' startest du einen detached Container.
Pruefen kannst du laufende Container mit:
  docker ps
H1

      cat << 'H2' > "$ARENA/hints/hint2"
=== HINT 2: EXAKTER BEFEHL ===
docker run -d --name arcade-nginx nginx:alpine
(Falls kein Internet/Image lokal: docker run -d --name arcade-nginx alpine sleep 300)
H2
      ;;
  esac
}

check_level() {
  case $1 in
    1)
      FILE="$ARENA/broken-compose.yml"
      [ ! -f "$FILE" ] && return 1
      grep -q $'\t' "$FILE" && return 1
      grep -qE "^services:[[:space:]]*$" "$FILE" && \
      grep -qE "^  web:[[:space:]]*$" "$FILE" && \
      grep -qE "^    image:[[:space:]]+nginx:alpine[[:space:]]*$" "$FILE" && \
      grep -qE "^    ports:[[:space:]]*$" "$FILE" && \
      grep -qE "^      -[[:space:]]+\"?8080:80\"?[[:space:]]*$" "$FILE" && return 0
      ;;
    2)
      FILE="$ARENA/docker-compose.yml"
      [ ! -f "$FILE" ] && return 1
      grep -q $'\t' "$FILE" && return 1
      grep -qE "^services:[[:space:]]*$" "$FILE" && \
      grep -qE "^  app:[[:space:]]*$" "$FILE" && \
      grep -qE "^    image:[[:space:]]+alpine:latest[[:space:]]*$" "$FILE" && \
      grep -qE "^    container_name:[[:space:]]+nostromo-app[[:space:]]*$" "$FILE" && \
      grep -qE "^    command:[[:space:]]+sleep 300[[:space:]]*$" "$FILE" && return 0
      ;;
    3)
      docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "arcade-nginx" && return 0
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
      echo "🐳 LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | ZEIT: ${REM}s   "
    else
      echo "🐳 LEVEL: $LEVEL/$MAX_LEVEL | SCORE: $SCORE | Entspannt   "
    fi
    echo "============================================="
    echo "MISSION:"
    echo "$MISSION" | fold -s -w 45
    echo "---------------------------------------------"
    echo "SPICKZETTEL (rechts im 2. Fenster):"
    echo "  In Ordner:  cd ~/lpic-gym/arena"
    echo "  Tipps:      cat hints/hint1  (oder hint2)"
    echo "  Tabs check: cat -A broken-compose.yml"
    echo "  Container:  docker ps / docker run -d"
    echo "============================================="

    if check_level "$LEVEL"; then
      echo ""
      echo "🟢 CONTAINER-STACK BEREIT! (+100 PUNKTE)    "
      tput ed
      SCORE=$((SCORE + 100))
      read -p ">>> Druecke [ENTER] fuer das naechste Level! <<<"
      break
    else
      echo "⏳ Warte auf sauberes YAML / Container...   "
      echo "   Hilfe noetig? cat ~/lpic-gym/arena/hints/hint1"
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
echo "🏆 DOCKER & YAML DRILL KOMPLETT! (300/300)"
echo "============================================="
