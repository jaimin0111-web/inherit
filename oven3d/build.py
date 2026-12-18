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
# --- frame weldment OVF100-01: x 403..1709, centre post 637 from left edge, mid rail 620 above base, 40mm tube
FT=30; fx0,fx1,fy0,fy1=EX,W,17,767; fz0,fz1,fzm=Z0,1578,Z0+620; fxm=1047
for x in (fx0,fxm-FT/2,fx1-FT):
    for y in (fy0,fy1-50): box('frame_post',FT,50,fz1-fz0,x,y,fz0,[150,160,170,255])
for z in (fz0,fzm,fz1-FT):
    box('frame_rail_x_front',fx1-fx0,50,FT,fx0,fy0,z,[150,160,170,255]); box('frame_rail_x_rear',fx1-fx0,50,FT,fx0,fy1-50,z,[150,160,170,255])
    for x in (fx0,fxm-FT/2,fx1-FT): box('frame_rail_y',FT,fy1-fy0-100,FT,x,fy0+50,z,[150,160,170,255])
# --- doors (front y<0 = outside)
def door(n,x0,x1,z0,z1,c=SUS,t=38): box(n,x1-x0,t,z1-z0,x0,-t,z0,c)   # upper doors 38.2 thick (OVF111-00), lower covers 20 (OVF131-01)
door('door_up_R',1083,1680,713,1581)
door('door_up_L_frame',453,1050,713,1581,SUS)
for z in (1480,820):
    for x in (453,1680-14): box('hinge',14,20,60,x,-58,z,DARK)
for i,(a,b,c_,d) in enumerate([(480,740,1210,1555),(750,1015,1210,1555),(480,740,745,1200),(750,1015,745,1200)]):
    box('glass',b-a,2,d-c_,a,-40,c_,GL)
door('door_low_L',447,934,Z0-5,715,SUS,20); door('door_low_R',1195,1682,Z0-5,715,SUS,20)
box('center_post',261,20,625,934,-20,Z0-5,SUS)   # door-lock column between lower doors (OVF200 solenoid lock)
for z in (1250,830):
    for x in (1050-40,1083+20): box('pressure_handle',20,24,130,x,-62,z,DARK)
for x in (900,1215): box('handle_low',14,22,110,x,-42,380,DARK)
# --- elec column front: touch PC, 6 temp controllers (2x3), 2 round buttons
box('touch_pc',308,30,220,47,-30,1158,DARK)
for r in range(2):
    for i in range(3): box('temp_ctrl',55,10,45,108+i*62,-20,1550-r*60,[25,25,25,255])
for x in (142,267): cyl('btn',20,20,x,-20,1063,[30,30,30,255],'y')
box('elec_inner_panel_upper',3,640,760,EX-8,60,1030,[170,175,180,255]); box('elec_inner_panel_lower',3,640,760,EX-8,60,150,[170,175,180,255])
box('elec_door_handle',14,18,90,25,-18,930,DARK)
# --- signal lamps on upper box front (protrude to y~-92)
for x in (485,1632): cyl('signal_lamp',50,190,x,-92+50,1703,[60,60,60,255]); 
# --- axial fans dia120: 4 on upper rear (350 pitch, OVF100-06), 2 on elec column rear
for i in range(4): cyl('fan',60,30,EX+128+i*350,D+10,1730,DARK,'y')
for z in (1700,1100): cyl('fan',60,30,EX/2,D+10,z,DARK,'y')

# --- interior from OVC001-01 / OVC100-00 / OVR000-00: two cook chambers behind the upper doors
# shortcut: chamber size ~560x664x850 scaled from drawing proportions (no overall dim printed); verify vs CAD
INS=[150,155,160,255]
for k,(x0,x1) in enumerate([(453,1039),(1090,1676)]):   # chamber width 586 (OVF180-01 rear cover)
    cw=x1-x0; z0,z1=725,1575; y0,y1=24,745
    box('ch_bottom',cw,y1-y0,T,x0,y0,z0,INS); box('ch_top',cw,y1-y0,T,x0,y0,z1-T,INS)
    box('ch_back',cw,T,z1-z0,x0,y1,z0,INS); box('ch_side_l',T,y1-y0,z1-z0,x0,y0,z0,INS); box('ch_side_r',T,y1-y0,z1-z0,x1-T,y0,z0,INS)
    box('ch_vent_rear',cw-80,6,40,x0+40,y1+T,z1-120,DARK)           # slotted vent strip on rear
    cyl('ch_duct_collar',80,60,(x0+x1)/2,(y0+y1)/2,z1+30,DARK)       # round duct on top plate
    for hx in (x0+60,x0+cw/2+20):
        for r in range(3): box('heater_tube',8,545,8,hx+r*65,y0+60,z1-70,[200,90,40,255])
        box('heater_plate',162,10,30,hx,y0+60+545,z1-85,SUS)
    # cook module 400x384x625 (OVC100-00): base 49 high, 3x2 tapered air ducts, side frame uprights
    mx=(x0+x1)/2-200; my=y0+130; mz=z0+T
    box('cm_base',400,384,49,mx,my,mz,SUS)
    for u in (0,396):
        for v in (0,380): box('cm_post',4,4,576,mx+u,my+v,mz+49,SUS)
    box('cm_top_plate',400,384,3,mx,my,mz+622,SUS)
    for i in range(3):
        for j in range(2): box('cm_air_duct',73,70,485,mx+40+i*120,my+50+j*170,mz+60,SUS)
    for u in (6,391): box('cm_nozzle_plate',3,372,481,mx+u,my+6,mz+60,[120,125,130,255])
    box('cm_guide_rail',50,380,40,mx+175,my+2,mz+49,DARK)
    box('cm_reflector',240,3,510,mx+80,my+384,mz+49,SUS)
    cyl('ch_impeller',71,3,(x0+x1)/2,(y0+y1)/2,z1-T-2,SUS); box('ch_motor_plate',102,116,5,(x0+x1)/2-51,(y0+y1)/2-58,z1+60,SUS); cyl('ch_motor',45,70,(x0+x1)/2,(y0+y1)/2,z1+100,DARK)
    # oil tray (OVR000-00): 413x258x194 with 2 slide rails, in lower cabinet under each chamber
    lx0,lx1=[(447,928),(1195,1690)][k]; tx=(lx0+lx1)/2-206
    box('oil_tray',340,258,194,tx+36,150,Z0+T+20,SUS)
    box('tray_rail_L',20,420,12,tx,100,Z0+T+20,DARK); box('tray_rail_R',20,420,12,tx+393,100,Z0+T+20,DARK)
# --- casters (4) + level feet (2, center line of door-lock column)
for x in (60,W-60):
    for y in (60,D-60): cyl('caster',45,Z0,x,y,Z0/2,[30,30,30,255])
for y in (80,D-80): cyl('level_foot',27,Z0,1060,y,Z0/2,SUS)
sc=tm.Scene({f'{n}__{i}':m for i,(n,m) in enumerate(S)}); out='/home/user/inherit/oven3d/'
sc.export(out+'samgyeopsal_oven.glb')
tm.util.concatenate([m for _,m in S]).export(out+'samgyeopsal_oven.stl')
print(len(S),'parts',sc.bounds.round())
