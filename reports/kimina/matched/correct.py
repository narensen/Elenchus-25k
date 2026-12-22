from verify_long import verify
import sys,subprocess,shutil
for name in sys.argv[1:]:
 new='corrected_'+name
 shutil.copyfile(name+'.json',new+'.json')
 verify(new)
 subprocess.run(['python3','confirm.py',new],check=True)
