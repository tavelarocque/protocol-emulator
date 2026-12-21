#!/usr/bin/env python3
"""Run with --root /path/containing/flex --out /fresh/directory.
Keep bin, packaged, extra_decoders and decoders alongside harness. See README.md.
"""
import argparse
import difflib
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
S = HERE.parent
GROUPS = [
    ("1", "census", "ac97 aud lpc avr_pdi maple_bus flexray"),
    ("2A", "census2", "can_fd c2 fsi mipi_dsi mipi_rffe qspi st7789"),
    ("2B", "census2/partB", "jtag dshot spacewire xy2_100 caliper lfast dmx512"),
    ("3A", "census3/A", "cjtag"),
    ("3B", "census3/B", "usb_pd spdif tdm_audio"),
]
CASES = [(r, folder, n) for r, folder, names in GROUPS for n in names.split()]
OLD = "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4"
OLD_A = OLD + "/scratchpad/flex2/decoders"
OLD_B = OLD + "/scratchpad/flexB/decoders_extra"
SPLIT = '"' + OLD + '"\n                          "/scratchpad/flex2/decoders"'

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def save(p, data):
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")

def clock(n):
    return 48 if n == 'dshot' else 50

def prepare():
    for d in ("home", "tmp", "home/cache"):
        (S/d).mkdir(exist_ok=True)
    for k in list(os.environ):
        if k.endswith(('_DECODERS','SIGROKDECODE_DIR','_KIT')) or k == 'KIT':
            del os.environ[k]
    os.environ.update(HOME=str(S/'home'), TMPDIR=str(S/'tmp'), PYTHONDONTWRITEBYTECODE='1',
                      XDG_CACHE_HOME=str(S/'home/cache'), JTAG_DECODERS=str(S/'packaged'),
                      CJTAG_DECODERS=str(S/'extra_decoders'))
    hashes = {k:sha(S/'bin'/k) for k in ('pe_sim_r12','pe_sim_r3')}
    if not hashes['pe_sim_r12'].startswith(('82b00ea2','76253ff8')) or not hashes['pe_sim_r3'].startswith('2897858c'):
        raise SystemExit('Unexpected simulator hash')
    if hashes['pe_sim_r12'].startswith('76253ff8'):
        print("WARNING: rounds 1-2 use the Mac rebuild of 771319c, not 82b00ea2.", flush=True)
    return hashes

def change(p, new, label):
    old = p.read_text()
    if old == new:
        return ''
    p.write_text(new)
    return ''.join(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
                                         'a/'+label, 'b/'+label))

def call(cmd, hidden, env, dest, expected):
    p = subprocess.run(cmd, cwd=hidden, env=env, text=True, capture_output=True)
    last = (p.stdout.strip().splitlines() or [''])[ -1 ]
    ok = p.returncode == 0 and last == expected
    dest.write_text(f"argv={json.dumps(cmd)}\nexit_status={p.returncode}\nlast_line={last}\n"
                    f"--- stderr ---\n{p.stderr}\n--- stdout ---\n{p.stdout}")
    return dict(result='pass' if ok else 'fail', last_line=last, exit_status=p.returncode, log=dest.name)

def port_fixtures(hidden, n, stage):
    """Apply only to a new temporary copy. Never patch a judge or kit."""
    patches = []
    for key in ('common', stage):
        path = HERE/'selftest-ports'/f'{n}.{key}.diff'
        if not path.exists():
            continue
        files = re.findall(r'^(?:--- a|\+\+\+ b)/(.+)$', path.read_text(), re.M)
        if not files or set(files) - {'selftest.py', 'ideal.py', 'ideal_wave.py', 'ideal_rx.py'}:
            raise ValueError(path)
        subprocess.run(['patch', '-s', '-f', '-F', '0', '-p1', '-i', str(path)],
                       cwd=hidden, check=True)
        for name in set(files):
            compile((hidden/name).read_text(), name, 'exec')
        patches.append(path.name)
    if not patches and n not in ('aud', 'tdm_audio', 'mipi_rffe'):
        raise ValueError(f'Missing fixture port for {n} {stage}')
    return patches


