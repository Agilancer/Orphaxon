# Every piece of the asset kit: its name, how it is turned to stand straight, its size in metres, where its origin is,
# and how many triangles it may have. tools/blender/kit.py reads this and makes assets/kit from it.
#
# A sheet's pieces are listed in the order kit.py finds them: the top row first, left to right.
#
#   turn   degrees about x (nods), y (leans to a side) and z (swings round), in that order, that bring the piece from how
#          it stood on its sheet to upright and facing the camera. A list of two turns does one after the other.
#   size   ("h", metres) tall, ("w", metres) wide (left to right as the camera sees it) or ("d", metres) deep, measured
#          after the turn. The hero is 1.78 m tall and the cave's mouth 4.6 m at its ends.
#   base   where the origin is, so that a piece is placed by the point it rests on:
#            floor    the middle of its foot (stands on the ground)
#            ceiling  the middle of its top (hangs)
#            wall     the middle of its back (is fixed to a wall behind)
#            top      the middle of its top surface (a ledge the hero stands on)
#            middle   its own middle (pickups, which float)
#   tris   the most triangles it may have
#   sink   metres of its foot that go under the ground (an uneven foot)
#   straight  "square": what should be straight and flat is made so, and square to the rest (straighten.py); "flat": its
#          plates are made flat and left at the angles they have. A whole sheet can ask for it
#   rails  what that leaves crooked is mended by rails.py: "deck", a walkway that lies left to right; "ladder";
#          ("rod", axis, from, to), a barrel or pole along "x", "y" or "z" between two shares of the piece's length;
#          ("barrel", axis, from, to), the same barrel made equally thick; "under", the underside of a long body on legs;
#          "roof", a box whose top slopes as if drawn in perspective; "bodies", things side by side that stand on no common floor;
#          ("block", from, to), boxes between two shares of its height that get narrower toward the back;
#          "feet", one foot lower than another, its lower part made even; "wheels", the same, but turned as a whole; "axles", far
#          wheels slid opposite the near ones; ("tuck", x0, x1, y0, y1, z), what hangs below there pushed up out of sight. A
#          list does one after the other
#   plumb  (low, high): a tower that leans, its middles at these two shares of its height put one above the other
#
# What a sheet's pieces are, when its separate bodies are not one piece each (numbers as kit_survey.py counts them, from 1):
#   join   bodies that are one piece: ((5, 6, 7), ...), the piece standing where the first one does in the order
#   part   a body that is really n pieces standing close: {body: n}, left to right
#   cut    pieces that grew together, cut apart at a share of their height (or width, "x"): {body: ("z", 0.6)}, the lower
#          (or left) one first
#   leave  bodies that do not go into the kit
#   core   what turns inside a housing, taken out of it: {body: (turn that squares it up, radius as a share of its width,
#          depth from its front as a share of its depth)}; the housing is thrown away


def P(name, turn, size, base, tris, **more):
    return dict(name=name, turn=turn, size=size, base=base, tris=tris, **more)


