# Vibe

Vibe macht aus eurem Mac eure eigene App-Werkstatt. Es installiert einen
KI-Helfer und alle Werkzeuge, die er braucht. So beschreibt ihr eine App mit
normalen Worten — und sie wird für euch gebaut, gezeigt und veröffentlicht.
Ganz ohne Programmieren.

## Installieren

Öffnet das **Terminal** und fügt diese eine Zeile ein:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/install.sh)"
```

Danach beantwortet ihr einfach die Fragen.

## Was ihr eingeben müsst

Bei der Einrichtung werdet ihr nach drei Dingen gefragt:

1. **Euren Namen**
2. **Eure E-Mail-Adresse**
3. **Den Vibe-Token** — ein Zugangscode, der alles verbindet.

Meldet euch bei dem Entwickler-Team, da bekommt ihr den Token für das initiale
Setup.

## Was installiert wird

- **Euer KI-Helfer** — ein Assistent, der mit euch Apps baut.
- **Die Bauwerkzeuge** — alles, was der Helfer braucht, um eure Apps zu
  erstellen, auszuführen und zu veröffentlichen.
- **Eure Konten** — verbindet eure KI- und Entwickler-Konten über den Code,
  den ihr einfügt, sodass alles zusammenarbeitet.

## So entsteht eine App

- Ihr beschreibt, was ihr wollt, und der Helfer zeigt euch sofort eine
  funktionierende Version auf eurem eigenen Computer.
- Wenn ihr zufrieden seid, macht er eine **Vorschau** — einen privaten Entwurf,
  den nur ihr seht.
- Wenn ihr bereit seid, geht die App **live** — sie wird auf einer Webadresse
  veröffentlicht.

## Wer eure App sehen kann — bitte lesen

- **Eine veröffentlichte App ist öffentlich.** Jeder mit dem Link kann sie
  öffnen.
- Hat eure App **private oder sensible Informationen** — oder ist sie mehr als
  eine einfache Seite — fügt der Helfer einen **Login** (Benutzername und
  Passwort) für euch hinzu.
- Ihr könnt auch **teilbare Links** erstellen: einen besonderen privaten Link,
  den ihr an bestimmte Personen schickt, damit nur sie die App öffnen können.

Wenn ihr euch je unsicher seid, wer eure App sehen kann, fragt einfach euren
Helfer.

## Hinweis

> Wenn beim ersten Mal zusätzliche Apple-Werkzeuge installiert werden, kann der
> Download eine Weile dauern — lasst ihn einfach fertig laufen.

## Alles entfernen

Wenn ihr Vibe komplett vom Mac entfernen wollt, öffnet das **Terminal** und fügt
diese eine Zeile ein:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/reset.sh)"
```

Das entfernt OpenCode samt allen gespeicherten Gesprächen und Einstellungen,
alle vorhandenen Node.js- und pnpm-Versionen, die Entwickler-Werkzeuge, eure
Zugangsschlüssel und euren hinterlegten Namen. Es fragt zur Sicherheit noch
einmal nach, bevor es etwas löscht — bestätigt die Frage mit `yes`.

## Für Entwickler

Zum Testen unveröffentlichter Änderungen kann das Skript auch vom `dev`-Zweig
geholt werden:

```sh
BRANCH=dev /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/dev/install.sh)"
```

Das lädt dann Konfiguration, Agenten, Anweisungen und Skills ebenfalls vom
`dev`-Zweig. Endnutzer nutzen weiterhin die normale Zeile oben (von `main`).
