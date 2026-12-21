"""Run with python3 -B scripts/test_night.py from the project root."""
import json
import sqlite3
import unittest
from pathlib import Path
from unittest.mock import patch, Mock
from tempfile import TemporaryDirectory

import research_night
import history_sources as sources
from history_control import Guard, refill
from savant_capacity import metrics, history_duration
from savant_night import slots, wait_seconds


class CooldownTests(unittest.TestCase):
    def test_content_cannot_pause_dispatch(self):
        for kind in ('text', 'tool_use', 'step_finish'):
            with self.subTest(kind=kind):
                line=json.dumps(dict(type=kind,part=dict(
                    text='quotation, pages 415–429. Retry-After: 999',tokens={'output':429})))
                self.assertEqual(wait_seconds(line),0)

    def test_real_errors_and_longest_retry_after(self):
        retry=json.dumps(dict(type='retry',error=dict(status=429,
            response={'headers':{'Retry-After':'950'}})))
        self.assertEqual(wait_seconds(retry+'\nHTTP 429 Too Many Requests'),950)
        self.assertEqual(wait_seconds('{"type":"error","error":{"message":"quota exhausted"}}'),300)
        self.assertEqual(wait_seconds('HTTP 429 Too Many Requests'),300)
        self.assertEqual(wait_seconds('{"type":"error","error":{"status":504}}'),300)
        self.assertEqual(wait_seconds('HTTP 408 Request Timeout'),300)
        self.assertEqual(wait_seconds('{"type":"retry","error":{"status":502}}'),0)
        self.assertEqual(wait_seconds('usage limit reached'),300)

    def test_preserve_limits(self):
        capacity=dict(memory_hold=False,available_GiB=10,p95_completed_seconds=36)
        self.assertEqual(slots(capacity,0,8,False),2)
        self.assertEqual(slots(capacity,1,28,False),1)
        self.assertEqual(slots(capacity,0,8,True),0)
        self.assertEqual(slots(dict(capacity,memory_hold=True),0,8,False),0)
        self.assertEqual(slots(dict(capacity,p95_completed_seconds=85),0,8,False),0)


class PromptTests(unittest.TestCase):
    def test_only_assigned_rows(self):
        with TemporaryDirectory() as root, patch.object(research_night,'R',Path(root)):
            (Path(root)/'JOBS.md').write_text('exact rules')
            prompt=research_night.assignment(Path('r0042'),'job',{'a':{'id':'a'},'b':{'id':'b'}},['b'])
            self.assertIn('exact rules',prompt)
            self.assertIn('r0042/source.lean',prompt)
            self.assertIn('job-b.draft',prompt)
            self.assertEqual(json.loads(prompt.splitlines()[-1]),[{'id':'b'}])


