#!/usr/bin/env python3
"""Read-only SQLite backup and rehearsal staging. No production installation."""
import argparse, hashlib, json, os, shutil, sqlite3, subprocess, sys, tempfile
from pathlib import Path
from datetime import datetime, timezone
from collections import Counter

class StageError(Exception): pass

def require(ok, message):
    if not ok: raise StageError(message)

def sha(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda:f.read(1024*1024),b''): h.update(chunk)
    return h.hexdigest()

def ro(path):
    return sqlite3.connect(path.resolve().as_uri()+'?mode=ro', uri=True)

def load_json(value):
    def reject_constant(x): raise StageError('Non-finite JSON value')
    return json.loads(value,parse_constant=reject_constant)

def classpilot_summary(db):
    rows=db.execute('SELECT ZKEY,ZKIND,ZPOSITION,ZPAYLOAD FROM ZLOCALRECORD ORDER BY ZKEY').fetchall()
    allowed={'course','meal','profile','intake','skip','settings'}
    kinds=Counter(); IDs=set(); profiles=set(); attendance=Counter(); meal_cost=Counter(); intake_mg=Counter(); relationships=Counter()
    for key,kind,position,blob in rows:
        require(isinstance(key,str) and key not in IDs and kind in allowed and key.startswith(kind+'/') and isinstance(position,int),'Unknown or duplicate ClassPilot row')
        IDs.add(key); kinds[kind]+=1; p=load_json(blob)
        require(isinstance(p,dict),'Invalid ClassPilot payload')
        if kind!='settings': require(p.get('id')==key.split('/',1)[1],'ClassPilot payload identity mismatch')
        if kind=='profile': profiles.add(p['id'])
        elif kind=='course':
            relationships['sessions']+=len(p['sessions']); relationships['periods']+=len(p['schedule'])
            attendance.update(s['status'] for s in p['sessions'])
        elif kind=='meal':
            require(type(p['paisa']) is int and p['paisa']>=0,'Invalid money amount'); meal_cost[p['source']]+=p['paisa']
        elif kind=='intake':
            require(type(p['amountMg']) is int and p['amountMg']>=0,'Invalid creatine amount'); intake_mg[p['personID']]+=p['amountMg']
        if kind in ('intake','skip'): require(p['personID'] in {'FAD6DFA5-7139-44B3-ACBA-89A6E42547E8','93E32BA7-94AB-489C-98EC-5014DE3FB69D'},'Unknown creatine profile')
    require(kinds['settings']==1 and kinds['profile']==2 and profiles=={'FAD6DFA5-7139-44B3-ACBA-89A6E42547E8','93E32BA7-94AB-489C-98EC-5014DE3FB69D'},'Missing settings or stable profiles')
    return {'counts':dict(kinds),'attendance':dict(attendance),'mealPaisa':dict(meal_cost),'creatineMgByProfile':dict(intake_mg),'nestedCounts':dict(relationships)}

def suite_summary(db):
    rows=db.execute('SELECT id,json FROM state').fetchall()
    require(len(rows)==1 and rows[0][0]==1,'Unexpected suite state rows')
    data=load_json(rows[0][1]); require(data.get('version')==1,'Unsupported BabarSuite version')
    arrays=['tasks','foods','foodLogs','workouts','weights','focus','restDays']
    require(all(isinstance(data.get(k),list) for k in arrays) and isinstance(data.get('checks'),dict) and isinstance(data.get('preferences'),dict),'Invalid suite structure')
    require(all(isinstance(v,list) for v in data['checks'].values()),'Invalid routine checks')
    counts={k:len(data[k]) for k in arrays}
    counts.update(checkDays=len(data['checks']),checks=sum(map(len,data['checks'].values())),exercises=sum(len(w['exercises']) for w in data['workouts']),sets=sum(len(e['sets']) for w in data['workouts'] for e in w['exercises']))
    return {'counts':counts,'completedWorkouts':sum(w['complete'] is True for w in data['workouts']),'focusedMinutes':sum(f['minutes'] for f in data['focus'])}

