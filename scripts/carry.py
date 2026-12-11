import sys, time, math, subprocess, os, re
def fk(a,b): return (-1.0+0.8*math.sin(a)+0.7*math.sin(a+b), 0.825+0.2+0.8*math.cos(a)+0.7*math.cos(a+b))
a0,b0,a1,b1,T=map(float,sys.argv[1:6])
OFF=os.path.expanduser('~/carry_offset.txt')
if not os.path.exists(OFF):
    o=subprocess.run("ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1",shell=True,capture_output=True,text=True).stdout
    sx,sy,sz=[float(v) for v in re.findall(r'-?\d+\.\d+',o)[:3]]
    gx,gz=fk(a0,b0); open(OFF,'w').write(f"{sx-gx} {sy} {sz-gz} {a0+b0}")
dx,sy,dz,S0=[float(v) for v in open(OFF).read().split()]
t0=time.time()
while True:
    t=min((time.time()-t0)/T,1.0); s=3*t*t-2*t**3
    a=a0+(a1-a0)*s; b=b0+(b1-b0)*s
    d=(a+b)-S0
    gx,gz=fk(a,b)
    x=gx+dx*math.cos(d)+dz*math.sin(d); z=gz-dx*math.sin(d)+dz*math.cos(d)
    req='name: "deformable_object" position: {x: %f y: %f z: %f} orientation: {x: 0 y: %f z: 0 w: %f}'%(x,sy,z,math.sin(d/2),math.cos(d/2))
    subprocess.run(["ign","service","-s","/world/deformable_world/set_pose","--reqtype","ignition.msgs.Pose","--reptype","ignition.msgs.Boolean","--timeout","500","--req",req],capture_output=True)
    if t>=1.0: break
