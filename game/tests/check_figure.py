"""Confirm personal model geometry is the character subtree, not just similarly named.
Usage: python tests/check_figure.py path/to/source.glb assets/local/my_melody.glb
"""
from pathlib import Path
import hashlib
import json
import struct
import sys

def load(path):
    blob = Path(path).read_bytes()
    assert blob[:4] == b'glTF' and struct.unpack_from('<I', blob, 8)[0] == len(blob)
    size = struct.unpack_from('<I', blob, 12)[0]
    assert blob[16:20] == b'JSON' and blob[24+size:28+size] == b'BIN\x00'
    return json.loads(blob[20:20+size]), blob[28+size:], hashlib.sha256(blob).hexdigest()

def descendants(j, idx):
    ordered = []
    todo = [idx]
    while todo:
        i = todo.pop()
        assert i not in ordered, 'node referenced twice'
        ordered.append(i)
        todo.extend(reversed(j['nodes'][i].get('children', [])))
    return ordered

def signature(j, buf, indices):
    rows = []
    for i in indices:
        n = j['nodes'][i]
        geom = []
        if 'mesh' in n:
            for prim in j['meshes'][n['mesh']]['primitives']:
                groups = dict(prim['attributes'])
                if 'indices' in prim:
                    groups['@indices'] = prim['indices']
                for name, idx in sorted(groups.items()):
                    a = j['accessors'][idx]
                    v = j['bufferViews'][a['bufferView']]
                    start = v.get('byteOffset',0) + a.get('byteOffset',0)
                    width = {5120:1,5121:1,5122:2,5123:2,5125:4,5126:4}[a['componentType']] * {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
                    stride = v.get('byteStride',width)
                    chunks = buf[start:start+a['count']*width] if stride==width else b''.join(buf[start+k*stride:start+k*stride+width] for k in range(a['count']))
                    assert len(chunks)==a['count']*width
                    geom.append((name, a['componentType'], a['type'], a['count'], hashlib.sha256(chunks).hexdigest()))
        rows.append((n['name'],tuple(j['nodes'][x]['name'] for x in n.get('children',[])),
                     tuple((k,str(n[k])) for k in ('rotation','scale','translation','matrix') if k in n), tuple(geom)))
    return rows

def main():
    source, source_buf, sha = load(sys.argv[1])
    fig, fig_buf, _ = load(sys.argv[2])
    assert sha == 'da5ea0d42b23b13b4d02260bd9d6094d997fcce0e1ad93a2ecb059060659994a', 'not the approved V4 source'
    root, = (i for i,n in enumerate(source['nodes']) if n['name'] == 'My_Melody')
    scene, = fig['scenes']
    actor, = scene['nodes']
    s, f = descendants(source,root), descendants(fig,actor)
    assert len(f)==len(fig['nodes']), 'leftover hidden nodes'
    assert {fig['nodes'][i]['mesh'] for i in f if 'mesh' in fig['nodes'][i]} == set(range(len(fig['meshes']))), 'leftover hidden meshes'
    assert signature(source,source_buf,s) == signature(fig,fig_buf,f), 'character tree or geometry differs'
    assert all(ch['target']['node'] in f for anim in fig.get('animations',[]) for ch in anim['channels'])
    print(f'FIGURE_QA_OK: 1 root; {len(f)} of {len(source["nodes"])} source nodes; {len(fig["meshes"])} distinct meshes; every primitive attribute/index byte matches source subtree')
if __name__=='__main__':
    main()
