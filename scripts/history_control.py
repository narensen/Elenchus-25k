"""History-only dispatch decisions and incremental OpenCode log handling."""
import json
import sqlite3
import time

from history_sources import copy_overflow
from savant_night import read, save, slots, wait_seconds


def refill(cap, external, running, ceiling, paused, cooldown):
    if paused:
        return 0, 'paused'
    if cooldown:
        return 0, 'cooldown'
    if external + running >= ceiling:
        return 0, 'at_capacity'
    if cap['memory_hold'] or cap['available_GiB'] < 5.5:
        return 0, 'memory'
    if running and not cap.get('completed_in_window', 1):
        return 0, 'no_completions'
    n = slots(cap, external, running, False, history=True, ceiling=ceiling)
    return n, 'ready' if n else 'latency'


class Guard:
    """Watch only scheduler-owned attempts. A rate limit affects new work immediately."""
    def __init__(self, root):
        self.root = root
        cooldown = root/'cooldown.json'
        recovery = root/'recovery.json'
        self.until = read(cooldown) if cooldown.exists() else 0
        self.recovery = read(recovery) if recovery.exists() else {}
        self.offsets = {}
        self.busy = {}
        self.tier = 30
        self.healthy_since = None
        self.copied = 0
        self.skipped = 0

    def ceiling(self, now):
        # After a throttle, try the preceding stable tier for one full window.
        if now < self.recovery.get('until', 0):
            return self.recovery['limit']
        return self.tier

    def trial(self, now, cap, occupied, paused):
        # Require a full stable window near the current tier before adding slots.
        speed = cap.get('history_p95_equivalent_seconds')
        ram = cap['available_GiB']
        if (paused or now < self.until or now < self.recovery.get('until', 0)
                or cap['memory_hold'] or ram < 5.5 or speed is None or speed > 84
                or not cap.get('completed_in_window')):
            self.tier = 30
            self.healthy_since = None
        elif ram < 6.5 or speed > 63 or occupied < self.tier-2:
            self.healthy_since = None
        elif self.healthy_since is None:
            self.healthy_since = now
        elif now-self.healthy_since >= 300 and self.tier < 35:
            self.tier = 32 if self.tier == 30 else 35
            self.healthy_since = None
        return self.ceiling(now)

    def hold(self, delay, cause, step_down=True):
        now = time.time()
        self.until = max(self.until, now+delay)
        save(self.root/'cooldown.json', self.until)
        if step_down:
            self.recovery = dict(limit=max(10, min(30,self.ceiling(now))-10), until=self.until+300)
            save(self.root/'recovery.json', self.recovery)
        print('cooldown', cause, 'until', self.until, 'recovery', self.recovery, flush=True)

    def scan(self, log, final=False):
        offset = self.offsets.get(log, 0)
        if not final and log.stat().st_size == offset:
            return
        delay = 0
        with log.open('rb') as stream:
            stream.seek(offset)
            while line := stream.readline():
                if not final and not line.endswith(b'\n'):
                    break
                offset = stream.tell()
                if b'"outputPath"' in line and b'"webfetch"' in line:
                    try:
                        event = json.loads(line)
                        if event.get('type') == 'tool_use':
                            if copy_overflow(log.parent, log.stem, event):
                                self.copied += 1
                            else:
                                self.skipped += 1
                    except (OSError, ValueError, KeyError, TypeError, AttributeError, sqlite3.Error) as exc:
                        self.skipped += 1
                        print('reference skipped', log.stem, type(exc).__name__, flush=True)
                delay = max(delay, wait_seconds(line.decode('utf-8',errors='replace')))
        if delay:
            self.hold(delay, log.stem)
        if final:
            self.offsets.pop(log, None)
        else:
            self.offsets[log] = offset

    def watch(self, logs, seconds=20):
        # Serve long web results while the worker can still inspect them.
        deadline = time.monotonic()+seconds
        while (left := deadline-time.monotonic()) > 0:
            time.sleep(min(1, left))
            for log in logs:
                self.scan(log)
