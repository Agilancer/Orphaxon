# the five rooms of the line, rebuilt: one large thing with a purpose in each, everything else quiet
def at(piece,xs,y,z,more=""): return "\n".join("p %s %g %g %g %s"%(piece,x,y,z,more) for x in xs)
def G(m,x0,x1,y,more):                                  # a gallery: what he stands on, and how it looks
    m.deck(x0,x1,y); return "gallery %g %g %g %s"%(x0,x1,y,more)
# ---------------------------------------------------------------- the pad: the launch tower, the dish
m=M(56,24,".").box(0,0,56,4,"%").box(0,0,2,24,"%")
write("pad",m,"""
; Where he lands, and where the line begins. Number 55 sits at the foot of the steps.
name The Pad
view 11.0
depth 60
outside 4
mapat 0 0
ambient 59607c 0.42
fog 2a1512 0.006
""","""
; the pad, his ship, the steps
p base_exterior/landing_pad 20.5 4 0
solid 13.9 6.5 27.7 7.08
p gunship/gunship 19.4 7.06 -3.3
p stairs_catwalks/stairs 30.72 4 -0.1 s=1.283 flip=1
ramp 27.7 7.08 31.35 4
p structure/railing 15.2 7.06 -5.6
p structure/railing 25.8 7.06 -4.9 ry=-18
use read 24.6 7.08 text=log_first reach=1.0 up=1.5
mark ship 20 9
mark start 23.4 7.2

; the rock on the left, and what is shut away up there
p surface_rock/cliff 0.2 3.2 -1.6 ry=38 s=1.35
p surface_rock/cliff -3.5 3 2.6 ry=64 s=1.3
p surface_rock/outcrop 6.2 3.8 -2.9 s=1.5 ry=40
p cave_rock/ledge 10.6 7.2 -0.1 s=1.05
solid 9.1 6.3 12.1 7.2
p cave_rock/ledge 6.6 10.6 -0.1 s=1.1 ry=180
p cave_rock/ledge 3.4 10.6 -0.3 s=1.2
solid 1.6 9.8 8.2 10.6
p cave_rock/ledge 3.3 13.5 -0.2 s=1.25 rz=180
solid 1.6 12.75 5.1 14.6
block tank_a 4.6 10.6 pickups/reinforced_block hard=1
block tank_b 4.6 11.65 pickups/reinforced_block hard=1
pick tank one 3.0 11.3
omni 3.0 11.5 0.8 c=7fd8ff e=0.9 r=3.5

; number 55, and the line from her to the door
num 55 72 33.0 4 step=0.86 z=1.0
p dead_crew/crew_sitting 33.05 4 -0.55 ry=-38 id=ruth
use read 33.3 4 text=call_1 reach=1.1 up=1.7
voice speaker 31 5 rx=17 ry=7 every=34
walker 56 42.5 4 call=33.86 wake=12.5
walker 61 54.0 4 call=38.16 wake=10 z=-0.2
walker 62 54.8 4 call=39.02 wake=10 z=-0.9
voice place_58 35.6 4 rx=0.9 ry=1.6 paper=1
voice place_61 38.2 4 rx=0.9 ry=1.6 paper=1
p clutter/toolbox 41.6 4 -0.7 ry=25
p clutter/waste_bin 44.6 4 -1.4 ry=-12
p cargo/crate_stack 46.4 4 -3.4 ry=20
p clutter/folding_gone 0 0 0

; the way in
p base_exterior/base_entrance 54.6 3.95 0 ry=-90
exit r 4 8 gate 1.4 3

; behind it all
p base_exterior/floodlight_tower 29.6 4 -6.4
p base_exterior/floodlight_tower 10.4 4 -7.4
p launch_tower/launch_tower 22.5 3.0 -27 ry=8 dark=0.72
p radio_dish/radio_dish 48.0 2.6 -31 ry=14 s=1.05 dark=0.66
p base_exterior/dome 68 3.0 -38 ry=10 s=1.5
p base_exterior/corridor_tube 60.0 3.8 -24 s=1.1
p surface_rock/cliff -9 1.5 -15 s=1.9 ry=-10
p surface_rock/cliff -26 1 -34 s=2.6 ry=30
p surface_rock/rock_arch 5.5 2.8 -23 s=1.3 ry=24
p surface_rock/mesa 18 1 -58 s=1.35 ry=20
p surface_rock/rock_spire 8.5 1 -50 s=1.15
p surface_rock/rock_spire 30 1 -74 s=1.5 ry=80
p surface_rock/mesa 47 1 -84 s=2.1 ry=110
p surface_rock/mesa 74 1 -70 s=2.2 ry=70
p surface_rock/rock_spire 60 1 -78 s=1.8 ry=50
p surface_rock/mesa 100 1 -80 s=2.6 ry=160
p surface_rock/outcrop 15 3.2 -13 ry=60
p surface_rock/outcrop 12 2.2 8.4 s=0.6 ry=15
p cave_rock/rubble 37.5 4 -3.6 ry=40

; light
spot 29.6 12.4 -5.6 c=ffe9c8 e=13 r=26 a=36 to=24,7,-1 beam=0.7 long=13
spot 10.4 12.4 -6.6 c=ffe9c8 e=12 r=24 a=34 to=18,7,-2 beam=0.6 long=12
omni 33.2 6.0 1.6 c=ffd9a8 e=2.2 r=7.5 f=1
omni 50.6 7.0 2.0 c=a8dcff e=2.6 r=9
omni 20 9.4 3.5 c=ffd9b0 e=1.6 r=10
""".replace("p clutter/folding_gone 0 0 0\n",""))

