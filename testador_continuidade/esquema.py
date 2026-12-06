import schemdraw, schemdraw.elements as elm
from schemdraw.segments import Segment, SegmentCircle, SegmentText

class Buzzer(elm.Element2Term):
    def __init__(self, **kw):
        super().__init__(**kw)
        r=0.45
        self.segments.append(Segment([(0,0),(0.05,0),(0.05,0)]))
        self.segments.append(SegmentCircle((r+0.05,0), r))
        self.segments.append(SegmentText((r+0.05,0),'BZ',fontsize=9,rotation=0,rotation_mode='anchor'))
        self.segments.append(Segment([(2*r+0.1,0)]))

schemdraw.config(fontsize=11)
d = schemdraw.Drawing(show=False)
d.config(unit=2.5)
TOP=6.5
# bateria
d += elm.Ground().at((0,0))
d += (bt:=elm.Battery().up().at((0,0)).to((0,3)).label(['BT1','2× AAA','3 V'],loc='bottom').reverse())
d += elm.Line().up().to((0,TOP))
d += elm.Line().right().to((12,TOP))
d += elm.Label().at((0.3,TOP+0.4)).label('+3 V',halign='left')
d += elm.Label().at((-0.45,2.0)).label('+',fontsize=14)

# pontas e componente testado
d += elm.Dot().at((3,TOP))
d += elm.Line().down().at((3,TOP)).to((3,5.3))
d += elm.Dot(open=True).at((3,5.3)).label('PONTA + (vermelha)',loc='right',ofst=0.15)
d += elm.Resistor().down().at((3,5.0)).to((3,3.0)).color('gray').linestyle(':').label('componente\ntestado',loc='bottom',color='gray')
d += elm.Dot(open=True).at((3,2.7)).label('PONTA − (preta)',loc='right',ofst=0.15)
d += elm.Line().down().at((3,2.7)).to((3,1.5))
d += elm.Dot().at((3,1.5)).label('P',loc='left',ofst=0.15)

# divisor de base
d += elm.Resistor().right().at((3,1.5)).to((6.5,1.5)).label('R3\n1 kΩ')
d += elm.Dot().at((6.5,1.5))
d += elm.Resistor().down().at((6.5,1.5)).to((6.5,-1.5)).label('R4\n470 Ω',loc='bottom')
d += elm.Ground().at((6.5,-1.5))
d += (q:=elm.BjtNpn(circle=True).theta(0).anchor('base').at((8,1.5)).label('Q1\nBC547',loc='right'))
d += elm.Line().right().at((6.5,1.5)).to(q.base)
d += elm.Line().down().at(q.emitter).to((q.emitter[0],-1.5))
d += elm.Ground().at((q.emitter[0],-1.5))
cx=q.collector[0]
d += elm.Line().up().at(q.collector).to((cx,3.3))
d += elm.Dot().at((cx,3.3))
# buzzer
d += elm.Dot().at((cx,TOP))
d += Buzzer().down().at((cx,TOP)).to((cx,3.3)).label('BZ1\nativo 3 V',loc='bottom')
d += elm.Label().at((cx-0.3,TOP-0.55)).label('+',fontsize=12)
# LED + R5
d += elm.Resistor().down().at((12,TOP)).to((12,4.9)).label('R5\n100 Ω',loc='bottom')
d += elm.LED().down().at((12,4.9)).to((12,3.3)).label('LED1',loc='bottom')
d += elm.Line().left().at((12,3.3)).to((cx,3.3))

# ramo do VU
d += elm.Resistor().down().at((3,1.5)).to((3,-0.5)).label('R2\n4,7 kΩ',loc='bottom')
d += elm.Potentiometer().down().at((3,-0.5)).to((3,-3)).label('RV1\n22 kΩ\n(calibração)',loc='bottom')
d += elm.Dot().at((3,-3.3))
d += elm.Line().down().at((3,-3)).to((3,-3.3))
d += elm.MeterA().down().at((3,-3.3)).to((3,-6)).label('VU-meter\n≈225 Ω',loc='top')
d += elm.Dot().at((3,-6))
d += elm.Label().at((3.35,-3.75)).label('+',fontsize=12)
d += elm.Ground().at((3,-6))
d += elm.Line().right().at((3,-3.3)).to((6.5,-3.3))
d += elm.Line().right().at((3,-6)).to((6.5,-6))
d += elm.Dot().at((5,-3.3)); d += elm.Dot().at((5,-6))
d += elm.Diode().down().at((5,-3.3)).to((5,-6)).label('D1',loc='top')
d += elm.Diode().up().at((6.5,-6)).to((6.5,-3.3)).label('D2',loc='bottom')

d += elm.Label().at((5.75,-6.6)).label('1N4148',fontsize=10)
d += elm.Label().at((6,-8)).label('Testador de continuidade — 2× AAA, buzzer, LED e VU-meter',fontsize=13)
import sys
d.save(sys.argv[1], dpi=200)
