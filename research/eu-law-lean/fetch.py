"""Download the metadata and the HTML part of the corpus (Zenodo 8174176, CC BY 4.0).

The archive is 5.6 GB, but its HTML files sit together at the front, so only the
zip index and that range (about 0.7 GB) are fetched.
"""
import concurrent.futures as cf, io, json, os, time, urllib.request, zipfile
from paths import S
URL = 'https://zenodo.org/api/records/8174176/files/'
ZIP = URL + 'eu_regulations_fulltexts_html_pdf_1971_2022.zip/content'
SIZE = 5619013999   # of the archive, from the Zenodo record
PARTS = 36


def get(a, b):
    for k in range(6):
        try:
            r = urllib.request.Request(ZIP, headers={'Range': f'bytes={a}-{b}'})
            d = urllib.request.urlopen(r, timeout=180).read()
            if len(d) == b - a + 1: return d
        except OSError:
            if k == 5: raise
        time.sleep(2 ** k)
    raise OSError(f'incomplete range {a}-{b}')


class Remote(io.RawIOBase):
    p = 0
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s, o, w=0): s.p = o + (0, s.p, SIZE)[w]; return s.p
    def readinto(s, b):
        n = min(len(b), SIZE - s.p)
        if n <= 0: return 0
        b[:n] = get(s.p, s.p + n - 1); s.p += n; return n


if __name__ == '__main__':
    os.makedirs(S + 'dl_reg/p', exist_ok=True); os.makedirs(S + 'lean', exist_ok=True)
    if not os.path.exists(S + 'dl_reg/meta.csv'):
        d = urllib.request.urlopen(URL + 'eu_regulations_metadata_1971_2022.csv/content', timeout=300).read()
        open(S + 'dl_reg/meta.csv', 'wb').write(d)
    z = zipfile.ZipFile(io.BufferedReader(Remote(), 1 << 24))
    L = [(i.header_offset, i.compress_size, i.file_size, i.filename, i.compress_type, i.CRC) for i in z.infolist() if not i.is_dir()]
    end = min(o for o, _, _, n, *_ in L if n.startswith('pdfs/')) 
    step = end // PARTS + 1
    json.dump(dict(step=step, files=L), open(S + 'dl_reg/index.json', 'w'))
    def part(i):
        f = S + f'dl_reg/p/{i:02d}'
        if not os.path.exists(f):
            d = get(i * step, min((i + 1) * step, end) - 1)
            open(f + '.t', 'wb').write(d); os.rename(f + '.t', f)
    with cf.ThreadPoolExecutor(6) as p: list(p.map(part, range(PARTS)))
