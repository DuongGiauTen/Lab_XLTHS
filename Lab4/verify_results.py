"""Audit delivered results using only the Python standard library."""
from pathlib import Path
import csv, hashlib, json, math, re, shutil, struct, subprocess, wave

BASE = Path(__file__).resolve().parent
ROOT = BASE.parent
OUT = BASE/'output'
TARGET = ROOT/'HK261_Lab3/validation'
TARGET.mkdir(parents=True,exist_ok=True)
checks = []

def check(condition, label):
    if not condition:
        raise AssertionError(label)
    checks.append(label)

def rows(name):
    with (OUT/name).open(newline='',encoding='utf-8-sig') as stream:
        return [[float(v) for v in row] for row in csv.reader(stream) if row]

def close(a,b,tol=1e-10):
    return len(a)==len(b) and all(abs(x-y)<=tol for x,y in zip(a,b))

report=ROOT/'HK261_Lab3'
sections=report/'sections'
wrapper=(sections/'02_thuc_hanh.tex').read_text(encoding='utf-8')
check(re.findall(r'\\input\{sections/bai_tap/bai(\d+)\}',wrapper)==
      [f'{n:02d}' for n in range(1,8)], 'Seven exercises grouped in numerical order')
check(wrapper.count(r'\section{Nội dung thực hành}')==1,'One shared exercise section')
for n in range(1,8):
    source=(sections/f'bai_tap/bai{n:02d}.tex').read_text(encoding='utf-8')
    check(source.count(r'\begin{debai}')==1 and source.count(r'\end{debai}')==1,
          f'Exercise {n} has its own complete prompt block')

def prompt(n):
    source=(sections/f'bai_tap/bai{n:02d}.tex').read_text(encoding='utf-8')
    return re.search(r'\\begin\{debai\}(.*?)\\end\{debai\}',source,re.S).group(1)

p6=prompt(6); p7=prompt(7)
for fragment,label in [
    ('defined over the entire range of $n$','Exercise 6 full-domain definition'),
    (r'\sum_{k=-\infty}^{\infty}h(k)x(n-k)','Exercise 6 bilateral convolution definition'),
    ('converges in the following cases','Exercise 6 convergence request'),
    ('Both $h(n)$ and $x(n)$ are causal.','Exercise 6 causal case'),
    (r'$h(n)=0$, $n<0\lor n>M$','Exercise 6 FIR support condition'),
    ('``folding and shifting\'\' method','Exercise 6 folding request'),
    ('using the matrix method.','Exercise 6 matrix request'),
    ('Drawing $x(n)$, $y(n)$ and energy of discrete signals in the same figure.',
     'Exercise 6 signal and energy drawing request')]:
    check(fragment in p6,label)
check(p6.count('Suppose the second case is hold')==2,'Exercise 6 repeated second-case assumptions')
check(p6.count('Implement your answer with Scilab script.')==2,'Exercise 6 both implementation requests')
check(p6.count(r'$x(n)=[\moc{1},2,-3,2,1]$')==2 and
      p6.count(r'$h(n)=[\moc{1},0,-1]$')==2,'Exercise 6 both original input pairs')
for fragment,label in [
    ('For a periodic signal $x(n)$ of length $N$','Exercise 7 periodic input definition'),
    ('impulse response $h(n)$ of length $M$','Exercise 7 impulse-response length'),
    (r'\sum_{k=0}^{M-1}h(k)x\big[(n-k)\bmod N\big]','Exercise 7 circular convolution definition'),
    ('Explain why $y(n)$ can be deprived that way.','Exercise 7 explanation request'),
    ('``folding and shifting\'\' method','Exercise 7 folding request'),
    ('using the matrix method.','Exercise 7 matrix request'),
    ('Drawing $x(n)$, $y(n)$ and energy of discrete signals in the same figure.',
     'Exercise 7 signal and energy drawing request')]:
    check(fragment in p7,label)
check(p7.count('Implement your answer with Scilab script.')==2,'Exercise 7 both implementation requests')
check(p7.count(r'$x(n)=[\moc{1},2,-3,2,1]$')==2 and
      p7.count(r'$h(n)=[\moc{1},0,-1,-1,1]$')==2,'Exercise 7 both original input pairs')
refs=(sections/'04_tai_lieu_tham_khao.tex').read_text(encoding='utf-8')
check(set(re.findall(r'\\bibitem\{([^}]+)\}',refs))==
      {'assignment','scilab-sound','ipcv','scilab-local'},'Only assignment and official technical references')

check((OUT/'SUCCESS.txt').is_file(), 'Scilab success marker')
log=(OUT/'run_log.txt').read_text(encoding='utf-8',errors='replace')
check('ALL LAB 4 CHECKS PASSED' in log and 'FAILED' not in log, 'Latest Scilab run completed')
check('PASS Original RGB PNG pixel equality' in log, 'Original RGB decoded pixels preserved')
zerrors=[r[0] for r in rows('ex01_03_errors.csv')]
check(len(zerrors)==4 and max(zerrors)<1e-12, 'Four Z-transform numerical checks')

