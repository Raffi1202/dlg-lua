# Lua-Studio

Mit [Lua-Studio](https://github.com/Raffi1202/lua-studio) stellst du die Seite FLUG am PC zusammen (Werte, Anordnung, Grenzen) und überträgst sie auf den Sender. Ohne Studio-Datei zeigt DLG seine eigene Seite FLUG. Die Seiten ELEKTRIK, STARTS und F3K ändert das Studio nicht; die Tasten unten und die Kopfleiste bleiben immer.

## Ein Layout für alle Modelle

In Lua-Studio beim Übertragen «Für alle Modelle (Standard)» wählen. Die Datei heisst dann `Standard.dlg.lua` und gilt für jedes Modell ohne eigene Datei. Reihenfolge: 1. Wahl im Menü «Studio-Layout», 2. Datei des Modells (Modellname.dlg.lua, z. B. `Segler_A.dlg.lua`), 3. `Standard.dlg.lua`, 4. eingebaute Seite. Im Menü erscheint der Eintrag «Standard (alle Modelle)»; «automatisch» zeigt «(Standard)», wenn `Standard.dlg.lua` gilt. Änderungen im Menü am Sender gelten nur für das aktuelle Modell. Heisst ein Modell selbst «Standard», gilt die Datei als seine Modelldatei.

## Farben im hellen Design

Farben aus einer Lua-Studio-Datei werden im hellen Design lesbar gemacht: Weiss und helles Grau werden dunkel, andere helle Farben im gleichen Farbton dunkler. Plätze mit eigener Hintergrundfarbe behalten ihre Farben; auf dunklem eigenem Hintergrund werden Titel und Nebentext wie im dunklen Design gezeichnet.
