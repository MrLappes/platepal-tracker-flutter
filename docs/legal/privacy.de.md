# Datenschutzerklärung – PlatePal Tracker

Version 2026-12-22 (gültig ab 22.12.2026)
English version: https://plate-pal.de/tracker/privacy (die deutsche Fassung ist maßgeblich)

<!-- DRAFT: Wortlaut noch nicht vom Betreiber oder einem Anwalt freigegeben; nicht vor der Freigabe veröffentlichen (NOTES.md Abschnitt 5). -->

Diese Datenschutzerklärung erläutert, welche personenbezogenen Daten PlatePal Tracker (App und Server) verarbeitet, zu welchen Zwecken, auf welcher Rechtsgrundlage, an wen sie weitergegeben werden und welche Rechte Sie nach der Datenschutz-Grundverordnung (DSGVO, Verordnung (EU) 2016/679) und dem deutschen Recht haben.

## 1. Verantwortlicher

Verantwortlicher im Sinne des Art. 4 Nr. 7 DSGVO:

Mike Busam (Privatperson)
Pater-Frey-Ring 75, 86698 Oberndorf am Lech, Deutschland
E-Mail: info@plate-pal.de

PlatePal Tracker ist eine kostenlose Open-Source-App (GPL-2.0). Der Betreiber führt kein Unternehmen und hat keinen Datenschutzbeauftragten benannt. Für Datenschutzfragen schreiben Sie bitte an die oben genannte E-Mail-Adresse.

## 2. Das Wichtigste in Kürze

- **Die App arbeitet lokal und offline.** Mahlzeiten, Gerichte, Profil, Ziele, Chatverlauf, Einstellungen und Fotos bleiben auf Ihrem Gerät. Wir erhalten diese Daten nicht.
- **Es gibt keine Werbung, keine Analyse-Tools und keine Tracking-SDKs** in der App.
- **Optionale Online-Funktionen** übertragen Daten nur, wenn Sie sie nutzen: ein Konto, die verwaltete KI-Chatfunktion, die Produktsuche (Open Food Facts) und das Laden externer Bilder oder Links.
- **Gesundheitsdaten** (Health Connect / Apple Health) bleiben auf Ihrem Gerät und werden nicht an unsere Server oder KI-Anbieter übertragen.
- **Die Community und das öffentliche Schaufenster** sind ausgeschaltet, bis Sie sie einschalten, und nur für Personen ab 16 Jahren. Ein Beitrag ist privat, bis Sie ihn für alle freigeben, und nichts wird ohne die Freigabe durch einen Menschen öffentlich. Einzelheiten stehen in Abschnitt 9.
- **Die verwaltete KI** sendet die Inhalte, die Sie senden (Nachrichten, Fotos und ausgewählte Profil- und Mahlzeitenangaben), an unseren Server und von dort an einen KI-Modellanbieter. KI-Antworten werden maschinell erzeugt und können falsch sein.

## 3. Übersicht der Verarbeitungstätigkeiten

