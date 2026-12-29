from pathlib import Path
import json, hashlib, shutil, subprocess, xml.etree.ElementTree as ET, concurrent.futures, argparse, tempfile
parser=argparse.ArgumentParser(description='Exercise Windows installer on private, hash-verified clean NSE fixtures.')
parser.add_argument('fixtures',type=Path,help='Directory with clean-747, clean-747test and clean-748 game fixture subdirectories')
parser.add_argument('package',type=Path,help='Extracted NeoBulk Windows ZIP')
args=parser.parse_args()
s=args.fixtures.resolve(); package=args.package.resolve()
tests=Path(tempfile.mkdtemp(prefix='NeoBulk-installer-tests-'))
print('Test copies:',tests,flush=True)
def hashfile(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def snapshot(root): return {str(p.relative_to(root)):hashfile(p) for p in root.rglob('*') if p.is_file()}
def ps(root,flags):
 p=subprocess.run(['powershell.exe','-NoProfile','-ExecutionPolicy','Bypass','-File',str(package/'Install-NeoBulk.ps1'),'-GameDirectory',str(root),*flags],capture_output=True,text=True,timeout=300)
 return p
def canon(row): return (row.tag,sorted(row.attrib.items()),(row.text or '').strip(),tuple(canon(x) for x in row))
def getrow(root,e):
 r=[r for r in root.iter('table') if r.get('name')==e['table'] and any(c.get('name')==e['key'] and (c.text or '')==e['id'] for c in r.findall('column'))]
 assert len(r)==1,(e,len(r))
 return r[0]
def same_xml_expected(original,actual,patch,stationary,n):
 old=ET.parse(original).getroot(); new=ET.parse(actual).getroot()
 expected=ET.fromstring(ET.tostring(old,encoding='unicode'))
 for e in patch['edits']:
  if 'insert' in e: expected.find('.//database').append(ET.fromstring(e['insert']))
  else:
   row=getrow(expected,e); c=next(x for x in row.findall('column') if x.get('name')==e['column'])
   assert (c.text or '') in (e['before'],e.get('alsoAcceptBefore')),e
   c.text=e['after']
 if stationary and 'NSExtended/neogame.xml' in patch['path']:
  for id in ([15,99,295] if n=='747test' else [13,84,276]):
   row=getrow(expected,{'table':'itemtypes','key':'id','id':str(id)}); c=next(x for x in row.findall('column') if x.get('name')=='vEquipSlots'); assert not c.text; c.text='207=0=0'
 assert canon(expected)==canon(new),patch['path']
def run(n,case,stationary=False):
 root=tests/(n+'-'+case); assert not root.exists()
 shutil.copytree(s/('clean-'+n),root)
 if case=='unknown-wrapper':
  p=root/'NEOScavenger.exe'; b=bytearray(p.read_bytes()); b[64]^=1; p.write_bytes(b)
 if case=='mixed':
  shutil.copy2(s/'clean-747'/'NEOScavenger.exe', root/'NEOScavenger.exe')
 if case=='conflict':
  p=root/'Mods/NeoScavExtended/NSExtended/neogame.xml'; raw=p.read_bytes(); old=b'<column name="nID">290</column>'; assert old in raw; p.write_bytes(raw.replace(old,b'<column name="nID">291</column>',1))
 if case=='custom':
  p=root/'getmods.php'; old=p.read_text(); p.write_text(old.replace('nRows=6','nRows=7')+'&strModName7=Extra&strModURL7=Mods/Extra\n')
 if case=='already-registered':
  p=root/'getmods.php'; old=p.read_text(); p.write_text(old.replace('nRows=6','nRows=7')+'&strModName7=NeoBulk&strModURL7=Mods/NeoBulk\n')
 flags=['-StationaryStorage'] if stationary else []
 before=snapshot(root)
 val=ps(root,['-ValidateOnly',*flags])
 assert before==snapshot(root),'ValidateOnly wrote files'
 should_pass=case not in ['mixed','conflict','already-registered']
 assert (val.returncode==0)==should_pass,(n,case,val.stdout,val.stderr)
 actual=ps(root,flags)
 assert (actual.returncode==0)==should_pass,(n,case,actual.stdout,actual.stderr)
 if not should_pass:
  assert before==snapshot(root),'failed installer wrote files'
  return f'PASS {n}/{case}: safe reject {actual.stderr.splitlines()[0][:180]}'
 assert hashfile(root/'NEOScavenger.exe')==before['NEOScavenger.exe']
 manifest='nse-edits-748.json' if n=='748' else 'nse-edits-test-747.json' if n=='747test' else 'nse-edits.json'
 patches=json.loads((package/manifest).read_text(encoding='utf-8-sig'))
 backups=list(root.glob('NeoBulk-install-backup-*')); assert len(backups)==1
 for patch in patches:
  f=patch['path']; assert hashfile(backups[0]/f)==before[str(Path(f))]
  same_xml_expected(backups[0]/f,root/f,patch,stationary,n)
 assert hashfile(backups[0]/'getmods.php')==before['getmods.php']
 rows=(root/'getmods.php').read_text().splitlines(); last=int(rows[0].split('=')[1])
 assert len(rows)==last+2 and rows[6]=='&strModName5=NeoBulk&strModURL5=Mods/NeoBulk'
 assert all(x.startswith(f'&strModName{i}=') and f'&strModURL{i}=' in x for i,x in enumerate(rows[1:]))
 if case=='custom': assert rows[-1]=='&strModName8=Extra&strModURL8=Mods/Extra'
 assert snapshot(root/'Mods/NeoBulk')==snapshot(package/'Mods/NeoBulk')
 return f'PASS {n}/{case}, stationary={stationary}: {sum(len(p["edits"]) for p in patches)} edits validated; exact backup, all unrelated XML data, game executable unchanged'
cases=[('747','standalone',False),('747','stationary',True),('747test','standalone',False),('747test','stationary',True),('748','standalone',False),('748','stationary',True),('748','unknown-wrapper',True),('748','mixed',False),('748','conflict',False),('748','custom',False),('748','already-registered',False)]
failed=[]
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
 futures={pool.submit(run,*x):x for x in cases}
 for f in concurrent.futures.as_completed(futures):
  try: print(f.result(),flush=True)
  except Exception as exc:
   failed.append(futures[f]); print('FAIL',futures[f],repr(exc),flush=True)
if failed: raise SystemExit(1)
