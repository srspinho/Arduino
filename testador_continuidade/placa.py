import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle, FancyBboxPatch, Polygon
import sys
W,H=16,14   # furos: colunas 0..15, linhas 0..13

# ---------- netlist geométrica ----------
# trilhas/jumpers do lado da solda: listas de pontos (col,lin)
traces = {
 'V+':  [[(0,1),(15,1)]],
 'GND': [[(0,12),(15,12)]],
 'C':   [[(9,4),(9,7)], [(9,6),(13,6)]],
 'L':   [[(13,4),(13,5)]],
 'B':   [[(10,7),(10,8),(6,8)]],
 'E':   [[(11,7),(11,12)]],
 'P':   [[(0,8),(2,8)], [(1,8),(1,9)]],
 'X':   [[(5,9),(5,10),(6,10)]],
 'M':   [[(4,10),(0,10)]],
}
netcol={'V+':'#d62728','GND':'#333333','C':'#1f77b4','L':'#9467bd','B':'#2ca02c',
        'E':'#333333','P':'#ff7f0e','X':'#8c564b','M':'#e377c2'}
pads = {  # fios para fora da placa
 (0,1):('PONTA +','#d62728'), (0,8):('PONTA −','#222'),
 (0,10):('VU +','#e377c2'), (0,12):('VU −','#222'),
 (15,1):('BAT + (3 V)','#d62728'), (15,12):('BAT −','#222'),
}

def board(ax, mirror=False, title=''):
    X=(lambda c: W-1-c) if mirror else (lambda c: c)
    Y=lambda r: H-1-r
    ax.add_patch(FancyBboxPatch((-1.3,-0.8),W+1.6,H+0.9,boxstyle='round,pad=0,rounding_size=0.3',
                 fc='#e9cf9a' if not mirror else '#d9b97a',ec='#8a6d3b',lw=2))
    for c in range(W):
        for r in range(H):
            ax.add_patch(Circle((X(c),Y(r)),0.30,fc='#c98b3a' if mirror else '#e9cf9a',ec='#9a6a2a',lw=1))
            ax.add_patch(Circle((X(c),Y(r)),0.12,fc='white',ec='none'))
    # coordenadas
    for c in range(W):
        ax.text(X(c),H-0.55,chr(65+c),ha='center',va='bottom',fontsize=8,color='#6b5228')
    for r in range(H):
        ax.text(-0.85 if not mirror else W-0.15,Y(r),str(r+1),ha='center',va='center',fontsize=8,color='#6b5228')
    ax.set_title(title,fontsize=14,pad=14)
    return X,Y

def seg(ax,X,Y,pts,**kw):
    ax.plot([X(p[0]) for p in pts],[Y(p[1]) for p in pts],solid_capstyle='round',**kw)

def resistor(ax,X,Y,a,b,label,bands):
    seg(ax,X,Y,[a,b],color='#9a9a9a',lw=2.5,zorder=3)
    (x1,y1),(x2,y2)=(X(a[0]),Y(a[1])),(X(b[0]),Y(b[1]))
    mx,my=(x1+x2)/2,(y1+y2)/2; horiz=abs(y1-y2)<1e-6
    w,h=(1.9,0.62) if horiz else (0.62,1.9)
    ax.add_patch(FancyBboxPatch((mx-w/2,my-h/2),w,h,boxstyle='round,pad=0,rounding_size=0.25',fc='#e8d8b0',ec='#7a6a4a',lw=1.2,zorder=4))
    for i,bc in enumerate(bands):
        o=-0.55+i*0.33
        if horiz: ax.add_patch(Rectangle((mx+o-0.07,my-h/2),0.14,h,fc=bc,ec='none',zorder=5))
        else:     ax.add_patch(Rectangle((mx-w/2,my-o-0.07),w,0.14,fc=bc,ec='none',zorder=5))
    if horiz: ax.text(mx,my+0.55,label,ha='center',va='bottom',fontsize=9,zorder=6,fontweight='bold')
    else: ax.text(mx+0.45,my,label,ha='left',va='center',fontsize=9,zorder=6,fontweight='bold')
    for p in (a,b): ax.add_patch(Circle((X(p[0]),Y(p[1])),0.13,fc='#555',zorder=6))

