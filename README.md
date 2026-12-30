# E-Tools

E-Tools ist eine lokale Sammlung technischer Werkzeuge für Netzwerk, IT,
Elektrotechnik, Wartung und Entwicklung. Die App läuft auf Android und als
Windows-x64-Desktopanwendung. Viele Funktionen arbeiten offline; einzelne
Netzwerkaktionen benötigen eine Verbindung und werden ausdrücklich von dir
gestartet.

> **Wichtig:** Ein sichtbares Modul bedeutet nicht, dass alle denkbaren
> Funktionen dieses Fachgebiets bereits umgesetzt sind. Die Abschnitte unten
> nennen den tatsächlich verfügbaren Umfang und Einschränkungen. Planungen,
> Berechnungen und Diagnosen ersetzen keine qualifizierte Prüfung, aktuelle
> Normen oder zugelassene Messgeräte.

## Loslegen

### Windows: App verwenden

Für die Nutzung brauchst du keinen Flutter- oder Android-Entwickler-Stack.

1. Lade das Windows-x64-ZIP aus dem GitHub-Release herunter.
2. Entpacke **den gesamten Inhalt** in einen beschreibbaren Ordner. Nicht nur
   `e_tools.exe` herauskopieren: DLLs und der Ordner `data` gehören dazu.
3. Starte `e_tools.exe` im entpackten Ordner.

Es gibt derzeit keinen Installer und kein MSIX-Paket. Die Anwendung speichert
Einstellungen, Datenbank und Tresor lokal im jeweiligen App-/Benutzerkontext.
Das ZIP sollte deshalb nicht in einem schreibgeschützten Systemordner laufen.
Der Release-Download ist ein Windows-x64-Build; ARM64 wird nicht als Ziel
angeboten.

### Windows: selbst bauen

Benötigt werden Windows 10/11 x64, Git, Flutter SDK **3.47.9** (die in CI
verwendete Version) sowie Visual Studio 2022 oder Build Tools mit dem Workload
**Desktop development with C++**. Danach in PowerShell im Projektordner:

```powershell
flutter doctor -v
flutter config --enable-windows-desktop
flutter pub get
flutter run -d windows
```

Einen Release-Build erzeugst du mit:

```powershell
flutter build windows --release
```

