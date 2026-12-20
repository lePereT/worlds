"""Trusted harness. Producers, checker, receiver and comparator are separate."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile
from contextlib import contextmanager

ROOT = Path(__file__).resolve().parent.parent
LUA = os.getenv('LUA', 'texlua')
GEOMETRY = 'geometry data relation support'.split()


@contextmanager
def stage():
    with tempfile.TemporaryDirectory(dir=ROOT, prefix='.trial-') as path:
        yield Path(path)
    assert not Path(path).exists()


def invoke(path, args, lines):
    cmd = [str(a) for a in args]
    env = {'PATH': os.environ['PATH'], 'LC_ALL': 'C', 'HOME': str(path)}
    proc = subprocess.run(cmd, cwd=path, text=True, input=''.join(x+'\n' for x in lines),
                          env=env, capture_output=True, close_fds=True)
    if proc.returncode:
        raise RuntimeError((proc.stdout[-800:], proc.stderr[-800:]))
    return proc.stdout.splitlines(), proc.stderr.splitlines()


def contribute(name, lines):
    with stage() as path:
        shutil.copy(ROOT/'contributors'/name, path)
        cmd = [sys.executable, '-I', name] if name.endswith('.py') else [LUA, name]
        values, _ = invoke(path, cmd, lines)
        assert len(values) == len(lines)
        return values


def isolated(phase, lines):
    if phase == 'establish':
        app, deps = ['form', 'number', 'permission'], ['data','relation']
    else:
        assert phase in ('receiver','history')
        app, deps = ['service' if phase=='receiver' else 'history', 'extent'], GEOMETRY
    with stage() as path:
        shutil.copy(ROOT/'tests/run.lua', path)
        for name in app:
            base=phase if phase!='history' else ('tests' if name=='history' else 'receiver')
            shutil.copy(ROOT/base/(name+'.lua'), path)
        (path/'worlds').mkdir()
        for name in deps:
            shutil.copy(ROOT.parent/'src'/'worlds'/(name+'.lua'), path/'worlds')
        allowed = app + ['worlds.' + x for x in deps]
        if phase=='establish':
            shutil.copy(ROOT.parent/'src/worlds.lua',path)
            allowed.append('worlds')
        files = {x.replace('.', '/')+'.lua' for x in allowed} | {'run.lua'}
        assert {str(x.relative_to(path)) for x in path.rglob('*') if x.is_file()} == files
        values, log = invoke(path, [LUA, 'run.lua', app[0], *allowed], lines)
        assert len(values) == len(lines), (len(values), len(lines))
        assert sorted(log) == sorted(allowed), log
        print(phase, 'imports verified:', ', '.join(sorted(log)))
        return values
