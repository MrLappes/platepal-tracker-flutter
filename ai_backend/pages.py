"""Tiny localized HTML pages and mail texts for the PlatePal Tracker backend.

No external assets, scripts or fonts: every page is self-contained and is served
with a strict Content-Security-Policy.
"""
from __future__ import annotations

from html import escape

CSP = ("default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; "
       "base-uri 'none'; frame-ancestors 'none'")

CONTACT = "info@plate-pal.de"

STRINGS: dict[str, dict[str, str]] = {
    "de": {
        "verified_title": "E-Mail bestätigt",
        "verified_text": "Danke! Deine E-Mail-Adresse ist bestätigt. Du kannst die App jetzt mit der PlatePal-KI nutzen.",
        "verify_failed_title": "Link ungültig",
        "verify_failed_text": "Dieser Bestätigungslink ist ungültig oder abgelaufen. Fordere in der App einen neuen Code an.",
        "delete_title": "Konto löschen",
        "delete_text": "Möchtest du das PlatePal-Konto und alle online gespeicherten Daten endgültig löschen? Das kann nicht rückgängig gemacht werden.",
        "delete_button": "Konto endgültig löschen",
        "deleted_title": "Konto gelöscht",
        "deleted_text": "Dein Konto und alle online gespeicherten Daten wurden gelöscht.",
        "delete_failed_title": "Link ungültig",
        "delete_failed_text": "Dieser Löschlink ist ungültig, abgelaufen oder wurde bereits verwendet. Fordere einen neuen Link an.",
        "footer": "PlatePal Tracker",
        "contact": "Kontakt",
    },
    "en": {
        "verified_title": "Email confirmed",
        "verified_text": "Thanks! Your email address is confirmed. You can now use PlatePal AI in the app.",
        "verify_failed_title": "Invalid link",
        "verify_failed_text": "This confirmation link is invalid or has expired. Request a new code in the app.",
        "delete_title": "Delete account",
        "delete_text": "Do you want to permanently delete your PlatePal account and all data stored online? This cannot be undone.",
        "delete_button": "Delete account permanently",
        "deleted_title": "Account deleted",
        "deleted_text": "Your account and all data stored online have been deleted.",
        "delete_failed_title": "Invalid link",
        "delete_failed_text": "This deletion link is invalid, expired or already used. Request a new link.",
        "footer": "PlatePal Tracker",
        "contact": "Contact",
    },
}


def pick_language(accept_language: str | None, requested: str | None = None) -> str:
    if requested in STRINGS:
        return str(requested)
    for part in str(accept_language or "").split(","):
        tag = part.split(";")[0].strip().lower()
        if tag.startswith("de"):
            return "de"
        if tag.startswith("en"):
            return "en"
    return "en"


def render_page(lang: str, title_key: str, text_key: str, *, form_action: str = "",
                token: str = "", button_key: str = "") -> bytes:
    t = STRINGS.get(lang, STRINGS["en"])
    form = ""
    if form_action:
        form = (f'<form method="post" action="{escape(form_action, quote=True)}">'
                f'<input type="hidden" name="token" value="{escape(token, quote=True)}">'
                f'<button type="submit">{escape(t[button_key])}</button></form>')
    html = f"""<!doctype html>
<html lang="{lang}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>{escape(t[title_key])} - PlatePal Tracker</title>
<style>
body{{font-family:system-ui,sans-serif;margin:0;background:#f6f8f6;color:#1d2b22}}
main{{max-width:30rem;margin:12vh auto;padding:2rem;background:#fff;border-radius:12px;box-shadow:0 2px 12px #0001}}
h1{{font-size:1.4rem;margin-top:0}} button{{font-size:1rem;padding:.7rem 1.2rem;border:0;border-radius:8px;background:#b3261e;color:#fff}}
footer{{margin-top:2rem;font-size:.85rem;color:#566}}
</style></head><body><main>
<h1>{escape(t[title_key])}</h1><p>{escape(t[text_key])}</p>{form}
<footer>{escape(t['footer'])} &middot; {escape(t['contact'])}: {CONTACT}</footer>
</main></body></html>"""
    return html.encode("utf-8")


def verification_mail(code: str, link: str) -> tuple[str, str]:
    subject = "PlatePal Tracker: E-Mail bestätigen / Confirm your email"
    body = (
        "Deutsch\n"
        f"Dein Bestätigungscode: {code}\n"
        f"Oder öffne diesen Link: {link}\n"
        "Der Code und der Link sind 24 Stunden gültig. Wenn du kein PlatePal-Konto "
        "angelegt hast, kannst du diese E-Mail ignorieren.\n\n"
        "English\n"
        f"Your confirmation code: {code}\n"
        f"Or open this link: {link}\n"
        "The code and link are valid for 24 hours. If you did not create a PlatePal "
        "account you can ignore this email.\n"
    )
    return subject, body


def deletion_mail(link: str) -> tuple[str, str]:
    subject = "PlatePal Tracker: Konto löschen / Delete your account"
    body = (
        "Deutsch\n"
        "Für dein PlatePal-Konto wurde die Löschung angefordert. Zum Bestätigen öffne:\n"
        f"{link}\n"
        "Der Link ist 24 Stunden gültig. Wenn du das nicht warst, ignoriere diese E-Mail; "
        "es passiert nichts.\n\n"
        "English\n"
        "Deletion was requested for your PlatePal account. To confirm, open:\n"
        f"{link}\n"
        "The link is valid for 24 hours. If this was not you, ignore this email; nothing happens.\n"
    )
    return subject, body


def inactivity_mail(days: int) -> tuple[str, str]:
    subject = "PlatePal Tracker: Konto wird bald gelöscht / Account will be deleted"
    body = (
        "Deutsch\n"
        f"Du hast dich seit langer Zeit nicht angemeldet. Dein PlatePal-Konto wird in {days} Tagen "
        "wegen Inaktivität gelöscht. Melde dich in der App an, um es zu behalten.\n\n"
        "English\n"
        f"You have not signed in for a long time. Your PlatePal account will be deleted in {days} "
        "days because of inactivity. Sign in to the app to keep it.\n"
    )
    return subject, body


def admin_login_mail(success: bool, ip_bucket: str) -> tuple[str, str]:
    """Notice to the admin about every sign-in attempt (the code itself is never included)."""
    if success:
        subject = "PlatePal Tracker: Admin-Anmeldung / Admin sign-in"
        de = "Eine Admin-Anmeldung war erfolgreich."
        en = "An admin sign-in succeeded."
    else:
        subject = "PlatePal Tracker: fehlgeschlagene Admin-Anmeldung / failed admin sign-in"
        de = "Eine Admin-Anmeldung ist fehlgeschlagen."
        en = "An admin sign-in failed."
    body = (
        f"Deutsch\n{de}\nNetzwerk: {ip_bucket}\n"
        "Warst du das nicht, ändere dein Passwort und prüfe den Server.\n\n"
        f"English\n{en}\nNetwork: {ip_bucket}\n"
        "If this was not you, change your password and check the server.\n"
    )
    return subject, body
