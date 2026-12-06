#!/bin/bash
mkdir -p arena/{web,shared,bin}
cat << 'TXT' > arena/AUFGABE.txt
LEKTION 02: DATEIRECHTE & SPEZIALBITS (chmod, chown, find)
1. In arena/web/ liegen HTML-Dateien. Einige haben fälschlicherweise Ausführrechte (x) oder sind für "others" beschreibbar. Setze alle Dateien in arena/web/ auf 644.
2. In arena/bin/ liegt ein Skript "deploy.sh", das nur dem Besitzer volle Rechte und der Gruppe Lese-/Ausführrechte geben darf (750).
3. Setze auf dem Ordner arena/shared/ das Sticky Bit, damit User nur eigene Dateien löschen können (1777).
4. Finde heraus, welche Datei unter arena/ bereits das SUID-Bit gesetzt hat!
TXT

touch arena/web/{index.html,style.css,secret.html}
chmod 777 arena/web/index.html
chmod 755 arena/web/style.css
chmod 666 arena/web/secret.html

echo -e "#!/bin/bash\necho Deploying..." > arena/bin/deploy.sh
chmod 600 arena/bin/deploy.sh

touch arena/bin/suid_tool
chmod 4755 arena/bin/suid_tool
