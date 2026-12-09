"""usage: python3 replay_stats.py (Windows는 python) <run-dir>...

run.sh가 만든 판마다 doc-reviewer 판정 순서, 판정을 가른 지적 수와 그중 기준 3(코드 사실 불일치) 수, 첫 검토 판정과 지적 기준을 출력한다.
"""
import json,glob,os,re,sys
sys.stdout.reconfigure(encoding='utf-8')
for run in sys.argv[1:]:
    rows=[]
    for m in glob.glob(run+'/home/.claude/projects/*/*/subagents/*.meta.json'):
        meta=json.load(open(m,encoding='utf-8'))
        if meta.get('agentType')!='doc-reviewer':continue
        res='';ts=''
        for line in open(m[:-10]+'.jsonl',encoding='utf-8'):
            d=json.loads(line);ts=ts or d.get('timestamp','')
            for x in (d.get('message') or {}).get('content') or []:
                if isinstance(x,dict) and x.get('type')=='tool_use' and x.get('name')=='SubagentHandback':res=x['input'].get('message','')
                elif isinstance(x,dict) and x.get('type')=='text' and d.get('type')=='assistant' and x['text'].strip():res=res if 'SubagentHandback' in res else x['text']
        sec=res.split('4. 남은')[0]
        v='fail' if re.search(r'판정\W{0,6}`?fail',res[:300]) else 'pass' if re.search(r'판정\W{0,6}`?pass',res[:300]) else '?'
        crit=re.findall(r'기준\W{0,4}(\d)',sec) if v=='fail' else []
        rows.append((ts,v,crit))
    rows.sort()
    seq=''.join(r[1][0] for r in rows)
    c3=sum(r[2].count('3') for r in rows);tot=sum(len(r[2]) for r in rows)
    first=rows[0] if rows else None
    print(os.path.basename(run),'reviews',len(rows),'seq',seq,'| findings',tot,'crit3',c3,'| first',first[1] if first else '-',first[2] if first else '')
