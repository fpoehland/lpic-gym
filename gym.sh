#!/bin/bash
LEKTION=$1
MODUS=$2

if [ -z "$LEKTION" ]; then
  echo "Verfügbare Lektionen:"
  ls lektionen/
  echo "Starten mit: ./gym.sh 01 | Tipp: ./gym.sh 01 hint | Lösung: ./gym.sh 01 solve"
  exit 0
fi

SCRIPT=$(ls lektionen/${LEKTION}*.sh 2>/dev/null | head -n 1)
if [ -z "$SCRIPT" ]; then
  echo "Lektion $LEKTION nicht gefunden."
  exit 1
fi

if [ "$MODUS" == "hint" ]; then
  grep "^# HINT:" "$SCRIPT" | sed 's/# HINT: //'
  exit 0
elif [ "$MODUS" == "solve" ]; then
  grep "^# SOLVE:" "$SCRIPT" | sed 's/# SOLVE: //'
  exit 0
fi

rm -rf arena && mkdir -p arena
bash "$SCRIPT"
echo "--------------------------------------------------"
cat arena/AUFGABE.txt
echo "--------------------------------------------------"
echo "Wechsle in die Arena: cd arena (Hilfe: ./gym.sh $LEKTION hint)"
