def frames(xs,y,top,back=-5.4):                         # the timbers of a mine: a post at the back, a cap over his head
    return "\n".join("beam %.2f %.2f %g %g %g %g\nbeam %.2f %.2f %.2f %g %g 1.0\nbeam %.2f %.2f %g %.2f %g %g"%(
        x-.2,x+.2,y-.3,top,back,back+.4, x-.24,x+.24,top-.45,top+.1,back, x-.34,x+.34,y-.3,y+.22,back-.1,back+.5) for x in xs)
def rails(x0,x1,y,z):
    r=["beam %g %g %.2f %.2f %.2f %.2f"%(x0,x1,y+.06,y+.17,z+k,z+k+.09) for k in (0,.95)]
    x=x0+.4
    while x<x1-.3: r.append("beam %.2f %.2f %.2f %.2f %.2f %.2f"%(x,x+.26,y-.06,y+.07,z-.3,z+1.35)); x+=1.1
    return "\n".join(r)
# Level Four: the animals' level. Rock, cold work lamps, and in each place one large thing.
# ---------------------------------------------------------------- level four
m=M(52,30,"%").box(2,4,50,25).box(50,4,52,7).box(50,18,52,21).box(0,10,2,13).box(0,19,2,22)
m.box(43,17,50,18,"%").box(44,16,50,17,"%").box(46,15,50,16,"%")
m.box(2,8,7,10,"%").box(2,7,5,8,"%").box(2,17,8,19,"%").box(2,16,6,17,"%")
m.box(2,24,6,25,"%").box(46,24,50,25,"%")
g=[G(m,35,39,7,"posts=35.5,38.5 low=4"),G(m,40,44,10,"posts=40.5,43.5 low=4"),G(m,35,39,13,"posts=35.3,38.7 low=4"),
   G(m,9,13,7,"posts=9.5,12.5 low=4"),G(m,9,13,13,"hang=9.5,12.5 high=24"),G(m,25,29,20,"hang=25.5,28.5 high=24.5")]