# ---------------------------------------------------------------- the gate
m=M(44,20).box(2,3,42,17).box(0,3,2,6).box(42,12,44,15).box(42,3,44,6).box(28,7,42,12,"#")
g=[G(m,24,27,6,"posts=24.4,26.6 low=3"),G(m,20,23,9,"hang=20.4,22.6 high=17"),G(m,25,28,12,"hang=25.4 high=17 rail=1")]
write("gate",m,"""
; The hall inside the entrance: the round gate that shut off the base, and Hruska's rules beside it.
name The Gate
view 11
depth 6.4
mapat 56 1
ambient 4b5872 0.42
fill a3b8de 0.26
fog 0c1018 0.008
paint 1d2b38 55585a 2b2d31 wear=0.45
edge bcd4ff 0.5
""","""
exit l 3 6 pad 53.4 4
exit r 12 15 hall 2.6 3
exit r 3 6 rest 2.6 12
door up 43.2 12 r blue
door low 43.2 3 r red

bays 1.4 28 3 17 -5.2 wide=3.8 belts=12.4
bays 28 42.6 12 17 -5.0 wide=3.65 hole=29:34.4:13.3:15.9,35.6:41:13.3:15.9
outlook 28.6 41.6 12.9 16.2 -5.6
bays 28 42.6 3 7 -5.0 wide=3.65 dark=0.7
floor 0 44 3 stairs_catwalks/floor_plate dark=0.55 from=-0.2
floor 28 44 12 stairs_catwalks/floor_plate dark=0.6 from=-0.2
"""+"\n".join(g)+"""
"""+at("structure/truss_girder",(5,11,17,23,29,35,41),17,-1.8,"dark=0.8")+"""

; the gate itself, shut, between its two lamps
p airlock_gate/airlock_gate 16.9 3 -4.2 s=1.02
spot 12.6 15.6 1.2 c=ffe2b8 e=11 r=18 a=27 to=15.6,6.5,-4.4 beam=0.5 long=11
spot 21.4 15.6 1.2 c=ffe2b8 e=11 r=18 a=27 to=18.2,6.5,-4.4 beam=0.5 long=11
haze -2.4 93a9cc 0.16 2.6 10

; what is painted on the wall
sign patch 6.6 8.62 -4.86 wide=7.36 deep=5.04 c=8f8a78
sign rules 6.52 9.10 -4.84 wide=6.56 c=14110d
sign rules_seventh 6.52 6.82 -4.82 wide=6.56 c=c01c12
spot 5.4 16.4 2.0 c=ffe6c0 e=9 r=17 a=33 to=6.6,8.5,-5 beam=0.25 long=8

; the line
; (the pad ends at 72; two of those are on their way back out to it)
num 73 83 3.6 3 step=1.64 z=0.95
walker 70 15.5 3 call=-3 wake=9
walker 72 12.2 3 call=-3 wake=7 z=-0.7
voice place_80 15.6 3 rx=1.2 ry=1.5 paper=1
use read 2.9 3 text=notice reach=1.0 up=1.9
p walls_windows/wall_machinery 3.0 4.3 -4.9

; the fall
block fall 29.8 3 wreckage/rubble_heap hard=1 w=3.2 h=4 s=1.5 z=-0.6
p wreckage/fallen_slab 27.2 3 -1.7 ry=62 s=1.2
p wreckage/bent_girder 30.6 3 -2.8 s=1.4
p wreckage/rubble_heap 31.4 3 -2.8 s=1.5 ry=40
p wreckage/broken_light 27.4 12 -1.4

; above, and what walks there
crab 24.6 6 way=1
crab 21 9 way=-1
crab 33 12 way=1
p control_room/radio_desk 37.8 12 -3.6
p control_room/command_chair 37.2 12 -2.4 ry=150

; the far side of the fall
p dead_crew/crew_crumpled 36.4 3 -1.3 ry=20
p infestation_walls/wall_veins 35.0 4.0 -4.8

; light
omni 2.4 5.4 0.8 c=9fb6ff e=1.8 r=6.5
omni 9.0 5.2 0.6 c=ffdcb0 e=1.5 r=8
omni 25.4 8.6 0.8 c=9fc0ff e=1.5 r=7.5
p pipes_lights/strip_light 35 16.4 -1
omni 35 15.2 0.6 c=ffd9a6 e=2.4 r=10 f=0.5
omni 36.2 5.6 0.4 c=d0688a e=1.8 r=7.5
p pipes_lights/beacon 27.6 6.95 -0.6 rx=180
omni 27.4 6.4 0.6 c=ff3b2a e=1.5 r=5 f=1.6
""")

