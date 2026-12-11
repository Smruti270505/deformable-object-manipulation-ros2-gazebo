import re,os
base=os.path.expanduser('~/deformable_world.sdf.pregravity')
out=os.path.expanduser('~/deformable_robot_ws/src/deformable_robot/worlds/deformable_world.sdf')
N=13; mid=6; L=0.04; SX,SY,SZ=0.06,0.04,0.04; K=0.08; M=0.02
def link(i):
    y=(i-mid)*L
    col='1 0.55 0.05 1' if i%2==0 else '0.85 0.3 0.0 1'
    return ('<link name="seg%d"><pose>0 %.4f 0 0 0 0</pose><inertial><mass>%s</mass><inertia><ixx>5.33e-6</ixx><iyy>8.67e-6</iyy><izz>8.67e-6</izz></inertia></inertial>'
    '<collision name="c"><geometry><box><size>%s %s %s</size></box></geometry><surface><friction><ode><mu>1.5</mu><mu2>1.5</mu2></ode></friction></surface></collision>'
    '<visual name="v"><geometry><box><size>%s %s %s</size></box></geometry><material><ambient>%s</ambient><diffuse>%s</diffuse></material></visual></link>')%(i,y,M,SX,SY,SZ,SX,SY,SZ,col,col)
def joint(k):
    if k>=mid: parent,child,py=k,k+1,-L/2
    else: parent,child,py=k+1,k,L/2
    return ('<joint name="hinge%d" type="revolute"><parent>seg%d</parent><child>seg%d</child><pose>0 %.4f 0 0 0 0</pose>'
    '<axis><xyz>1 0 0</xyz><limit><lower>-1.8</lower><upper>1.8</upper></limit><dynamics><damping>0.005</damping><spring_stiffness>%s</spring_stiffness></dynamics></axis></joint>')%(k,parent,child,py,K)
order=[mid]+[i for i in range(N) if i!=mid]
model=('<model name="deformable_object"><pose>-0.5407 0 0.8455 0 0 0</pose>'+''.join(link(i) for i in order)+''.join(joint(k) for k in range(N-1))+
 '<plugin filename="ignition-gazebo-joint-state-publisher-system" name="ignition::gazebo::systems::JointStatePublisher"/></model>')
s=open(base).read()
s,n=re.subn(r'<model\s+name="deformable_object"\s*>.*?</model>',lambda m:model,s,flags=re.S)
assert n==1,'strip model not found (%d)'%n
open(out,'w').write(s)
print('rope world written: %d segments, spring %s N*m/rad'%(N,K))
