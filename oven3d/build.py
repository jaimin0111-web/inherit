# Samgyeopsal oven (T2605G-OVF000-00) simplified 3D model from drawing BOM + envelope 876x784x1709 mm.
# shortcut: envelope axes (W876/D784/H1709) read from loose PDF text; part positions are estimates. Verify vs 3D CAD.
import trimesh as tm, numpy as np
W,D,H=876,784,1589  # frame; fans/lamps bring overall to ~1709
S=[]
def box(n,sx,sy,sz,x,y,z,c):  # x,y,z = min corner
    m=tm.creation.box([sx,sy,sz]); m.apply_translation([x+sx/2,y+sy/2,z+sz/2])
    m.visual.face_colors=c; S.append((n,m))
def cyl(n,r,h,x,y,z,c,ax='z'):
    m=tm.creation.cylinder(radius=r,height=h,sections=32)
    if ax=='y': m.apply_transform(tm.transformations.rotation_matrix(np.pi/2,[1,0,0]))
    m.apply_translation([x,y,z]); m.visual.face_colors=c; S.append((n,m))
SUS=[190,195,200,255]; DARK=[60,60,65,255]; GL=[120,170,200,120]
CH=100  # caster height
# frame: posts + rails (40mm SUS tube)
t=40
for x in (0,W-t):
    for y in (0,D-t): box('post',t,t,H-CH,x,y,CH,SUS)
for z in (CH,H-t,900):
    box('rail_x_front',W,t,t,0,0,z,SUS); box('rail_x_rear',W,t,t,0,D-t,z,SUS)
    box('rail_y_l',t,D,t,0,0,z,SUS); box('rail_y_r',t,D,t,W-t,0,z,SUS)
# side + rear + top panels
box('left_panel',2,D,H-CH-60,0,0,CH+20,SUS); box('right_panel',2,D,H-CH-60,W-2,0,CH+20,SUS)
box('rear_panel',W,2,H-CH-60,0,D-2,CH+20,SUS); box('base',W,D,3,0,0,CH,SUS)
# doors (front): lower cook-cabinet left/right doors with glass
box('door_L',W/2-4,10,760,2,-10,150,SUS); box('door_R',W/2-4,10,760,W/2+2,-10,150,SUS)
box('glass_L',W/2-120,2,520,60,-12,270,GL); box('glass_R',W/2-120,2,520,W/2+60,-12,270,GL)
box('latch_L',20,12,60,W/2-30,-22,500,DARK); box('latch_R',20,12,60,W/2+10,-22,500,DARK)
# lower covers, elec box, upper utility box, upper covers
box('lower_cover',W-4,10,140,2,-10,CH,SUS)
box('elec_box',W-4,10,420,2,-10,H-780,SUS)   # front elec cover above doors
box('upper_utility_box',W-4,D-4,160,2,2,H-160,SUS)
# cook module (inside cabinet): base 250x340, 6 air ducts, bell mouth, guide rail, rear reflector, lard line
cx,cy=W/2-125,D/2-170
box('cook_base',250,340,3,cx,cy,300,SUS)
for i in range(6): cyl('air_duct',18,260,cx+30+i*38,cy+60,430,SUS)
box('bell_mouth',250,340,40,cx,cy,720,SUS)
box('guide_rail',20,340,20,cx-30,cy,500,SUS); box('rear_reflector',250,3,400,cx,cy+340,300,SUS)
box('support_bar_L',10,340,10,cx,cy,300,SUS)
# oil tray (lard storage, with 2 slides) under cook module
box('oil_tray',300,420,60,W/2-150,D/2-210,160,SUS)
# top: 6 axial fans dia120 + 2 signal lamps
for i in range(6): cyl('fan',60,40,120+(i%3)*(W-240)/2,200+(i//3)*350,H+20,DARK)
for i in range(2): cyl('signal_lamp',25,120,60+i*(W-120),60,H+60,[40,200,60,255])
# control panel on utility box: 6 temp controllers, 2 EMG, 2 push buttons, touch PC
for i in range(6): box('temp_ctrl',48,10,48,90+i*95,-10,H-120,[30,30,30,255])
for i in range(2): cyl('emg',20,25,W-140+i*60,-22,H-80,[220,30,30,255],'y')
cyl('btn_white',12,20,W-290,-20,H-80,[240,240,240,255],'y'); cyl('btn_green',12,20,W-260,-20,H-80,[40,200,60,255],'y')
box('touch_pc',320,40,200,W/2-160,-45,H-450,DARK)
# casters (4) + level feet
for x in (60,W-60):
    for y in (60,D-60): cyl('caster',45,CH,x,y,CH/2,[30,30,30,255])
sc=tm.Scene([m for _,m in S]); out='/home/user/inherit/oven3d/'
sc.export(out+'samgyeopsal_oven.glb')
tm.util.concatenate([m for _,m in S]).export(out+'samgyeopsal_oven.stl')
print(len(S),'parts',sc.bounds.round())