# ---------------------------------------------------------------- the long hall: a platform, and the tram that was never sent
m=M(70,16).box(2,3,56,13).box(56,3,68,9).box(0,3,2,6).box(68,3,70,6).box(49,0,52,3)
g=[G(m,15,23,7,"hang=15.6,19,22.4 high=13 rail=1"),G(m,28,39,7,"hang=28.6,33.5,38.4 high=13 rail=1"),G(m,53,56,9,"hang=53.4 high=13")]
holes=",".join("%g:%g:3:8.2"%(8+i*6.4,8+i*6.4+5.8) for i in range(6))
write("hall",m,"""
; The line itself: numbers 84 to 203, two abreast along a platform, and the tram beside it.
name The Long Hall
view 11
depth 11.5
mapat 100 10
ambient 3c5458 0.42
fill 8fc0c4 0.22
fog 0a1415 0.010
paint 17333a 4e5a55 262a2b wear=0.5
edge b4ecec 0.45
""","""
exit l 3 6 gate 41.4 12
exit d 49 52 rest 50.5 16.6
exit r 3 6 back 2.6 3
door west 0.8 3 l blue
door east 69.2 3 r blue

bays 1.4 56 3 13 -4.9 wide=3.2 belts=10.2 hole="""+holes+"""
bays 56 68.6 3 9 -4.9 wide=3.2 dark=0.8
floor 0 49 3 stairs_catwalks/floor_plate dark=0.55 from=-0.2
floor 52 70 3 stairs_catwalks/floor_plate dark=0.55 from=-0.2
"""+"\n".join(g)+"""
"""+at("structure/truss_girder",(5,11,17,23,29,35,41,47,53),13,-1.8,"dark=0.8")+"""

; the track bed, the tram, the far wall of the tunnel
beam 5 49 1.6 2.0 -11.4 -5.6
beam 5 49 2.0 2.14 -6.6 -6.45
beam 5 49 2.0 2.14 -8.3 -8.15
bays 5 49 2 9 -11.0 wide=4.4 dark=0.45 foot=0
p tram/tram 27.0 2.1 -7.4 s=1.1
haze -9.4 5f8f94 0.35 1.8 7.5 x0=5 x1=49
haze -5.5 6fa4a8 0.16 2.0 8.0 x0=5 x1=49
spot 12.0 8.0 -9.6 c=ffb27a e=9 r=16 a=40 to=16,2.2,-8.6
spot 43.0 8.0 -9.6 c=ffb27a e=9 r=16 a=40 to=39,2.2,-8.6
omni 27.0 7.9 -9.4 c=8fe0e6 e=3.0 r=11
omni 9.6 4.4 -9.4 c=ff3a26 e=3.0 r=5.5
p pipes_lights/beacon 9.6 5.6 -10.7 rx=90

; the line
num 84 189 3.4 3 step=0.86 abreast=2 z=1.05
num 198 203 52.8 3 step=0.86 abreast=2 z=1.05
walker 84 on
walker 90 on
walker 97 on
walker 104 on z=-0.8
walker 110 on
walker 116 on
walker 121 on
walker 131 on z=-0.8
walker 139 on
walker 146 on
walker 152 on z=-0.7
walker 163 on
walker 172 on
walker 178 on z=-0.8
walker 187 on

; what they left
pick boots id 53.72 3 z=0.1
p clutter/toolbox 6.6 3 -0.9 ry=30
p crew_quarters/corner_sofa 5.4 3 -3.7
p dead_crew/helmet_cracked 22.4 3 -0.9 ry=70
p clutter/gas_bottles 47.4 3 -3.6 ry=15
p dead_crew/crew_on_back 45.6 3 -2.3 ry=-12

; above the line
p cargo/crate_stack 12.9 3 -0.7 s=1.0
solid 11.9 3 13.9 5.6
pick tank two 54.6 9.7
washing 25.5 10.4
washing 44 9.6
lamp 34.0 12.9
lamp 47.0 12.9
crab 30 7 way=1

; the hole in the floor
p stairs_catwalks/ladder 50.5 -0.4 -2.6 s=1.3
p clutter/warning_barrier 47.9 3 -1.9 ry=8 s=1.1
p clutter/warning_barrier 52.9 3 -2.4 ry=-12 s=1.1
p infestation_walls/wall_veins 53.8 5.0 -4.7 s=1.2

; what has grown across the way
p infestation_growths/overgrown_pillar 57.8 3 -3.4 s=1.2
block flesh 61.0 3 infestation_growths/flesh_barrier hard=1 flesh=1 w=3.4 h=6 s=1.6 ry=-74 z=-2.5
p infestation_walls/wall_crust 64.6 5.2 -4.7 s=1.2
p dead_crew/crew_face_down 65.6 3 -1.4 ry=15

; light
"""+"\n".join("p pipes_lights/strip_light %g 11.6 -1.0\nomni %g 10.4 0.2 c=%s e=%g r=10 f=%g"%(x,x,c,e,f) for x,c,e,f in ((7,"ffe6c4",2.2,0.9),(25.5,"d8f4ff",2.0,0.6),(43.5,"ffe6c4",2.2,0.8)))+"""
omni 16.6 5.0 0.8 c=ffcf98 e=1.3 r=7
omni 35.0 4.8 0.8 c=9fe2e6 e=1.2 r=7.5
omni 50.6 1.6 0.4 c=ff9a5c e=2.2 r=7
omni 54.0 4.6 1.2 c=ffd9a0 e=1.5 r=5
omni 59.4 5.6 1.2 c=e0609a e=2.6 r=8 f=0.4
omni 65.8 6.4 0.8 c=a8d0ff e=2.2 r=7.5
""")

