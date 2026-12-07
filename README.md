# LPIC-Gym & Arcade

Kleine CLI-Übungen für LPIC-1 im Stil von CLMystery & Terminal-Arcade.

## 1. Lektionen (`gym.sh`)
- `./gym.sh` – Alle Lektionen anzeigen
- `./gym.sh 01` – Lektion starten oder zurücksetzen (`hint` / `solve` als 2. Argument)
- `cd arena` – In den Übungsordner wechseln

## 2. Process Invaders (`arcade.sh`)
- Links starten: `./arcade.sh`
- Rechts im 2. Linux-Fenster (`wsl`) bekämpfen:
  - **Kompakt suchen:** `ps -eo pid,ni,args | grep [i]nvader`
  - **Drohne (SIGTERM):** `kill <PID>`
  - **Boss (SIGKILL):** `kill -9 <PID>`
  - **Hog (Priorität senken):** `renice 19 -p <PID>`

## 3. LPIC-103.5 Mini-Spickzettel: `ps` & `[i]nvader`
- **`ps aux`** (BSD-Stil): Zeigt *alle* Prozesse mit vielen Details (User, CPU, RAM) – ideal im Vollbild.
- **`ps -eo pid,ni,args`** (UNIX-Stil): Zeigt alle Prozesse (`-e`), aber nur deine Wunsch-Spalten (`-o`):
  - `pid` = Prozess-ID (für `kill` und `renice`)
  - `ni` = Nice-Wert (`-20` bis `+19`, wichtig um `HOG` in Level 3 zu prüfen!)
  - `args` = Programmname + Argumente (passt perfekt in den schmalen Split-Screen)
- **Warum `grep [i]nvader`?**
  - `grep` interpretiert `[i]` als Regex (*„suche das Zeichen i“*), sucht also nach dem Wort `invader` **ohne** Klammern.
  - In der Prozessliste steht `grep` selbst aber mit Klammern als `grep [i]nvader` – deshalb filtert es sich selbst heraus!