write("four",m,"""
; Where the mine lift stops. Something very large died here before there was a mine.
; The middle of everything below. From the lift the road (a) and the cold store (b) are both open, in either order. The two
; high doors (c, d) want the boots: from the top galleries the ledges are 5 and 6 metres up, and one jump is 4.3. Behind
; c the wall takes either the ice head or the glove. d has three lamps and wants all three heads the animals carry.
name Level Four
view 13.5
depth 9.5
mapat 100 0
ambient 3c5a78 0.50
fill 9cc4ee 0.28
fog 081018 0.012
paint 26343c 4c5560 2a2c30 wear=0.7
edge a8dcff 0.5
""","""
exit r 4 7 road 2.6 3
exit r 18 21 hanging 2.6 3
exit l 10 13 store 53.4 9
exit l 19 22 power 37.4 3
door a 51.2 4 r blue
door b 0.8 10 l blue
door c 51.2 18 r blue
door d 0.8 19 l seal

"""+"\n".join(g)+"""

; what is in the rock
p beast_skeleton/beast_skeleton 26.0 11.0 -6.2 ry=6 rz=-3
omni 17.5 15.5 -2.6 c=8fd4ff e=5 r=11
omni 25.5 17.5 -3.0 c=8fd4ff e=4 r=11
omni 34.0 14.5 -3.0 c=6fb4ff e=3.5 r=10
haze -4.6 5f9cc4 0.22 4 19 x0=-3 x1=55

; the lift and its guides, up into the dark
p stations/lift 20 1.16 -0.6 id=lift
use lift 20 4 reach=1.0 to=back,39.2,3
mark lift 20 5
beam 18.45 18.65 4 29 -1.7 -1.5
beam 21.35 21.55 4 29 -1.7 -1.5
beam 18.55 21.45 11.9 12.1 -1.7 -1.5
beam 18.55 21.45 17.9 18.1 -1.7 -1.5
beam 18.55 21.45 23.9 24.1 -1.7 -1.5
floor 15 33 4 stairs_catwalks/floor_plate from=0.6 dark=0.6

p stations/save_station 26.4 4 -0.35 s=0.9
solid 24.8 4 28.0 4.74
ramp 24.0 4 24.8 4.74
ramp 28.8 4 28.0 4.74
use save 26.4 4.74 reach=1.0 text=letter_1
p stations/map_terminal 31.4 4 -1.4
use map 31.4 4 reach=1.0
"""+rails(2.6,17.2,4,-3.2)+"""
p mine/ore_cart 12.2 4.16 -2.7 s=1.15
p mine/ore_cart 10.0 4.16 -2.7 s=1.15 ry=180
p mine/lamp_post 16.2 4 -2.4
p mine/lamp_post 34.2 4 -2.4

p cave_rock/stalactites 8.0 24.9 -3 s=1.5
p cave_rock/stalactites 31.4 24.9 -2.4 s=1.8 ry=50
p cave_rock/stalactites 41.6 24.9 -3 s=1.4 ry=120
p cave_rock/stalagmites 5.4 3.9 -3.6 s=1.2
p cave_rock/boulder 45.6 3.8 -3.4 s=1.6 ry=40
p cave_life/crystals 47.6 4 -2.4 s=1.1
p cave_life/crystal_spire 4.2 10 -2.6 s=0.8
p cave_life/mushrooms 8.2 4 -2.2

pick missiles high 27 20.8
crab 11 7 way=1
crab 42 10 way=-1
crab 37 7 way=-1
; nothing flies here, and nothing climbs to the high ledges: what the ice head freezes bears his weight, and it would do
; instead of the boots

use read 2.4 19 text=pump_door reach=0.9 up=1.7

; light
omni 16.2 6.9 -1.4 c=ffcf8a e=2.6 r=8.5
omni 34.2 6.9 -1.4 c=ffcf8a e=2.6 r=8.5
omni 26.4 6.2 1.6 c=58d8ff e=2.0 r=7
omni 47.4 6.2 0.6 c=7fe8ff e=1.6 r=6.5
omni 4.4 12.4 0.6 c=86e0ff e=1.6 r=6.5
omni 47.2 20.6 0.8 c=a8d4ff e=1.8 r=7.5
omni 5.0 21.6 0.8 c=b898ff e=1.8 r=7.5
""")

