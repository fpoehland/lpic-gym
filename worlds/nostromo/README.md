# USCSS NOSTROMO – Missions-Handbuch & LPIC-1 Befehle

Willkommen an Bord der USCSS Nostromo. Du bewegst dich mit echten Linux-Befehlen durch die Schiffsdecks (Verzeichnisse) und sicherst das Schiff.

---

## 1. Spielstart & Steuerung

1. Schiff im Terminal starten:
   cd ~/lpic-gym && ./nostromo.sh

2. Auf die Brücke wechseln:
   cd ~/lpic-gym/worlds/nostromo/01_bridge

3. Wichtige Bord-Befehle (funktionieren in jedem Raum):
   - scan       -> Zeigt die Deck-Karte, deinen Standort, den Auftrag und den Status.
   - hint1      -> Erster Hinweis (Erklärung des Befehls).
   - hint2      -> Zweiter Hinweis (konkreter Lösungsbefehl).
   - ref ps     -> Spickzettel für Prozess-Befehle.
   - ref perms  -> Spickzettel für Datei-Rechte.

---

## 2. Missions-Handbuch & Befehle pro Deck

### Deck 1: 01_bridge (Versteckte Dateien & Textsuche – LPIC 103)
- Auftrag: Finde das versteckte Logbuch, lies den 4-stelligen OVERRIDE-CODE aus und speichere ihn in der Datei 'code_verified.ok'.
- Wichtige Befehle:
  ls -la                  Zeigt alle Dateien inkl. versteckter Dateien (mit Punkt am Anfang).
  cat .muthur_secret.log  Gibt den Inhalt der Log-Datei aus.
  grep "OVERRIDE" .muthur_secret.log   Sucht gezielt nach der Code-Zeile.
- Lösung:
  echo "9370" > code_verified.ok
  scan
  cd ../02_medbay

### Deck 2: 02_medbay (Rechte & SUID-Suche – LPIC 104.5)
- Auftrag: Sperre die offene Probe 'facehugger_sample.dat' (aktuell 777) auf 600 und lösche Ashs manipulierte SUID-Datei (Rechte 4755).
- Wichtige Befehle:
  ls -la                  Zeigt Rechte (ein 's' bei -rwsr-xr-x markiert SUID = 4000).
  stat -c "%a %n" *       Zeigt die oktalen Rechte (z. B. 777, 4755) kompakt an.
  chmod 600 <datei>       Setzt Rechte auf Lesen/Schreiben nur für den Besitzer.
  find . -perm -4000      Findet gezielt Dateien mit gesetztem SUID-Bit.
  rm -f <datei>           Löscht die gefundene Trojaner-Datei.
- Lösung:
  chmod 600 facehugger_sample.dat
  rm -f ash_trojan.bin
  scan
  cd ../03_engineering

### Deck 3: 03_engineering (Prozesse im RAM – LPIC 103.5)
- Auftrag: Der gepanzerte Prozess 'nostromo_coolant_leak' überhitzt den Reaktor und ignoriert normales kill. Finde ihn im RAM und beende ihn sofort mit Signal -9.
- Wichtige Befehle:
  ps -eo pid,ni,args | grep [n]ostromo   Listet alle Prozesse im RAM mit PID, Nice-Wert und Startbefehl.
  pgrep -af nostromo                     Zeigt direkt PID und Namen des Prozesses.
  kill -9 <PID>                          Beendet eine einzelne PID sofort (SIGKILL).
  pkill -9 -f nostromo_coolant_leak      Beendet den Prozess direkt über seinen Namen.
- Lösung:
  pkill -9 -f nostromo_coolant_leak
  scan

### Deck 4 & 5: 04_armory & 05_airlock (Vorschau auf Ausbau)
- 04_armory (LPIC 104.6): Archive entpacken ('tar -xzf') und Symlinks ('ln -s') setzen.
- 05_airlock (LPIC 105): Eigenes Notfall-Skript 'lockdown.sh' ('#!/usr/bin/env bash', 'chmod +x') schreiben und ausführen.

