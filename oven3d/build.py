# Samgyeopsal oven (T2605G-OVF000-00) simplified 3D model from drawing BOM + envelope 876x784x1709 mm.
# shortcut: envelope axes (W876/D784/H1709) read from loose PDF text; part positions are estimates. Verify vs 3D CAD.
import trimesh as tm, numpy as np
S=[]
W,D,H=1709,784,1842   # front view of OVF000-00 sheet 1: 1709 wide x 1842 high, body depth 784 (876 incl. upper-box overhang + lamps)
Z0=90                 # underside of body above floor (casters)
def box(n,sx,sy,sz,x,y,z,c):  # x,y,z = min corner
    m=tm.creation.box([sx,sy,sz]); m.apply_translation([x+sx/2,y+sy/2,z+sz/2])
    m.visual.face_colors=c; S.append((n,m))
def cyl(n,r,h,x,y,z,c,ax='z'):
    m=tm.creation.cylinder(radius=r,height=h,sections=32)
    if ax=='y': m.apply_transform(tm.transformations.rotation_matrix(np.pi/2,[1,0,0]))
    if ax=='x': m.apply_transform(tm.transformations.rotation_matrix(np.pi/2,[0,1,0]))
    m.apply_translation([x,y,z]); m.visual.face_colors=c; S.append((n,m))
SUS=[190,195,200,255]; DARK=[50,50,55,255]; GL=[130,180,210,110]; RED=[220,30,30,255]; GRN=[40,200,60,255]
EX=403; UZ=1581; T=3  # elec column width, upper-box bottom z, sheet thickness
# --- carcass (all dims from front/side view, 3.386 mm/px)
box('base',W,D,T,0,0,Z0,SUS)
box('rear_panel',W,T,H-Z0,0,D-T,Z0,SUS)
box('left_panel',T,D,H-Z0,0,0,Z0,SUS)
box('right_panel',T,D,H-Z0,W-T,0,Z0,SUS)
box('elec_partition',T,D,H-Z0,EX,0,Z0,SUS)
box('elec_top',EX,D,T,0,0,H-T,SUS); box('elec_front',EX-6,10,H-Z0-10,3,-10,Z0+5,SUS)
# upper open-top box over chamber: walls 1581..1842, slotted floor plate inside
box('upper_front',W-EX,T,H-UZ,EX,0,UZ,SUS)
box('slot_plate',W-EX-2*T,D-2*T,T,EX+T,T,UZ+80,SUS)
for r in range(3):
    for i in range(18): box('slot',22,6,2,EX+120+i*65,150+r*230,UZ+83,DARK)
# --- doors (front y<0 = outside)
def door(n,x0,x1,z0,z1,c=SUS): box(n,x1-x0,10,z1-z0,x0,-10,z0,c)
door('door_up_R',1083,1683,717,1581)
door('door_up_L_frame',454,1040,717,1581,SUS)
for i,(a,b,c_,d) in enumerate([(480,740,1210,1555),(750,1015,1210,1555),(480,740,745,1200),(750,1015,745,1200)]):
    box('glass',b-a,2,d-c_,a,-12,c_,GL)
door('door_low_L',447,928,Z0+10,705); door('door_low_R',1195,1690,Z0+10,705)
box('center_post',267,10,620,928,-10,Z0+10,SUS)   # door-lock column between lower doors
for z in (1480,1000): box('latch_up',22,18,60,1048,-28,z,DARK)
for x in (868,1236): box('handle_low',14,22,110,x,-32,380,DARK)
# --- elec column front: touch PC, 6 temp controllers (2x3), 2 round buttons
box('touch_pc',308,30,220,47,-30,1158,DARK)
for r in range(2):
    for i in range(3): box('temp_ctrl',55,10,45,108+i*62,-20,1550-r*60,[25,25,25,255])
for x in (142,267): cyl('btn',20,20,x,-20,1063,[30,30,30,255],'y')
box('elec_door_handle',14,18,90,25,-18,930,DARK)
# --- signal lamps on upper box front (protrude to y~-92)
for x in (485,1632): cyl('signal_lamp',50,190,x,-92+50,1703,[60,60,60,255]); 
# --- axial fans dia120: 3 on upper rear, 2 on elec column rear, 1 on right end
for i in range(3): cyl('fan',60,30,EX+260+i*430,D+10,1730,DARK,'y')
for z in (1700,1100): cyl('fan',60,30,EX/2,D+10,z,DARK,'y')
cyl('fan',60,30,W+10,D/2,1730,DARK,'x')
# --- interior (behind doors): cook module + oil tray (OVC100 / OVR000), sizes from part drawings
cx,cy=EX+300,D/2-170
box('cook_base',250,340,T,cx,cy,760,SUS)
for i in range(6): cyl('air_duct',18,260,cx+30+i*38,cy+60,900,SUS)
box('bell_mouth',250,340,40,cx,cy,1250,SUS); box('rear_reflector',250,T,400,cx,cy+340,760,SUS)
box('guide_rail',20,340,20,cx-30,cy,1000,SUS)
box('oil_tray',300,420,60,cx-25,D/2-210,Z0+200,SUS)
# --- casters (4) + level feet (2, center line of door-lock column)
for x in (60,W-60):
    for y in (60,D-60): cyl('caster',45,Z0,x,y,Z0/2,[30,30,30,255])
for y in (80,D-80): cyl('level_foot',27,Z0,1060,y,Z0/2,SUS)
sc=tm.Scene([m for _,m in S]); out='/home/user/inherit/oven3d/'
sc.export(out+'samgyeopsal_oven.glb')
tm.util.concatenate([m for _,m in S]).export(out+'samgyeopsal_oven.stl')
print(len(S),'parts',sc.bounds.round())
