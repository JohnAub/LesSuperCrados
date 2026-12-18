#!/usr/bin/env python3
"""Activer le contrôle de confidentialité dans ce clone Linux."""
import hashlib
import io
from pathlib import Path
import platform
import subprocess as sp
import sys
import tarfile

VERSION = "8.28.0"
ARCHIVES = {
    "x86_64": ("x64", "a65b5253807a68ac0cafa4414031fd740aeb55f54fb7e55f386acb52e6a840eb"),
    "aarch64": ("arm64", "eff65261156100e5d94a6b3dec313d532fddfe19ae1590bf7a2b4f2699128356"),
}
ROOT = Path(__file__).resolve().parents[1]


def git(*args):
    return sp.check_output(["git", *args], cwd=ROOT, text=True, timeout=15).strip()


def install_gitleaks(private):
    arch, expected = ARCHIVES[platform.machine()]
    binary = private / "gitleaks"
    if binary.is_file() and sp.check_output([binary, "version"], text=True, timeout=10).strip() == VERSION:
        return
    archive = f"gitleaks_{VERSION}_linux_{arch}.tar.gz"
    url = f"https://github.com/gitleaks/gitleaks/releases/download/v{VERSION}/{archive}"
    data = sp.check_output(["curl", "--proto", "=https", "-fsSL", "--max-time", "90", url], timeout=95)
    if hashlib.sha256(data).hexdigest() != expected:
        sys.exit("Empreinte de Gitleaks incorrecte. Installation interrompue.")
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as tar:
        for name in ("LICENSE", "gitleaks"):
            (private / name).write_bytes(tar.extractfile(name).read())
    binary.chmod(0o700)
    if sp.check_output([binary, "version"], text=True, timeout=10).strip() != VERSION:
        sys.exit("Version de Gitleaks inattendue.")


def main():
    if platform.system() != "Linux" or platform.machine() not in ARCHIVES:
        sys.exit("L’installation automatique prend en charge Linux x86-64 et ARM64.")
    if sys.version_info < (3, 10):
        sys.exit("Python 3.10 ou plus récent est nécessaire.")
    if Path(git("rev-parse", "--show-toplevel")) != ROOT:
        sys.exit("Lancer ce script depuis le clone du projet.")
    common = ROOT / git("rev-parse", "--git-common-dir")
    current = sp.run(["git", "config", "--get", "core.hooksPath"], cwd=ROOT,
                     capture_output=True, text=True, timeout=10)
    if current.returncode == 0 and current.stdout.strip() != ".githooks":
        sys.exit("Un autre core.hooksPath est actif. Configuration conservée.")
    if current.returncode == 1 and any(not p.name.endswith(".sample") for p in (common / "hooks").glob("*")):
        sys.exit("Des hooks locaux existent déjà. Configuration conservée.")
    private = common / "privacy"
    private.mkdir(mode=0o700, exist_ok=True)
    python = private / "venv/bin/python"
    if not python.exists():
        python = "python3"
    check = sp.run([python, "-I", "-c", "import PIL.Image, zstandard"], cwd=ROOT, timeout=15)
    if check.returncode:
        sys.exit("Installer Pillow et zstandard comme indiqué dans le README puis relancer.")
    install_gitleaks(private)
    git("config", "--local", "core.hooksPath", ".githooks")
    print("Hook pre-commit activé dans ce clone. Vérification de l’identité et de l’index…", flush=True)
    sp.run(["git", "hook", "run", "pre-commit"], cwd=ROOT, check=True, timeout=120)


if __name__ == "__main__":
    try:
        main()
    except (OSError, sp.SubprocessError, tarfile.TarError) as exc:
        sys.exit(f"Échec du contrôle ou de l’installation ({type(exc).__name__}).")
