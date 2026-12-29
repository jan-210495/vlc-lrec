"""Generate the standalone installer from this checkout and two built packages."""
from pathlib import Path
import hashlib, sys
dest = Path(sys.argv[1])
hashes = ''
for version in ('24.04', '26.04'):
    deb = dest / f'vlc-lrec-ubuntu-{version}-amd64.deb'
    hashes += f'{hashlib.sha256(deb.read_bytes()).hexdigest()}  {deb.name}\n'
payload = ''
for name, text in [('debs.sha256', hashes), ('lrec.cpp', Path('lrec.cpp').read_text()), ('Makefile', Path('Makefile').read_text())]:
    assert 'LREC_END' not in text
    payload += f"""cat > "$tmp/{name}" <<'LREC_END'
{text.rstrip()}
LREC_END
"""
(dest / 'install-linux.sh').write_text(Path('install-linux.sh').read_text().replace('# RELEASE_PAYLOAD', payload))
