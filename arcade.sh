#!/bin/bash
# LPIC-ARCADE: PROCESS INVADERS
# Öffne ein ZWEITES Terminal zum Abschießen mit: ps, pgrep, kill -9, killall!

trap "pkill -f 'invader_' 2>/dev/null; exit" SIGINT SIGTERM EXIT
pkill -f 'invader_' 2>/dev/null

SCORE=0
WAVE=1

spawn_invader() {
  local name="invader_${1}_${RANDOM}"
  bash -c "exec -a $name sleep 600" &
}

echo "=== LPIC-ARCADE: PROCESS INVADERS ==="
echo "Öffne JETZT ein zweites Terminal!"
echo "Töte alle Prozesse die mit 'invader_' beginnen (z.B. pkill -f invader_ oder ps aux + kill -9 PID)"
sleep 4

while true; do
  clear
  echo "=== WELLE $WAVE | SCORE: $SCORE ==="
  
  # Neue Gegner spawnen
  for ((i=1; i<=WAVE; i++)); do
    spawn_invader "drone"
  done
  [ $((WAVE % 2)) -eq 0 ] && spawn_invader "BOSS_DAEMON"

  # 10 Sekunden Zeit pro Welle (Countdown)
  for ((t=12; t>0; t--)); do
    ALIVE=$(pgrep -f "invader_" | wc -l)
    clear
    echo "=== WELLE $WAVE | SCORE: $SCORE | ZEIT: ${t}s ==="
    echo ""
    if [ "$ALIVE" -eq 0 ]; then
      echo ">>> ALLE INVADERS ELIMINIERT! +100 PUNKTE <<<"
      SCORE=$((SCORE + 100))
      sleep 2
      break
    fi

    # Visuelle Annäherung darstellen
    DIST=$(printf '%*s' "$t" '' | tr ' ' '.')
    echo "SERVER [|]${DIST}👾 ($ALIVE aktive Prozesse im RAM!)"
    echo ""
    echo "Tipp im 2. Terminal: ps aux | grep invader"
    sleep 1
  done

  ALIVE=$(pgrep -f "invader_" | wc -l)
  if [ "$ALIVE" -gt 0 ]; then
    clear
    echo "💥 GAME OVER! $ALIVE Prozesse haben den Server überrannt!"
    echo "Endstand: $SCORE Punkte (Welle $WAVE)"
    pkill -f "invader_" 2>/dev/null
    exit 0
  fi

  WAVE=$((WAVE + 1))
done