| Nr. | Verarbeitung | Datenkategorien | Zweck | Rechtsgrundlage | Empfänger / Ort | Speicherdauer |
|---|---|---|---|---|---|---|
| A | Lokale Nutzung der App | Gerichte, Mahlzeiten, Wassereinträge, Ruhetage der Eintragsserie, Wochenpläne, Profil (u. a. Gewicht, Größe, Alter, Geschlecht, Ziele), Chatverlauf, Einstellungen, Fotos, Diagnoseprotokoll | Führen des Ernährungstagebuchs auf Ihrem Gerät | Keine Verarbeitung durch uns: Die Daten verlassen Ihr Gerät nicht. | Nur auf dem Gerät | Bis Sie sie löschen (Abschnitt 10) |
| B | Optionales Konto (Registrierung, Anmeldung, E-Mail-Bestätigung, Passwort-Zurücksetzen, Cloud-Gerichte, Freigaben) | E-Mail-Adresse, Passwort (nur als Hash gespeichert), Sitzungs-Token, Bestätigungsstatus, Zustimmung zu den Nutzungsbedingungen (Version und Zeitpunkt), Altersangabe, verschlüsselte Cloud-Gerichte, Freigabe-Datensätze | Bereitstellung des Kontos und seiner Funktionen | Art. 6 Abs. 1 lit. b DSGVO (Vertrag) für das Konto; Art. 6 Abs. 1 lit. a DSGVO für optionale Cloud-Funktionen, die Sie aktivieren | Unser Server (VPS) | Bis zur Löschung des Kontos; inaktive Konten siehe Abschnitt 10 |
| C | Verwaltete KI-Chat (PlatePal AI, kostenloses Kontingent) | Konto-ID (die verwaltete KI erfordert ein Konto mit bestätigter E-Mail-Adresse), Chatnachrichten, angehängte Mahlzeitenfotos, ausgewählter Profil- und Mahlzeitenkontext (Alter, Geschlecht, Größe, Gewicht, Aktivitätslevel, Ziel, Ernährungsform, Allergien, Abneigungen, Küchenvorlieben; kein Name, keine E-Mail-Adresse), Gesprächsverlauf, Anfrage-ID, Modell, Nutzungszähler | Beantwortung Ihrer Fragen und fotobasierte Schätzungen von Mahlzeiten | Art. 6 Abs. 1 lit. b DSGVO; Art. 9 Abs. 2 lit. a DSGVO (ausdrückliche Einwilligung), soweit Gesundheitsdaten enthalten sind (z. B. Gewicht, Ziele, Kalorien- oder Nährwertangaben) | Unser Server, dann OpenRouter, dann der Modellanbieter (Abschnitt 5) | Siehe Abschnitt 10 |
| D | Nutzungsprotokoll (Kontingent, Missbrauchsschutz) | Konto-ID, monatliche Kostensummen; nach Kontolöschung ein pseudonymer Schlüssel (HMAC der E-Mail-Adresse) mit der Monatssumme, Anfragezähler | Einhaltung des kostenlosen monatlichen Nutzungslimits, Missbrauchsschutz, Kostendeckung des kostenlosen Dienstes | Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an einem missbrauchsfreien, kostenlosen Betrieb) | Unser Server | 13 Monate, danach gelöscht (Abschnitt 10) |
| E | Meldungen zu fehlerhaften KI-Antworten | Kategorie, optionaler Kommentar, Auszug der Nachricht (bis 2.000 Zeichen), Anfrage-ID, Modell, App-Version, Sprache, Konto-Bezug | Prüfung falscher, schädlicher oder anstößiger KI-Antworten | Art. 6 Abs. 1 lit. a DSGVO (Sie entscheiden sich für die Meldung); Art. 6 Abs. 1 lit. f DSGVO für die Aufbewahrung von 6 Monaten | Unser Server | 6 Monate, bei Kontolöschung sofort |
| F | Produktsuche (Open Food Facts) | Suchbegriff, Barcode, gewählte Filter, IP-Adresse | Ermitteln von Nährwerten für Produkte | Art. 6 Abs. 1 lit. b DSGVO | world.openfoodfacts.org (Open Food Facts, Frankreich; Abschnitt 5) | Nach den Regeln des Anbieters |
| G | Health Connect (Android) / Apple Health (iOS) | Lesen: Gesamt- und Aktivkalorien (Android), Aktiv- und Grundumsatz (iOS). Schreiben: Nährwerte aus von Ihnen erfassten Mahlzeiten; von Ihnen erfasstes Wasser (Health Connect: Flüssigkeitszufuhr, Apple Health: Wasser), nur wenn Sie "Wasser schreiben" einschalten | Energie- und Zielberechnung in der App; Schreiben der Nährwerte und des Wassers | Art. 9 Abs. 2 lit. a DSGVO (ausdrückliche Einwilligung, erteilt über die Systemberechtigung und die Einstellungen der App) | Verbleibt auf dem Gerät (Zwischenspeicher); geschriebene Daten liegen in Health Connect bzw. Apple Health | Zwischenspeicher bis zur Löschung oder Deinstallation; Datensätze in Health Connect/Apple Health werden dort verwaltet |
| H | Rezeptlinks | URL, die Sie eingeben oder teilen | Vorbefüllen eines neuen Gerichts | Art. 6 Abs. 1 lit. b DSGVO | Die App ruft die von Ihnen gewählte Seite direkt auf (die Website sieht Ihre IP-Adresse). Bei uns wird nichts gespeichert. | Nicht bei uns gespeichert |
| I | Mitwirkenden-Bildschirm | Bildabrufe | Anzeige der Profilbilder von Mitwirkenden | Art. 6 Abs. 1 lit. f DSGVO | GitHub (avatars.githubusercontent.com) | Nach der Richtlinie von GitHub |
| J | Feedback per E-Mail | Ihr Text und Ihre E-Mail-Adresse | Beantwortung Ihres Feedbacks | Art. 6 Abs. 1 lit. b und f DSGVO | Ihr E-Mail-Programm und unser Postfach | Bis zur Erledigung, danach gelöscht |
| K | Serverbetrieb | IP-Adresse, Zeitstempel, Anfragemetadaten in Server-Protokollen, Fehlerinformationen | Sicherheit, Verfügbarkeit, Fehleranalyse | Art. 6 Abs. 1 lit. f DSGVO; Art. 32 DSGVO | Unser Server (VPS) | 14 Tage. Die Server-Software protokolliert keine Klar-IP-Adressen, sondern nur einen gekürzten, gesalzenen Hash |
| L | Freigabe von Gerichten per E-Mail | E-Mail-Adresse des Empfängers, freigegebenes Gericht | Teilen eines Gerichts mit einer Person Ihrer Wahl | Art. 6 Abs. 1 lit. b DSGVO | Unser Server, dann der Empfänger | Bis zur Aufhebung der Freigabe oder Löschung des Kontos |
| M | Optionale PlatePal-Verbindung und Eingang | Pseudonymer Verweis auf Ihr PlatePal-Konto (HMAC der Konto-ID; kein Name, keine E-Mail, kein Profil), Datum der Verbindung; Teller, die Sie aus PlatePal in Ihren Eingang schicken (Name, Beschreibung, Zutatennamen, Rolle und Datum des Tellers) | Teller aus PlatePal in Ihr Tagebuch übernehmen | Art. 6 Abs. 1 lit. a DSGVO (freiwillige Verbindung, jederzeit trennbar) | Unser Server (VPS); PlatePal (eigener Dienst, siehe dessen Datenschutzerklärung) bestätigt die Verbindung | Verbindung bis zum Trennen oder zur Kontolöschung; Eingangseinträge 30 Tage oder bis zum Hinzufügen bzw. Entfernen |
| N | KI-Nährwertschätzung für ein importiertes Gericht | Nur wenn Sie auf „Nährwerte mit KI ergänzen“ tippen: Name, Beschreibung, Zutatennamen, Portionszahl des Gerichts | Kalorien und Makros für ein Gericht ohne Nährwerte schätzen | Art. 6 Abs. 1 lit. a DSGVO (KI-Einwilligung, Abschnitt 8) | Verwaltete KI: wie Zeile C; mit eigenem Schlüssel: direkt an Ihren Anbieter | Wie Zeile C; ohne Ihr Tippen wird nichts gesendet |
| O | Play-Integrity-Prüfung (Android, nur solange wir sie eingeschaltet haben) | Bei Registrierung, Anmeldung oder Nutzung der PlatePal-KI: ein Token, das Google Play Services auf Ihrem Gerät erzeugt und das an einen Hash der Anfrage gebunden ist; unser Server schickt es zur Auswertung an Google und liest nur die Urteile (echte App, zertifiziertes Gerät). Urteile und Token werden nicht gespeichert | Schutz des Dienstes und des kostenlosen KI-Kontingents vor Missbrauch durch veränderte Apps und Bots | Art. 6 Abs. 1 lit. f DSGVO (Sicherheit und Missbrauchsabwehr) | Google (Google Play Services, Play Integrity API) | Wird von uns nicht gespeichert |
| P | Community-Profil, Beiträge und öffentliches Schaufenster (freiwillig; ausgeschaltet, bis Sie sie einschalten) | Handle (öffentlich), Anzeigename und Avatar (öffentlich mit Ihren freigegebenen Beiträgen), Sprache, akzeptierte Regelversion und Zeitpunkt, Altersbestätigung (16+). Je Beitrag: Titel, Beschreibung, Portionen, Kategorie, Zutatennamen, Mengen, Einheiten und optionale Werte, von Ihnen eingegebene Barcode-Nummern, die Nährwerte des Rezepts (ein Schalter, siehe Abschnitt 9), ein Foto, Sprache, Status und Daten. Keine Tagebucheinträge, Uhrzeiten, Mahlzeitentypen, Ziele, kein Gewicht und keine E-Mail-Adresse | Rezepte teilen, standardmäßig privat und, wenn Sie „Alle“ wählen, öffentlich unter plate-pal.de/recipes | Art. 6 Abs. 1 lit. b DSGVO für das Profil; Art. 6 Abs. 1 lit. a DSGVO für die Veröffentlichung (Einwilligung je Beitrag, widerrufen durch Löschen des Beitrags oder Verlassen der Community) | Unser Server (VPS); nach der Freigabe öffentlich auf plate-pal.de/recipes und über tracker.plate-pal.de | Bis Sie den Beitrag löschen, die Community verlassen oder das Konto löschen (Abschnitt 10) |
| Q | Moderation: Vorfilter, Entscheidungen, Begründungen, Entscheidungsprotokoll | Der Text des Beitrags (Titel, Beschreibung, Zutatennamen, Herkunft); Label und Notiz des Modells; Entscheidung, Grund und Notiz des Admins; die Begründung; ein Verweis auf die Autorin bzw. den Autor | Sicherstellen, dass nichts Rechtswidriges oder gegen die Community-Regeln Verstoßendes veröffentlicht wird; jede Entscheidung dokumentieren | Art. 6 Abs. 1 lit. c DSGVO (Verordnung (EU) 2022/2065, Digital Services Act) und Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an einem sicheren Schaufenster) | Unser Server (VPS) und ein selbst betriebenes Modell auf der eigenen Hardware des Betreibers. Kein Dritter erhält den Text | Abgelehnte oder entfernte Inhalte 6 Monate; Entscheidungsprotokoll ohne Inhalt 3 Jahre (Abschnitt 10) |
| R | Meldungen zu Inhalten | Web-Meldung: Kategorie, Erläuterung, URL oder Beitrags-ID, Name und E-Mail-Adresse. In-App-Meldung: dasselbe; wenn Sie angemeldet sind, ist Ihr Konto die meldende Person, und wenn Sie abgemeldet sind, fragt die App nach Ihrem Namen und Ihrer E-Mail-Adresse. Unsere Eingangs- und Entscheidungs-E-Mails | Meldungen bearbeiten, den Eingang bestätigen und die Entscheidung mitteilen | Art. 6 Abs. 1 lit. c DSGVO (Art. 16 DSA) und Art. 6 Abs. 1 lit. f DSGVO | Unser Server (VPS); E-Mails über die united-domains GmbH | 12 Monate nach der Entscheidung; Name und E-Mail-Adresse der meldenden Person nach 6 Monaten gelöscht |
| S | Schaufenster ansehen ohne Konto | IP-Adresse und Zeitpunkt der Anfrage | Ratenbegrenzung gegen Missbrauch; Zählen der monatlichen Empfänger des Schaufensters (DSA-Transparenz) | Art. 6 Abs. 1 lit. f DSGVO | Unser Server (VPS) | Ratenbegrenzung: ein Schlüssel-Hash der IP-Adresse, nur für das Begrenzungsfenster gespeichert. Empfängerzählung: ein Hash unter einem Schlüssel, der sich jeden Monat ändert; nach Monatsende bleibt nur die Zahl |