---

## 3. Aufräumen nach dem Spielen
Falls du vor Deck 3 abbrichst, kannst du den Hintergrundprozess manuell stoppen:
  pkill -9 -f nostromo_coolant_leak

---

## 4. LPIC-1 Kommando-Referenz (Alle wichtigen Befehle an Bord)

### Navigation & Dateien (LPIC 103.1 / 103.3)
- pwd                     Zeigt den aktuellen Pfad (in welchem Deck du stehst).
- ls -la                  Listet alle Dateien inkl. versteckter Dateien (.) und Rechte auf.
- cd <ordner> / cd ..     Wechselt in ein Deck bzw. eine Ebene zurück.
- touch <datei>           Erstellt eine neue leere Datei.
- cp <quelle> <ziel>      Kopiert Dateien oder Ordner (-r für rekursiv).
- mv <quelle> <ziel>      Verschiebt Dateien oder benennt sie um.
- rm -rf <ordner>         Löscht Dateien oder ganze Ordner ohne Rückfrage.

### Texte lesen, suchen & bearbeiten (LPIC 103.2 / 103.4 / 103.7)
- cat <datei>             Gibt den gesamten Inhalt einer Datei aus.
- head -n 10 <datei>      Zeigt die ersten 10 Zeilen (tail für die letzten 10).
- grep -i "muster" <dat>  Sucht nach Textmustern (-i ignoriert Groß-/Kleinschreibung).
- find . -name "*.log"    Sucht Dateien im aktuellen Verzeichnisbaum nach Namen.
- find . -perm -4000      Sucht Dateien mit gesetztem SUID-Bit (Spezialrechte).
- sed -i 's/alt/neu/g' d  Ersetzt Text direkt innerhalb einer Datei.
- cut -d ':' -f 1 <datei> Schneidet Spalten anhand eines Trennzeichens heraus.
- sort | uniq -c          Sortiert Zeilen und zählt doppelte Einträge.

### Berechtigungen & Besitz (LPIC 104.5)
- chmod 600 <datei>       Nur Besitzer darf lesen & schreiben (-rw-------).
- chmod 755 <skript.sh>   Besitzer darf alles, alle anderen lesen & ausführen.
- chmod +x <skript.sh>    Macht ein Bash-Skript ausführbar.
- chmod 1777 <ordner>     Setzt das Sticky Bit (nur Besitzer darf eigene Dateien löschen).
- chown user:gruppe <dat> Ändert Besitzer und Gruppe einer Datei.
- stat -c "%a %n" *       Zeigt Oktalrechte und Dateinamen kompakt an.

### Prozesse & RAM (LPIC 103.5 / 103.6)
- ps -eo pid,ni,args      Zeigt alle Prozesse im RAM mit PID, Nice-Wert und Startbefehl.
- pgrep -af <name>        Sucht gezielt nach PID und Befehlszeile eines Prozesses.
- kill -15 <PID>          Beendet einen Prozess sauber (SIGTERM).
- kill -9 <PID>           Erzwingt das sofortige Beenden (SIGKILL).
- pkill -9 -f "A|B"       Beendet mehrere Prozessmuster gleichzeitig im RAM.
- renice 19 -p <PID>      Setzt die Priorität eines Prozesses auf das Minimum (+19).

### Links, Archive & Scripting (LPIC 104.6 / 105)
- ln -s <ziel> <link>     Erstellt einen symbolischen Link (Softlink).
- tar -czf arch.tar.gz d/ Packt ein komprimiertes Gzip-Archiv.
- tar -xzf arch.tar.gz    Entpackt ein Gzip-Archiv im aktuellen Ordner.
- #!/usr/bin/env bash     Shebang: Erste Zeile jedes ausführbaren Bash-Skripts.
