"""Contrôle local de l'index Git. Ne jamais afficher le contenu des fichiers."""
import hashlib
import json
import os
from pathlib import Path
import pwd
import re
import subprocess as sp
import sys
from io import BytesIO

HOOKS = Path(__file__).resolve().parent
USER = os.fsencode(pwd.getpwuid(os.getuid()).pw_name).lower()
GODOT_LICENCE = "8f97996d7a2da2f52567ca962e393e371e17127699a763bbb5ae1b302f916d39"
PATH = re.compile(rb"(?i)(?:/(?:home|users)/[^/\s\x00]+|[a-z]:[\\/]+users[\\/]+[^\\/\s\x00]+)")
EMAIL = re.compile(rb"(?i)[a-z0-9._%+-]{1,64}@[a-z0-9.-]{1,253}\.[a-z]{2,}\b")
KEY = re.compile(rb"(?i)-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----")
CREDENTIAL = re.compile(
    rb"""(?im)^\s*["']?(?:password|passwd|mot_de_passe|api[_-]?key|client_secret|access_token|secret_key|token|secret)["']?\s*[:=]\s*["']?([^\s"'#$,;}{]+)"""
)
SENSITIVE = re.compile(
    r"(?i)^(?:\.env(?:\..*)?|\.netrc|\.pypirc|\.npmrc|\.git-credentials|id_(?:rsa|ed25519|ecdsa|dsa)|"
    r"export_credentials\.cfg|credentials(?:\.json)?|.*\.(?:key|p12|pfx|jks|keystore))$"
)


class Finding(Exception):
    pass


def git(*args):
    return sp.check_output(["git", *args], stderr=sp.PIPE, timeout=20)


def identity():
    for field in ("GIT_AUTHOR_IDENT", "GIT_COMMITTER_IDENT"):
        ident = git("var", field)
        if not re.match(rb"^([a-z0-9-]+) <(?:[0-9]+\+)?\1@users\.noreply\.github\.com> ", ident, re.I):
            raise Finding(f"{field} doit utiliser le pseudo GitHub et son adresse noreply.")


def label(path):
    if EMAIL.search(path) or USER in path.lower() or PATH.search(path):
        return "nom de fichier masqué"
    return repr(os.fsdecode(path))


def check_bytes(data):
    lower = data.lower()
    if local_login.search(lower) or (personal_email and personal_email in lower):
        raise Finding("identifiant personnel")
    if PATH.search(data):
        raise Finding("chemin personnel")
    if KEY.search(data):
        raise Finding("clé privée")
    if b"@" in data and b"." in data:
        # Chercher autour des @ pour limiter le coût sur les gros fichiers binaires.
        for at in re.finditer(rb"(?i)@[a-z0-9.-]{1,253}\.[a-z]{2,}\b", data):
            i = at.start()
            match = EMAIL.search(data[max(0, i - 64):at.end()])
            if b"\x00" in data and not at[0].lower().endswith((b".com", b".org", b".fr", b".net")):
                continue
            if match and not match[0].lower().endswith(b"@users.noreply.github.com"):
                raise Finding("adresse électronique")
    if b"\x00" not in data:
        if re.search(rb"(?<!\d)(?:\+33[ .-]?[1-9]|0[1-9])(?:[ .-]\d{2}){4}(?!\d)", data):
            raise Finding("numéro de téléphone potentiel")
        for match in CREDENTIAL.finditer(data):
            if match[1].lower() not in (b"null", b"none", b"false", b"true", b"changeme", b"example"):
                raise Finding("identifiant ou mot de passe en clair")