Nicht verarbeitet werden: Zahlungsdaten (es gibt keine Zahlungen), Standort, Kontakte, Werbe-Kennungen und Daten für Profilbildung.

## 4. Daten auf Ihrem Gerät

Gerichte, Mahlzeiten, Profilangaben (einschließlich Körpermaße), Ziele, Chatverlauf und Einstellungen werden auf Ihrem Gerät in einer SQLite-Datenbank und in den Einstellungsspeichern von Android bzw. iOS abgelegt. Gespeicherte Speisefotos können im App-Speicher liegen. Ein eigener API-Schlüssel (bei Nutzung mit eigenem Schlüssel) wird im sicheren Speicher der Plattform abgelegt.

**Wochenpläne** (geplante Gerichte oder Notizen je Tag und Mahlzeit, Portionen und optionale Nährwerte) werden nur in dieser Datenbank auf Ihrem Gerät gespeichert. Die Basisangaben aus der Einführung beim ersten Start (Alter, Geschlecht für die Energieformel, Größe, Gewicht, Aktivität und Ziel) werden im selben lokalen Profil gespeichert; die Einführung selbst sendet nichts.

Bei einem unerwarteten Fehler schreibt die App einen kurzen Diagnoseeintrag: Zeitpunkt, App-Version, Fehlerart, gekürzte Meldung und Stelle im Code. Texte, die Sie identifizieren könnten (E-Mail-Adressen, Schlüssel, zitierte Werte, Messwerte), werden entfernt; es bleiben höchstens die letzten 20 Einträge. Der Eintrag wird nicht automatisch gesendet. Er verlässt Ihr Gerät nur, wenn Sie „Problem melden“ wählen und eine App zum Teilen auswählen.