def pin(ax,X,Y,p): ax.add_patch(Circle((X(p[0]),Y(p[1])),0.13,fc='#555',zorder=8))

def components(ax,X,Y):
    # cores: marrom 1, preto 0, vermelho 2, laranja 3(x1k), amarelo 4, violeta 7
    BR,BK,RD,OR,YE,VI='#7b3f00','#111','#d00','#f80','#fd0','#8a2be2'
    resistor(ax,X,Y,(2,8),(6,8),'R3 1k',[BR,BK,RD])
    resistor(ax,X,Y,(8,8),(8,12),'R4 470',[YE,VI,BR])
    resistor(ax,X,Y,(1,9),(5,9),'R2 4k7',[YE,VI,RD])
    resistor(ax,X,Y,(13,1),(13,4),'R5 100',[BR,BK,BR])
    # buzzer
    ax.add_patch(Circle((X(9),Y(2.5)),2.35,fc='#1a1a1a',ec='#000',zorder=7,alpha=0.92))
    ax.add_patch(Circle((X(9),Y(2.5)),0.35,fc='#444',ec='#777',zorder=8))
    ax.text(X(9)+1.05,Y(2.5),'BZ1',color='white',ha='center',va='center',fontsize=10,fontweight='bold',zorder=9)
    ax.text(X(9)+0.6,Y(1)-0.55,'+',color='#ff5050',ha='center',va='center',fontsize=14,fontweight='bold',zorder=9)
    pin(ax,X,Y,(9,1)); pin(ax,X,Y,(9,4))
    # LED (ânodo em F6 = (13,5), cátodo (13,6))
    cx,cy=X(13),Y(5.5)
    ax.add_patch(Circle((cx,cy),0.75,fc='#ff4040',ec='#900',zorder=7,alpha=0.9))
    ax.plot([cx-0.75,cx+0.75],[cy-0.45,cy-0.45],color='#900',lw=2,zorder=8)  # chanfro = cátodo
    ax.text(cx+0.95,cy,'LED1\n(chanfro = K)',ha='left',va='center',fontsize=8,fontweight='bold',zorder=9)
    pin(ax,X,Y,(13,5)); pin(ax,X,Y,(13,6))
    # Q1 TO-92: C (9,7) B (10,7) E (11,7), face plana para baixo
    xs=[X(9),X(11)]; x0,x1=min(xs)-0.45,max(xs)+0.45; yt=Y(7)+0.7; yb=Y(7)-0.35
    ax.add_patch(Polygon([(x0,yb),(x1,yb),(x1,yt-0.2),(X(10),yt+0.15),(x0,yt-0.2)],closed=True,fc='#222',ec='#000',zorder=7))
    ax.text(X(10),Y(7)+0.35,'Q1 BC547',color='white',ha='center',va='center',fontsize=7.5,fontweight='bold',zorder=9)
    for c,l in ((9,'C'),(10,'B'),(11,'E')):
        pin(ax,X,Y,(c,7)); ax.text(X(c),Y(7)-0.6,l,ha='center',va='top',fontsize=8,fontweight='bold',zorder=9)
    ax.text(X(10),Y(7)-1.05,'face plana p/ baixo',ha='center',va='top',fontsize=7,zorder=9)
    # trimpot (4,10) (5,10) (6,10)
    ax.add_patch(Rectangle((X(4)-0.5,Y(10)-0.5),2.0*abs(X(6)-X(4))/2+1.0,1.0*1.0+0.0,fc='#2a5bd7',ec='#123',zorder=7))
    ax.add_patch(Circle((X(5),Y(10)+0.05),0.33,fc='#ddd',ec='#555',zorder=8))
    ax.plot([X(5)-0.22,X(5)+0.22],[Y(10)+0.05,Y(10)+0.05],color='#333',lw=1.5,zorder=9)
    ax.text(X(5),Y(10)-0.75,'RV1 22k',ha='center',va='top',fontsize=9,fontweight='bold',zorder=9)
    for c in (4,5,6): pin(ax,X,Y,(c,10))