# ---------------------------------------------------------------- the haulage road
m=M(74,15,"%").box(0,3,2,6).box(2,3,18,9).box(18,5,32,12).box(16,5,20,9).box(32,3,52,13).box(50,4,72,9).box(72,4,74,7)
m.box(39,7,47,9,"%").box(40,6,46,7,"%").box(52,3,53,4,"%")
m.box(58,9,61,14).box(61,10,67,12).box(60,9,61,10,"%")
g=[G(m,24,28,8,"posts=24.4,27.6 low=5")]
write("road",m,"""
; The road the ore came along. The dogs have it now. The green door takes the three-way head or a missile, so it can be
; passed without the boots; the head itself and the glove are both 6 metres up.
name The Haulage Road
view 11
depth 6.6
mapat 152 1
ambient 64503a 0.56
fill e0b27c 0.30
fog 140c06 0.014
paint 3a2a1c 5a4c3a 2c2825 wear=0.8
edge ffd49a 0.5
""","""
exit l 3 6 four 49.4 4
exit r 4 7 face 2.6 3
door a 0.8 3 l blue
door b 73.2 4 r three

"""+"\n".join(g)+"\n"+frames((4.2,9.0,13.8),3,9)+"\n"+frames((21.4,26.2,31.0),5,12)+"\n"+frames((54.2,57.6,68.0,71.4),4,9)+"""
"""+rails(2.6,17.6,3,-3.2)+"""
"""+rails(52.6,71.8,4,-3.2)+"""
p mine/ore_cart 7.2 3.16 -2.7 s=1.15
p mine/ore_cart 9.4 3.16 -2.7 s=1.15 ry=180
p mine/ore_cart 61.4 4.16 -2.7 s=1.15
p mine/ore_cart 63.6 4.16 -2.7 s=1.15 ry=180
p mine/ore_cart 65.8 4.16 -2.7 s=1.15
p mine/mine_support 24.2 5 -2.8 s=1.5
p mine/drill_rig 37.0 3 -4.4 s=1.35 ry=20
p cave_rock/stalactites 24 11.9 -2.4 s=1.5
p cave_rock/stalactites 45 12.9 -2.6 s=1.6 ry=80
p cave_rock/column 50.6 2.8 -5.4 s=1.6
p cave_rock/rubble 34.0 3 -2.6
p cave_rock/boulder 48.6 2.9 -2.6 s=1.2
p cave_life/mushrooms 29.4 5 -2.4
p cave_life/crystals 20.4 5 -2.6

; what was left here
pick missiles first 21.6 5.8
pick three head 44.6 9
pick claw glove 64.6 10
block wall 62.4 10 pickups/breakable_block w=1.9 h=1.9 s=1.9

stalker 13.5 3 way=-1
spitter 30.2 5
crab 26 8 way=1
beetle 37.5 3 way=-1
spitter 47.6 12.9 over=1
gut 48 52 3
stalker 60 4 way=-1
stalker 67 4 way=-1

haze -4.4 c08a50 0.16 3 9 x0=-3 x1=77
omni 4.5 6.0 0 c=ffcb86 e=2.2 r=8
omni 14.6 6.4 0 c=ffb566 e=2.0 r=8 f=1
omni 22.4 9.2 0.2 c=ffcb86 e=2.2 r=9
omni 30.4 8.4 0.2 c=9fd08a e=1.4 r=7
omni 37.2 8.0 -0.6 c=ffbc74 e=2.6 r=10
omni 44.2 11.2 0.8 c=7cff8e e=1.6 r=7
omni 51.4 7.4 0.2 c=ffcb86 e=1.8 r=8
omni 61.0 7.4 0.2 c=ffb566 e=2.2 r=9 f=0.8
omni 69.0 7.2 0.4 c=ffcb86 e=2.0 r=8
omni 64.6 11.3 0.8 c=ffd8a0 e=2.0 r=5
""")

# ---------------------------------------------------------------- the face
m=M(32,17,"%").box(0,3,2,6).box(2,3,30,14)
write("face",m,"""
; As far as the machine got.
name The Face
view 13.5
depth 11
mapat 226 2
ambient 5c4032 0.48
fill e8a070 0.26
fog 180a05 0.012
paint 3a2a1c 5a4c3a 2c2825 wear=0.8
edge ffbc80 0.5
""","""
exit l 3 6 road 71.4 4
door a 0.8 3 l blue
p boring_machine/boring_machine 15.5 2.9 -6.4 ry=-5
p cave_rock/rubble 25.6 2.9 -4.4 s=1.6
p cave_rock/boulder 27.6 2.9 -4.6 s=1.9 ry=70
p cave_rock/stalactites 8 13.9 -3 s=1.7
p cave_rock/stalactites 24 13.9 -2.6 s=1.9 ry=60
p mine/lamp_post 5.2 3 -3.0
boss borer 16 3 reward=plasma rx=16 ry=3 tin=82 wake=9.5
haze -3.6 c07848 0.20 3 11 x0=-3 x1=35
spot 7.0 13.4 -1.0 c=ffd09a e=14 r=18 a=30 to=13,4,-6 beam=0.7 long=11
spot 25.0 13.4 -1.0 c=ff8a50 e=12 r=18 a=30 to=20,4,-6 beam=0.6 long=11
omni 5.2 5.9 -1.8 c=ffcf8a e=2.4 r=8
omni 16 9.6 1.2 c=ffd0a8 e=1.8 r=12
omni 28.4 5.6 0.2 c=ff6a3a e=2.0 r=8
""")

