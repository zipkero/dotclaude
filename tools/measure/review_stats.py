"""usage: python3 review_stats.py (Windows는 python) [--root <projects 폴더>]... [--marker <문장 일부>] [--detail] [--out <json 경로>]

subagent 기록에서 verifier·doc-reviewer 판정과 doc-reviewer 지적 기준을 모아 --root마다 출력한다.
출력은 판정 수, 판정을 가른 지적 중 기준 3(코드 사실 불일치)이 붙은 지적의 비율, (세션, 대상 문서) 묶음 수와 최장 연속 fail 분포다.
--root 기본값은 ~/.claude/projects이고, run.sh 판은 <판>/home/.claude/projects를 판마다 넘긴다.
--marker를 주면 그 문장이 든 CLAUDE.md를 읽은 실행과 아닌 실행을 나눠 출력하고, CLAUDE.md 기록이 없는 실행은 수만 센다.
--detail은 묶음마다 판정 순서와 첫 검토의 지적 기준을 출력한다.
"""
import argparse
import collections
import glob
import json
import os
import re
import sys

sys.stdout.reconfigure(encoding="utf-8")

TYPES = ("verifier", "doc-reviewer")
VERDICT_LINE = re.compile(r"판정\W{0,6}`?(approved|rejected|pass|fail)")
VERDICT_HEAD = re.compile(r"^\W*`?(approved|rejected|pass|fail)")
CRITERIA_LINE = re.compile(r"^\s*-\s*\**기준\**\s*[:：]\s*([^\n]*)", re.M)
TARGET_LINE = re.compile(r"대상\**\s*[:：]\s*([^\n]+)")
FEATURE_DOC = re.compile(r"features[\\/]+([^\\/\s`]+)[\\/]+([\w.-]+\.md)")


def read_run(path, marker):
    prompt, ts, handback, text, config = "", "", "", "", "unknown"
    for line in open(path, encoding="utf-8"):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        att = d.get("attachment")
        # resume한 세션은 바뀐 CLAUDE.md를 다시 읽으므로, 세션 시작 시각이 아니라 실행이 실제로 받은 CLAUDE.md로 가른다.
        if isinstance(att, dict) and att.get("type") == "instructions" and marker:
            config = "new" if marker in line else "old"
        m = d.get("message")
        if not isinstance(m, dict):
            continue
        c = m.get("content")
        if d.get("type") == "user" and not ts:
            ts = d.get("timestamp", "")
            prompt = c if isinstance(c, str) else "".join(x.get("text", "") for x in c if isinstance(x, dict))
        if d.get("type") == "assistant" and isinstance(c, list):
            for x in c:
                if x.get("type") == "tool_use" and x.get("name") == "SubagentHandback":
                    handback = x["input"].get("message", "")
                elif x.get("type") == "text" and x["text"].strip():
                    text = x["text"]
    # SubagentHandback이 subagent의 최종 보고이고, 마지막 텍스트는 그 호출이 없던 옛 기록에만 쓴다.
    return prompt, ts, handback or text, config


def verdict(result):
    head = result[:400].lower()
    m = VERDICT_LINE.search(head) or VERDICT_HEAD.search(head)
    if not m:
        return "other"
    return "pass" if m.group(1) in ("approved", "pass") else "fail"


def findings(result):
    # 지적 하나가 "- 기준: 3, 4"처럼 여러 기준에 걸리므로, 지적마다 괄호 앞 번호를 모두 모은다.
    blocking = result.split("4. 남은")[0]
    return [re.findall(r"\d", line.split("(")[0]) for line in CRITERIA_LINE.findall(blocking)]


def target(result):
    m = TARGET_LINE.search(result)
    if not m:
        return ""
    doc = FEATURE_DOC.search(m.group(1))
    return f"{doc.group(1)}/{doc.group(2)}" if doc else m.group(1).strip()


def collect(root, marker):
    runs = []
    for meta_path in glob.glob(os.path.join(root, "*", "*", "subagents", "*.meta.json")):
        kind = json.load(open(meta_path, encoding="utf-8")).get("agentType")
        log = meta_path[: -len(".meta.json")] + ".jsonl"
        if kind not in TYPES or not os.path.exists(log):
            continue
        prompt, ts, result, config = read_run(log, marker)
        if "harness test" in prompt:
            continue
        v = verdict(result)
        session_dir = os.path.dirname(os.path.dirname(log))
        runs.append(dict(
            type=kind, project=os.path.basename(os.path.dirname(session_dir)), session=os.path.basename(session_dir),
            ts=ts, config=config, verdict=v,
            findings=findings(result) if kind == "doc-reviewer" and v == "fail" else [],
            target=target(result) if kind == "doc-reviewer" else "", file=log, result=result,
        ))
    return sorted(runs, key=lambda r: r["ts"])


def longest_fail(seq):
    best = cur = 0
    for r in seq:
        cur = cur + 1 if r["verdict"] == "fail" else 0
        best = max(best, cur)
    return best


def report(label, runs, detail):
    print(f"\n## {label}: 실행 {len(runs)}")
    for kind in TYPES:
        c = collections.Counter(r["verdict"] for r in runs if r["type"] == kind)
        print(f"{kind}: " + " ".join(f"{k} {c[k]}" for k in ("pass", "fail", "other")))
    found = [f for r in runs for f in r["findings"]]
    with3 = sum(1 for f in found if "3" in f)
    share = f"{with3 / len(found):.0%}" if found else "-"
    print(f"doc-reviewer 판정을 가른 지적 {len(found)}개, 그중 기준 3이 붙은 지적 {with3}개 ({share})")
    groups = collections.defaultdict(list)
    for r in runs:
        if r["type"] == "doc-reviewer" and r["target"]:
            groups[(r["session"], r["target"])].append(r)
    streaks = collections.Counter(longest_fail(g) for g in groups.values())
    print(f"묶음 {len(groups)}개, 최장 연속 fail 분포 " + " ".join(f"{k}:{streaks[k]}" for k in sorted(streaks)))
    if detail:
        for (session, doc), g in groups.items():
            seq = "".join(r["verdict"][0] for r in g)
            first = [",".join(f) for f in g[0]["findings"]]
            print(f"  {session[:8]} {doc} {seq} 첫 검토 지적 기준 {first}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", action="append", help="subagent 기록이 든 projects 폴더, 여러 번 줄 수 있다")
    ap.add_argument("--marker", help="비교할 새 CLAUDE.md에만 있는 문장 일부")
    ap.add_argument("--detail", action="store_true")
    ap.add_argument("--out", help="실행 기록을 쓸 json 경로(세션 내용이 들어가므로 저장소 밖에 둔다)")
    a = ap.parse_args()
    all_runs = []
    for root in a.root or [os.path.expanduser("~/.claude/projects")]:
        runs = collect(root, a.marker)
        all_runs += runs
        print(f"\n# {root}")
        if not a.marker:
            report("전체", runs, a.detail)
            continue
        report("새 CLAUDE.md를 읽은 실행", [r for r in runs if r["config"] == "new"], a.detail)
        report("옛 CLAUDE.md를 읽은 실행", [r for r in runs if r["config"] == "old"], a.detail)
        print(f"\nCLAUDE.md 기록이 없는 실행 {sum(1 for r in runs if r['config'] == 'unknown')}")
    if a.out:
        json.dump(all_runs, open(a.out, "w", encoding="utf-8"), ensure_ascii=False)


main()
