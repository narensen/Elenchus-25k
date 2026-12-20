"""Build a local SQLite catalog. No network needed."""
from pathlib import Path
import gzip,json,sqlite3
root=Path('research')
db=sqlite3.connect(root/'catalog.sqlite')
db.execute('PRAGMA foreign_keys=ON')
db.executescript('''
BEGIN;
DROP TABLE IF EXISTS citation;
DROP TABLE IF EXISTS claim;
DROP TABLE IF EXISTS problem;
DROP TABLE IF EXISTS module;
DROP TABLE IF EXISTS paper;
DROP TABLE IF EXISTS study;
CREATE TABLE module(path TEXT PRIMARY KEY,url TEXT,lean_source TEXT);
CREATE TABLE claim(path TEXT REFERENCES module,line INTEGER,name TEXT,category TEXT,url TEXT,proof_links TEXT,PRIMARY KEY(path,line));
CREATE TABLE problem(number TEXT PRIMARY KEY,status TEXT,module TEXT REFERENCES module,url TEXT,metadata TEXT);
CREATE TABLE paper(id TEXT PRIMARY KEY,title TEXT,posted TEXT,url TEXT,metadata TEXT);
CREATE TABLE citation(path TEXT REFERENCES module,id TEXT REFERENCES paper,PRIMARY KEY(path,id));
CREATE TABLE study(collection TEXT,title TEXT,record TEXT);
CREATE INDEX claim_name ON claim(name);
''')
def read(k):
    return map(json.loads,gzip.open(root/'index'/(k+'.jsonl.gz')))
def encode(x):
    return json.dumps(x,ensure_ascii=False)
for r in read('modules'):
    db.execute('INSERT INTO module VALUES (?,?,?)',(r['path'],r['url'],r['lean_source']))
for r in read('claims'):
    db.execute('INSERT INTO claim VALUES (?,?,?,?,?,?)',(r['path'],r['line'],r['name'],r['category'],r['url'],encode(r['proof_links'])))
for r in read('erdos'):
    db.execute('INSERT INTO problem VALUES (?,?,?,?,?)',(r['number'],r['status']['state'],r['module'],r['problem_url'],encode(r)))
for r in map(json.loads,(root/'index/papers.jsonl').read_text().splitlines()):
    db.execute('INSERT INTO paper VALUES (?,?,?,?,?)',(r['id'],r['title'],r['published'],r['url'],encode(r)))
for r in read('citations'):
    db.executemany('INSERT INTO citation VALUES (?,?)',[(p,r['id']) for p in r['modules']])
for file in sorted(root.glob('*/*.jsonl')):
    if file.name not in {'records.jsonl','affirmative.jsonl'}: continue
    for r in map(json.loads,file.read_text().splitlines()):
        db.execute('INSERT INTO study VALUES (?,?,?)',(file.parent.name,r['title'],encode(r)))
assert db.execute('PRAGMA integrity_check').fetchone()==('ok',)
assert not db.execute('PRAGMA foreign_key_check').fetchall()
db.commit()
print(db.execute('SELECT collection,count(*) FROM study GROUP BY collection').fetchall())
print(db.execute("SELECT name,category FROM problem JOIN claim ON module=path WHERE number='1' LIMIT 3").fetchall())
db.close()
