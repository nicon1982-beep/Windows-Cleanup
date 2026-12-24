# Windows Cleanup

Ein kleines Batch-Werkzeug für Windows, das ausgewählte Wartungs- und Bereinigungsaktionen über ein Textmenü anbietet. Es ist aus einem praktischen Bedarf entstanden und verwendet Windows-Bordmittel.

**Aktuelle Version:** 1.1 (Teststand)

## Funktionen

Jede Aktion wird einzeln ausgewählt. Beim Start wird **keine Bereinigung automatisch ausgeführt**.

| Menü | Aktion | Hinweis |
|---|---|---|
| 1 | Benutzer-Temp bereinigen | Gesperrte Dateien können verbleiben |
| 2 | Windows-Temp bereinigen | Administratorrechte erforderlich |
| 3 | Papierkorb leeren | Zusätzliche Bestätigung; endgültige Löschung |
| 4 | DNS-Cache leeren | Führt `ipconfig /flushdns` aus |
| 5 | Windows-Update-Downloadcache bereinigen | Erweiterte Aktion, Adminrechte und Bestätigung |
| 6 | NVIDIA-Shader-Caches bereinigen | Zusätzliche Bestätigung; Cache wird bei Bedarf neu aufgebaut |
| 7 | Windows-Komponentenbereinigung | DISM, Administratorrechte und Bestätigung |
| 8 | Netzwerktest | Ping an `8.8.8.8`, kein vollständiger Internetnachweis |
| 0 | Beenden | |

## Verwendung

1. Datei `Windows_Cleanup_v1_1.bat` herunterladen.
2. Den Inhalt vor der Ausführung prüfen.
3. Die Batchdatei unter Windows starten; für Systemaktionen bei Bedarf **Als Administrator ausführen**.
4. Eine Menüoption wählen und Hinweise beachten.

Das Skript wurde bislang **nicht unter Windows vollständig getestet**. Vor allem die Windows-Update-Bereinigung zunächst auf einem Testsystem prüfen. Keine Bereinigung während laufender Updates durchführen.

## Sicherheit und Grenzen

- Downloads, Dokumente, Bilder, Videos und Desktop werden **nicht gezielt** bereinigt.
- Temp- und Cache-Ordner können dennoch Dateien enthalten, die gerade gebraucht werden. Anwendungen vor der Bereinigung schließen.
- Papierkorb-Löschung ist endgültig. Vorher kontrollieren, ob Dateien noch benötigt werden.
- Einige Aktionen können scheitern oder Dateien überspringen. Eine Meldung über einen Bereinigungsversuch bedeutet **nicht**, dass alles entfernt wurde.
- Für Schäden oder Datenverluste wird im Rahmen der MIT-Lizenz keine Gewährleistung übernommen. Vor Systemwartung sind Sicherungen sinnvoll.

## Technisches

- Windows-Batch (`cmd.exe`)
- Windows-Bordmittel: `del`, `rd`, `ipconfig`, `sc`, `net`, `ping`, `dism`
- PowerShell für `Clear-RecycleBin`
- Keine zusätzlichen Programmbibliotheken

## Lizenz

Der selbst erstellte Skriptcode steht unter der [MIT-Lizenz](LICENSE.md). Windows, PowerShell und andere Produktnamen sind Kennzeichen ihrer jeweiligen Rechteinhaber; die MIT-Lizenz des Skripts erteilt keine Rechte an diesen Kennzeichen oder an Windows-Bestandteilen.

**Projekt:** Windows Cleanup · **Autor:** Dennis Jansen
