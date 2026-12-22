import json
def passed(n):
 r=json.load(open(n+'.replay.json'))
 return {x['id'] for x in r if x['ok']}
a,b,c,d=map(passed,['base_ext','final_grpo_ext','sample42_base_ext','sample42_grpo_ext'])
for x,y in [(a,c),(b,d),(c,d)]:print('first',len(x),'second',len(y),'both',len(x&y),'gains',sorted(y-x),'losses',sorted(x-y))
