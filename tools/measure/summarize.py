"""usage: python3 summarize.py (Windows는 python) <run-dir>...

run.sh가 만든 판마다 모든 턴을 더한 측정값과 main의 도구 호출 순서, 작업 트리 변경, 응답 앞부분을 출력한다.
설정을 넣은 판인데 CLAUDE.md loaded가 False면 설정 사본이 로드되지 않은 것이므로 버린다.
"""
import collections
import glob
import json
import os
import sys

sys.stdout.reconfigure(encoding="utf-8")


def cut(s, n):
    return s if len(s) <= n else f"{s[:n]}… (+{len(s) - n}자)"


def target(c):
    i = c.get("input", {})
    v = i.get("file_path") or i.get("skill") or i.get("subagent_type") or i.get("command") or i.get("pattern") or ""
    return cut(str(v).replace("\n", " "), 80)


def tool_uses(path):
    for line in open(path, encoding="utf-8"):
        if '"tool_use"' not in line:
            continue
        content = json.loads(line).get("message", {}).get("content")
        if isinstance(content, list):
            yield from (c for c in content if c.get("type") == "tool_use")


KEYS = ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens", "output_tokens")


def usage(path):
    # 스트리밍 중 같은 message id의 줄이 여러 번 기록되므로 id마다 한 번만 센다.
    total, seen = dict.fromkeys(KEYS, 0), set()
    for line in open(path, encoding="utf-8"):
        if '"usage"' not in line:
            continue
        d = json.loads(line)
        m = d.get("message")
        if d.get("type") != "assistant" or not isinstance(m, dict) or m.get("id") in seen:
            continue
        seen.add(m.get("id"))
        for k in KEYS:
            total[k] += (m.get("usage") or {}).get(k, 0)
    return total


def agent_type(log):
    meta = log[:-6] + ".meta.json"
    return json.load(open(meta, encoding="utf-8")).get("agentType") if os.path.exists(meta) else "?"


for run in sys.argv[1:]:
    turns = sorted(glob.glob(os.path.join(run, "t*.json")), key=lambda p: int(os.path.basename(p)[1:-5]))
    if not turns:
        print(f"##### {run}: 결과 없음")
        continue
    last = turns[-1]
    try:
        r = json.load(open(last, encoding="utf-8"))
    except ValueError:
        print(f"##### {run}: {last} 파싱 실패, {last[:-5]}.err 확인")
        continue
    sessions = glob.glob(os.path.join(run, "home", ".claude", "projects", "*", r["session_id"] + ".jsonl"))
    if not sessions:
        print(f"##### {run}: 세션 기록 없음")
        continue
    main = sessions[0]
    subs = glob.glob(main[:-6] + "/subagents/*")
    agent_types = [json.load(open(p, encoding="utf-8")).get("agentType") for p in subs if p.endswith(".meta.json")]
    sub_logs = [p for p in subs if p.endswith(".jsonl")]
    text = open(main, encoding="utf-8").read()
    results = [json.load(open(p, encoding="utf-8")) for p in turns]
    # Claude Code 2.1.277부터 --resume한 턴의 total_cost_usd에는 앞 턴 비용이 들어 있어, 더하지 않고 가장 큰 값을 쓴다(크래시한 턴은 0을 낼 수 있다).
    cost = max(x.get("total_cost_usd", 0) for x in results)
    failed = [f"{os.path.basename(p)}:{x.get('subtype')}" for p, x in zip(turns, results) if x.get("is_error") or x.get("subtype") != "success"]
    num_turns = sum(x.get("num_turns", 0) for x in results)
    by_agent = collections.defaultdict(lambda: dict.fromkeys(KEYS, 0))
    for p, kind in [(main, "main")] + [(p, agent_type(p)) for p in sub_logs]:
        for k, v in usage(p).items():
            by_agent[kind][k] += v
    main_calls = [f"{c['name']}:{target(c)}" for c in tool_uses(main)]
    total_calls = len(main_calls) + sum(1 for p in sub_logs for _ in tool_uses(p))
    status = open(os.path.join(run, f"status-{os.path.basename(last)[:-5]}.txt"), encoding="utf-8").read().split("\n")

    print(f"\n##### {run} (턴 {len(turns)}회)")
    print(f"num_turns {num_turns} cost ${cost:.2f} tools {total_calls} subagents {agent_types}")
    for kind, u in sorted(by_agent.items()):
        print(f"  {kind}: " + " ".join(f"{k} {u[k]}" for k in KEYS))
    if failed:
        print("실패한 턴:", failed, "— 완료된 판과 비교하지 않는다")
    print("CLAUDE.md loaded:", "Contents of /home/node/.claude/CLAUDE.md" in text)
    for call in main_calls:
        print("  ", call)
    print("changed:", [s for s in status if s])
    print(cut(r.get("result") or "\n".join(r.get("errors") or []), 600))