# ---------------------------------------------------------------- the cold store
m=M(56,21,"#").box(54,9,56,12).box(44,9,54,17).box(16,3,44,17).box(2,11,16,17).box(0,11,2,14).box(3,3,16,7)
m.box(44,3,48,6)
g=[G(m,38,42,6,"posts=38.4,41.6 low=3"),G(m,27,31,6,"hang=27.4,30.6 high=17"),G(m,20,24,9,"hang=20.4,23.6 high=17"),G(m,33,36,12,"hang=33.4,35.6 high=17 rail=1")]
write("store",m,"""
; It has been left on. What hangs in the air here came in for the damp.
name The Cold Store
view 11.5
depth 7.6
mapat 44 1
ambient 4a6a86 0.46
fill c4e6ff 0.24
fog 0c1a24 0.016
paint 2a4a5c 8a9ca4 3a444c wear=0.35
edge dcf6ff 0.6
""","""
exit r 9 12 four 2.6 10
exit l 11 14 freezer 29.4 3
door a 55.2 9 r blue
door b 0.8 11 l blue

bays 15.6 54.6 3 17 -6.4 wide=3.9 belts=9
bays 1.4 16 11 17 -5.0 wide=3.7
bays 2.6 16.4 3 7 -5.0 wide=3.4 dark=0.8
floor 2 48 3 structure/floor_grate from=-0.2
floor 44 56 9 structure/floor_grate from=-0.2
floor 0 16 11 structure/floor_grate from=-0.2
"""+"\n".join(g)+"""
"""+at("structure/truss_girder",(19,25,31,37,43,49),17,-2.4,"dark=0.8")+"""
p cold_store/cold_store 28.4 3 -4.6 s=1.0
"""+at("pipes_lights/pipe_run",(18.5,22.5,34.5,38.5,42.5),12.6,-5.9)+"""


block dash 16.6 3 pickups/reinforced_block hard=1 w=1.1 h=1.1
block dash2 16.6 4.1 pickups/reinforced_block hard=1 w=1.1 h=1.1
block dash3 16.6 5.2 pickups/reinforced_block hard=1 w=1.1 h=1.1
block dash4 16.6 6.3 pickups/reinforced_block hard=1 w=1.1 h=1.1 s=0.65
pick dash sled 6.6 3
pick tank cold 34.5 12.8

drifter 40 9.5
drifter 25.5 7.4
drifter 30 13.6
drifter 10 14
spitter 24.6 3
washing 18.5 13

haze -3.4 a8dcf4 0.26 2.4 9 x0=-3 x1=59
spot 24.0 16.4 -1.0 c=dff4ff e=13 r=18 a=28 to=27,5,-5 beam=0.6 long=12
spot 33.0 16.4 -1.0 c=dff4ff e=13 r=18 a=28 to=30,5,-5 beam=0.6 long=12
omni 49.5 13.4 0.4 c=dff4ff e=2.2 r=9
omni 40.0 8.8 0.6 c=a8e0ff e=1.8 r=8.5
omni 20.0 6.0 0.8 c=8fd0ff e=1.8 r=8
omni 9.0 14.2 0.6 c=dff4ff e=2.0 r=9
omni 8.6 5.2 0.6 c=6fb8ff e=1.6 r=7
""")

# ---------------------------------------------------------------- the freezing room
m=M(32,19,"#").box(30,3,32,6).box(2,3,30,16)
write("freezer",m,"""
; The largest sheet on the line.
name The Freezing Room
view 14.5
depth 9.5
mapat 12 9
ambient 3c5c80 0.42
fill a8d8ff 0.22
fog 0a1826 0.012
paint 24405a 6c8494 343e48 wear=0.5
edge cfeeff 0.6
""","""
exit r 3 6 store 2.6 11
door a 31.2 3 r blue
bays 1.4 30.6 3 16 -8.6 wide=3.65 belts=11
floor 0 32 3 structure/floor_grate from=-0.2
"""+at("structure/truss_girder",(4,10,16,22,28),16,-2.4,"dark=0.8")+"""
p cold_store/cold_store 16 3 -6.6 s=1.1
p cave_life/crystal_spire 4.6 3 -5.4 s=2.6
p cave_life/crystal_spire 27.6 3 -5.4 s=2.6 ry=80
p cave_life/crystals 7.4 3 -4.4 s=2.0 ry=30
p cave_life/crystals 25.0 3 -4.4 s=1.8 ry=120
boss shroud 16 10.8 reward=ice rx=16 ry=3 tin=140 wake=9
haze -4.2 9cd4f4 0.30 2.4 11 x0=-3 x1=35
spot 10 15.4 -1.6 c=cfeeff e=14 r=18 a=28 to=13.4,5,-6 beam=0.7 long=12
spot 22 15.4 -1.6 c=cfeeff e=14 r=18 a=28 to=18.6,5,-6 beam=0.7 long=12
omni 5 5.6 -2.4 c=58b8ff e=3.0 r=9
omni 27 5.6 -2.4 c=58b8ff e=3.0 r=9
omni 16 9 2.0 c=d8f0ff e=1.6 r=13
""")

