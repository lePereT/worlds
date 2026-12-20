"""Contributed arithmetic. No access to the protocol or its representation."""
import sys

for text in sys.stdin:
    q, r = divmod(int(text), 2)
    print(f"{q},{r}")
