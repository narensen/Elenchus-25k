"""Quarantined historical research notes. No SFT or evaluation exports."""
import collections, gzip, hashlib, json, random, sys
from savant_night import B,A,D,MODEL,CLI,Path,read,save,slots,wait_seconds,sp,os,time,signal,fcntl
R=Path('research/history_night')
def sha(data):
    return hashlib.sha256(data).hexdigest()
def stage():
    groups=collections.defaultdict(list)
    for line in gzip.open('research/index/claims.jsonl.gz'):
        c=json.loads(line)
        if c['category']=='solved':
            groups[c['path']].append(c)
    modules={r['path']:r for r in map(json.loads,gzip.open('research/index/modules.jsonl.gz'))}
    assert len({c['url'] for g in groups.values() for c in g})==sum(map(len,groups.values()))==3775
    paths=sorted(groups)
    random.Random(20261221).shuffle(paths)
    R.mkdir()
    plans={}
    for n,path in enumerate(paths):
        m=modules[path]
        src=m['lean_source'].encode()
        assert all(c['url'].split('#')[0]==m['url'] for c in groups[path])
        k=f'r{n:04}'
        folder=R/k
        folder.mkdir()
        (folder/'source.lean').write_bytes(src)
        ids={}
        for c in groups[path]:
            i=sha(c['url'].encode())[:24]
            ids[i]=dict(c,id=i,split='research_only',family=path,source_sha256=sha(src),
                        model=MODEL,output=str(folder/(i+'.json')))
        save(folder/'manifest.json',ids)
        plans[k]=sha((folder/'manifest.json').read_bytes())
    save(R/'plan.json',plans)
    print(len(plans))
def publish(folder,i,row,job):
    m=read(folder/'manifest.json')[i]
    assert row['id']==i and row['url']==m['url']
    assert row['status'] in ('proof_draft','disproof_draft','unresolved')
    def filled(key):
        return isinstance(row.get(key),str) and bool(row[key].strip())
    assert filled('statement') and filled('evidence')
    if row['status']=='unresolved':
        assert filled('gap')
    else:
        assert all(filled(key) for key in ('argument','method','hypotheses','intuition','exercise','locator'))
    dst=folder/(i+'.json')
    assert str(dst)==m['output']
    data=dict(row,job=job,model=MODEL,training_eligible=False,reviewed=False,source_sha256=m['source_sha256'])
    tmp=folder/(i+'.'+job+'.tmp')
    save(tmp,data)
    os.link(tmp,dst)
    tmp.unlink()
def collect(folder,ids,job):
    for i in ids:
        p=folder/(i+'.json')
        raw=folder/(job+'-'+i+'.draft')
        if raw.exists() and not p.exists():
            try:
                publish(folder,i,read(raw),job)
            except (AssertionError,ValueError,KeyError,TypeError):
                print('invalid draft',raw,flush=True)
    return [i for i in ids if not (folder/(i+'.json')).exists()]
def run():
    lock=(R/'lock').open('a')
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    plan=read(R/'plan.json')
    jobs=read(R/'jobs.json') if (R/'jobs.json').exists() else {}
    active={}
    pause=read(R/'cooldown.json') if (R/'cooldown.json').exists() else 0
    while True:
        tasks=read(B/'dispatched_tasks.json')
        if not all(f's{i}' in tasks for i in range(100)):
            save(R/'report.json',dict(updated=time.ctime(),state='waiting for last Mathlib assignments',remaining=100-len(tasks)))
            time.sleep(60)
            continue
        now=time.time()
        for k,(proc,started,log) in list(active.items()):
            if proc.poll() is None:
                if time.monotonic()-started<3600:
                    continue
                os.killpg(proc.pid,signal.SIGKILL)
                proc.wait()
                pause=max(pause,now+300)
            del active[k]
            delay=wait_seconds(log.read_text(errors='replace')[-64000:])
            if delay or proc.returncode:
                pause=max(pause,now+max(120,delay))
                save(R/'cooldown.json',pause)
        external=sum(not (b/k/'solver/DONE').exists() for b in (A,B) for k in read(b/'dispatched_tasks.json'))
        cap=json.loads(sp.check_output(['python3','scripts/savant_capacity.py']))
        limit=slots(cap,external,len(active),now<pause or (D/'PAUSE').exists() or (R/'PAUSE').exists())
        if limit and MODEL not in sp.check_output([CLI,'models'],text=True,timeout=60).splitlines():
            limit=0
            pause=now+300
        counts=collections.Counter()
        held=[]
        pending=False
        for k,digest in plan.items():
            if k in active:
                continue
            folder=R/k
            if k not in jobs and limit==0:
                pending=True
                continue
            assert sha((folder/'manifest.json').read_bytes())==digest
            ids=read(folder/'manifest.json')
            assert sha((folder/'source.lean').read_bytes())==next(iter(ids.values()))['source_sha256']
            history=jobs.setdefault(k,[])
            for entry in history:
                collect(folder,entry['ids'],entry['job'])
            missing=[]
            for i in ids:
                p=folder/(i+'.json')
                if p.exists():
                    counts[read(p)['status']]+=1
                elif sum(i in e['ids'] for e in history)>=2:
                    held.append(i)
                else:
                    missing.append(i)
            if not missing:
                if not (folder/'DONE').exists():
                    save(folder/'DONE',{i:sha((folder/(i+'.json')).read_bytes()) if i not in held else 'held' for i in ids})
                continue
            pending=True
            if not limit:
                continue
            batch=missing[:4]
            job=f'history-{k}-{len(history)+1}'
            history.append(dict(job=job,ids=batch,started=now,model=MODEL))
            save(R/'jobs.json',jobs)
            prompt=f"""Research note writer only. Read research/history_night/JOBS.md. Work ONLY in {folder}, job {job}, IDs {','.join(batch)}. Read manifest.json and source.lean there. Write each requested draft immediately per instructions. No delegation or shared edits."""
            log=folder/(job+'.log')
            env=dict(os.environ,OPENCODE_CONFIG_CONTENT=json.dumps(dict(model=MODEL,small_model=MODEL,enabled_providers=['opencode-go'],permission=dict(task='deny',question='deny',shell='deny',bash='deny',external_directory='deny'))))
            with log.open('xb') as out:
                proc=sp.Popen([CLI,'run','--standalone','--auto','--format','json','--model',MODEL,'--title',job,prompt],env=env,stdout=out,stderr=sp.STDOUT,stdin=sp.DEVNULL,start_new_session=True)
            active[k]=(proc,time.monotonic(),log)
            limit-=1
        save(R/'report.json',dict(updated=time.ctime(),counts=counts,held=held,active=list(active),external=external,cooldown=pause))
        if not pending and not active:
            return
        time.sleep(60)
if __name__=='__main__':
    os.umask(0o077)
    if not __debug__:
        raise RuntimeError('assertions required')
    if sys.argv[1:]==['stage']:
        stage()
    elif sys.argv[1:]==['run']:
        run()