def judge(root, out, case, stage, plan=None, mode=None):
    r, folder, n = case
    src = root/'flex'/folder/n
    dst = out/n
    dst.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=S/'tmp',prefix=n+'-') as work:
        hidden = Path(work)/n/'hidden'
        kit = Path(work)/'kits'/n
        shutil.copytree(src/'hidden', hidden)
        shutil.copytree(src/('full' if r=='1' else 'handin'), kit)
        shutil.copy(src/'TASK.md',kit)
        if not r.startswith('3'):
            shutil.copy(root/'flex/census2/isa.md',kit)
        shutil.copy(S/'bin'/('pe_sim_r3' if r.startswith('3') else 'pe_sim_r12'), kit/'pe_sim')
        env = os.environ.copy()
        env.update({k:str(kit) for k in ('KIT','CJTAG_KIT','SPDIF_KIT','TDM_KIT','SPACEWIRE_KIT')})
        acc = hidden/'accept.py'
        args = kit/'run_args.txt'
        code = acc.read_text()
        if r == '2A':
            assert OLD_A in code or SPLIT in code
            code = code.replace(OLD_A, str(S/'decoders')).replace(SPLIT,repr(str(S/'decoders')))
        elif r == '2B':
            code = code.replace(OLD_B, str(S/'extra_decoders'))
        assert OLD not in code
        run_args = args.read_text()
        if stage != 'control':
            code, run_args = apply_plan(n, stage, plan, code, run_args)
        diff = change(acc, code, 'hidden/accept.py') + change(args, run_args, 'kit/run_args.txt')
        if n == 'st7789' and stage != 'control':
            val = hidden/'validate.py'
            old = '["git", "-C", accept.DECODERS, "diff", "--stat", "--", "st7789"]'
            assert val.read_text().count(old) == 1
            new = '["diff", "-r", '+repr(str(S/'decsrc/decoders/st7789'))+', os.path.join(accept.DECODERS, "st7789")]'
            diff += change(val, val.read_text().replace(old,new),'hidden/validate.py')
        if mode:
            original = (S/'out'/n/(stage+'.diff')).read_text()
            if diff != original:
                raise ValueError(f'{n} {stage} judge or kit differs from original replay')
            if mode == 'selftest':
                patches = port_fixtures(hidden, n, stage)
                if acc.read_text() != code or args.read_text() != run_args:
                    raise ValueError('Fixture patch changed judge or kit')
                check, expected = ('validate.py', 'VALIDATION OK') if n == 'st7789' else ('selftest.py', 'SELFTEST PASS')
                result = call([sys.executable, check], hidden, env, dst/(stage+'.selftest.log'), expected)
                return dict(patches=patches, **result)
        else:
            (dst/(stage+'.diff')).write_text(diff)
        runs = []
        for seed in (range(1,6) if r.startswith('3') else [None]):
            cmd = [sys.executable, 'accept.py', str(kit)] + ([] if seed is None else [str(seed)])
            log = dst/(stage+('' if seed is None else f'.seed{seed}')+'.log')
            run = call(cmd,hidden,env,log,"ACCEPT PASS")
            runs.append(dict(seed=seed or 1, **run))
            if stage == 'control' and run['result'] != 'pass':
                break
        verdict = next((v for v in runs if v['result']!='pass'),runs[-1])
        res = {k:verdict[k] for k in ('result','exit_status','last_line')}
        if mode == 'verdict':
            return dict(runs=runs, **res)
        res.update(runs=runs,diff=stage+'.diff')
        print(n, stage, res['result'], res['last_line'], flush=True)
        if stage != 'control':
            res['selftest'] = None
            check, expected = ('validate.py','VALIDATION OK') if n == 'st7789' else ('selftest.py','SELFTEST PASS')
            if (hidden/check).exists():
                res['selftest'] = call([sys.executable,check],hidden,env,
                                       dst/(stage+'.selftest.log'),expected)
                print(n, stage, 'selftest', res['selftest']['last_line'],flush=True)
        save(dst/(stage+'.json'), res)
        return res