# ---------------------------------------------------------------- the rest room
m=M(56,18,"#").box(0,0,22,18,"%")
m.box(0,12,9,15).box(2,12,9,16).box(8,9,14,14).box(13,6,18,12).box(17,2,23,8).box(17,2,19,4,"%").box(23,2,55,16).box(49,15,52,18)
g=[G(m,45,52,5,"posts=45.4,51.6 low=2"),G(m,41,44,8,"posts=41.3,43.7 low=2"),G(m,46,55,11,"hang=46.4,51 high=16 rail=1")]
write("rest",m,"""
; Where they slept while they waited, and the fan that still moves the air. A tunnel through the rock goes back to the gate.
; The ladder up to the hall has come down: from the top gallery the shaft takes a second jump in the air. Whoever has not
; found the boots goes round by the tunnel.
name The Rest Room
view 11.5
depth 6.6
mapat 100 -8
ambient 5a4c44 0.42
fill d8b48e 0.22
fog 140e0a 0.010
paint 3a2a20 6a5f50 2d2a27 wear=0.55
edge ffd8a4 0.5
""","""
exit l 12 15 gate 41.4 3
exit u 49 52 hall 50.5 0.8 hop=21
; red, so that nobody goes out by the tunnel without the charged shot: the gate beyond it has a red door and the fall
door tunnel 0.8 12 l red

; the tunnel
p cave_rock/column_thin 4.4 11.6 -4.2
p cave_rock/stalactites 6.4 15.9 -1.8
p cave_rock/stalagmites 12.2 8.9 -3.0
p cave_rock/column_thin 16.2 5.8 -4.4 ry=20 s=1.1
p cave_rock/boulder 20.2 1.9 -3.2 s=1.2
p cave_life/crystals 16.6 6 -2.3 s=0.9
p cave_life/mushrooms 10.4 9 -2.4
crab 6 12 way=1
crab 11 9 way=-1
crab 20.5 2 way=1
omni 3.6 13.8 0.4 c=5ad8ff e=2.2 r=6.5
omni 10.6 11.0 0.2 c=52d8e8 e=2.2 r=7
omni 16.4 8.4 0.2 c=5a98ff e=2.6 r=7
omni 20.4 4.4 0.4 c=52d4dc e=2.0 r=6.5

; the room
bays 22.8 55.2 2 16 -5.4 wide=3.6 belts=13.6
floor 22 55 2 stairs_catwalks/floor_plate dark=0.6 from=-0.2
"""+"\n".join(g)+"""
"""+at("structure/truss_girder",(26,32,38,44),16,-2,"dark=0.8")+"""

; the fan, turning, with the light of the shaft behind it
p giant_fan/housing 38.0 9.0 -5.3 s=1.12
p giant_fan/rotor 38.0 9.0 -3.6 s=1.0 spin=0.55
spot 38.0 9.0 -9.5 c=ffb060 e=26 r=26 a=30 to=37,4,3 beam=1.0 long=14
omni 38.0 9.0 -1.6 c=ff9c50 e=2.4 r=8
; the tanks
p water_tanks/water_tanks 28.2 2 -4.0 s=1.0
omni 28.2 8.4 -1.4 c=6fe0ea e=2.4 r=8
haze -2.2 d09a64 0.13 1.6 9 x0=22 x1=56

; the beds, in two tiers over the benches
"""+"\n".join("p crew_quarters/bunk_bed %.1f %d -3.2 s=1.2"%(x,y) for x,y in ((47.0,5),(50.0,5),(48.4,11),(51.6,11)))+"""
floor 45 52 5 stairs_catwalks/floor_plate from=-1.2 dark=0.6
floor 46 55 11 stairs_catwalks/floor_plate from=-1.2 dark=0.6
p dead_crew/crew_on_back 42.4 2 -2.6 ry=10
p crew_quarters/kitchen_counter 53.4 2 -3.8
p dead_crew/helmet_open 46.2 5 -1.0 ry=20
walker 147 46.2 5 z=-1.2 lying=1

p stairs_catwalks/ladder 51.4 15.4 -2.2 s=1.3
p stairs_catwalks/ladder 50.6 11.14 -1.7 rz=90 ry=6 s=1.15
; what still works
p stations/save_station 32.4 2 -0.35 s=0.9 id=save
solid 30.8 2 34.0 2.74
ramp 30.0 2 30.8 2.74
ramp 34.8 2 34.0 2.74
use save 32.4 2.74 reach=1.0
p stations/map_terminal 38.0 2 -1.6
use map 38.0 2 reach=1.0
p stations/suit_booth 48.6 2 -1.3 s=0.98
use booth 48.6 2 reach=0.8
lamp 41.0 15.9
washing 34 12.5

; light
p pipes_lights/strip_light 27 15.2 -1.2
omni 27 14.0 0 c=ffdcae e=2.0 r=9 f=0.8
omni 32.4 4.2 1.6 c=58d8ff e=2.2 r=7
omni 38.0 3.8 0.8 c=6fd0ff e=1.1 r=4.5
omni 48.6 3.9 0.9 c=ffc768 e=2.3 r=6.5
omni 48.4 7.6 0.4 c=ffe0c0 e=1.8 r=6.5 f=1.2
p pipes_lights/strip_light 50.6 15.2 -0.8
omni 50.6 13.8 0.6 c=ffb070 e=2.4 r=8
""")