def wires_out(ax,X,Y,mirror):
    for (c,r),(lab,col) in pads.items():
        x,y=X(c),Y(r)
        left = (x < W/2)
        dx=-1.9 if left else 1.9
        ax.plot([x,x+dx*1.0],[y,y],color=col,lw=3,zorder=9,solid_capstyle='round')
        ax.text(x+dx*1.08,y,lab,ha='right' if left else 'left',va='center',fontsize=9,fontweight='bold',color=col if col!='#222' else '#000')
        ax.add_patch(Circle((x,y),0.16,fc=col,zorder=10))

fig,axs=plt.subplots(1,2,figsize=(22,9.6))
X,Y=board(axs[0],False,'Lado dos componentes (vista de cima)')
for net,ts in traces.items():   # trilhas por baixo, mostradas fantasma
    for t in ts: seg(axs[0],X,Y,t,color=netcol[net],lw=5,alpha=0.22,zorder=2)
components(axs[0],X,Y); wires_out(axs[0],X,Y,False)

X2,Y2=board(axs[1],True,'Lado da solda (vista de baixo — espelhada)')
for net,ts in traces.items():
    for t in ts:
        seg(axs[1],X2,Y2,t,color='#b8b8b8',lw=7,zorder=3)
        seg(axs[1],X2,Y2,t,color=netcol[net],lw=3,zorder=4)
# pontos de solda de todos os terminais
allpins=[(2,8),(6,8),(8,8),(8,12),(1,9),(5,9),(13,1),(13,4),(9,1),(9,4),(13,5),(13,6),(9,7),(10,7),(11,7),(4,10),(5,10),(6,10)]+list(pads)
for c,r in allpins: axs[1].add_patch(Circle((X2(c),Y2(r)),0.27,fc='#c0c0c0',ec='#666',zorder=5))
for (c,r),(lab,col) in pads.items():
    axs[1].text(X2(c),Y2(r)+0.42,lab,ha='center',va='bottom',fontsize=7.5,fontweight='bold',zorder=6,
                bbox=dict(fc='white',ec='none',alpha=0.7,pad=0.5))
for t,txt in [((9,5.2),'BZ−'),((11.2,10),'E'),((10.2,8.4),'B'),((3,7.5),'P'),((1.7,10.4),'M'),((6.8,5.6),'C')]:
    pass
for ax in axs:
    ax.set_xlim(-5.0,W+3.8); ax.set_ylim(-1.6,H+0.8); ax.set_aspect('equal'); ax.axis('off')

leg=[('V+ (3 V)','#d62728'),('GND','#333333'),('Coletor Q1','#1f77b4'),('Base Q1','#2ca02c'),
     ('Nó P (ponta −)','#ff7f0e'),('R5→LED','#9467bd'),('R2→RV1','#8c564b'),('RV1→VU +','#e377c2')]
for i,(l,c) in enumerate(leg):
    fig.text(0.53+0.055*i*1.6/1.6*1.0,0.06,'',)
from matplotlib.lines import Line2D
fig.legend([Line2D([0],[0],color=c,lw=4) for _,c in leg],[l for l,_ in leg],loc='lower center',ncol=8,fontsize=10,frameon=False,bbox_to_anchor=(0.5,0.02))
fig.text(0.5,0.955,'Testador de continuidade — montagem em placa perfurada (16 × 14 furos, passo 2,54 mm)',ha='center',fontsize=16,fontweight='bold')
fig.text(0.5,0.085,'Trilhas = fio nu / ponte de solda pelo lado de baixo.  D1 e D2 (1N4148, antiparalelo) soldados direto nos terminais do VU-meter.  '
         'Ajuste RV1 com as pontas encostadas.',ha='center',fontsize=10.5,style='italic')
plt.subplots_adjust(left=0.01,right=0.99,top=0.92,bottom=0.11,wspace=0.05)
fig.savefig(sys.argv[1],dpi=110)
