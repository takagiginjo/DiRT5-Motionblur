import pathlib, re, csv, sys
root=pathlib.Path(sys.argv[1]); rows=[]
for p in root.rglob('*.asm'):
    t=p.read_text(encoding='utf-8',errors='replace')
    def count(pattern): return len(re.findall(pattern,t,re.I|re.M))
    loads=count(r'\bcall\b[^\n]*@dx\.op\.(?:textureLoad|sample(?:Level|Bias|Grad)?|textureGather)\.')
    mins=count(r'\bcall\b[^\n]*@dx\.op\.binary\.[^(]+\(i32 (?:35|36),')
    roots=count(r'\bcall\b[^\n]*@dx\.op\.unary\.[^(]+\(i32 (?:24|25),')
    div=count(r'\bfdiv\b')
    name=bool(re.search(r'\b(?:casfilter|cassharpen|contrastadaptive|sharpen\w*|fidelityfx)\b',t,re.I))
    score=20*name+4*(4<=loads<=20)+3*(mins>=4)+4*(roots>0)+2*(div>0)+2*(loads>=5 and mins>=4 and roots>0)
    rows.append((score,p.name,loads,mins,roots,div,int(name)))
rows.sort(reverse=True)
with (root/'CAS-candidates.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['heuristic_score','shader','texture_calls','min_max','sqrt_rsqrt','division','name_hint']);w.writerows(rows)
print(f'Ranked {len(rows)} shaders; heuristic only. Inspect high scoring assembly and actual pass bindings.')