# ---------------------------------------------------------------- the back of the line: the loading hall, and the crane
m=M(42,20).box(2,3,31,17).box(0,3,2,6).box(31,3,33,7).box(33,3,41,10)
g=[G(m,15,18,6,"hang=15.3,17.7 high=17"),G(m,23,26,6,"hang=23.3,25.7 high=17"),G(m,19,22,9,"hang=19.3,21.7 high=17")]
write("back",m,"""
; The last nine numbers, STAND HERE, and Hruska with his back against the door.
name The Back of the Line
view 11.5
depth 13.5
mapat 170 10
ambient 4f4a3a 0.36
fill d2c08a 0.20
fog 120f08 0.014
paint 3b3516 5d5a48 2a2926 wear=0.6
edge ffe9a8 0.5
""","""
exit l 3 6 hall 67.0 3
door west 0.8 3 l blue

bays 1.4 31.4 3 17 -12.6 wide=5.0 belts=10 dark=0.7
bays 31 41.2 3 10 -4.9 wide=3.4
floor 0 33 3 stairs_catwalks/floor_plate dark=0.5 from=-0.2
floor 33 41 3 structure/floor_grate from=-0.2
"""+"\n".join(g)+"""
"""+at("structure/truss_girder",(5,11,17,23,29),17,-1.8,"dark=0.8")+"""
"""+at("structure/truss_girder",(5,11,17,23,29),17,-7.5,"dark=0.5")+"""

; the crane, over the loads it did not move
p freight_crane/freight_crane 15.4 3 -8.6 s=0.96
p cargo/cargo_container 4.6 3 -6.2 ry=4
p cargo/cargo_container 4.9 5.36 -6.4 ry=-3
p cargo/cargo_container 25.6 3 -9.4 ry=2
p cargo/cargo_container 26.2 5.36 -9.6
p cargo/fork_loader 24.4 3 -4.6 ry=24
haze -10.4 b0a468 0.30 2.4 13 x0=-3 x1=33
haze -4.2 b0a468 0.14 2.4 9 x0=-3 x1=33
spot 8.6 16.4 -4.0 c=ffe3a0 e=15 r=20 a=30 to=13.5,5,-9 beam=0.8 long=12
spot 22.6 16.4 -4.0 c=ffe3a0 e=12 r=20 a=28 to=19.5,5,-9 beam=0.6 long=12

; the end of the line
num 204 212 2.9 3 step=0.95 z=1.0
sign back_of_the_line 13.4 3.06 0.35 wide=4.6 deep=2.1 flat=1 c=e0b02c
walker 204 on
walker 207 on z=-0.7
walker 209 on
hruska 28.6 3 13.2 15.6
vent 16.5 16.4
vent 24.5 16.4

; the last door
p doors/blast_door 32.0 3 -0.36 ry=-90 id=lastdoor
solid 31.3 3 32.6 7.2
use read 29.4 3 text=swaps,far_side reach=1.2 id=clipboard up=1.4

; the other side, and the mine lift
p dead_crew/crew_sitting 33.9 3 -0.7 ry=-70
p dead_crew/crew_face_down 35.2 3 0.3 ry=170
p dead_crew/crew_crumpled 34.6 3 -1.8 ry=20
p dead_crew/crew_on_back 36.4 3 -1.2 ry=-30
p dead_crew/crew_face_down 36.9 3 0.5 ry=30
p dead_crew/crew_sitting 35.8 3 -2.9 ry=-20
p stations/lift 39.2 0.16 -0.6 id=lift
beam 37.75 37.9 3 10 -1.6 -1.45
beam 40.5 40.65 3 10 -1.6 -1.45
sign animals 35.4 6.6 -4.55 wide=3.4 c=f4eed8
omni 35.4 6.9 -3.2 c=ffe9c0 e=1.8 r=4.5
use read 36.4 3 text=animals reach=0.9 up=1.6
use lift 39.2 3 reach=1.0 to=four,20,4

; light
p pipes_lights/strip_light 6 11.6 -1.2
omni 6 10.4 0 c=ffe6b0 e=2.2 r=10 f=0.9
omni 13 6.2 1.0 c=ffdca8 e=1.6 r=7.5
omni 20.5 11.0 0.6 c=ffe2a4 e=2.2 r=10
spot 28.2 15.8 2.2 c=ffd89a e=14 r=18 a=24 to=29.0,3,-0.4 shadow=1 beam=0.6 long=11
p pipes_lights/beacon 30.7 7.6 -0.6
omni 30.2 8.0 0.4 c=ff4a30 e=1.6 r=6 f=1.5
omni 36 7.0 0.8 c=9ab4ff e=2.2 r=8
""")
