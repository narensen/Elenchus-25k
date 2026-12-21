"""Single-owner local Savant draft scheduler. Run from repository root."""
import collections, fcntl, json, math, os, re, signal, subprocess as sp, time, uuid
from email.utils import parsedate_to_datetime
from pathlib import Path

B = Path("research/savant_bulk02")
A = B.with_name("savant_bulk01")
D = B/"night"
MODEL = "opencode-go/subq-savant-1.4-free"
CLI = str(Path.home()/".opencode/bin/opencode")
def read(p):
    return json.loads(p.read_text())

def save(p, data):
    tmp = p.with_suffix(".new")
    tmp.write_text(json.dumps(data, indent=2)+"\n")
    tmp.replace(p)

def sealed(b,k):
    return (b/k/"solver/DONE").is_file()

def slots(cap, external, running, cooldown, *, history=False, ceiling=30):
    duration = cap["p95_completed_seconds"]
    if history:
        duration = cap.get("history_p95_equivalent_seconds", duration)
    if cooldown or cap["memory_hold"] or (duration or 0)>84:
        return 0
    if history:
        ram = cap["available_GiB"]
        return max(0, min(min(35, ceiling)-external-running, int(ram >= 5.5)+int(ram >= 6.5)))
    return max(0, min(min(30,ceiling)-external-running, int((cap["available_GiB"]-4)/1.5), 2))

def retry_after(value):
    """HTTP Retry-After may be a delta in seconds or a GMT timestamp."""
    if value.isascii() and value.isdigit() and len(value) <= 12:
        return int(value)
    try:
        return max(0, math.ceil(parsedate_to_datetime(value).timestamp() - time.time()))
    except (TypeError, ValueError, OverflowError, OSError):
        return 0

def wait_seconds(log):
    """Read complete OpenCode events, never generated prose or web/tool output."""
    delay = 0
    for line in log.split('\n'):
        try:
            event = json.loads(line)
        except ValueError:
            # OpenCode can emit plain diagnostics before JSON mode starts.
            if line.lstrip().startswith('{'):
                continue
        else:
            if not isinstance(event, dict) or event.get('type') not in ('error', 'retry'):
                continue
            line = json.dumps(event)
        if re.search(r'\b(?:429|408|504|rate[._ -]?limit(?:ed|ing|_exceeded)?|usage limit|too many requests|quota(?:_exceeded)?|unauthorized|model not found|timeout|timed out)\b',line,re.I):
            delay = max(delay, 300)
        for value in re.findall(r'\bretry[-_ ]?after\b["\s:=]+(\d{1,12}\b|[A-Za-z]{3}, [^"]{20,32}? GMT)',line,re.I):
            delay = max(delay, 300, retry_after(value))
    return delay

def launch(k, job, running):
    sid = job["id"]+"-"+str(job["tries"])
    log = D/(sid+".log")
    prompt = (f"Solver only {B/k}, Lean lock {int(k[1:])%4}. Follow {B}/JOBS.md. "
              "Resume missing IDs only. Never overwrite submitted records. Five minutes per ID excluding locks. "
              "Submit incrementally, save all source notes before finish. No shared edits, delegation or review. Counts only.")
    env = dict(os.environ, OPENCODE_CONFIG_CONTENT=json.dumps({
        "model":MODEL,"small_model":MODEL,"enabled_providers":["opencode-go"],
        "permission":{"task":"deny","question":"deny","external_directory":{ "*":"deny",
        str(Path.home()/"ElenchusPilot")+"/*":"allow","/tmp/*":"allow"}}}))
    with log.open("xb") as out:
        proc = sp.Popen([CLI,"run","--standalone","--auto","--format","json","--model",MODEL,
                         "--title",sid,prompt],env=env,stdin=sp.DEVNULL,stdout=out,stderr=sp.STDOUT,start_new_session=True)
    running[k]=(proc,time.monotonic(),log)
    print("started",k,sid,flush=True)

def main():
    os.umask(0o077)
    D.mkdir(exist_ok=True)
    lock=(D/"lock").open("a")
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    sp.run(["python3","scripts/family_guard.py",str(B/"manifest.jsonl")],check=True)
    rows=lambda p:[json.loads(x) for x in (p/"manifest.jsonl").read_text().splitlines()]
    names=[f"s{i}" for i in range(100)]
    manifest=rows(B)
    assert len(manifest)==len({r["id"] for r in manifest})==500
    assert {r["id"]:r for r in manifest}=={r["id"]:r for k in names for r in rows(B/k)}
    ledger=B/"dispatched_tasks.json"
    state=D/"jobs.json"
    jobs=read(state) if state.exists() else {}
    running={}
    until=D/"cooldown.json"
    pause=read(until) if until.exists() else 0
    while True:
        now=time.time()
        tasks=read(ledger)
        for k,(proc,start,log) in list(running.items()):
            if proc.poll() is None:
                if time.monotonic()-start<5400:
                    continue
                os.killpg(proc.pid,signal.SIGKILL)
                proc.wait()
                pause=max(pause,now+300)
            del running[k]
            delay=wait_seconds(log.read_text(errors="replace"))
            if delay or not sealed(B,k):
                pause=max(pause,now+max(delay,60))
                jobs[k]["error"]=log.name
                save(until,pause)
                save(state,jobs)
        for k,j in jobs.items():
            assert tasks.get(k,j["id"])==j["id"]
            if k not in tasks:
                tasks[k]=j["id"]
                save(ledger,tasks)
        external=sum(not sealed(b,k) for b in (A,B) for k in read(b/"dispatched_tasks.json") if b!=B or k not in jobs)
        cap=json.loads(sp.check_output(["python3","scripts/savant_capacity.py"]))
        limit=slots(cap,external,len(running),now<pause or (D/"PAUSE").exists())
        attempts=[k for k in names if k in jobs and k not in running and not sealed(B,k) and jobs[k]["tries"]<2]
        fresh=[k for k in names if k not in tasks and not any(x.is_file() for x in (B/k/"solver").rglob("*"))]
        if limit and (attempts or fresh) and MODEL not in sp.check_output([CLI,"models"],text=True,timeout=60).splitlines():
            pause=now+300
            save(until,pause)
            limit=0
        for k in (attempts+fresh)[:limit]:
            j=jobs.setdefault(k,dict(id="night-"+k+"-"+uuid.uuid4().hex,tries=0,model=MODEL,started=now))
            j["tries"]+=1
            save(state,jobs)
            tasks[k]=j["id"]
            save(ledger,tasks)
            launch(k,j,running)
        counts=collections.Counter()
        errors=[]
        for b in (A,B):
            result=sp.run(["python3",str(b/"bind_sealed.py")],capture_output=True,text=True)
            (D/(b.name+".txt")).write_text(result.stdout+result.stderr)
            if result.returncode:
                errors.append(str(b))
        for k in names:
            if sealed(B,k):
                for i in read(B/k/"solver/DONE"):
                    counts[read(B/k/"solver"/(i+".json"))["verdict"]]+=1
        save(D/"report.json",dict(updated=time.ctime(),bulk02_sealed=counts,external_open=external,
            local_running=list(running),remaining_unassigned=len(set(names)-tasks.keys()),capacity=cap,
            cooldown_until=pause,provenance_errors=errors,held=[k for k in jobs if k not in running and not sealed(B,k) and jobs[k]["tries"]>=2]))
        if not running and not attempts and not fresh and not external:
            return
        time.sleep(60)

if __name__=="__main__":
    main()