# ---------------------------------------------------------------- the hanging wall
m=M(54,28,"%").box(0,3,2,6).box(2,3,18,12).box(16,3,31,23).box(31,17,52,24).box(52,17,54,20).box(9,14,18,18)
m.box(2,11,5,12,"%").box(12,11,16,12,"%").box(28,3,31,5,"%")
write("hanging",m,"""
; They let go of the roof when they feel somebody under them. Two ways up the shaft: freeze the two that rise and sink in it
; and stand on them, or climb its right-hand wall with the glove from the road.
name The Hanging Wall
view 12
depth 7.6
mapat 152 15
ambient 5c3e52 0.60
fill d090a8 0.32
fog 14080e 0.014
paint 2a2630 4c4650 2a282c wear=0.8
edge ffb8c8 0.45
""","""
exit l 3 6 four 49.4 18
exit r 17 20 roost 2.6 3
door a 0.8 3 l blue
door b 53.2 17 r blue

p cave_rock/stalactites 7 11.9 -2.4 s=1.2
p cave_rock/column 14.8 2.8 -5.0 s=1.9
p cave_rock/stalagmites 22.4 2.9 -3.8 s=1.5
p cave_rock/stalactites 23.5 22.9 -3 s=1.9 ry=40
p cave_rock/boulder 29.8 4.9 -2.6 s=1.4
p infestation_walls/wall_crust 8.6 5.6 -6.4 s=1.8
p infestation_walls/wall_veins 18.6 9.0 -6.4 s=2.2
p infestation_walls/wall_veins 27.4 13.5 -6.4 s=2.4
p infestation_walls/hanging_pod 11.6 11.9 -2.6 s=1.3
p infestation_walls/hanging_pod 37.4 23.9 -2.4 s=1.6
p infestation_walls/tendrils 20.4 22.9 -2.8 s=1.8
p infestation_floors/egg_sacs 25.0 2.9 -3.2 s=1.3
p infestation_floors/spore_pods 35.6 17 -2.6
p infestation_floors/cocoon 39.4 17 -2.8 ry=20
p hanging_hive/hanging_hive 45.2 24.4 -4.6 s=0.86

pick plate vest 10.6 14
pick missiles more 29.6 5.8
lamp 8.5 11.9
lamp 35.5 23.9
lamp 48.6 23.9
gut 4 13 3
crab 22 3 way=1
crab 14 14 way=-1
drifter 20.6 9 lo=5.6 hi=11.5
drifter 25.6 14 lo=10.2 hi=16.6
spitter 41.6 17
washing 24 19

haze -4.0 a86078 0.20 3 14 x0=-3 x1=57
omni 3.6 5.4 0.4 c=ffcf8a e=1.8 r=7
omni 11.0 7.0 0.4 c=e08aa0 e=1.8 r=9
omni 22.0 6.0 0.4 c=8fc8ff e=1.8 r=9
omni 27.0 12.5 0.6 c=d080a8 e=2.0 r=10
omni 20.0 18.6 0.4 c=a8b8ff e=1.8 r=9
omni 12.6 16.2 0.8 c=ffd8a0 e=1.5 r=6
omni 37.0 20.6 0.6 c=ffb070 e=2.0 r=9 f=0.4
omni 45.2 19.6 -1.6 c=ffa050 e=3.2 r=9 f=0.3
omni 50.4 19.8 0.8 c=ffcf9a e=1.4 r=6
""")

