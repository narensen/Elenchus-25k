"""Read-only Savant capacity snapshot. Message counts are not HTTP request counts."""
from contextlib import closing
import json
import re
import sqlite3
import time
from pathlib import Path

DB = Path.home()/'.local/share/opencode/opencode.db'
WINDOW_MS = 300_000
# Baseline from the historical queue, 2026-12-22 01:18–02:18 IST.
# Short messages keep the existing 42s baseline. Large generations have
# a baseline of 85 output + reasoning tokens/s, including tool time.
BASE_SECONDS = 42
TOKENS_PER_SECOND = 85


def history_duration(seconds, title, output, reasoning):
    """Seconds at the reference size. No credit for input/cache tokens."""
    if not re.fullmatch(r'history-r[0-9]{4}-[0-9]+', title or ''):
        return seconds
    if any(type(n) is not int or n < 0 for n in (output, reasoning)):
        return seconds
    return seconds / max(1, (output + reasoning) / (BASE_SECONDS * TOKENS_PER_SECOND))


def p95(values):
    return sorted(values)[int(.95*(len(values)-1))] if values else None


def messages(conn, now):
    # Include long turns that *finished* in this window even if they started
    # earlier. A history worker has a one-hour lifetime.
    return conn.execute("""
        SELECT m.session_id, m.time_created, json_extract(m.data,'$.time.completed'),
               s.title, json_extract(m.data,'$.tokens.output'),
               json_extract(m.data,'$.tokens.reasoning')
        FROM session_message m JOIN session_v2 s ON m.session_id=s.id
        WHERE s.directory=? AND json_extract(s.model,'$.id')='subq-savant-1.4-free'
        AND m.type='assistant' AND m.time_created BETWEEN ? AND ?
        AND (m.time_created >= ? OR json_extract(m.data,'$.time.completed') >= ?)
    """, (str(Path.cwd()), now-WINDOW_MS-3_600_000, now,
          now-WINDOW_MS, now-WINDOW_MS)).fetchall()


def metrics(rows, now):
    starts = []
    raw = []
    history = []
    for sid, start, end, title, output, reasoning in rows:
        if now-WINDOW_MS <= start <= now:
            starts.append(sid)
            if end and start <= end <= now:
                raw.append((end-start)/1000)
        if end and max(start, now-WINDOW_MS) <= end <= now:
            history.append(history_duration((end-start)/1000, title, output, reasoning))
    return dict(epoch_ms=now, window_s=WINDOW_MS//1000, sessions_seen=len(set(starts)),
                messages_started=len(starts), completed_of_started=len(raw),
                p95_completed_seconds=p95(raw), completed_in_window=len(history),
                history_p95_equivalent_seconds=p95(history))


def snapshot():
    now = int(time.time()*1000)
    with closing(sqlite3.connect(DB.as_uri()+'?mode=ro', uri=True)) as conn:
        data = metrics(messages(conn, now), now)
    available = int(next(s for s in Path('/proc/meminfo').read_text().splitlines()
                         if s.startswith('MemAvailable:')).split()[1])/1048576
    pressure = float(Path('/proc/pressure/memory').read_text().split()[1].split('=')[1])
    return dict(data, available_GiB=round(available,2), memory_pressure_avg10=pressure,
                memory_hold=available<4 or pressure>=1)


if __name__ == '__main__':
    print(json.dumps(snapshot(), indent=2))
