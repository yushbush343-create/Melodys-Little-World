#!/usr/bin/env python3
"""Strictly validate the exact inherited Atelier model shard, not a green sum."""
import re,sys
from pathlib import Path

def expected_models(spec):
    if not re.fullmatch(r'(0|[1-9][0-9]*)/[1-9][0-9]*',spec):raise ValueError('Malformed Atelier shard')
    index,count=map(int,spec.split('/'))
    if not 1<=count<=60 or not 0<=index<count:raise ValueError('Atelier shard outside 60-model roster')
    return [f'atelier_{i+1:02d}' for i in range(index,60,count)]

def confirm(spec,lines):
    expected=expected_models(spec)
    markers=[]
    results=[]
    for line in lines:
        if line.startswith('ATELIER_MODEL '):
            m=re.fullmatch(r'ATELIER_MODEL id=(atelier_[0-9]{2}) passed=true',line)
            if not m:raise ValueError('Unsuccessful or malformed Atelier model marker: '+line)
            markers.append(m[1])
        if line.startswith('ATELIER_MODELS_RESULT '):results.append(line)
        if re.match(r'^(FAIL(?:[: ]|$)|ERROR:|SCRIPT ERROR)',line):raise ValueError('Actual Atelier test failure: '+line)
    if markers!=expected:raise ValueError(f'Incomplete, repeated, unordered or foreign Atelier identities: {markers!r}, expected {expected!r}')
    n=len(expected)
    pattern=rf'ATELIER_MODELS_RESULT checks=[1-9][0-9]* failed=0 completed={n} requested={n} shard={re.escape(spec)}'
    if len(results)!=1 or not re.fullmatch(pattern,results[0]):raise ValueError('Incorrect or missing complete Atelier shard result')

if __name__=='__main__':
    try:confirm(sys.argv[1],Path(sys.argv[2]).read_text().splitlines())
    except (ValueError,OSError,IndexError) as e:sys.exit(f'Atelier release shard failed: {e}')