**Export und Import.** Exportdateien (JSON, CSV oder ZIP-Vollsicherung mit Speisefotos) werden lokal erstellt, wenn Sie exportieren, und nur von Ihnen geteilt. Beim Import wird die gewählte Datei gelesen; zuvor wird eine lokale Sicherung vor dem Import angelegt, außer Sie setzen den Import ausdrücklich ohne Sicherung fort. Bei aktivierter automatischer Sicherung schreibt die App ZIP-Sicherungen in einen von Ihnen gewählten Ordner oder in den App-Speicher; es bleiben die neuesten fünf erhalten.

**Systemsicherung unter Android.** Datenbank (Mahlzeiten, Chatverlauf, zwischengespeicherte Gesundheitswerte) und Dateien des sicheren Speichers sind von der Google-Cloud-Sicherung ausgenommen. Bei einer direkten Geräteübertragung (z. B. per Kabel auf ein neues Telefon) kann Android die Datenbank mitübertragen. Für eigene Sicherungen nutzen Sie bitte den Export der App.

## 5. Empfänger und Auftragsverarbeiter

Wir setzen folgende Empfänger ein. Wenn Daten den EU/EWR-Raum verlassen, stützen wir uns auf die genannten Garantien.

| Empfänger | Rolle | Empfangene Daten | Ort | Garantie |
|---|---|---|---|---|
| Hostinger International Ltd. (Zypern), Hostinger UK Ltd. bzw. Hostinger Global S.à r.l., je nach Vertragspartner | Hosting unseres Servers (VPS) | Alle serverseitigen Daten aus Abschnitt 3 (B–E, K–M, P–S) | Deutschland (Rechenzentrum Frankfurt am Main) | Auftragsverarbeitungsvertrag (Art. 28 DSGVO) unter https://www.hostinger.com/legal/dpa (zuletzt geändert 27.11.2026); EU-Standardvertragsklauseln (Durchführungsbeschluss (EU) 2021/914, Module 2 und 3) für Übermittlungen außerhalb des EWR |
| united-domains GmbH, Starnberg (E-Mail/SMTP) | Versand von Konto- und Transaktions-E-Mails (Bestätigung, Passwort-Zurücksetzen, Löschbestätigung, Eingang und Entscheidung von Meldungen) | E-Mail-Adresse, Inhalt der Transaktions-E-Mail | Deutschland | Auftragsverarbeitungsvertrag nach Art. 28 DSGVO |
| OpenRouter (USA) | Vermittlungsdienst für verwaltete KI-Anfragen | Inhalt der Anfrage (Nachrichten, Fotos, Kontext), Nutzungsmetadaten | USA | EU-Standardvertragsklauseln (Art. 46 DSGVO), wie in der Datenschutzerklärung von OpenRouter angegeben (Stand 02.12.2026); Auftragsverarbeitungsvertrag unter https://openrouter.ai/assets/data-processing-agreement.pdf. OpenRouter verwendet Eingaben und Ausgaben nach eigenen Angaben nicht für das Training eigener Modelle. Anfragen werden mit der Anbietereinstellung data_collection=deny gesendet, sodass nur Anbieter gewählt werden, die keine Daten zum Training erheben |
| Modellanbieter, z. B. Google (Gemini), von OpenRouter je Anfrage gewählt | KI-Verarbeitung Ihrer Anfrage | Derselbe Anfrageinhalt wie an OpenRouter | Je nach Anbieter und Route; auch USA möglich | Deren Nutzungs- und Auftragsverarbeitungsbedingungen; für US-Anbieter wie Google LLC das EU-US Data Privacy Framework (Angemessenheitsbeschluss der EU-Kommission vom 10.07.2023) bzw. EU-Standardvertragsklauseln |
| Open Food Facts (gemeinnütziger Verein, Frankreich) | Produktdatenbank | Suchbegriff, Barcode, Filter, IP-Adresse | EU (Frankreich) | Datenschutzerklärung des Anbieters; keine Übermittlung außerhalb EU/EWR durch uns |
| GitHub, Inc. (USA) | Profilbilder auf dem Mitwirkenden-Bildschirm | IP-Adresse und Anfragemetadaten | USA | EU-US Data Privacy Framework bzw. EU-Standardvertragsklauseln |
| Google LLC / Google Ireland Ltd. (Play Integrity API) | Prüft, ob Anmeldung und verwaltete KI-Anfragen von der echten App auf einem echten Gerät kommen (Android, nur solange eingeschaltet) | Das auf Ihrem Gerät erzeugte Integritäts-Token (mit Hash der Anfrage); Google sieht die Anfrage des Geräts und die Prüfung durch unseren Server | USA und EU | EU-US Data Privacy Framework bzw. EU-Standardvertragsklauseln; Bedingungen von Google für die Play Integrity API |
| Health Connect (Google) / Apple Health | Gesundheitsspeicher der Plattform auf Ihrem Gerät | Nur die von Ihnen erlaubten Daten; Übertragung durch die App nur beim Schreiben von Nährwerten auf dem Gerät | Auf dem Gerät | Eigene Bedingungen der Plattform |