SHEETS = {
    "doors": dict(src="01 Doors", flip=False, straight="square", pieces=[
        P("hatch_red", (1.6, 0.8, -23.4), ("h", 2.6), "wall", 9000, straight="flat"),
        P("hatch_blue", (-1.1, -0.3, -21.6), ("h", 2.6), "wall", 9000, straight="flat"),
        P("door_frame", (0.8, 0.5, -17.7), ("h", 3.4), "floor", 14000, rails="feet"),
        P("vent_cover", (0.0, 0.2, 16.7), ("h", 0.9), "wall", 3500),
        P("airlock_door", (-2.2, 0.2, 18.1), ("h", 3.4), "floor", 14000),
        P("blast_door", (-0.6, -0.3, 14.8), ("h", 4.2), "floor", 16000),
    ]),
    "stations": dict(src="02 Stations", straight="square", pieces=[
        P("save_station", (-6.4, -7.8, 6.7), ("h", 3.0), "floor", 14000),
        P("map_terminal", (-0.8, -1.1, 26.7), ("h", 2.2), "floor", 12000),
        P("recharge_booth", (-1.9, -0.5, -51.4), ("h", 3.0), "floor", 18000),
        P("suit_booth", (2.7, -1.2, 3.0), ("h", 3.0), "floor", 16000),
        P("lift", (1.7, 0.3, 0.5), ("w", 2.6), "floor", 12000),
        P("upgrade_pedestal", (-1.6, 2.2, -18.7), ("h", 1.7), "floor", 10000),
    ]),
    "pickups": dict(src="03 Pickups", straight="square", pieces=[
        P("upgrade_capsule", (-1.4, -1.7, 1.9), ("h", 0.9), "middle", 6000),
        P("energy_tank", (-0.9, -1.1, -19.1), ("h", 0.7), "middle", 6000),
        P("ammo_pack", (-2.3, 1.4, 51.9), ("h", 0.6), "middle", 6000),
        P("breakable_block", (-1.1, -1.4, -35.2), ("w", 1.0), "floor", 4000),
        P("reinforced_block", (-0.9, 0.9, 54.1), ("w", 1.0), "floor", 7000),
    ]),
    "structure": dict(src="04 Structure", straight="square", pieces=[
        P("pillar", (-2.2, -1.9, 26.7), ("h", 4.6), "floor", 12000),
        P("floor_grate", [(13.3, 7.2, -28.4), (-90, 0, 0)], ("w", 2.0), "top", 6000),
        P("wall_rib", [(-6.1, -5.3, 29.5), (0, -90, 0), (-3.5, 0, 0)], ("h", 4.4), "floor", 12000, rails="feet"),
        P("railing", (1.7, -0.2, -58.0), ("w", 2.4), "floor", 6000, rails="feet"),
        P("truss_girder", (-3.3, -6.4, 21.6), ("w", 6.0), "ceiling", 14000),
        P("wall_panel", (0.2, 0.2, 9.2), ("h", 3.2), "floor", 10000),
    ]),
    "pipes_lights": dict(src="05 Pipes and lights", straight="square", pieces=[
        P("pipe_run", (-0.3, 0.0, 0.0), ("w", 4.0), "wall", 8000),
        P("pipe_valve", (-0.3, -0.2, 0.0), ("w", 1.8), "wall", 12000),
        P("cable_lamp", (-0.2, -0.3, -0.8), ("h", 1.4), "wall", 12000),
        P("strip_light", (-0.2, 0.3, 0.0), ("w", 2.0), "ceiling", 5000),
        P("pipe_elbow", (0.0, 0.9, 0.2), ("w", 2.8), "wall", 8000),
        P("beacon", (0.0, 0.5, -1.9), ("h", 0.4), "floor", 5000),
    ]),
    "wreckage": dict(src="06 Wreckage", pieces=[
        P("fallen_slab", [(9.4, -35.5, 11.4), (-90, 0, 90)], ("w", 2.2), "floor", 8000, straight="square"),
        P("torn_panel", (-5.5, -27.2, 47.7), ("h", 2.0), "floor", 9000, straight="flat"),
        P("rubble_heap", (-22.0, 4.0, 0.0), ("w", 2.4), "floor", 12000, sink=0.12),
        P("open_crate", (-30.3, 7.3, 37.2), ("h", 1.3), "floor", 12000, straight="square"),
        P("bent_girder", [(19.1, -29.5, 36.6), (0, 0, -90), (0, 61, 0)], ("w", 3.2), "floor", 7000, straight="flat"),
        P("broken_light", (17.3, -1.1, 0.0), ("h", 0.9), "ceiling", 7000),
    ]),
    "dead_crew": dict(src="07 Dead crew", pieces=[
        P("crew_sitting", (-14.8, -4.4, 0.0), ("h", 1.35), "floor", 16000),
        P("crew_face_down", (136.7, -0.3, 61.0), ("w", 1.9), "floor", 16000),
        P("crew_on_back", (-56.7, -3.5, 103.9), ("w", 1.75), "floor", 16000),
        P("crew_crumpled", (118.4, -20.6, -112.5), ("w", 1.75), "floor", 16000),
        P("helmet_cracked", (-16.4, 0.3, -58.9), ("h", 0.34), "floor", 5000),
        P("rifle", [(24.5, -2.0, 5.3), (-90, 0, 0)], ("w", 0.95), "floor", 6000, straight="square"),
        P("helmet_open", (-29.1, 5.2, 55.9), ("h", 0.36), "floor", 5000),
    ]),
    "infestation_walls": dict(src="08 Infestation walls", pieces=[
        P("wall_crust", (3.6, 0, 0), ("h", 2.4), "wall", 10000),
        P("ceiling_growth", (0, 0, 0), ("h", 1.8), "ceiling", 10000),
        P("tendrils", (0, 0, 0), ("h", 2.2), "ceiling", 14000),
        P("membrane", (6.9, 0, 0), ("h", 3.2), "wall", 10000),
        P("wall_veins", (1.6, 0, 0), ("h", 2.4), "wall", 12000),
        P("hanging_pod", (0, 0, 0), ("h", 1.6), "ceiling", 9000),
    ]),
    "infestation_floors": dict(src="09 Infestation floors", part={1: 2}, pieces=[
        P("egg_sacs", (0, 0, 0), ("h", 1.9), "floor", 12000),
        P("nest_mound", (-4.3, 0, 0), ("h", 1.7), "floor", 12000, sink=0.05),
        P("cocoon", (-6.2, 0, 0), ("h", 2.1), "floor", 12000),
        P("bones", (0.5, 0, 0), ("w", 1.8), "floor", 14000),
        P("spore_pods", (0, 0, 0), ("h", 1.6), "floor", 10000),
        P("split_egg", (0, 0, 0), ("h", 1.4), "floor", 10000),
    ]),
    "cave_rock": dict(src="10 Cave rock", pieces=[
        P("stalactites", (0, 0, 0), ("h", 2.4), "ceiling", 9000),
        P("stalagmites", (0, 0, 0), ("h", 2.2), "floor", 9000),
        P("boulder", (-10.9, 0, 0), ("h", 1.8), "floor", 6000),
        P("column", (0, 0, 0), ("h", 4.6), "floor", 9000),
        P("column_thin", (0, 0, 0), ("h", 4.6), "floor", 9000),
        P("loose_rock", (0, 0, 0), ("w", 0.7), "floor", 1500),
        P("ledge", (0, 0, 0), ("w", 3.2), "top", 9000),
        P("rubble", (0, 0, 0), ("w", 2.2), "floor", 7000),
    ]),
    "cave_life": dict(src="11 Cave life", pieces=[
        P("crystals", (-7.0, 0, 0), ("h", 1.6), "floor", 8000),
        P("crystal_spire", (-6.6, 0, 0), ("h", 2.4), "floor", 8000),
        P("mushrooms", (-2.8, 0, 0), ("h", 1.5), "floor", 10000),
        P("shelf_fungus", (0, 0, 0), ("h", 1.5), "floor", 11000),
        P("frond_plant", (0, 0, 0), ("h", 1.4), "floor", 11000),
        P("hanging_roots", (4.4, 0, 0), ("h", 2.4), "ceiling", 12000),
    ]),
    "surface_rock": dict(src="12 Surface rock", pieces=[
        P("cliff", (0, 0, 0), ("h", 9.0), "floor", 14000),
        P("rock_spire", (0, 0, 0), ("h", 10.0), "floor", 12000),
        P("rock_arch", (0, 0, 0), ("h", 8.0), "floor", 14000, sink=0.7),
        P("mesa", (0, 0, 0), ("h", 8.0), "floor", 14000),
        P("outcrop", (0, 0, 0), ("h", 4.0), "floor", 12000),
        P("rock_shards", (0, 0, 0), ("h", 4.5), "floor", 12000),
    ]),
    "base_exterior": dict(src="13 Base exterior", straight="square", pieces=[
        P("antenna_mast", (0.9, 3.1, -5.6), ("h", 14.0), "floor", 14000, plumb=(0.015, 0.97)),
        P("landing_pad", (0.9, 2.3, 0.0), ("w", 14.0), "floor", 18000),
        P("base_entrance", (-0.2, 1.1, 90.9), ("h", 5.5), "floor", 22000),
        P("floodlight_tower", (-3.0, -0.5, 94.7), ("h", 9.0), "floor", 14000, plumb=(0.015, 0.78)),
        P("corridor_tube", (-0.2, 1.6, 89.7), ("w", 9.0), "floor", 16000, straight="flat", rails="feet"),
        P("dome", (-1.4, -0.3, 168.1), ("h", 6.0), "floor", 18000),
    ]),
    "gunship": dict(src="14 Gunship", straight="flat", pieces=[
        P("gunship", (0, 0, 0), ("w", 12.0), "floor", 60000),
    ]),
    # ---- the second round: sheets 19 to 38 ----
    "walls_windows": dict(src="19 Walls and windows", straight="square", pieces=[
        P("window_wall", (-0.2, 0.0, 0.0), ("h", 3.2), "floor", 11000),
        P("window_wall_b", (0.0, 0.2, 0.2), ("h", 3.2), "floor", 11000),
        P("wall_plates", (-0.2, 0.3, 3.4), ("h", 3.2), "floor", 10000),
        P("wall_recess", (-0.5, -0.9, 16.4), ("h", 3.2), "floor", 10000),
        P("wall_pipes", (0.2, 0.2, 53.4), ("h", 3.2), "floor", 10000),
        P("floor_kerb", (-4.1, -0.3, -0.3), ("w", 3.2), "floor", 9000),
        P("wall_machinery", [(-25.3, -0.3, -1.1), (90, 0, 0)], ("w", 1.2), "wall", 7000),
    ]),
    "stairs_catwalks": dict(src="20 Stairs and catwalks", straight="square", pieces=[
        P("support_leg", (2.0, 0.0, -1.1), ("h", 3.0), "floor", 10000),
        P("ramp", (4.0, 0.0, 88.9), ("h", 2.4), "floor", 10000),
        P("catwalk", (6.7, -0.2, 81.9), ("w", 4.0), "top", 12000, rails="deck"),
        P("ladder", (-2.7, -3.8, -39.7), ("h", 3.2), "floor", 5000, rails="ladder"),
        P("floor_plate", (0.2, 0.6, -20.9), ("w", 2.0), "top", 7000),
        P("stairs", (2.5, -0.5, 80.3), ("h", 2.4), "floor", 14000),
        P("catwalk_short", (-1.1, 0.5, 85.0), ("w", 3.0), "top", 10000, rails="deck"),
    ]),
    "doors_2": dict(src="21 Doors 2", straight="square", pieces=[
        P("hatch_green", (-0.2, -0.2, 0.0), ("h", 2.6), "wall", 9000),
        P("hatch_yellow", (-0.2, 0.2, 0.0), ("h", 2.6), "wall", 9000),
        P("hangar_door", (0.6, 0.0, 0.0), ("h", 4.6), "floor", 14000),
        P("roll_shutter", (0.0, 0.0, 0.0), ("h", 3.4), "floor", 14000),
        P("glass_door", (0.2, -0.3, 0.0), ("h", 3.0), "floor", 11000),
        P("keypad_door", (0.2, 0.3, 0.2), ("h", 2.6), "floor", 8000),
    ]),
    "hazards": dict(src="22 Hazards", part={2: 2}, straight="square", pieces=[
        P("shock_coil", (-1.9, 0.6, 2.7), ("h", 1.6), "floor", 9000),
        P("lift_platform", (-0.2, 0.0, 0.3), ("w", 3.0), "top", 14000),
        P("shock_coil_small", (-1.9, 0.0, 0.3), ("h", 1.1), "floor", 7000),
        P("laser_gate", (-0.3, 0.0, 5.2), ("h", 3.4), "floor", 13000),
        P("steam_engine", (-2.0, 0.0, 0.3), ("w", 2.0), "floor", 13000),
        P("big_fan", (0.3, 0.3, 8.3), ("w", 1.8), "wall", 11000),
    ]),
    "pickups_2": dict(src="23 Pickups 2", straight="square", pieces=[
        P("energy_orb", (8.4, 0.0, 0.2), ("h", 0.6), "middle", 7000, straight="flat"),
        P("missile_pack", (13.4, 0.0, -0.2), ("h", 0.6), "middle", 8000),
        P("health_cell", (9.7, -0.3, -0.2), ("h", 0.5), "middle", 7000),
        P("key_card", (7.5, -0.9, 3.9), ("h", 0.42), "middle", 5000),
        P("data_tablet", (6.2, -0.2, 0.8), ("h", 0.42), "middle", 5000),
        P("upgrade_module", (6.4, 0.0, -0.5), ("h", 0.6), "middle", 7000),
    ]),
    "security": dict(src="24 Security machines", cut={6: ("z", 0.60)}, straight="flat", pieces=[
        P("hover_drone", (-1.4, -2.5, -39.5), ("w", 1.0), "middle", 12000),
        P("radar_turret", (0.9, -1.4, 38.1), ("h", 1.7), "floor", 13000),
        P("wall_turret", (-1.7, -0.6, 44.1), ("h", 0.9), "wall", 9000, straight="square", rails=[("rod", "y", 0.0, 0.55), ("barrel", "y", 0.15, 0.6)]),
        P("sentry_robot", (0.6, -0.5, -38.3), ("h", 1.6), "floor", 15000),
        P("sentry_gun", (0.2, -0.2, 38.6), ("h", 1.6), "floor", 14000),
        P("broken_drone", (-6.2, 1.6, 35.2), ("w", 0.9), "middle", 11000),
        P("camera", (-6.2, 1.6, 35.2), ("h", 0.5), "wall", 6000),
    ]),
    "lab": dict(src="25 Lab", straight="square", pieces=[
        P("specimen_tank", (-4.2, 0.5, 0.0), ("h", 2.6), "floor", 11000),
        P("specimen_tank_broken", (-3.0, 0.6, 0.0), ("h", 2.6), "floor", 12000),
        P("robot_arm", [(-3.4, 1.1, -25.3), (-1.4, 2.4, 0.0)], ("h", 1.9), "floor", 12000, straight="flat"),
        P("sample_fridge", (0.5, -1.4, 8.3), ("h", 2.2), "floor", 12000, rails=["roof", "feet"]),
        P("sample_fridge_narrow", (0.0, -0.5, -0.5), ("h", 2.1), "floor", 11000, rails="roof"),
        P("body_scanner", (2.3, 0.2, 47.3), ("w", 2.4), "floor", 12000),
        P("work_bench", (-3.1, 0.3, 51.4), ("w", 2.4), "floor", 13000, rails="feet"),
    ]),
    "medical": dict(src="26 Medical bay", straight="square", pieces=[
        P("healing_pod", (-4.4, -1.9, 3.3), ("w", 2.4), "floor", 14000),
        P("exam_bed", (-10.2, -6.9, 5.6), ("w", 2.2), "floor", 14000),
        P("monitor_stand", (1.1, 0.8, -58.9), ("h", 1.7), "floor", 13000),
        P("injector", (0.0, 0.0, 0.0), ("h", 0.9), "ceiling", 5000, straight="flat"),
        P("medicine_cabinet", (0.2, 0.8, 0.0), ("h", 2.1), "floor", 12000),
        P("folding_chair", (0.0, 0.0, 2.2), ("h", 1.2), "floor", 13000, straight="flat"),
    ]),
    "crew_quarters": dict(src="27 Crew quarters", straight="square", pieces=[
        P("bunk_bed", (-2.0, 0.9, -1.7), ("w", 2.1), "floor", 18000),
        P("kitchen_counter", (-3.4, 1.0, 76.7), ("w", 2.6), "floor", 11000, rails="feet"),
        P("shower", (0.5, -2.0, -3.6), ("h", 2.3), "floor", 12000, rails="roof"),
        P("corner_sofa", (1.5, -2.0, 82.5), ("w", 2.7), "floor", 12000),
        P("desk", (-0.5, -0.9, 8.1), ("w", 2.0), "floor", 16000, rails="bodies"),
    ]),
    "reactor": dict(src="28 Reactor", straight="square", pieces=[
        P("reactor_core", (-0.6, -0.3, 0.0), ("h", 4.6), "floor", 18000),
        P("coolant_pump", [(-12.2, 2.2, -38.8), (0, 5, 0)], ("h", 1.7), "floor", 13000),
        P("turbine", (-0.2, 0.6, 15.2), ("w", 4.2), "floor", 17000),
        P("generator", (-12.8, 6.4, -29.8), ("w", 2.2), "floor", 14000),
        P("power_coupling", (-0.2, -1.1, -5.5), ("h", 1.8), "floor", 9000),
        P("fuel_rods", (-1.1, -0.3, -3.3), ("h", 2.0), "floor", 13000),
        P("breaker_box", (0.5, 0.8, -1.6), ("h", 1.9), "floor", 8000),
        P("switch_box", (0.9, 0.3, 2.8), ("h", 1.9), "floor", 8000),
    ]),
    "cargo": dict(src="29 Cargo bay", straight="square", pieces=[
        P("cargo_container", (-7.8, -0.3, -1.2), ("w", 5.0), "floor", 14000),
        P("crate_stack", (-5.9, 0.8, -42.3), ("h", 2.7), "floor", 15000, rails=("block", 0.428, 1.01)),
        P("fork_loader", (0.6, 0.2, 16.4), ("w", 2.9), "floor", 16000, straight="flat", rails="wheels"),
        P("barrels", (-1.9, 0.9, -1.9), ("h", 2.0), "floor", 11000, straight="flat"),
        P("crane_hook", (2.7, 0.2, 17.5), ("h", 2.4), "ceiling", 5000, straight="flat"),
        P("conveyor", (1.9, 0.9, -0.3), ("w", 5.0), "floor", 14000, rails=["deck", "feet", "under"]),
    ]),
    "control_room": dict(src="30 Control room", straight="square", pieces=[
        P("wall_screen", (0.8, 0.3, -19.8), ("w", 4.0), "wall", 11000),
        P("hologram_table", (-11.2, -4.2, -21.1), ("w", 2.6), "floor", 13000),
        P("server_rack", (-3.9, -0.5, 19.2), ("h", 2.4), "floor", 13000),
        P("radio_desk", (-1.6, 0.3, 3.1), ("w", 2.0), "floor", 13000),
        P("dish", (1.1, 0.3, 0.0), ("h", 2.2), "floor", 8000, straight="flat"),
        P("command_chair", (0.5, 0.0, 19.4), ("h", 1.5), "floor", 12000, straight="flat"),
    ]),
    "greenhouse": dict(src="31 Greenhouse", part={3: 2}, pieces=[
        P("water_tank", (0.0, 0.6, 3.0), ("h", 2.6), "floor", 11000, straight="flat"),
        P("plant_wall", (-0.3, -0.3, -0.2), ("h", 2.2), "floor", 14000),
        P("hanging_planter", (0.0, 0.0, 0.0), ("h", 1.5), "ceiling", 18000),
        P("plant_wall_overgrown", (-0.2, -0.3, -0.3), ("h", 2.2), "floor", 18000),
        P("seed_cabinet", (0.2, 0.0, 38.8), ("h", 1.6), "floor", 8000, straight="square"),
        P("grow_lamp", (-0.8, 0.3, -28.6), ("h", 2.2), "floor", 12000, straight="square"),
    ]),
    "clutter": dict(src="32 Clutter", straight="flat", pieces=[
        P("toolbox", (-3.1, 3.1, -18.3), ("w", 0.6), "floor", 11000, straight="square"),
        P("fire_extinguisher", (-4.4, 1.9, 2.0), ("h", 0.6), "floor", 5000),
        P("gas_bottles", (-4.7, 2.2, -9.7), ("h", 1.5), "floor", 12000, rails="feet"),
        P("warning_barrier", (0.9, 0.2, -14.7), ("w", 1.2), "floor", 6000, straight="square"),
        P("work_lamp", (0.0, 0.0, 33.1), ("h", 1.7), "floor", 7000),
        P("waste_bin", (1.1, -0.5, -13.6), ("h", 1.1), "floor", 9000, rails="feet"),
    ]),
    "mine": dict(src="33 Mine", straight="square", pieces=[
        P("drill_rig", (-7.2, -1.4, 90.2), ("h", 4.4), "floor", 20000, straight="flat", rails="feet"),
        P("ore_cart", (-12.2, -1.0, 92.3), ("w", 1.7), "floor", 14000, straight="flat", rails="feet"),
        P("mine_track", [(8.0, -0.2, -0.8), (-90, 0, 90), (0, 4.4, 0)], ("w", 3.0), "floor", 10000),
        P("mine_support", (0.5, 0.3, 2.3), ("h", 3.6), "floor", 12000, rails="roof"),
        P("mine_support_ore", (0.0, 1.1, 1.9), ("h", 3.4), "floor", 14000),
        P("lamp_post", (0.0, 0.0, 5.3), ("h", 3.0), "floor", 4000, straight="flat"),
    ]),
    "vehicles": dict(src="34 Vehicles", straight="flat", pieces=[
        P("rover", (-2.3, -0.3, 31.7), ("w", 5.6), "floor", 20000, rails=["wheels", "axles"]),
        P("rover_roof_rack", (-3.8, -0.8, 31.6), ("w", 5.6), "floor", 20000, rails=["wheels", ("tuck", 0.073, 0.22, 0.536, 0.779, 0.29), "wheels", "axles"]),
        P("crane_truck", (-3.3, -0.5, 48.1), ("w", 6.4), "floor", 24000, rails="wheels"),
        P("rover_wreck", (-5.8, -0.3, 31.7), ("w", 5.4), "floor", 20000, rails="wheels"),
        P("truck_cab", (-4.1, 0.2, 90.2), ("h", 2.8), "floor", 14000),
        P("rover_rusty", (-0.8, 0.3, 24.8), ("w", 5.4), "floor", 18000, rails=["wheels", "axles"]),
        P("trailer", (0.8, 0.5, 12.7), ("w", 4.8), "floor", 12000, straight="square", rails="wheels"),
    ]),
    "infestation_growths": dict(src="35 Infestation 2", leave=(2, 4), pieces=[
        P("flesh_barrier", (-3.3, 0.0, -32.3), ("h", 3.4), "floor", 18000, sink=0.05),
        P("tentacle", (-4.5, 0.0, 0.0), ("h", 2.8), "floor", 9000),
        P("overgrown_pillar", (0.3, -0.2, 36.7), ("h", 3.2), "floor", 12000),
        P("overgrown_pillar_b", (0.5, 0.5, -45.5), ("h", 3.2), "floor", 11000),
        P("overgrown_console", (0.5, 0.0, 33.4), ("h", 1.5), "floor", 14000),
        P("floor_growth", (0.9, 0.0, 0.0), ("w", 3.2), "floor", 16000, sink=0.03),
    ]),
    "ruins": dict(src="36 Alien ruins", straight="square", pieces=[
        P("ruin_door", (-0.5, -0.2, -45.8), ("h", 4.6), "floor", 13000),
        P("altar", (-0.9, -0.5, -7.8), ("h", 1.3), "floor", 8000),
        P("statue", (0.3, -0.5, -7.2), ("h", 3.6), "floor", 14000, straight=None),
        P("carved_wall", (-1.2, -5.0, 3.0), ("w", 3.2), "floor", 12000),
        P("carved_pillar", (-1.0, 0.3, 0.3), ("h", 4.6), "floor", 12000),
        P("broken_wall", (-1.2, -4.0, 7.7), ("w", 3.2), "floor", 10000, straight=None, sink=0.1),
        P("carved_stone", (0.9, 0.8, 3.0), ("h", 3.0), "floor", 11000),
    ]),
    "lava": dict(src="37 Lava caves", join=((5, 6, 7, 8, 9, 10, 11), (13, 12, 14, 15)), pieces=[
        P("lava_rock", (-10.0, 0.0, 0.0), ("h", 1.9), "floor", 11000, sink=0.1),
        P("lava_vent", (-8.0, 0.0, 0.0), ("h", 1.5), "floor", 10000, sink=0.03),
        P("lava_slab", (0.0, 0.0, 0.0), ("w", 2.8), "top", 10000),
        P("lava_ledge", (0.0, 0.0, 0.0), ("w", 3.0), "top", 10000),
        P("basalt_columns", (0.0, 0.0, 0.0), ("h", 2.4), "floor", 9000),
        P("obsidian", (-2.0, 0.0, 0.0), ("h", 1.9), "floor", 9000),
        P("lava_crust", (0.0, 0.0, 0.0), ("w", 3.0), "floor", 11000, sink=0.1),
        P("lava_crust_b", (-4.1, 0.0, 0.0), ("w", 3.0), "floor", 11000, sink=0.1),
    ]),
    "flooded_cave": dict(src="38 Flooded caves", leave=(4,), pieces=[
        P("coral", (-10.6, 0.5, 0.0), ("h", 1.3), "floor", 15000),
        P("water_plants", (-11.1, 0.0, 0.0), ("h", 1.6), "floor", 16000),
        P("slime_rock", (-6.9, 0.0, 0.0), ("w", 2.4), "floor", 14000, sink=0.08),
        P("hanging_moss", (-4.4, -2.2, 44.1), ("w", 2.6), "ceiling", 15000),
        P("giant_shell", (0.0, 0.0, 0.0), ("h", 1.3), "floor", 11000, sink=0.06),
        P("pool_edge", (-11.6, 1.2, 0.0), ("w", 3.2), "floor", 12000, sink=0.05),
    ]),
    # ---- the large things a room is built round, and what he picks up (round 3)
    "doorways": dict(src="63 Doorways", straight="square", pieces=[
        P("doorway", (0.0, 0.0, 0.0), ("h", 3.4), "floor", 14000),
        P("cover_plates", (0.0, 0.0, 0.0), ("h", 2.7), "wall", 10000, straight=None),
        P("cover_barred", (0.0, 0.0, 0.0), ("h", 2.7), "wall", 10000, straight=None),
        P("cover_net", (0.0, 0.0, 0.0), ("h", 2.7), "wall", 14000, straight=None),
        P("cover_net_b", (0.0, 0.0, 0.0), ("h", 2.7), "wall", 14000, straight=None),
        P("leaf", (0.0, 0.0, 0.0), ("h", 3.0), "floor", 8000),
    ]),
    "tram": dict(src="50 Tram", straight="square", pieces=[P("tram", (0.0, 0.0, 0.0), ("w", 15.0), "floor", 46000)]),
    "airlock_gate": dict(src="51 Airlock gate", straight="square", pieces=[P("airlock_gate", (-0.5, 0.0, -0.3), ("h", 8.6), "floor", 46000)]),
    "giant_fan": dict(src="52 Giant fan", straight="square", core={2: ((0.5, -0.2, 10.9), 0.405, 0.42)}, pieces=[
        P("housing", (0.2, -0.5, -27.0), ("w", 7.0), "wall", 24000),
        P("rotor", (0.0, 0.0, 0.0), ("w", 5.5), "middle", 16000, straight=None),
    ]),
    "memorial": dict(src="57 Memorial", pieces=[P("memorial", (-0.2, 0.0, 0.0), ("h", 7.4), "floor", 40000)]),
    "water_tanks": dict(src="58 Water tanks", straight="square", pieces=[P("water_tanks", (0.0, 0.3, -0.8), ("h", 9.4), "floor", 46000)]),
    "freight_crane": dict(src="53 Freight crane", straight="square", pieces=[P("freight_crane", (0.6, -0.3, 1.9), ("h", 14.0), "floor", 46000)]),
    "launch_tower": dict(src="54 Launch tower", straight="square", pieces=[P("launch_tower", (0.0, -0.3, -1.6), ("h", 30.0), "floor", 46000)]),
    "radio_dish": dict(src="55 Radio dish", pieces=[P("radio_dish", (0.3, 0.2, 0.0), ("h", 17.0), "floor", 46000, sink=0.3)]),
    "beast_skeleton": dict(src="56 Beast skeleton", pieces=[P("beast_skeleton", (0.0, 0.0, 0.0), ("w", 24.0), "floor", 60000, sink=0.35)]),
    "cold_store": dict(src="59 Cold store", straight="square", pieces=[P("cold_store", (0.2, 0.2, 0.0), ("w", 11.0), "floor", 46000)]),
    "reactor_core": dict(src="60 Reactor core", pieces=[P("reactor_core", (0.0, 0.0, 0.0), ("h", 11.0), "floor", 50000)]),
    "boring_machine": dict(src="61 Boring machine", straight="square", pieces=[P("boring_machine", (0.0, 1.1, 0.2), ("w", 17.0), "floor", 50000)]),
    "hanging_hive": dict(src="62 Hanging hive", pieces=[P("hanging_hive", (0.0, 0.0, 0.0), ("h", 7.5), "ceiling", 46000)]),
    "upgrades_worn": dict(src="64 Upgrades worn", part={5: 2}, pieces=[
        P("boot", (0.0, 0.0, 0.0), ("h", 0.72), "floor", 9000),
        P("boot_b", (0.0, 0.0, 0.0), ("h", 0.72), "floor", 9000),
        P("dash_unit", (8.3, 0.8, -0.2), ("h", 0.85), "middle", 9000),
        P("chest_plate", (0.0, 0.0, 0.0), ("h", 0.85), "middle", 10000),
        P("claw", (0.0, 0.0, 0.0), ("h", 0.85), "middle", 10000),
        P("visor", (0.0, 0.0, 0.0), ("h", 0.6), "middle", 8000),
    ]),
    "upgrades_beams": dict(src="65 Upgrades beams", pieces=[
        P("head_three", (0.0, -0.6, 0.0), ("h", 1.1), "middle", 10000),
        P("head_ice", (0.0, -0.3, 0.0), ("h", 1.1), "middle", 14000),
        P("head_plasma", (0.0, -0.3, 0.0), ("h", 1.1), "middle", 10000),
        P("head_wave", (-0.3, 0.3, 0.0), ("h", 1.1), "middle", 11000),
        P("head_charge", (-0.3, -0.6, 0.0), ("h", 1.1), "middle", 10000),
    ]),
    "upgrades_supplies": dict(src="66 Upgrades supplies", pieces=[
        P("charges", (0.0, 0.0, 0.0), ("h", 0.95), "middle", 12000),
        P("big_charge", (0.0, 0.0, 0.0), ("h", 0.95), "middle", 9000),
        P("air_tank", (0.0, 0.0, 0.0), ("h", 0.9), "middle", 9000),
        P("shield", (0.0, 0.0, 0.0), ("h", 0.75), "middle", 9000),
        P("map_case", (0.0, 0.0, 0.0), ("h", 0.6), "middle", 8000),
    ]),
    # ---- the animals that have no bones: the game moves them in a shader (shaders/creature.gdshader)
    "spitter": dict(src="71 Spitter", pieces=[P("spitter", (0.0, 0.0, 0.0), ("h", 1.9), "floor", 26000)]),
    "drifter": dict(src="73 Drifter", pieces=[P("drifter", (0.0, 0.0, 0.0), ("h", 2.3), "middle", 26000)]),
    "shroud": dict(src="76 Boss Shroud", pieces=[P("shroud", (0.0, 0.0, 0.0), ("w", 7.6), "middle", 48000)]),
}
