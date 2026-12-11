import xml.etree.ElementTree as ET, os, sys
p=os.path.expanduser('~/deformable_robot_ws/src/deformable_robot/urdf/deformable_robot.urdf')
if 'v2_visuals' in open(p).read():
    print('URDF already patched'); sys.exit()
t=ET.parse(p); r=t.getroot()
def mat(name,rgba):
    m=ET.Element('material',{'name':name}); ET.SubElement(m,'color',{'rgba':rgba}); return m
def cyl(link,name,rgba,radius,length):
    v=ET.SubElement(link,'visual',{'name':name})
    ET.SubElement(v,'origin',{'xyz':'0 0 0','rpy':'1.5708 0 0'})
    g=ET.SubElement(v,'geometry'); ET.SubElement(g,'cylinder',{'radius':str(radius),'length':str(length)})
    v.append(mat(name+'_mat',rgba))
links={l.get('name'):l for l in r.findall('link')}
colors={'base_link':'0.25 0.25 0.28 1','link1':'0.1 0.35 0.85 1','link2':'0.1 0.65 0.35 1','gripper':'0.8 0.15 0.15 1','finger_left':'0.9 0.9 0.2 1','finger_right':'0.9 0.9 0.2 1'}
for n,c in colors.items():
    if n in links:
        for i,v in enumerate(links[n].findall('visual')):
            for m in v.findall('material'): v.remove(m)
            v.append(mat('%s_c%d'%(n,i),c))
cyl(links['link1'],'v2_visuals_joint1','0.95 0.5 0.05 1',0.085,0.16)
cyl(links['link2'],'v2_visuals_joint2','0.95 0.5 0.05 1',0.085,0.16)
for j in r.findall('joint'):
    if j.get('name')=='finger_left_joint':
        o=j.find('origin'); xyz=o.get('xyz').split(); xyz[0]='0.06'; o.set('xyz',' '.join(xyz))
    if j.get('name')=='finger_right_joint':
        l=j.find('limit'); l.set('upper','0.09'); l.set('effort','20')
t.write(p,xml_declaration=True,encoding='utf-8')
print('URDF patched: joint cylinders + colors + fixed left jaw + right finger travel 0.09')
