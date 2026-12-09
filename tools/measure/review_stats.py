"""usage: python3 review_stats.py (Windows는 python)

~/.claude/projects 세션 기록에서 verifier·doc-reviewer·implementer subagent의 첫 프롬프트와 최종 결과를 모아 현재 폴더의 runs.json에 쓰고,
agent 종류별 판정(approved/pass, rejected/fail) 수를 출력한다.
최종 결과는 SubagentHandback 호출의 message이고, 없으면 마지막 assistant 텍스트다.
"""
import json,glob,os,sys,re
root=os.path.expanduser('~/.claude/projects')
out=[]
for m in glob.glob(root+'/*/*/subagents/*.meta.json'):
    meta=json.load(open(m,encoding='utf-8'))
    t=meta.get('agentType')
    if t not in('verifier','doc-reviewer','implementer'):continue
    j=m[:-len('.meta.json')]+'.jsonl'
    if not os.path.exists(j):continue
    prompt=None;last=None;ts=None
    for line in open(j,encoding='utf-8'):
        try:d=json.loads(line)
        except:continue
        msg=d.get('message')
        if not msg:continue
        c=msg.get('content')
        if d.get('type')=='user' and prompt is None:
            prompt=c if isinstance(c,str) else ''.join(x.get('text','') for x in c if isinstance(x,dict))
            ts=d.get('timestamp')
        if d.get('type')=='assistant' and isinstance(c,list):
            txt=''.join(x.get('text','') for x in c if x.get('type')=='text')
            if txt.strip():last=txt
            for x in c:
                if x.get('type')=='tool_use' and x.get('name')=='SubagentHandback':
                    last=x['input'].get('message',last)
    proj=m.replace(chr(92),'/').split('/projects/')[1].split('/')[0]
    out.append(dict(type=t,proj=proj,ts=ts,file=j,prompt=prompt or '',result=last or ''))
json.dump(out,open('runs.json','w',encoding='utf-8'),ensure_ascii=False)
import collections
c=collections.Counter()
for r in out:
    res=r['result']
    v='other'
    head=res[:400].lower()
    if re.search(r'판정\W{0,6}`?(rejected|fail)',head) or re.search(r'^\W*`?(rejected|fail)',head): v='rejected/fail'
    elif re.search(r'판정\W{0,6}`?(approved|pass)',head) or re.search(r'^\W*`?(approved|pass)',head): v='approved/pass'
    if 'harness test' in r['prompt']: v='test'
    c[(r['type'],v)]+=1
for k,v in sorted(c.items()):print(k,v)
