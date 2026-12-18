"""Ne télécharge que le modèle Linux de l'archive officielle, avec contrôle CRC ZIP."""
import io, os, re, urllib.request, zipfile, shutil
from pathlib import Path
url = 'https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz'
with urllib.request.urlopen(urllib.request.Request(url,method="HEAD"), timeout=20) as r:
    size = int(r.headers["Content-Length"])
    url = r.url

class Distant(io.RawIOBase):
    pos = 0
    def tell(self):
        return self.pos
    def seek(self, offset, whence=0):
        self.pos = [0, self.pos, size][whence] + offset
        return self.pos
    def read(self, n=-1):
        end = size if n < 0 else min(size, self.pos+n)
        if end <= self.pos: return b''
        req = urllib.request.Request(url,headers={"Range":f"bytes={self.pos}-{end-1}"})
        with urllib.request.urlopen(req,timeout=60) as r:
            assert r.status==206
            chunk=r.read()
        assert len(chunk)==end-self.pos
        self.pos = end
        return chunk
with zipfile.ZipFile(Distant()) as tpz:
    path=next(n for n in tpz.namelist() if n.endswith('/linux_release.x86_64'))
    payload=tpz.read(path)
    assert payload.startswith(b"\x7fELF")
    target=Path(__file__).parent / 'linux_release.x86_64'
    target.write_bytes(payload)
    target.chmod(0o755)
    print(path, len(payload), 'octets, CRC validé')