class HistoryTimingTests(unittest.TestCase):
    def test_only_costly_history_work_is_adjusted(self):
        job='history-r0030-1'
        self.assertEqual(history_duration(168,job,1140,6000),84)
        self.assertEqual(history_duration(168,'mathlib',1140,6000),168)
        self.assertEqual(history_duration(168,job,None,6000),168)
        self.assertEqual(history_duration(100,job,100,20),100)
        self.assertEqual(history_duration(100,job,-1,8000),100)

    def test_slow_completion_started_before_window(self):
        values=metrics([('a',1000,501000,'history-r0001-1',1000,6000)],510000)
        self.assertIsNone(values['p95_completed_seconds'])
        self.assertGreater(values['history_p95_equivalent_seconds'],84)

    def test_refill(self):
        cap=dict(memory_hold=False,available_GiB=10,p95_completed_seconds=125,
                 history_p95_equivalent_seconds=49,completed_in_window=25,messages_started=30)
        self.assertEqual(slots(cap,0,15,False),0)  # Mathlib unchanged
        self.assertEqual(refill(cap,1,28,30,False,False),(1,'ready'))
        self.assertEqual(refill(cap,0,20,20,False,False),(0,'at_capacity'))
        self.assertEqual(refill(cap,0,12,30,True,False),(0,'paused'))
        self.assertEqual(refill(cap,0,12,30,False,True),(0,'cooldown'))
        for change,reason in [
            (dict(available_GiB=5),'memory'),(dict(memory_hold=True),'memory'),
            (dict(history_p95_equivalent_seconds=85),'latency'),
            (dict(completed_in_window=0),'no_completions')]:
            self.assertEqual(refill(dict(cap,**change),0,12,30,False,False),(0,reason))

    def test_inflight_retry_once_even_with_partial_log(self):
        with TemporaryDirectory() as tmp, patch('time.time',return_value=1000):
            root=Path(tmp)
            log=root/'job.log'
            log.write_bytes(b'{"type":"retry","error":{"status":429,')
            g=Guard(root)
            g.scan(log)
            self.assertEqual(g.until,0)
            with log.open('ab') as f:
                f.write(b'"headers":{"retry-after":"600"}}}\n')
            g.scan(log)
            g.scan(log,final=True)
            self.assertEqual(g.until,1600)
            self.assertEqual(Guard(root).ceiling(1601),20)
            self.assertEqual(g.ceiling(1901),30)

    def test_http_date(self):
        with patch('time.time',return_value=0):
            self.assertEqual(wait_seconds('Retry-After: Thu, 01 Jan 1970 00:30:00 GMT'),1800)


class SourceTests(unittest.TestCase):
    link='https://github.com/owner/repo/blob/'+'a'*40+'/Proof.lean'

    def test_job_directory_ready_before_any_fetch(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp)
            refs=sources.References(root)
            with refs.pool:
                self.assertEqual(refs.stage(root,'job',[],''),[])
                self.assertEqual(list((root/'references/job').iterdir()),[])
                (root/'references/alias').symlink_to(root/'references/job')
                with self.assertRaises(ValueError):
                    refs.stage(root,'alias',[],'')

    def test_reject_unsafe_or_moving_references(self):
        self.assertTrue(sources.raw_path(self.link+'#L1-L2'))
        for link in [self.link.replace('a'*40,'main'),self.link.replace('github.com','elsewhere'),
                     self.link.replace('/Proof','/../Proof'),self.link+'?x',self.link+'/other']:
            self.assertIsNone(sources.raw_path(link))
        for content in (b'',b'abc\x00',b'\xff'):
            with self.assertRaises(ValueError):
                sources.text_only(content)

    def test_download_once_and_reuse_across_jobs(self):
        with TemporaryDirectory() as tmp, patch('history_sources.http.client.HTTPSConnection') as https:
            root=Path(tmp)
            resp=https.return_value.getresponse.return_value.__enter__.return_value
            resp.status=200
            resp.getheader.return_value=None
            resp.headers.get_content_type.return_value='text/plain'
            resp.read.return_value=b'-- pinned text'
            rows=[dict(id='a',category='solved',proof_links=[self.link])]
            for job in ('first','second'):
                r=sources.References(root)
                r.warm(rows)
                r.pool.shutdown()
                refs=r.stage(root,job,rows,'https://arxiv.org/abs/2201.12345')
                self.assertEqual(Path(refs[0]['local']).read_bytes(),b'-- pinned text')
                self.assertIn('html',refs[1])
            https.assert_called_once_with('raw.githubusercontent.com',timeout=8)

    def test_no_external_paths(self):
        e={'part':{'tool':'webfetch','state':{'status':'completed','metadata':
           {'metadata':{'truncated':True,'outputPath':'/etc/passwd'}}}}}
        self.assertFalse(sources.copy_overflow(Path('.'),'job',e))

    def test_overflow_is_bound_to_job_and_fetch(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp)
            path=root/'tool_123'
            path.write_bytes(b'full article')
            url='https://arxiv.org/html/2401.00001'
            meta=dict(outputPath=str(path),truncated=True)
            state=dict(status='completed',input={'url':url},metadata=meta)
            db=root/'test.db'
            with sqlite3.connect(db) as conn:
                conn.execute('CREATE TABLE session_v2(id,title,directory)')
                conn.execute('CREATE TABLE session_part(session_id,message_id,data)')
                conn.execute('INSERT INTO session_v2 VALUES(?,?,?)',('s','job',str(Path.cwd())))
                conn.execute('INSERT INTO session_part VALUES(?,?,?)',
                             ('s','m',json.dumps(dict(id='call',name='webfetch',state=state))))
            conn.close()
            event=dict(sessionID='s',part=dict(tool='webfetch',messageID='m',id='call',
                       state=dict(state,metadata={'metadata':meta})))
            with patch.multiple(sources,DB=db,OUTPUT=root):
                self.assertFalse(sources.copy_overflow(root,'other',event))
                self.assertTrue(sources.copy_overflow(root,'job',event))
                local=root/'references/job/tool_123.txt'
                self.assertEqual(local.read_bytes(),path.read_bytes())
                path.write_bytes(b'changed')
                with self.assertRaises(ValueError):
                    sources.copy_overflow(root,'job',event)
                self.assertEqual(local.read_bytes(),b'full article')
                event['part']['state']['input']['url']='https://example.org'
                self.assertFalse(sources.copy_overflow(root,'job',event))