Das Moderationsmodell ist kein Empfänger: Es läuft auf der eigenen Hardware des Betreibers, sodass kein externer KI-Anbieter Beiträge erhält. Wir verkaufen keine personenbezogenen Daten, geben sie nicht zu Werbezwecken weiter und nutzen sie nicht zur Profilbildung.

**Verwaltete KI und eigener Schlüssel.** Im verwalteten Modus laufen Anfragen über unseren Server zu OpenRouter und dann zu einem Modellanbieter. Wenn Sie einen eigenen API-Schlüssel nutzen, sendet die App Anfragen direkt von Ihrem Gerät an den von Ihnen gewählten Anbieter (z. B. OpenAI oder einen OpenAI-kompatiblen Dienst). Diese Anfragen erhalten wir nicht. Es gelten die Datenschutzbestimmungen dieses Anbieters.

## 6. Übermittlung in Drittländer

Einige Empfänger (OpenRouter, Modellanbieter, GitHub, ggf. Hostinger und United Domains) können Daten in den USA oder anderen Staaten außerhalb des EU/EWR verarbeiten. Die Übermittlung stützt sich auf die in Abschnitt 5 genannten Mechanismen, insbesondere die EU-Standardvertragsklauseln. Auf Anfrage stellen wir Ihnen Informationen zu den getroffenen Garantien zur Verfügung.

## 7. Gesundheitsdaten sowie Health Connect und Apple Health

- Die App liest nur die in Abschnitt 3 (G) genannten Kalorienwerte, und nur nachdem Sie die Berechtigung in Health Connect oder Apple Health erteilt und die Funktion in der App aktiviert haben. Die Berechtigung können Sie jederzeit in den Systemeinstellungen widerrufen. Sie können den Zugriff auch in der App ausschalten (Gesundheitseinstellungen oder Rechtliches und Datenschutz unter „Gesundheitsdaten trennen“): Die App liest und schreibt dann nichts mehr, löscht ihre zwischengespeicherten Werte und zieht unter Android die Health-Connect-Berechtigung zurück. Unter iOS entziehen Sie den Zugriff in der Health-App.
- Gesundheitswerte werden auf Ihrem Gerät für Energie- und Zielberechnungen zwischengespeichert. Sie werden nicht an unsere Server übertragen, nicht in KI-Anfragen aufgenommen und nicht verkauft, nicht zu Werbezwecken weitergegeben und nicht für Kredit-, Versicherungs- oder Beschäftigungsentscheidungen verwendet.
- Die Nutzung der Health-Connect-Daten entspricht der Richtlinie von Google Play zu Health Connect und den Vorgaben zur eingeschränkten Nutzung (Limited Use): Wir verwenden die Daten nur, um die von Ihnen gewünschten Gesundheits- und Ernährungsfunktionen bereitzustellen.
- Das Schreiben von Nährwerten in Health Connect bzw. Apple Health erfolgt nur für von Ihnen erfasste Mahlzeiten und nur, wenn Sie dies aktivieren.
- Wasser (Flüssigkeitszufuhr) wird nur für von Ihnen erfasstes Wasser geschrieben, nur nachdem Sie "Wasser schreiben" in den Health-Einstellungen eingeschaltet haben, und mit einer eigenen Berechtigung. Bearbeiten oder Löschen eines Wassereintrags in der App ändert bzw. entfernt den von der App geschriebenen Datensatz.
- Das Löschen von Mahlzeiten in der App entfernt bereits in Health Connect bzw. Apple Health geschriebene Nährwert-Datensätze nicht. Diese löschen Sie dort.

## 8. Künstliche Intelligenz (KI)

- Die KI-Chatfunktion und die Schätzung von Mahlzeitenfotos werden von maschinellen Lernmodellen erzeugt. Antworten sind **KI-generiert und können falsch oder unvollständig sein**. Sie dienen der Information und ersetzen keine medizinische Beratung.
- Im verwalteten Modus werden die von Ihnen gesendeten Inhalte (Nachrichten, Fotos, ausgewählter Profil- und Mahlzeitenkontext) von OpenRouter und einem Modellanbieter verarbeitet, wie in Abschnitt 5 beschrieben. Im Modus mit eigenem Schlüssel gehen sie direkt an den von Ihnen gewählten Anbieter.
- Wir nutzen Ihre Daten nicht zum Training eigener KI-Modelle. Die Anbieter sind vertraglich wie in Abschnitt 5 beschrieben gebunden.
- Wenn Sie den Chat um einen Wochenplan bitten, ist das eine gewöhnliche KI-Chatanfrage (Abschnitt 3, C, oder Ihr eigener Anbieter) und wird nur gesendet, wenn Sie diese Nachricht absenden. Die KI liefert einen als KI-generiert gekennzeichneten Vorschlag; er wird erst in Ihren Plan übernommen, wenn Sie ihn geprüft und auf Speichern getippt haben. Der Plan selbst bleibt auf Ihrem Gerät.
- Sie können eine fehlerhafte, schädliche oder anstößige KI-Antwort in der App melden. Eine Meldung enthält die Angaben, die Sie aufnehmen (siehe Abschnitt 3, E). Meldungen enthalten keine Bilder.
- „Nährwerte mit KI ergänzen“ bei einem importierten Gericht sendet Name, Beschreibung, Zutatennamen und Portionen nur dann an die KI, wenn Sie darauf tippen, und erst nach der KI-Einwilligung. Das Ergebnis ist als KI-generiert gekennzeichnet, nur eine Schätzung und wird zur Kontrolle und Änderung vor dem Speichern ins Formular eingetragen. Es wird nichts automatisch ausgefüllt. Das Foto aus PlatePal wird nie übertragen; ein eigenes Foto bleibt auf Ihrem Gerät.
- Es werden keine Entscheidungen im Sinne des Art. 22 DSGVO getroffen, die Ihnen gegenüber rechtliche Wirkung entfalten oder Sie ähnlich erheblich beeinträchtigen. Kalorien- und Makroziele werden nach einer Formel berechnet, die Sie einsehen und ändern können; sie sind keine Entscheidung über Sie.
- Nach Art. 50 der Verordnung (EU) 2024/1689 (KI-Verordnung) werden Sie darüber informiert, dass Sie mit einem KI-System interagieren und dass Inhalte KI-generiert sind. Die App zeigt dies im Chat und im Einwilligungsdialog an.