def replay(root, out, hashes, jobs, only):
    from concurrent.futures import ThreadPoolExecutor
    baseline = S/'out'
    plans = json.loads((HERE/'plans.json').read_text())
    old = {r['name']: r for r in json.loads((baseline/'results.json').read_text())}
    if hashes != json.loads((baseline/'simulators.json').read_text()):
        raise ValueError('Simulator hashes differ from original replay')
    if sha(HERE/'plans.json') != json.loads((baseline/'plan-hashes.json').read_text())['plans.json']:
        raise ValueError('Judge plans changed')
    tasks = [(case, stage) for case in CASES for stage in ('tier1', 'tier2')
             if old[case[2]][stage]['selftest'] is not None]
    rows = [dict(name=c[2], tier=t, before=old[c[2]][t]['selftest']['result']) for c,t in tasks]
    save(out/'inputs.json', dict(simulators=hashes, baseline=sha(baseline/'results.json'),
        plans=sha(HERE/'plans.json'), ports={p.name: sha(p) for p in sorted((HERE/'selftest-ports').glob('*.diff'))}))

    def run(task):
        case, stage = task
        return judge(root, out, case, stage, plans[case[2]], mode)

    with ThreadPoolExecutor(max_workers=jobs) as pool:
        for mode in (['selftest'] if only else ['verdict', 'selftest']):
            for row, result in zip(rows, pool.map(run, tasks)):
                n, stage = row['name'], row['tier']
                row[mode] = result
                if mode == 'verdict':
                    original = old[n][stage]
                    row['unchanged'] = all(original[k] == v for k,v in result.items())
                    if not row['unchanged']:
                        save(out/'comparison.json', rows)
                        raise SystemExit(f'STOP: {n} {stage} verdict changed')
            save(out/'comparison.json', rows)
            print(mode, len(rows), 'completed', flush=True)
    failed = [r for r in rows if r['selftest']['result'] != 'pass']
    for r in failed:
        print(r['name'], r['tier'], r['selftest']['last_line'])
    if failed:
        raise SystemExit('STOP: inspect failed self-tests')


def main():
    global S
    a = argparse.ArgumentParser(description=__doc__)
    a.add_argument('--root',type=Path,required=True)
    a.add_argument('--out',type=Path,required=True)
    a.add_argument('--control-only',action='store_true')
    a.add_argument('--plan-only',action='store_true',help='prepare decisions and check patches without simulation')
    a.add_argument('--jobs',type=int,default=6)
    a.add_argument('--reuse-controls',action='store_true',help='resume with verified controls from this output')
    a.add_argument('--work', type=Path, default=S, help='work area with frozen out/, simulators and decoders')
    m = a.add_mutually_exclusive_group()
    m.add_argument('--selftest-only', action='store_true', help='run ported fixtures only')
    m.add_argument('--compare', action='store_true', help='compare all tier verdicts, then run ported fixtures')
    args = a.parse_args()
    S = args.work.resolve()
    root, out = args.root.resolve(), args.out.resolve()
    if args.compare or args.selftest_only:
        if args.control_only or args.plan_only or args.reuse_controls:
            a.error('replay modes require a fresh output and do not run controls')
        out.mkdir(parents=True, exist_ok=False)
        return replay(root, out, prepare(), args.jobs, args.selftest_only)
    out.mkdir(parents=True,exist_ok=True)
    hashes = prepare()
    if args.plan_only:
        prepare_plans(root,out)
        return
    if args.reuse_controls:
        assert json.loads((out/'simulators.json').read_text()) == hashes
        controls = json.loads((out/'controls.json').read_text())
        assert all(controls[n]['result']=='pass' for r,f,n in CASES)
        tiers(root,out,controls,args.jobs)
        return
    save(out/'simulators.json',hashes)
    controls = {}
    for case in CASES:
        n = case[2]
        controls[n] = judge(root,out,case,'control')
        save(out/'controls.json', controls)
        if controls[n]['result'] != 'pass':
            raise SystemExit(f"Control stopped on {n}, see {out/n}")
    if not args.control_only:
        tiers(root,out,controls,args.jobs)


def apply_plan(n, stage, plan, code, run_args):
    sets = {'NS':'25'} if n=='st7789' else {'CLOCK_HZ':'40_000_000'}
    for k in ('common',stage):
        sets.update(plan[k])
        for a,b in plan['literals'].get(k,[]):
            if code.count(a) != 1:
                raise ValueError((n,stage,a,code.count(a)))
            code = code.replace(a,b)
    for key,value in sets.items():
        pattern = '^'+re.escape(key)+r' = [^\n]+$'
        code,count = re.subn(pattern,lambda m: key+' = '+value,code,flags=re.MULTILINE)
        if count != 1:
            raise ValueError((n,stage,key,count))
    if stage == 'tier2' and plan['config']:
        k,a,b = plan['config']
        assert run_args.count(f'{k}={a},') == 1
        run_args = run_args.replace(f'{k}={a},',f'{k}={b},')
    compile(code,n+'/accept.py','exec')
    return code,run_args

