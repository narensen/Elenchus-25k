"""Bound a scheduler-owned OpenCode launcher and its separate stdio server."""
import os
from pathlib import Path
import signal
import time

from savant_night import CLI, MODEL

TICKS = os.sysconf('SC_CLK_TCK')


def args(path):
    return (path/'cmdline').read_bytes().decode(errors='replace').rstrip('\0').split('\0')


def spinning(old, now, ticks):
    if old is None:
        return False
    dt = now-old[0]
    return dt >= 60 and ticks-old[1] >= .8*dt*TICKS


def check_worker(pid, log, age, guard):
    """Never signal by process name. Pin both PIDs before validating ownership."""
    key = log.stem
    idle = time.time()-log.stat().st_mtime
    if age < 3600 and idle < 900:
        guard.busy.pop(key, None)
        return False
    root = Path('/proc')/str(pid)
    fds = []
    try:
        fds.append(os.pidfd_open(pid))
        group = Path('/proc/self/cgroup').read_bytes()
        prefix = [CLI,'run','--standalone','--auto','--format','json','--model',MODEL,'--title',key]
        if (args(root)[:len(prefix)] != prefix or os.getpgid(pid) != pid or
                (root/'cgroup').read_bytes() != group or not (root/'fd/1').samefile(log)):
            return False
        children = (root/f'task/{pid}/children').read_text().split()
        server = None
        for child in children:
            sub = Path('/proc')/child
            if args(sub)[:3] != [CLI,'serve','--stdio']:
                continue
            if server is not None:
                return False
            fds.append(os.pidfd_open(int(child)))
            fields = (sub/'stat').read_text().split()
            if (fields[3] != str(pid) or (sub/'cgroup').read_bytes()!=group
                    or args(sub)[:3] != [CLI,'serve','--stdio']):
                return False
            server = (child, fields[21], int(fields[13])+int(fields[14]))
        if age < 3600:
            if not server:
                return False
            now = time.monotonic()
            token = (server[:2],log.stat().st_mtime_ns)
            old = guard.busy.get(key)
            if not old or old[2]!=token or not spinning(old,now,server[2]):
                if not old or old[2]!=token or now-old[0]>=60:
                    guard.busy[key]=(now,server[2],token)
                return False
            if time.time()-log.stat().st_mtime<900:
                return False
        reason = 'timeout' if age>=3600 else 'local CPU spin'
        print('stopping',key,reason,'idle',round(idle),'pid',pid,'server',server,flush=True)
        for fd in reversed(fds):
            try:
                signal.pidfd_send_signal(fd, signal.SIGKILL)
            except ProcessLookupError:
                pass
        guard.busy.pop(key,None)
        if age>=3600:
            guard.hold(300,key+' timeout')
        return True
    except (OSError,IndexError,ValueError):
        return False
    finally:
        for fd in fds:
            os.close(fd)