## 9. Community und öffentliches Schaufenster

Die Community ist freiwillig und ausgeschaltet, bis Sie sie einschalten; bis dahin nimmt die App von sich aus keinen Kontakt zu den Community-Servern auf. Die einzige Ausnahme: Wenn Sie einen Link zu einem einzelnen Beitrag öffnen, lädt die App diesen Beitrag und seine Fotos von tracker.plate-pal.de, und Sie können von dort aus eine Meldung dazu senden. Sonst wird nichts gesendet. Sie ist nur für Personen ab 16 Jahren (Abschnitt 12). Die Community-Regeln stehen unter https://plate-pal.de/recipes/rules.

**Was ein Beitrag enthält.** Ein Rezept oder eine Mahlzeit: Titel, Beschreibung, Portionen, Kategorie, Zutaten mit Mengen, Einheiten und optionalen Werten, optionale Barcode-Nummern, die Nährwerte des Rezepts und ein Foto. Tagebucheinträge, Uhrzeiten, Mahlzeitentypen, Ziele, Gewicht und Ihre E-Mail-Adresse sind nie Teil eines Beitrags.

**Standardmäßig privat, öffentlich nur auf Ihren Wunsch.** Ein Beitrag ist privat, bis Sie „Alle“ wählen. Die Veröffentlichung ist Ihre Einwilligung für diesen Beitrag; Sie widerrufen sie, indem Sie den Beitrag löschen oder die Community verlassen. Der Schalter für Nährwerte ist bei Beiträgen aus dem Tracker zunächst an, weil die Werte das Gericht beschreiben und nicht Sie; er ist im Teilen-Dialog sichtbar, die Vorschau zeigt die Werte, und Sie können ihn für jeden Beitrag ausschalten.

**Öffentliche Seiten.** Ein freigegebener Beitrag erscheint auf plate-pal.de/recipes und wird über tracker.plate-pal.de an die Website und die Apps geliefert. Er zeigt Ihren Handle sowie den von Ihnen gewählten Anzeigenamen und Avatar. Der Handle ist öffentlich, sobald Sie ihn festlegen, und kann ohne Freigabe geändert werden; Anzeigename und Avatar werden zusammen mit Ihrem ersten Beitrag freigegeben. Die öffentliche Autorenseite zeigt nur den Handle, den freigegebenen Namen und Avatar sowie Ihre veröffentlichten Rezepte; Suchmaschinen werden gebeten, sie nicht zu indexieren.

**Fotos.** Jedes Foto wird auf unserem Server neu in kleinere Fassungen kodiert, und alle Metadaten, auch der Aufnahmeort, werden entfernt. Öffentlich sind nur die neu kodierten Fassungen. Ein Foto, das Sie hochgeladen, aber keinem Beitrag zugeordnet haben, wird nach 24 Stunden gelöscht.

**Moderation.** Jeder Beitrag für alle wird geprüft, bevor er erscheint. Zuerst lesen feste Regeln und ein selbst betriebenes Sprachmodell auf der eigenen Hardware des Betreibers Titel, Beschreibung, Zutatennamen und Herkunft des Beitrags (in dieser Version keine Bilder) und fügen nur ein Label und eine kurze Notiz hinzu. Dann entscheidet ein Mensch, der Betreiber, mit echter Befugnis, vom Label abzuweichen: Nur die Freigabe durch einen Menschen veröffentlicht, und eine fehlende Markierung veröffentlicht nie etwas. Keine Entscheidung über Sie wird ausschließlich automatisiert getroffen. Jede Entscheidung wird ohne den Inhalt in ein Entscheidungsprotokoll geschrieben. Wird ein Beitrag abgelehnt oder entfernt, erhalten Sie eine Begründung, die angibt, ob automatisierte Mittel bei der Erkennung geholfen haben und wie Sie Beschwerde einlegen: kostenlos, innerhalb von 6 Monaten nach der Entscheidung, per E-Mail an info@plate-pal.de.

**Meldungen.** Jede Person kann einen Beitrag in der App melden; einen Beitrag oder ein Profil melden Sie außerdem mit dem Formular unter plate-pal.de/recipes/report oder per E-Mail an info@plate-pal.de. Wir verarbeiten die Meldung, Ihren Namen und Ihre E-Mail-Adresse (Webformular und, wenn Sie abgemeldet sind, in der App) sowie die E-Mails zur Eingangsbestätigung und zur Entscheidung. Die Autorin bzw. der Autor des gemeldeten Inhalts erhält Ihren Namen oder Ihre E-Mail-Adresse nicht von uns. Meldungen werden 12 Monate nach der Entscheidung aufbewahrt; Name und E-Mail-Adresse werden nach 6 Monaten gelöscht.