def description(p):
    if not p['possible']:
        return None
    if not p['config']:
        return 'unchanged'
    key,before,after = p['config']
    return f'{key} {before} to {after}' + (' (rounded, unchanged)' if before==after else '')

def prepare_plans(root,out):
    plans=json.loads((HERE/'plans.json').read_text())
    assert list(plans)==[n for _,_,n in CASES]
    for r,folder,n in CASES:
        d=out/n
        d.mkdir(exist_ok=True)
        src=root/'flex'/folder/n
        kit=src/('full' if r=='1' else 'handin')
        notes=(kit/'notes.md').read_text().splitlines()
        p=plans[n]
        record = [f'# {n} | Round {r}', '',
            f'Control at {clock(n)} MHz. Both tiers use 40 MHz (25 ns per cycle).',
            'The rate multiplier is 40/'+str(clock(n))+'. A period in cycles therefore stays constant for the scaled rate. '
            'Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. '
            'Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.',
            '', '## Tier 1 | '+p['rate1'],'',p['wire'],'',p['limits'],'',
            'No argument or instruction changes.', '',
            '## Tier 2 | '+p['rate2'],'',
            ('Run with '+description(p)+'.' if p['possible'] else 'Not possible.'),'',p['configuration'],'',
            'The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. '
            'No instruction or payload edits. No tuning.','', '### Programmer evidence','']
        for i in p['notes']:
            record += [f'> notes.md L{i}  ', '> '+notes[i-1], '']
        record+=['## Exact replacements in accept.py','',
                 'Decoder paths follow the original replay scripts. See the generated diffs for the paths.',
                 'The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.','']
        if n=='st7789':
            record+=['The validation-only decoder integrity check uses diff -r against the pinned source because Git operations are forbidden. No waveform or verdict change.','']
        for stage in ('tier1','tier2'):
            if stage=='tier2' and not p['possible']:
                continue
            code=(src/'hidden/accept.py').read_text()
            args=(kit/'run_args.txt').read_text()
            new,argv=apply_plan(n,stage,p,code,args)
            record += ['### '+stage,'','```diff']
            for old,edited in ((code,new),(args,argv)):
                record.extend(difflib.unified_diff(old.splitlines(),edited.splitlines(),n=0,lineterm=''))
            record+=['```','']
        target=d/'plan.md'
        content='\n'.join(record)
        if target.exists() and target.read_text()!=content:
            raise SystemExit(f'Existing plan differs: {target}')
        if not target.exists():
            target.write_text(content)
    manifest={n:sha(out/n/'plan.md') for _,_,n in CASES}
    manifest['plans.json']=sha(HERE/'plans.json')
    save(out/'plan-hashes.json',manifest)
    return plans

def tiers(root,out,controls,jobs):
    from concurrent.futures import ThreadPoolExecutor
    plans=prepare_plans(root,out)
    def run_case(case):
        r,folder,n=case
        p=plans[n]
        t1=dict(rate=p['rate1'],**judge(root,out,case,'tier1',p))
        t2=dict(possible=p['possible'],change=description(p),rate=p['rate2'],
                why_not=None if p['possible'] else p['configuration'])
        if p['possible']:
            t2.update(judge(root,out,case,'tier2',p))
        else:
            t2.update(result='not possible',last_line=None,exit_status=None,selftest=None,runs=[],diff=None)
        verdict=('fail' if t1['result']!='pass' else 'pass at the required rate'
                 if t2['result']=='pass' else 'pass at a scaled rate only')
        row=dict(name=n,round=r,original_clock=clock(n)*1_000_000,original_clock_mhz=clock(n),
                 control=controls[n],tier1=t1,tier2=t2,**{'class':verdict})
        save(out/n/'result.json',row)
        return row
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        rows=list(pool.map(run_case,CASES))
    save(out/'results.json',rows)

if __name__ == "__main__":
    main()