class SchedulerTests(unittest.TestCase):
    def test_dispatch_and_restart_coverage(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp)
            r,a,b=root/'R',root/'A',root/'B'
            for p in (r,a,b,b/'night'):
                p.mkdir()
            (r/'JOBS.md').write_text('test rules')
            save=research_night.save
            save(a/'dispatched_tasks.json',{})
            save(b/'dispatched_tasks.json',{f's{i}':str(i) for i in range(100)})
            for i in range(100):
                (b/f's{i}/solver/DONE').mkdir(parents=True)
            plan={}
            for k in ('r0001','r0002','r0003','r0004'):
                f=r/k
                f.mkdir()
                (f/'source.lean').write_bytes(b'pin')
                save(f/'manifest.json',{k:dict(id=k,url='test',category='solved',proof_links=[],
                     source_sha256=research_night.sha(b'pin'),output=str(f/(k+'.json')))})
                plan[k]=research_night.sha((f/'manifest.json').read_bytes())
            save(r/'plan.json',plan)
            save(r/'jobs.json',{'r0001':[dict(job='history-r0001-1',ids=['r0001'])]})
            (r/'r0001/history-r0001-1.log').touch()
            def check(args,**opts):
                return research_night.MODEL if args[-1]=='models' else json.dumps(dict(
                    memory_hold=False,p95_completed_seconds=135,available_GiB=10,
                    history_p95_equivalent_seconds=45))
            def launch(args,stdout,**opts):
                title=args[-2]
                k=title.split('-')[1]
                self.assertNotEqual(k,'r0001')
                save(r/k/(title+'-'+k+'.draft'),dict(id=k,url='test',statement='s',
                       evidence='quotation',gap='test',status='unresolved'))
                stdout.write(b'{"type":"text","text":"quota 429"}\n')
                return Mock(returncode=0,poll=lambda:0)
            with patch.multiple(research_night,R=r,A=a,B=b,D=b/'night'), \
                 patch.object(research_night,'inherited',return_value={'r0001'}), \
                 patch.object(research_night.sp,'Popen',launch), \
                 patch.object(research_night.sp,'check_output',check), \
                 patch.object(Guard,'watch',side_effect=[None,StopIteration()]):
                with self.assertRaises(StopIteration):
                    research_night.run()
            report=research_night.read(r/'report.json')
            self.assertEqual(report['active'],['r0001','r0004'])
            self.assertEqual(report['counts'],{'unresolved':2})
            self.assertEqual(report['started'],['history-r0004-1'])
            self.assertEqual(len(research_night.read(r/'jobs.json')['r0001']),1)