**Ansehen ohne Konto.** Das öffentliche Schaufenster zu lesen erfordert kein Konto. Beim Aufruf wird Ihre IP-Adresse für die Ratenbegrenzung und die Zählung der monatlichen Empfänger verwendet: Wir speichern nur einen Schlüssel-Hash, nie die Adresse, und für die Monatszählung ändert sich der Schlüssel jeden Monat, sodass Zählungen verschiedener Monate nicht verknüpft werden können.

**Entfernung.** Wenn Sie einen Beitrag löschen, werden Inhalt und Foto sofort gelöscht, und der Beitrag ist innerhalb einer Stunde von der Seite und aus der API verschwunden (die öffentlichen Daten werden höchstens 60 Sekunden, Fotos höchstens eine Stunde zwischengespeichert). Suchmaschinen wird mitgeteilt, dass die Seite nicht mehr existiert. Wenn Sie die Community verlassen, werden Ihr Community-Profil und alle Ihre Beiträge gelöscht, und das Konto bleibt bestehen. Die Löschung des Kontos tut dasselbe und entfernt zusätzlich das Konto. Kopien, die andere bereits in ihre eigene App übernommen haben, gehören diesen Personen und können nicht zurückgeholt werden. Sicherungen werden 14 Tage aufbewahrt (Abschnitt 10).

## 10. Speicherdauer und Löschung

| Daten | Speicherdauer |
|---|---|
| Lokale Daten auf Ihrem Gerät | Bis Sie „App zurücksetzen“ nutzen, die Daten löschen oder die App deinstallieren |
| Kontodaten (E-Mail, Passwort-Hash, Sitzungen, Cloud-Gerichte, Freigaben) | Bis Sie das Konto löschen. Die Kontolöschung entfernt das Konto und seine Daten auf dem Server (siehe Löschseite) |
| PlatePal-Verbindung (pseudonymer Verweis, Datum) | Bis Sie sie trennen (in der App) oder das Konto löschen |
| PlatePal-Eingang | 30 Tage oder bis Sie Einträge hinzufügen bzw. entfernen; beim Trennen oder bei Kontolöschung gelöscht |
| Bestätigungs- und Löschtoken | 24 Stunden, nur einmal verwendbar |
| Nutzungsprotokoll (Kontingent und Kostensummen) | 13 Monate. Nach Kontolöschung bleibt nur der pseudonymisierte Nutzungsnachweis, der für die Abrechnung des Zeitraums nötig ist, längstens 13 Monate |
| Meldungen zu KI-Antworten | 6 Monate |
| Inaktive Konten | Löschung nach 24 Monaten ohne Anmeldung. Ist E-Mail konfiguriert, erhalten Sie 30 Tage vorher eine Benachrichtigung |
| Server-Protokolle | 14 Tage. Die Server-Software protokolliert keine Klar-IP-Adressen, sondern nur einen gekürzten, gesalzenen Hash |
| Server-Sicherungen | Tägliche Sicherung mit beschränktem Zugriff, Aufbewahrung 14 Tage. Die Sicherung umfasst das Medienverzeichnis mit den Beitragsfotos. Gelöschte Daten verschwinden spätestens nach 14 Tagen auch aus den Sicherungen |
| Feedback-E-Mails | Bis zur Erledigung, danach gelöscht |
| Community-Profil und Beiträge mit ihren Fotos | Bis Sie den Beitrag löschen, die Community verlassen oder das Konto löschen. Sofort gelöscht; innerhalb einer Stunde von der Seite und aus der API verschwunden |
| Abgelehnte oder entfernte Beitragsinhalte | 6 Monate nach der Entscheidung, danach gelöscht (sofort gelöscht, wenn Sie das Konto löschen) |
| Fotos, die keinem Beitrag zugeordnet sind | 24 Stunden |
| Entscheidungsprotokoll (ohne Inhalt) | 3 Jahre nach der Entscheidung. Wird Ihr Konto gelöscht, verlieren die Einträge den Bezug zu Ihnen |
| Meldungen und Beschwerden | 12 Monate nach der Entscheidung; Name und E-Mail-Adresse der meldenden Person nach 6 Monaten gelöscht |
| Zählung der monatlichen Empfänger | Bis der Monat endet, danach nur die Zahl |

## 11. Ihre Rechte

Nach Art. 15 bis 22 DSGVO haben Sie das Recht auf:

- **Auskunft** (Art. 15) – über den Export in der App oder durch Anfrage bei uns (Abschnitt 13).
- **Berichtigung** (Art. 16) und **Löschung** (Art. 17) – durch Löschen in der App oder Kontolöschung (Abschnitt 13).
- **Einschränkung der Verarbeitung** (Art. 18) und **Widerspruch** (Art. 21), insbesondere gegen Verarbeitungen auf Grundlage berechtigter Interessen.
- **Datenübertragbarkeit** (Art. 20) – der Kontoexport (`GET /v1/account/export` über die App) liefert eine maschinenlesbare JSON-Kopie, einschließlich Ihres Community-Profils, Ihrer Beiträge mit Status und Daten, der erhaltenen Begründungen und der von Ihnen abgegebenen Meldungen.
- **Widerruf einer Einwilligung** (Art. 7 Abs. 3) jederzeit für einwilligungsbasierte Verarbeitungen, z. B. Health-Connect-Zugriff oder Einwilligung zur verwalteten KI. Der Widerruf berührt die bis dahin erfolgte Verarbeitung nicht.
- **Beschwerde** bei einer Aufsichtsbehörde (Art. 77 DSGVO). Zuständig für Bayern ist das Bayerische Landesamt für Datenschutzaufsicht (BayLDA), Postfach 1349, 91504 Ansbach; Telefon +49 (0) 981 180093-0; poststelle@lda.bayern.de. Sie können sich auch an die Behörde Ihres gewöhnlichen Aufenthaltsorts wenden.

