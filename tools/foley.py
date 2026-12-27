"""Rebuild mono game cues with numpy and scipy. Run at project root."""
import numpy as np
from scipy import signal as sig
from scipy.io.wavfile import write
rng=np.random.default_rng(113)
sr=32000
t=np.arange(4*sr)/sr
def ring(hz,d,f=0,s=.025):
 return np.sin(6.283*(t*hz+f*s*(1-np.exp(-t/s))))*np.exp(-t/d)
def noise(hz,d,lo=30):
 a=sig.sosfilt(sig.butter(3,[lo,hz],fs=sr,btype='bandpass',output='sos'),rng.normal(size=len(t)))
 return a/a.std()*np.exp(-t/d)
def delay(a,dt):
 return np.r_[np.zeros(int(dt*sr)),a][:len(a)]
def save(name,a,dur,echo=.15):
 ir=noise(4900,.33)
 a=a+sig.fftconvolve(a,delay(ir,.035))[:len(a)]*(echo/70)+delay(a,.086)*echo*.8
 a=a[:int(dur*sr)]
 a[-600:]*=np.linspace(1,0,600)
 write('audio/'+name+'.wav',sr,(np.tanh(a*2/np.percentile(abs(a),99.98))*29000).astype(np.int16))
clank=noise(12500,.013,1400)+ring(1680,.013)+noise(900,.034)
for i,(f,d) in enumerate([(64,.115),(45,.21),(84,.074),(40,.24)]):
 a=2.7*ring(f,d,205)+noise(9000,.021)*1.4+noise(1300,d*.76)+noise(3600,.065)+delay(clank*.55,.087)
 if i==1:a+=delay(noise(3400,.12),.034)+delay(clank,.43)+delay(clank,.62)
 if i==2:a+=ring(380,.19,1200,.056)+ring(390,.2,1160,.054)
 if i==3:a+=2*ring(94,.34,630,.13)+noise(670,.34)+delay(noise(8500,.09),.13)
 save('gun'+str(i),a,1.4,.46)
save('reload',clank+delay(noise(6100,.08),.15)+delay(clank,.42)+delay(clank,.78)+delay(clank,.89),1.15)
save('step',noise(400,.052)+.35*noise(3700,.036)+delay(noise(1100,.06),.06),.4)
save('flesh',noise(580,.10)+noise(6400,.055)*np.sin(t*109)**4+ring(71,.085,130),.52)
save('crack',noise(6300,.04)+ring(710,.06,2400),.48)
save('bell',sum(ring(98*f,2.4/f**.6)/f**.65 for f in [.5,1,1.192,1.506,2.001,2.67,3.02,4.14,5.24])+noise(3100,.013)*.6,4,.36)
save('click',ring(850,.032)+.7*noise(7000,.014),.2)
save('rift',noise(2000,.32)*np.sin(t*8)+ring(56,.36,500,.056)+ring(106,.34,730,.06),1.56,.52)
save('pulse',ring(48,.15,30)+delay(ring(52,.078,37),.27),.7)
for i in range(3):
 phase=np.cumsum((68+13*i+np.sin(t*39)*4+np.sin(t*5)*23+noise(28,2,4)*8)*6.283/sr)
 a=sum(np.sin(phase*j)*(.12+np.sin(j/4+t*2)**2)/j**.5 for j in range(1,39))
 save('roar'+str(i),(a+noise(2800,.9)*.49)*np.sin(np.minimum(t*3.1,np.pi))**.8,1.9,.46)