class CapacityUpgradeTests(unittest.TestCase):
    def test_second_slot_and_caps(self):
        cap=dict(memory_hold=False,available_GiB=6.5,p95_completed_seconds=42)
        self.assertEqual(slots(cap,0,20,False),1)
        self.assertEqual(refill(cap,0,20,30,False,False),(2,'ready'))
        self.assertEqual(refill(dict(cap,available_GiB=6.49),0,20,30,False,False),(1,'ready'))
        self.assertEqual(refill(cap,2,32,35,False,False),(1,'ready'))
        self.assertEqual(slots(cap,0,35,False,history=True,ceiling=50),0)

    def test_trial_windows_and_fallback(self):
        cap=dict(memory_hold=False,available_GiB=7,completed_in_window=100,
                 history_p95_equivalent_seconds=43)
        with TemporaryDirectory() as tmp:
            g=Guard(Path(tmp))
            for t,n,expected in [(0,30,30),(299,30,30),(300,30,32),(301,32,32),(601,32,35)]:
                self.assertEqual(g.trial(t,cap,n,False),expected)
            self.assertEqual(g.trial(602,dict(cap,available_GiB=5.2),35,False),30)
            self.assertEqual(g.trial(603,cap,30,True),30)

    def test_silent_worker_cpu(self):
        import history_workers as hw
        self.assertFalse(hw.spinning((10,0),50,40*hw.TICKS))
        self.assertFalse(hw.spinning((10,0),70,5*hw.TICKS))
        self.assertTrue(hw.spinning((10,0),70,59*hw.TICKS))

    def test_own_launcher_and_detached_server(self):
        self.check_pair(False)

    def test_recovery_after_confirmed_spin(self):
        self.check_pair(True)

    def check_pair(self, spin):
        import history_workers as hw
        import subprocess,os,sys,time
        with TemporaryDirectory() as tmp:
            folder=Path(tmp)
            cli=folder/'fake'
            # Use a copied interpreter and a fake script named run to keep the exact argv.
            import shutil
            shutil.copy(sys.executable,cli)
            (folder/'run').write_text("import subprocess,sys\np=subprocess.Popen([sys.executable,'serve','--stdio'],start_new_session=True)\nprint(p.pid,flush=True)\np.wait()\n")
            (folder/'serve').write_text("import time\ntime.sleep(20)\n")
            log=folder/'history-r0000-1.log'
            g=Guard(folder)
            with log.open('wb') as out, patch.object(hw,'CLI',str(cli)), subprocess.Popen(
                [str(cli),'run','--standalone','--auto','--format','json','--model',hw.MODEL,'--title',log.stem],
                cwd=folder,stdout=out,start_new_session=True) as p:
                try:
                    for _ in range(100):
                        if log.read_text().strip(): break
                        time.sleep(.01)
                    child=int(log.read_text())
                    other=folder/'other.log'
                    other.touch()
                    self.assertFalse(hw.check_worker(p.pid,other,3601,g))
                    self.assertFalse(hw.check_worker(p.pid,log,1800,g))
                    self.assertIsNone(p.poll())
                    if spin:
                        os.utime(log,(time.time()-1000,)*2)
                        self.assertFalse(hw.check_worker(p.pid,log,1800,g))
                        t,c,token=g.busy[log.stem]
                        g.busy[log.stem]=(t-61,c-61*hw.TICKS,token)
                        self.assertTrue(hw.check_worker(p.pid,log,1800,g))
                    else:
                        self.assertTrue(hw.check_worker(p.pid,log,3601,g))
                    p.wait(timeout=3)
                    self.assertEqual(g.until>time.time(),not spin)
                    stat=Path('/proc')/str(child)/'stat'
                    self.assertTrue(not stat.exists() or stat.read_text().split()[2]=='Z')
                finally:
                    if p.poll() is None: p.kill()


if __name__=='__main__':
    unittest.main()
