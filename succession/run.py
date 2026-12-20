#!/usr/bin/env python3
"""Reproduce the succession trials. No network, build tools or external fixtures."""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
sys.path.insert(0,str(Path(__file__).resolve().parent/'tests'))
from establishment import build
from traces import exercise
from erase import trial, delayed
from lab import LUA, isolated

if not __debug__:
    raise SystemExit("Run Python with assertions enabled")
print("Receiver",Path(LUA).name)
publications = build()
exercise(publications)
trial(publications)
print("Reopening private choice until an offer is known")
late = build(True)
exercise(late,True)
delayed(late,publications)
for line in isolated('history',['compare']):
    print(line)
print("PASS")
