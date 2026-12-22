"""Read acts out of the downloaded zip ranges as lines of text."""
from paths import S
import re,html,json,zlib,struct,bisect,os
P=S+'dl_reg/'
INDEX=json.load(open(P+'index.json')); K=INDEX['step']
def load():
    return {n.split('/')[-1][:-5]:(o,s,c) for o,s,f,n,t,c in INDEX['files'] if n.startswith('htmls/') and n.endswith('.html')}
def rng(o,n):
    b=b''
    while n>0:
        i,r=divmod(o,K)
        with open(P+f'p/{i:02d}','rb') as f: f.seek(r); d=f.read(min(n,K-r))
        if not d: break
        b+=d;o+=len(d);n-=len(d)
    return b
def raw(e):
    o,s,c=e; b=rng(o,s+600); n,x=struct.unpack('<HH',b[26:30])
    t=zlib.decompress(b[30+n+x:30+n+x+s],-15)
    assert zlib.crc32(t)==c
    return t.decode('utf8','replace')
SK=re.compile(r'<(script|style|head)\b.*?</\1>|<!--.*?-->',re.S|re.I)
BL=re.compile(r'</?(?:p|div|tr|td|table|br|li|h\d|hr|title|ti|txt|dt|dd|tbody|ul|ol|pre)\b[^>]*>',re.I)
TG=re.compile(r'<[^>]+>')
def lines(h):
    h=SK.sub(' ',h); 
    parts=re.split(r'(<pre\b.*?</pre>|<txt_te\b.*?</txt_te>)',h,flags=re.S|re.I) if '<pre' in h.lower() else [h]
    out=[]
    for i,p in enumerate(parts):
        if i%2==0: p=re.sub(r'\s+',' ',p)
        p=html.unescape(TG.sub('',BL.sub('\n',p))).replace('\xa0',' ')
        out+=[re.sub(r'\s+',' ',l).strip() for l in p.split('\n')]
    return [l for l in out if l]
