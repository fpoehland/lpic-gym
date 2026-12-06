#!/bin/bash
mkdir -p arena/{logs,archiv}
cat << 'TXT' > arena/AUFGABE.txt
LEKTION 01: LOG-ANALYSE & SUCHE (grep, awk, sort, uniq, find)
1. Welche IP hat die meisten "Failed password" Einträge in logs/auth.log?
2. Welcher User hat sich zwischen 02:00 und 03:59 Uhr erfolgreich eingeloggt?
3. Finde die versteckte Datei (> 1 KB) in arena/ und lies das TOKEN= aus.
TXT

for i in {1..80}; do
  echo "Dec 06 01:$((RANDOM%59)):12 srv sshd[$i]: Failed password for admin from 192.168.1.$((RANDOM%15+10)) port 44$i ssh2" >> arena/logs/auth.log
done
for i in {1..25}; do
  echo "Dec 06 01:14:$((i+10)) srv sshd[20$i]: Failed password for root from 10.99.42.77 port 51$i ssh2" >> arena/logs/auth.log
done
echo "Dec 06 02:47:19 srv sshd[9912]: Accepted password for lpic_agent from 10.99.42.77 port 55102 ssh2" >> arena/logs/auth.log

dd if=/dev/zero bs=1500 count=1 2>/dev/null | tr '\0' 'X' > arena/archiv/.payload
echo -e "\nTOKEN=LPIC1-GREP-MASTER" >> arena/archiv/.payload

# HINT: 1. grep "Failed password" logs/auth.log | awk '{print $11}' | sort | uniq -c | sort -nr
# HINT: 2. grep -E "0[23]:[0-5][0-9]:.*Accepted" logs/auth.log
# HINT: 3. find . -type f -name ".*" -size +1024c
# SOLVE: 1) IP: 10.99.42.77 -> grep "Failed password" logs/auth.log | awk '{print $11}' | sort | uniq -c | sort -nr | head -n1
# SOLVE: 2) User: lpic_agent -> grep -E "0[23]:.*Accepted" logs/auth.log
# SOLVE: 3) Datei: ./archiv/.payload | Token: LPIC1-GREP-MASTER -> find . -type f -name ".*" -size +1k -exec cat {} +