# ---------------------------------------------------------------- the lamp room
m=M(34,20,"%").box(0,3,2,6).box(2,3,32,17)
write("roost",m,"""
; Where the lamps come from.
name The Lamp Room
view 14.5
depth 10
mapat 206 29
ambient 5a383a 0.54
fill e8a080 0.28
fog 180a08 0.012
paint 2a2630 4c4650 2a282c wear=0.8
edge ffc488 0.5
""","""
exit l 3 6 hanging 51.4 17
door a 0.8 3 l blue
p hanging_hive/hanging_hive 17 17.6 -6.6 s=1.35
p infestation_walls/hanging_pod 6.4 16.9 -3.4 s=2.0
p infestation_walls/hanging_pod 27.6 16.9 -3.4 s=2.2 ry=40
p infestation_walls/wall_crust 8.0 6.0 -8.8 s=2.6
p infestation_walls/wall_veins 26.0 5.4 -8.8 s=2.4
p infestation_floors/egg_sacs 5.4 2.9 -4.6 s=1.8
p infestation_floors/egg_sacs 28.6 2.9 -4.8 s=2.0 ry=70
p infestation_floors/spore_pods 9.4 2.9 -5.0 s=1.6
p infestation_floors/cocoon 25.0 2.9 -5.4 s=1.7
boss lampmother 18 3 reward=wave rx=17 ry=3 tin=171 wake=9.5
haze -4.4 c87850 0.22 3 13 x0=-3 x1=37
omni 17 10.6 -3.4 c=ffa850 e=5.0 r=13 f=0.25
omni 5.6 5.6 -2.6 c=ff9060 e=2.4 r=8
omni 28.6 5.8 -2.6 c=ff9060 e=2.4 r=8
omni 10 12.4 -2.0 c=c070a0 e=2.2 r=9
omni 24 12.4 -2.0 c=c070a0 e=2.2 r=9
omni 17 8.0 2.2 c=ffd8b8 e=1.5 r=13
""")

# ---------------------------------------------------------------- the power house
m=M(40,20,"#").box(38,3,40,6).box(2,3,38,17)
write("power",m,"""
; The works' own power, that kept the lift going. Something has been standing in here in the dark.
name The Power House
view 14.5
depth 10.5
mapat 60 16
ambient 2c4a50 0.40
fill 8fd8e0 0.20
fog 061416 0.010
paint 1c3438 46565a 282c30 wear=0.6
edge a0f0ff 0.5
""","""
exit r 3 6 four 2.6 19
door a 39.2 3 r blue
bays 1.4 38.6 3 17 -9.4 wide=4.6 belts=11.5
floor 0 40 3 stairs_catwalks/floor_plate dark=0.5 from=-0.2
"""+at("structure/truss_girder",(4,10,16,22,28,34),17,-2.4,"dark=0.8")+"""
p reactor_core/reactor_core 20 3 -6.2 s=1.0
"""+at("pipes_lights/pipe_run",(4,8,12,28,32,36),7.4,-8.9)+"""
p doors/blast_door 4.6 3 -8.8 s=1.15
p doors/blast_door 35.4 3 -8.8 s=1.15
boss titan 12 3 wake=13.5 rx=12 ry=3
p stations/lift 4.2 0.16 -0.6 id=lift
use end 4.2 3 reach=1.0 after=titan text=End_of_part_two
haze -4.2 58b8c8 0.20 3 12 x0=-3 x1=43
omni 20 8.6 -2.4 c=40e8f8 e=5.5 r=13
spot 10 16.4 -1.0 c=d8f8ff e=10 r=18 a=26 to=8,3,-3 beam=0.5 long=12
spot 30 16.4 -1.0 c=d8f8ff e=10 r=18 a=26 to=32,3,-3 beam=0.5 long=12
omni 35.4 8.4 -6.4 c=ff5a38 e=2.4 r=7 f=0.8
omni 4.6 8.4 -6.4 c=ff5a38 e=2.4 r=7 f=0.7
omni 20 9.0 2.4 c=d8f4ff e=1.5 r=15
""")