def inspect(db,kind):
    require(db.execute('PRAGMA integrity_check').fetchall()==[('ok',)],'SQLite integrity check failed')
    require(not db.execute('PRAGMA foreign_key_check').fetchall(),'Foreign key check failed')
    schema=db.execute("SELECT type,name,tbl_name,sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type,name").fetchall()
    tables={r[1] for r in schema if r[0]=='table'}
    require(({'ZLOCALRECORD','Z_METADATA','Z_PRIMARYKEY'}<=tables if kind=='classpilot' else tables=={'state'}),'Unexpected source schema')
    # Exact logical digest of every table, including unknown columns and metadata; not printed as records.
    digest=hashlib.sha256(repr(schema).encode())
    for table in sorted(tables):
        identifier='"'+table.replace('"','""')+'"'
        hashes=sorted(hashlib.sha256(repr(row).encode()).digest() for row in db.execute('SELECT * FROM '+identifier))
        digest.update(table.encode()); digest.update(b''.join(hashes))
    return {'logicalSHA256':digest.hexdigest(),'summary':classpilot_summary(db) if kind=='classpilot' else suite_summary(db)}

def check_closed(paths):
    if sys.platform!='darwin': return
    require(Path('/usr/sbin/lsof').exists(),'lsof unavailable; cannot check open files')
    for path in paths:
        for candidate in [path,Path(str(path)+'-wal'),Path(str(path)+'-shm')]:
            if candidate.exists():
                result=subprocess.run(['/usr/sbin/lsof','-t',str(candidate)],capture_output=True,text=True)
                require(result.returncode==1 and not result.stdout and not result.stderr,'Database may be open or lsof could not verify it; close apps first')

def backup_one(source, backup, target, kind):
    require(source.is_file(),'Database is missing')
    with ro(source) as src:
        src.execute('BEGIN')
        before=inspect(src,kind)
        with sqlite3.connect(backup) as dst: src.backup(dst)
        src.rollback()
    with ro(backup) as dst: after=inspect(dst,kind)
    require(before==after,'Backup logical verification failed')
    shutil.copy2(backup,target)
    with ro(target) as dst: require(inspect(dst,kind)==before,'Staging restore verification failed')
    os.chmod(backup,0o400); os.chmod(target,0o600)
    return {'source':str(source),'backup':backup.name,'stage':target.name,'backupSHA256':sha(backup),'verification':before}

def stage(cp,suite,output,confirmed=False):
    require(confirmed,'Close all original apps and explicitly confirm quiescence first')
    cp,suite,output=map(lambda p:Path(p).expanduser().resolve(),(cp,suite,output))
    require(cp.is_file() and suite.is_file() and not cp.samefile(suite),'Two distinct existing stores are required')
    require(not output.exists() and output.parent.is_dir(),'Choose a new output directory under an existing parent')
    require(all(parent not in output.parents for parent in (cp.parent,suite.parent)),'Do not stage inside source database directories')
    check_closed([cp,suite])
    old_umask=os.umask(0o077)
    temporary=None
    try:
        temporary=Path(tempfile.mkdtemp(prefix='.lifex-incomplete-',dir=output.parent)); backup=temporary/'backups'; backup.mkdir(); working=temporary/'working'; working.mkdir()
        entries=[backup_one(cp,backup/'ClassPilot.sqlite',working/'ClassPilot.sqlite','classpilot'),backup_one(suite,backup/'BabarSuite.sqlite',working/'BabarSuite.sqlite','suite')]
        manifest={'format':'LifeX-staging-v1','createdAt':datetime.now(timezone.utc).isoformat(),'stores':entries,'productionApproved':False,'scope':'Database-only rehearsal; original app bundles, preferences and additional files not backed up by this utility.'}
        (temporary/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
        (working/'STAGING_ONLY').write_text('LifeX-staging-v1\n',encoding='utf-8')
        check_closed([cp,suite]); require(not output.exists(),'Output already exists'); temporary.rename(output); temporary=None
        return manifest
    finally:
        if temporary is not None: shutil.rmtree(temporary)
        os.umask(old_umask)

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('--classpilot',required=True); p.add_argument('--suite',required=True); p.add_argument('--output',required=True); p.add_argument('--confirm-closed',action='store_true'); a=p.parse_args()
    try: stage(a.classpilot,a.suite,a.output,a.confirm_closed); print('Verified database-only rehearsal created. No production installation performed.')
    except (StageError,sqlite3.Error,OSError,ValueError,KeyError,TypeError) as e: print('Staging stopped; no production installation: '+str(e),file=sys.stderr); sys.exit(1)
