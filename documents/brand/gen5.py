IND="#2B2D6E"; TEAL="#14B8A6"; AMB="#F59E0B"
def runs(idx,f):
    return "".join(f(i,i) for i in idx)  # one cut per crossing: with wide spacing the strand shows between crossings
    out=[];i=0
    while i<len(idx):
        j=i
        while j+1<len(idx) and idx[j+1]==idx[j]+1: j+=1
        out.append(f(idx[i],idx[j])); i=j+1
    return "".join(out)
def make(fn,S=600,w=96,gap=12,mono=False):
    n=3; cs=[140,300,460]; ov=40
    a=cs[0]-w/2-gap-ov; b=cs[-1]+w/2+gap+ov
    over={(0,0):'f',(0,1):'F',(0,2):'f',   # bar over everything; F = fused
          (1,0):'f',(1,1):'p',(1,2):'f',   # stem over the middle row
          (2,0):'p',(2,1):'f',(2,2):'p'}   # stem dives under the last row
    c=lambda x:"currentColor" if mono else x
    wcol=[c(TEAL),c(IND),c(TEAL)]; fcol=[c(IND),c(AMB),c(AMB)]
    wspan=[(a,b),(cs[0],b),(a,b)]          # stem starts inside the bar: no tip above
    R=lambda x,y,W,H,f,r=None:f'<rect x="{x}" y="{y}" width="{W}" height="{H}" rx="{min(W,H)/2 if r is None else r}" fill="{f}"/>'
    full=f'<rect width="{S}" height="{S}" fill="#fff"/>'
    o=[]
    for k,x in enumerate(cs):
        cuts=runs([r for r in range(n) if over[(r,k)]=='f'],lambda s,e:R(x-w/2-2,cs[s]-w/2-gap,w+4,cs[e]-cs[s]+w+2*gap,"#000",0))
        s0,e0=wspan[k]
        o.append(f'<mask id="p{k}" maskUnits="userSpaceOnUse" x="0" y="0" width="{S}" height="{S}">{full}{cuts}</mask><g mask="url(#p{k})">{R(x-w/2,s0,w,e0-s0,wcol[k])}</g>')
    for r,y in enumerate(cs):
        cuts=runs([k for k in range(n) if over[(r,k)]=='p'],lambda s,e:R(cs[s]-w/2-gap,y-w/2-2,cs[e]-cs[s]+w+2*gap,w+4,"#000",0))
        o.append(f'<mask id="f{r}" maskUnits="userSpaceOnUse" x="0" y="0" width="{S}" height="{S}">{full}{cuts}</mask><g mask="url(#f{r})">{R(a,y-w/2,b-a,w,fcol[r])}</g>')
    open(fn,"w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {S} {S}">{"".join(o)}</svg>\n')
make("trama-logo-3x3.svg"); make("trama-logo-3x3-mono.svg",mono=True)
