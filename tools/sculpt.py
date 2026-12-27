"""Implicit sculpts. Coordinates are Y up, facing positive Z."""
import numpy as np
import trimesh as tm
from skimage.measure import marching_cubes
def begin(r,h,s):
 global field,X,Y,Z,off,step
 off=np.array([-r,-h,-r]);step=s
 X,Y,Z=np.ogrid[-r:r:s,-h:h:s,-r:r:s]
 field=np.zeros((len(X),Y.size,Z.size))+5
def blob(x,y,z,w,h,d,ang=0,k=.012,cut=False):
 global field
 a=(X-x)*np.cos(ang)+(Y-y)*np.sin(ang)
 b=(Y-y)*np.cos(ang)-(X-x)*np.sin(ang)
 f=(np.sqrt((a/w)**2+(b/h)**2+((Z-z)/d)**2)-1)*min(w,h,d)
 if cut:field=np.maximum(-f,field)
 else:field=np.minimum(f,field)-np.maximum(k-np.abs(field-f),0)**2/(4*k)
def save(name):
 f=field+np.sin(179*X+np.sin(109*Y))*np.sin(140*Y-20*X)*np.cos(131*Z)*step*.38
 v,faces,n,_=marching_cubes(f,0)
 mesh=tm.Trimesh(v*step+off,faces)
 mesh.fix_normals()
 mesh.export('art/'+name+'.obj',include_normals=True,digits=5)
begin(.23,.28,.0046)
blob(0,.05,0,.145,.173,.148)
blob(0,-.032,.091,.105,.104,.091)
blob(0,-.172,.114,.08,.048,.048)
for s in [-1,1]:
 blob(s*.097,-.085,.048,.023,.12,.047,-s*.32)
 blob(s*.106,-.011,.099,.041,.045,.061)
 blob(s*.067,.089,.105,.095,.045,.069,s*.42)
 blob(s*.062,.035,.144,.057,.044,.055,s*.34,cut=True)
 blob(s*.014,-.02,.165,.014,.04,.04,-s*.25,cut=True)
 for i in range(4):blob(s*(.041+i*.017),.15,.04,.015,.098,.097,s*.13)
save('skull')
begin(.46,.51,.009)
blob(0,0,0,.19,.42,.133)
blob(0,.15,-.035,.3,.244,.16)
for s in [-1,1]:
 blob(s*.12,.166,.094,.177,.106,.081,.11*s)
 blob(s*.17,.29,-.04,.221,.096,.097,-.42*s)
 blob(s*.22,.065,-.034,.067,.231,.091,-s*.45)
 for j in range(4):
  blob(s*.067,.039-j*.081,.111,.067,.051,.041,-s*.18)
  blob(s*(.165-j*.011),.055-j*.078,.066,.04,.083,.04,-s*.59)
 blob(s*.115,-.30,0,.123,.129,.139)
for j in range(11):blob(0,.37-j*.068,-.164+.045*(j>6),.037,.051,.056)
save('torso')