def metadata(data):
    from PIL import Image
    with Image.open(BytesIO(data)) as im:
        exif = im.getexif()
        if any(exif.get(key) for key in (315, 34853, 42032, 42033, 42037)):
            raise Finding("auteur, GPS ou numéro de série dans les métadonnées")
        for key in (34665, 34853):  # EXIF et GPS
            if key in exif:
                nested = exif.get_ifd(key)
                if (key == 34853 and nested) or any(nested.get(k) for k in (42032, 42033, 42037)):
                    raise Finding("GPS, propriétaire ou numéro de série EXIF")
                check_bytes(str(nested).encode())
        for key, value in im.info.items():
            if key.lower() in ("author", "artist", "hostname") and value:
                raise Finding("auteur ou machine dans les métadonnées")
            if isinstance(value, str):
                check_bytes(value.encode())
            elif isinstance(value, bytes) and key != "icc_profile":
                check_bytes(value.replace(b"\0", b""))


def inspect(path, oid, mode):
    check_bytes(path)
    name = Path(os.fsdecode(path)).name.lower()
    if SENSITIVE.fullmatch(name) and name not in (".env.example", ".env.sample", ".env.template"):
        raise Finding("fichier de configuration sensible")
    if mode == b"160000":  # Sous-module, seul son identifiant est enregistré.
        return
    data = git("cat-file", "blob", oid)
    if data.startswith((b"\xff\xfe", b"\xfe\xff")):
        data = data.decode("utf-16").encode()
    if data.startswith(b"\x28\xb5\x2f\xfd"):
        import zstandard
        with zstandard.ZstdDecompressor().stream_reader(BytesIO(data), read_across_frames=True) as stream:
            tail = b""
            while block := stream.read(1024 * 1024):
                part = tail + block
                check_bytes(part)
                tail = part[-512:]
        return
    # La licence d'origine contient les coordonnées publiques des contributeurs.
    if path == b"licences/Godot.txt" and hashlib.sha256(data).hexdigest() == GODOT_LICENCE:
        return
    check_bytes(data)
    if data.startswith((b"\x89PNG\r\n\x1a\n", b"\xff\xd8\xff")):
        metadata(data)


def scan():
    identity()
    diff = git("diff", "--cached", "--raw", "--no-abbrev", "--no-renames",
               "--no-ext-diff", "--no-textconv", "--diff-filter=ACMT", "-z")
    if not diff:
        return
    fields = diff[:-1].split(b"\0")
    for header, path in zip(fields[::2], fields[1::2], strict=True):
        _, mode, _, oid, _ = header.split()
        try:
            inspect(path, oid, mode)
        except Finding as exc:
            raise Finding(f"{label(path)} — {exc}") from None
        except Exception as exc:
            raise Finding(f"{label(path)} — analyse impossible ({type(exc).__name__})") from None
    private = Path(os.fsdecode(git("rev-parse", "--git-common-dir").rstrip(b"\n"))) / "privacy"
    result = sp.run([private / "gitleaks", "git", "--staged", "--pre-commit",
                     "--config", HOOKS / "gitleaks.toml", "-i", private,
                     "--no-banner", "--redact=100", "--ignore-gitleaks-allow",
                     "--exit-code", "23", "-f", "json", "-r", "/dev/stdout"],
                    capture_output=True, timeout=60)
    if result.returncode == 23:
        for hit in json.loads(result.stdout):
            print(f"{label(os.fsencode(hit['File']))}, ligne {hit['StartLine']} — {hit['RuleID']}", file=sys.stderr)
        raise Finding("secret potentiel détecté par Gitleaks.")
    if result.returncode != 0:
        raise Finding("échec de Gitleaks, vérification impossible.")


try:
    # Éviter les correspondances au milieu des mots et dans les données binaires.
    local_login = re.compile(rb"(?<![a-z0-9])" + re.escape(USER) + rb"(?![a-z0-9])")
    personal_email = sp.run(["git", "config", "--global", "--get", "user.email"],
                            capture_output=True, timeout=5).stdout.strip().lower()
    if personal_email.endswith(b"@users.noreply.github.com"):
        personal_email = b""
    scan()
except Exception as error:
    message = str(error) if isinstance(error, Finding) else f"analyse impossible ({type(error).__name__})"
    sys.exit(f"Commit bloqué pour confidentialité — {message}\nVérifiez les fichiers indexés et l’identité Git.")
