"""Machines de tests selon les suites demandées dans cible.txt. Usage : matrice.py <suites séparées par des virgules>"""
import json,sys
def m(nom,suite,n,np,parts): return dict(nom=nom,suite=suite,n=n,np=np,parts=" ".join(map(str,parts)))
G={"core":[m("core","core",2,2,[0,1])],"cpu":[m("cpu","cpu",4,4,range(4))],"onnx":[m("onnx","onnx",4,4,range(4))],"quant":[m("quant","quant",1,1,[0])],"cpp":[m("cpp-core","cpp",2,1,[0]),m("cpp-cpu","cpp",2,1,[1])],
 "export":[m("autres","autres",1,1,[0]),m("lourd","lourd",1,1,[0])]+[m("ops-"+"abcdefgh"[i],"ops",24,3,range(3*i,3*i+3)) for i in range(8)]+[m("exp-"+"abcd"[i],"exp",8,2,[2*i,2*i+1]) for i in range(4)],
 "zoo":[m("zoo-reste","zooreste",1,1,[0]),m("zoo","zoo",2,1,[0,1])],"geants":[m("geants-a","geants",4,1,[0,1]),m("geants-b","geants",4,1,[2,3])]}
s=[x.strip() for x in sys.argv[1].split(",") if x.strip()]
if "tout" in s: s=list(G)
if "habituelles" in s: s=[k for k in G if k!="geants"]
bad=[x for x in s if x not in G]
if bad or not s: sys.exit(f"suites inconnues : {bad}")
print("matrice="+json.dumps({"include":[x for k in s for x in G[k]]}))
