#!/usr/bin/env bash
BASE="$HOME/lpic-gym/worlds/nostromo"
mkdir -p "$HOME/lpic-gym/arena/hints"

pkill -f "nostromo_coolant_leak" 2>/dev/null
rm -rf "$BASE"/{01_bridge,02_medbay,03_engineering,04_armory,05_airlock}
mkdir -p "$BASE"/{01_bridge,02_medbay,03_engineering,04_armory,05_airlock}

# --- DECK 01: BRIDGE ---
cat << 'LOG' > "$BASE/01_bridge/.muthur_secret.log"
WEYLAND-YUTANI CORP // SPECIAL LOG
CREW STATUS: SLEEPING
OVERRIDE-CODE: 9370
LOG

# --- DECK 02: MEDBAY ---
echo "XENOMORPH_SPECIMEN_A1" > "$BASE/02_medbay/facehugger_sample.dat"
chmod 777 "$BASE/02_medbay/facehugger_sample.dat"
echo "BACKDOOR_PAYLOAD" > "$BASE/02_medbay/ash_trojan.bin"
chmod 4755 "$BASE/02_medbay/ash_trojan.bin"

# --- DECK 03: ENGINEERING ---
bash -c "trap '' TERM; exec -a nostromo_coolant_leak sleep 1800" >/dev/null 2>&1 &

clear
cat << 'BANNER'
===========================================================
                 USCSS NOSTROMO  -  MU/TH/UR 6000
===========================================================
  "In space, no one can hear you type..."

  DEIN START:
  1. Betritt die Brücke:  cd ~/lpic-gym/worlds/nostromo/01_bridge
  2. Starte den Scanner:  scan
  3. Hilfe jederzeit:     hint1  oder  hint2
===========================================================
BANNER
