"""Read-only local capacity snapshot. Message counts are not HTTP request counts."""
import json, sqlite3, time
from pathlib import Path

now = int(time.time()*1000)
db = Path.home()/'.local/share/opencode/opencode.db'
conn = sqlite3.connect(db.as_uri()+'?mode=ro', uri=True)
since = now - 300000
rows = conn.execute("""
SELECT m.session_id, m.time_created, json_extract(m.data,'$.time.completed')
FROM session_message m JOIN session_v2 s ON m.session_id=s.id
WHERE s.directory=? AND json_extract(s.model,'$.id')='subq-savant-1.4-free'
AND m.type='assistant' AND m.time_created BETWEEN ? AND ?
""", (str(Path.cwd()),since,now)).fetchall()
latency = sorted((end-start)/1000 for _,start,end in rows if end and end>=start)
available = int(next(s for s in Path('/proc/meminfo').read_text().splitlines() if s.startswith('MemAvailable:')).split()[1])/1048576
pressure = float(Path('/proc/pressure/memory').read_text().split()[1].split('=')[1])
print(json.dumps(dict(epoch_ms=now, window_s=300, sessions_seen=len(set(r[0] for r in rows)),
    messages_started=len(rows), completed_of_started=len(latency),
    p95_completed_seconds=latency[int(.95*(len(latency)-1))] if latency else None,
    available_GiB=round(available,2), memory_pressure_avg10=pressure,
    memory_hold=available<4 or pressure>=1),indent=2))