Das vollständige, startbare Bundle liegt unter
`build\windows\x64\runner\Release\`. Zum Verteilen den **gesamten Ordnerinhalt**
als ZIP weitergeben.

### Android: App aus dem Quellcode starten

Installiere Flutter SDK 3.47.9, Android Studio mit Android SDK und ein
verbundenes Android-Gerät oder einen Emulator. Akzeptiere die Android-SDK-
Lizenzen (`flutter doctor --android-licenses`) und führe im Projektordner aus:

```bash
flutter doctor -v
flutter pub get
flutter run
```

Ein Debug-APK kannst du lokal mit `flutter build apk --debug` bauen. Die
Android-CI erstellt ebenfalls ein Debug-APK, kein signiertes Store-Release.
Eine Release-Signierung ist nicht eingerichtet.

### Entwicklung und Tests

```bash
dart format .
flutter analyze
flutter test
```

Windows-Desktop-Build lokal prüfen:

```powershell
flutter build windows --release
```

Die normalen Push-/Pull-Request-Checks laufen auf Linux (Formatierung,
statische Analyse und Tests). Zusätzlich baut der Windows-Workflow auf
`windows-latest` bei Pushes auf `main`, Pull Requests nach `main`, `v*`-Tags
und manuellem Start. Ein grüner CI-Build bestätigt den Build auf dem
CI-System, aber nicht die Funktion auf jeder individuellen Windows-Installation
oder Android-Hardware.

## Module verwenden

Öffne ein Modul über das Dashboard oder **Alle Module**. Über die Suche kannst
du nach Modulnamen und Schlagwörtern filtern. Der Dock bietet bis zu drei
Favoriten, zuletzt geöffnete Module und Einstellungen. In **Settings** stellst
du Glas-Unschärfe und -Deckkraft ein und schaltest Haptik sowie reduzierte
Bewegungen um. Daten, die ausdrücklich als sitzungsbezogen bezeichnet sind,
gehen beim Schließen der App verloren.

### 1. Network & Connectivity

- **Network interfaces** zeigt lokale Interfaces und IP-Adressen.
- **Subnet calculator**: IPv4-Adresse mit CIDR eingeben und berechnen.
- **Reachability probe (TCP)**: Host und TCP-Port eingeben; es werden vier
  TCP-Verbindungsversuche durchgeführt. Das ist kein ICMP-Ping.
- **DNS lookup** löst einen Hostnamen auf.
- **TCP port scan**: Host und Start-/End-Port bewusst eingeben und den Scan
  explizit starten. Nur Systeme scannen, für die du autorisiert bist.
- **HTTP check** sendet eine HTTP-GET-Anfrage; Redirects werden nicht verfolgt.
- **TLS certificate** zeigt Zertifikatsdaten eines Hosts.
- **Public IP** fragt die externe Adresse bei einem öffentlichen Dienst ab;
  dafür wird eine Internetverbindung benötigt.

### 2. System & Device

Zeigt Fenster-/Displaymaße und kann Geräteinformationen, Akkustand sowie
Sensorwerte laden. Android-Geräteinformationen sind Android-spezifisch;
Sensorströme sind auf Android/iOS verfügbar. Windows zeigt bei nicht
unterstützten Geräte-APIs einen Hinweis statt Messwerte. Akkuwerte hängen von
Betriebssystem und Hardware ab.

### 3. Developer Tools

JSON formatieren/minifizieren, Text encodieren/dekodieren (Base64, URL, Hex,
HTML), Hashes berechnen, JWT-Header und -Payload dekodieren, UUID v4 erzeugen,
Zeitstempel umrechnen, Farben konvertieren und reguläre Ausdrücke mit einem
Beispieltext testen. JWT-Dekodierung **prüft keine Signatur**. Hashing ist
keine Verschlüsselung.

### 4. Server Administration

Lokale Verbindungsprofile mit Name, Host, Port und Typ anlegen, ein Profil
auswählen, dessen TCP-Erreichbarkeit ausdrücklich testen und lokale
Wartungsnotizen speichern. Das Modul stellt derzeit **keine SSH-Sitzung,
Remote-Shell oder Docker-Steuerung** bereit und speichert keine Passwörter.

### 5. Electrical Engineering

Unterstützt Ohmsches Gesetz, Ein-/Dreiphasen-Wechselstrom, vereinfachte
Kupfer-Spannungsfallabschätzung, grobe Querschnittsempfehlung und Energiekosten.
Werte und Einheiten in die jeweilige Berechnung eingeben und Ergebnis prüfen.
Annahmen und Grenzen werden in der App angezeigt. Ergebnisse sind unverbindliche
Hilfen, keine normgerechte Auslegung oder Freigabe einer elektrischen Anlage.

### 6. 3D Printing

Filamentlänge und -masse umrechnen, Material-/Energiekosten abschätzen und
G-Code-Metadaten aus eingefügtem Text auslesen. Die App führt G-Code nicht aus
und sendet ihn nicht an einen Drucker.

### 7. Automation & Workflow

Einen Workflow benennen und die Schritte **HTTP GET**, **wait 1s** und **log**
hinzufügen. Erst **Dry run** verwenden, um die Schritte ohne HTTP-Aufruf
anzusehen; **Run** führt HTTP-GET-Schritte aus. Es gibt keine beliebige
Codeausführung, Verzweigungen oder gespeicherten Workflows.

### 8. Security & Privacy

Passwortlänge und Zeichengruppen wählen oder eine Passphrase erzeugen.
Geheimnisse können im lokalen Betriebssystem-Tresor gespeichert werden.
SHA-256/HMAC berechnen, ein TLS-Zertifikat ansehen und eine URL heuristisch
prüfen. Die URL-Prüfung ist kein vollständiger Sicherheitsnachweis.

### 9. Files & Documents

Eine Datei über den Dateiauswahldialog auswählen, CSV-Text zur Prüfung
einfügen oder Dateinamen für eine Umbenennungsvorschau eingeben. Die
Umbenennungsfunktion zeigt nur eine Vorschau; sie benennt keine Dateien
um. Der Dateidialog beschränkt den Zugriff auf ausdrücklich ausgewählte Dateien.

### 10. Productivity

Stoppuhr bedienen, Textstatistiken berechnen und die angezeigte Zeit bewusst
in die Zwischenablage kopieren. Notizen und Stoppuhrdaten sind nur für die
aktuelle Sitzung vorhanden und werden nicht dauerhaft gespeichert.

### 11. Barcode & Scanner

Text-, URL- oder WLAN-QR-Code offline erzeugen. Einen WLAN-QR-Code nur mit
Bedacht teilen, da er die eingegebenen Zugangsdaten enthält. Kamera-Scanning
startet erst nach Auswahl von **Start scanner** und ist auf Android/iOS
verfügbar; auf Windows bleibt die QR-Erzeugung verfügbar. Erfasste Inhalte
werden angezeigt und nicht automatisch geöffnet.

### 12. Diagnostics & Troubleshooting

Host und Port eingeben und **Run diagnostics** starten. Die geführte Sequenz
prüft Namensauflösung, TCP-Erreichbarkeit, HTTP und TLS. Ergebnisse sind
Beobachtungen des aktuellen Laufs; vermutete Ursachen sind keine gemessenen
Tatsachen.

### 13. Network Design

Für gleiche Teilnetze IPv4-Netz, Präfix und Anzahl eingeben. Die Anzahl muss
eine Zweierpotenz sein; maximal 4096 Teilnetze werden auf einmal erzeugt.
Für VLSM Hostzahlen kommasepariert angeben; die größten Netze werden zuerst
vergeben. Ungültige oder nicht in das Basisnetz passende Anforderungen werden
abgelehnt. IPv6-Prüfung kontrolliert nur die Schreibweise und testet keine
Erreichbarkeit.

### 14. Industrial Technology

Host, Port, Unit-ID, Registeradresse, Anzahl und Skalierung eingeben und
**Read registers** drücken. Das Modul unterstützt Modbus TCP, Funktion 3
(Register lesen). Es sendet keine Schreibbefehle. Verbindung nur zu Geräten
und Anlagen herstellen, für die du zuständig bist.

### 15. Maintenance & Operations

Anlage mit Name, Standort und Wartungsintervall in Tagen hinzufügen. Eintrag
und Wartungsnotizen werden lokal in SQLite gespeichert. Der Status richtet
sich nach dem nächsten Fälligkeitsdatum. **Service performed** protokolliert
eine Wartung für den ersten Eintrag und setzt dessen Intervall zurück.

### 16. Hardware Center

Lokale Netzwerkschnittstellen anzeigen und eigene Kompatibilitätsberichte mit
Gerät, Adapter und beobachtetem Ergebnis speichern. USB-Geräteerkennung,
serielle Adaptersteuerung und Messgeräteintegration sind nicht implementiert.
Ein selbst gespeicherter Bericht ist kein unabhängiger Kompatibilitätsnachweis.

## Daten und Plattformgrenzen

- Die Datenbank für Wartungsanlagen, Service-Notizen und Adapterberichte wird
  lokal gespeichert. Sie wird nicht automatisch synchronisiert oder gesichert.
- Favoriten, zuletzt verwendete Module und Einstellungen werden lokal
  gespeichert.
- Geheimnisse liegen im Plattform-Tresor (Windows: Windows-Implementierung mit
  DPAPI; Android: Android Keystore über das Plugin). Bei Gerätewechsel oder
  Neuinstallation sind Tresorwerte nicht automatisch übertragbar.
- Datei-, Kamera-, Sensor- und Geräteinformationen hängen von Betriebssystem,
  Plugin und verfügbarer Hardware ab. Windows zeigt bei nicht verfügbaren
  Funktionen einen Hinweis an.
- Netzwerkdiagnosen erzeugen echte Verbindungen. Nur autorisierte Ziele
  verwenden; unerwartete Hostnamen oder sensible Eingaben nicht in Berichte
  kopieren.

## Projektstruktur

```text
lib/
  app/                 App-Shell und Navigation
  core/                Module, Einstellungen und Fachlogik
  data/                SQLite-Datenbank und Repositorys
  ui/                  Seiten, Komponenten und Layout
android/               Android-Projekt
windows/               Windows-Desktop-Runner
test/                  Unit-, Datenbank- und Widget-Tests
docs/                  Architektur, Sicherheit und Modulspezifikationen
```

Weitere Details: [Windows-Build und Plattformmatrix](docs/WINDOWS.md),
[Modulumfang](docs/MODULES.md), [Sicherheitsgrenzen](docs/SECURITY.md) und
[Architektur](docs/ARCHITECTURE.md).

## Sicherheit und Verantwortung

Netzwerkdiagnosen ausschließlich auf autorisierten Systemen ausführen.
Elektrotechnische Funktionen sind unverbindliche Rechenhilfen und ersetzen
weder geltende Normen noch qualifizierte Fachkräfte oder zugelassene
Messgeräte. Keine Tablets oder nicht dafür zugelassenen Adapter direkt an
gefährliche Stromkreise anschließen. Passwörter, Schlüssel und personenbezogene
Diagnosedaten nicht in Issues, Screenshots oder Logs veröffentlichen.

## Lizenz

Für dieses Repository ist derzeit keine Lizenz festgelegt. Eine
Wiederverwendung ist damit nicht automatisch freigegeben.
