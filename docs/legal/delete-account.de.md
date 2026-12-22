# Konto und Daten löschen – PlatePal Tracker

<!-- DRAFT: Wortlaut noch nicht vom Betreiber oder einem Anwalt freigegeben; nicht vor der Freigabe veröffentlichen (NOTES.md Abschnitt 5). -->

Diese Seite erklärt, wie Sie Ihr PlatePal-Konto und Ihre Daten löschen können. Die Datenschutzerklärung finden Sie unter https://plate-pal.de/tracker/privacy.

## Vorab: Welche Daten wo liegen

- **Lokale Daten auf Ihrem Gerät** (Gerichte, Mahlzeiten, Profil, Chatverlauf, Einstellungen, Fotos) liegen nur auf Ihrem Gerät. Wir können sie nicht einsehen oder löschen. Sie löschen sie mit einer der unten genannten Methoden.
- **Konto und Serverdaten** (E-Mail-Adresse, Passwort-Hash, Anmeldesitzungen, verschlüsselte Cloud-Gerichte, Freigaben) liegen auf unserem Server. Die Löschung entfernt sie dort.
- **Community-Daten** (Profil, Beiträge und deren Fotos) liegen auf unserem Server; freigegebene Beiträge sind außerdem öffentlich unter plate-pal.de/recipes sichtbar. Die Löschung entfernt sie dort (siehe unten).

## Methode 1: In der App

1. Öffnen Sie die App und gehen Sie zu **Menü** → **PlatePal-Konto**.
2. Wählen Sie **Konto löschen**.
3. Bestätigen Sie mit Ihrem Passwort.

Die Löschung wird sofort ausgeführt. Der lokale Speicher bleibt bestehen, bis Sie ihn zurücksetzen (**Profil → App Zurücksetzen**).

## Methode 2: Ohne App (Webformular)

Falls Sie die App deinstalliert haben oder die Funktion nicht erreichen:

1. Öffnen Sie https://plate-pal.de/tracker/delete-account.
2. Geben Sie die E-Mail-Adresse Ihres Kontos ein und senden Sie das Formular ab.
3. Wenn ein Konto zu dieser Adresse existiert, erhalten Sie eine E-Mail mit einem Bestätigungslink. Der Link ist **24 Stunden** gültig und kann **einmal** verwendet werden.
4. Öffnen Sie den Link und bestätigen Sie die Löschung.

Die Seite antwortet unabhängig davon, ob ein Konto existiert, mit derselben Meldung. So lässt sich nicht feststellen, welche Adressen registriert sind.

## Methode 3: Per E-Mail

Schreiben Sie an info@plate-pal.de mit der Bitte um Löschung Ihres Kontos. Zur Sicherheit prüfen wir, ob Sie Inhaber des Kontos sind.

## Was gelöscht wird

Mit der Löschung des Kontos werden gelöscht:

- Ihre E-Mail-Adresse, Ihr Passwort-Hash und alle Anmeldesitzungen;
- Ihre Cloud-Gerichte und alle Freigaben (Empfänger verlieren den Zugriff);
- offene Bestätigungs- und Löschtoken;
- Ihr Community-Profil und alle Ihre Beiträge samt Fotos, auch die öffentlichen. Der Inhalt wird sofort gelöscht, und die Beiträge sind innerhalb einer Stunde von der Seite und aus der API verschwunden. Suchmaschinen wird mitgeteilt, dass die Seite nicht mehr existiert.

## Was aufbewahrt wird, und wie lange

| Daten | Aufbewahrung | Grund |
|---|---|---|
| Pseudonymisierter Nutzungsnachweis (Kosten- und Anfragesummen je Monat) | bis zu 13 Monate nach dem Monat der Nutzung | Abrechnung des kostenlosen Kontingents und Missbrauchsschutz |
| KI-Meldungen (falls Sie welche gesendet haben) | bis zu 6 Monate (bei Kontolöschung sofort gelöscht) | Prüfung von Fehlern und Missbrauch |
| Entscheidungsprotokoll zu Beiträgen (ohne Inhalt, ohne Bezug zu Ihnen, nachdem das Konto gelöscht wurde) | 3 Jahre nach der Entscheidung | Nachweis der Moderationsentscheidungen (Digital Services Act) |
| Meldungen, die Sie abgegeben haben (ohne Ihren Namen und Ihre E-Mail-Adresse) | 12 Monate nach der Entscheidung | Nachweis der Bearbeitung von Meldungen |
| Server-Sicherungen | 14 Tage (einschließlich des Medienverzeichnisses mit Beitragsfotos); danach sind die Daten aus allen Sicherungen entfernt | Wiederherstellung nach Störungen |

Lokale Daten auf Ihrem Gerät, exportierte Dateien, bereits geteilte Kopien und Kopien von Beiträgen, die andere in ihre eigene App übernommen haben (sie können nicht zurückgeholt werden), Einträge in Health Connect bzw. Apple Health und Android-Systemsicherungen sind davon **nicht** betroffen. Diese löschen Sie selbst über die jeweiligen Einstellungen.

## Nur die Community verlassen, das Konto behalten

Öffnen Sie in der App Community → „Meine Beiträge“ → Menü „Mehr“ und wählen Sie „Community verlassen und meine Beiträge löschen“. Das löscht Ihr Community-Profil und alle Ihre Beiträge samt Fotos mit denselben Fristen wie oben und lässt Ihr Konto bestehen. Einen einzelnen Beitrag löschen Sie unter „Meine Beiträge“; sein Inhalt und sein Foto werden sofort gelöscht.

## Daten vorab exportieren

Vor der Löschung können Sie Ihre Kontodaten exportieren (Kontoeinstellungen → **Daten exportieren**). Der Export ist eine JSON-Datei mit Ihrem Kontoprofil, der Nutzungsübersicht je Monat, Ihren Cloud-Gerichten, Freigaben und gesendeten Meldungen sowie, falls vorhanden, Ihrem Community-Profil, Ihren Beiträgen mit Status und Daten und den erhaltenen Begründungen.

## Fragen

info@plate-pal.de