## 12. Kinder und Mindestalter

- Das **lokale Tagebuch** kann jede Person ohne Konto nutzen, auch Kinder. Es überträgt keine Daten an uns.
- **Ein Konto und die verwaltete KI** dürfen nur von Personen genutzt werden, die **mindestens 16 Jahre alt** sind, oder mit Einwilligung eines Elternteils oder Sorgeberechtigten (Art. 8 DSGVO; in Deutschland ab 16 Jahren). Bei der Registrierung bestätigen Sie diese Altersangabe (bzw. die Einwilligung der Eltern). Ohne sie legen wir kein Konto an.
- **Die Community und das öffentliche Schaufenster** sind streng nur für Personen ab **16 Jahren**: Es gibt keinen Weg über Eltern oder Sorgeberechtigte. Wir bitten bei der Profilanlage um Ihre Bestätigung.
- Für das lokale Tagebuch gibt es keine Altersgrenze. Die App ist nicht speziell für Kinder gestaltet und wird im Play Store nicht als Kinder- oder Familien-App angeboten.
- Wenn Sie glauben, dass ein Kind unter dem erforderlichen Alter ein Konto angelegt hat, schreiben Sie uns; wir löschen das Konto.

## 13. Ausübung Ihrer Rechte und Löschung

- **In der App:** Profil → „App Zurücksetzen“ löscht die lokalen Daten. Die Kontolöschung und der Export sind in den Kontoeinstellungen verfügbar.
- **Ohne App (Webformular):** https://plate-pal.de/tracker/delete-account. Geben Sie Ihre E-Mail-Adresse ein; besteht ein Konto, senden wir einen Bestätigungslink, der 24 Stunden gültig ist. Die Antwort ist unabhängig davon gleich, ob ein Konto existiert.
- **Per E-Mail:** info@plate-pal.de. Wir antworten innerhalb eines Monats (Art. 12 Abs. 3 DSGVO); gegebenenfalls prüfen wir vorher Ihre Identität.

## 14. Sicherheit

- Alle Verbindungen zu unserem Server laufen über HTTPS/TLS. Die App akzeptiert für eigene KI-Endpunkte nur HTTPS, außer für lokale Entwicklungsrechner.
- Passwörter werden nur als Hash gespeichert. Sitzungs- und Geräte-Token werden serverseitig gehasht abgelegt.
- Cloud-Gerichte werden verschlüsselt gespeichert.
- API-Schlüssel liegen auf dem Gerät im sicheren Speicher der Plattform.
- Anmelde-, Zurücksetzungs- und Bestätigungsversuche werden je Konto und IP-Adresse gedrosselt; Registrierung, Meldungen und KI-Anfragen sind ratenbegrenzt; die KI-Nutzung ist je Konto begrenzt und erfordert eine bestätigte E-Mail-Adresse. Sitzungen laufen automatisch ab. Passwörter werden mit scrypt gehasht, Cloud-Gerichte mit AES-256-GCM verschlüsselt.
- Der Zugriff auf den Server ist auf den Betreiber beschränkt. Der Quellcode ist öffentlich einsehbar.
- Kein System ist vollständig sicher. Bei einer Verletzung des Schutzes personenbezogener Daten mit wahrscheinlichem Risiko für Ihre Rechte informieren wir Sie und die Aufsichtsbehörde innerhalb der Fristen der Art. 33 und 34 DSGVO.

## 15. Cookies und ähnliche Technologien

Die App verwendet keine Cookies und kein Tracking. Sie speichert nur die oben beschriebenen, technisch notwendigen Daten (Abschnitt 4); für solche Speicherungen ist nach § 25 Abs. 2 Nr. 2 TDDDG keine Einwilligung erforderlich. Für die Website plate-pal.de gilt deren eigene Datenschutzerklärung (https://plate-pal.de/privacy).

## 16. Keine automatisierte Entscheidungsfindung

Wir treffen keine ausschließlich auf automatisierter Verarbeitung beruhenden Entscheidungen, die Ihnen gegenüber rechtliche Wirkung entfalten oder Sie in ähnlicher Weise erheblich beeinträchtigen (Art. 22 DSGVO). Der Vorfilter für Beiträge markiert nur; jeden Beitrag entscheidet ein Mensch (Abschnitt 9).

## 17. Änderungen dieser Erklärung

Wir aktualisieren diese Erklärung, wenn sich die App oder die Verarbeitung ändert. Die Version und das Datum oben zeigen den aktuellen Stand. Wesentliche Änderungen zeigen wir vor dem Wirksamwerden in der App; wo eine Einwilligung erforderlich ist, fragen wir erneut. Frühere Fassungen sind im öffentlichen Quellcode-Repository einsehbar.

## 18. Kontakt

Mike Busam, info@plate-pal.de. Quellcode und Fehlermeldungen: https://github.com/MrLappes/platepal-tracker-flutter (bitte keine personenbezogenen Daten in öffentliche Issues schreiben).