lin=rows('ex06_results.csv'); circ=rows('ex07_results.csv')
yl=[1,2,-4,0,4,-2,-1]; yc=[4,-4,-3,0,3]
check(len(lin)==7 and all(len(r)==8 for r in lin), 'Linear output shape')
check(len(circ)==5 and all(len(r)==8 for r in circ), 'Circular output shape')
for table, expected, name in [(lin,yl,'linear'),(circ,yc,'circular')]:
    for column in (3,4,5):
        check(close([r[column] for r in table],expected), f'{name} method column {column}')
    check(close([r[6] for r in table],[r[1]**2 for r in table]),f'{name} input sample energies')
    check(close([r[7] for r in table],[v*v for v in expected]),f'{name} output sample energies')
check(sum(r[6] for r in lin)==19 and sum(r[7] for r in lin)==42,'Linear total energies 19 and 42')
check(sum(r[6] for r in circ)==19 and sum(r[7] for r in circ)==50,'Periodic energies 19 and 50')
check(abs(sum(yc))<1e-12, 'Circular DC consistency: sum(h)=0 implies sum(y)=0')
check(len(rows('ex06_toeplitz.csv'))==7,'Toeplitz matrix has seven output rows')
check(len(rows('ex07_circulant.csv'))==5,'Circulant matrix has five output rows')
with wave.open(str(BASE/'SampleAudio_StartFresh_30sec.wav')) as w:
    check((w.getnchannels(),w.getframerate(),w.getnframes(),w.getsampwidth())==(2,48000,720000,3),'Original WAV metadata')
with wave.open(str(OUT/'ex04_mu_reconstructed.wav')) as w:
    check((w.getnchannels(),w.getframerate(),w.getnframes(),w.getsampwidth())==(1,48000,720000,2),'Reconstructed WAV metadata')
pngs=sorted(OUT.glob('*.png'))
check(len(pngs)==10,'Ten required PNG figures')
image_info=[]
for png in pngs:
    header=png.read_bytes()[:24]
    check(header[:8]==b'\x89PNG\r\n\x1a\n',f'PNG signature {png.name}')
    width,height=struct.unpack('>II',header[16:24])
    check(width>=300 and height>=300 and png.stat().st_size>10000,f'PNG dimensions and payload {png.name}')
    image_info.append(dict(file=png.name,width=width,height=height,bytes=png.stat().st_size))

pdf=ROOT/'HK261_Lab3/main.pdf'
check(pdf.is_file() and pdf.stat().st_size>100000,'Report PDF exists')
pdftotext=shutil.which('pdftotext')
if pdftotext:
    text=subprocess.check_output([pdftotext,'-layout',str(pdf),'-']).decode('utf-8')
    for value in ['Trần Minh Dương','2310609','Nguyễn Trung Kiên','2311738']:
        check(value in text,f'PDF identity {value}')
    check('LAB 4' in text and 'Lab 3' not in text and 'LAB 3' not in text,'PDF changed fully to Lab 4')
    check('Phép toán tín hiệu' not in text,'No stale Lab 3 subject')
    for n in range(1,8):
        check(f'Bài {n}' in text,f'PDF includes Exercise {n}')
    # Origin arrows sit below the text baseline and may be extracted mid-sentence.
    flat=' '.join(text.replace('↑','').split())
    for n in range(1,8):
        check(re.search(rf'\b2\.{n}\s+Bài {n}\b',flat) is not None,
              f'PDF groups Exercise {n} under section 2')
    check('defined over the entire range of n.' in flat,'PDF includes Exercise 6 full-domain definition')
    check(flat.count('Suppose the second case is hold, compute the convolution')==2,
          'PDF retains both Exercise 6 conditional requests')
    check(flat.count('Implement your answer with Scilab script.')==4,
          'PDF retains all four Scilab implementation requests')
    check(flat.count('and energy of discrete signals in the same figure.')==2,
          'PDF retains both drawing and energy requests')
    check('\ufffd' not in text,'No replacement glyph in extracted PDF')
    (ROOT/'HK261_Lab3/validation/report_text.txt').write_text(text,encoding='utf-8')

report=ROOT/'HK261_Lab3'
files=[*BASE.glob('*.sci'),*BASE.glob('*.sce'),*BASE.glob('*.ps1'),BASE/'verify_results.py',
       report/'main.tex',report/'config.tex',report/'build.ps1',
       *sorted((report/'sections').rglob('*.tex')),report/'images/hcmut.png',
       BASE/'sampleimage.jpg',BASE/'watermark.png',BASE/'SampleAudio_StartFresh_30sec.wav',
       ROOT/'DSP2627 - Lab 4.pdf',pdf,*pngs]
manifest=dict(status='PASS',check_count=len(checks),checks=checks,images=image_info,
              files=[dict(file=str(f.relative_to(ROOT)),sha256=hashlib.sha256(f.read_bytes()).hexdigest()) for f in files])
target=ROOT/'HK261_Lab3/validation'
target.mkdir(parents=True,exist_ok=True)
(target/'verification.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(f'PASS: {len(checks)} artifact checks; manifest: HK261_Lab3/validation/verification.json')
