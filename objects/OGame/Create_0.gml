/// OGame — Create (clean + consistent)

// ---- Grid / house layout ----
gw   = 3;
gh   = 3;
cell = 96;

house_w = gw * cell;
house_h = gh * cell;
house_x = (room_width  - house_w) * 0.5;
house_y = (room_height - house_h) * 0.5;

// ---- Inner floor (inside the round rim) ----
RIM_FRAC = 0.19; // tweak 0.16..0.22 to align grid with your art
var rim = round(house_w * RIM_FRAC);

floor_x   = house_x + rim;
floor_y   = house_y + rim;
floor_w   = house_w - 2 * rim;
floor_h   = house_h - 2 * rim;
floor_cell= floor_w / gw;

// ---- Global animation clock ----
if (!variable_global_exists("anim_fps"))   global.anim_fps   = 10;
if (!variable_global_exists("anim_time"))  global.anim_time  = 0;
if (!variable_global_exists("anim_frame")) global.anim_frame = 0;

// ---- CATALOG  (ORDER MATTERS for Step counting!) ----
// 0: Air, 1: Power, 2: Food, 3: Water, 4: Therm, 5: Rad, 6: Med
global.catalog = [
    { name:"Air",   spr:spr_air,      cost:6 }, // 0
    { name:"Power", spr:spr_power,    cost:6 }, // 1
    { name:"Food",  spr:spr_food,     cost:6 }, // 2
    { name:"Water", spr:spr_water,    cost:6 }, // 3
    { name:"Therm", spr:spr_thermal,  cost:6 }, // 4
    { name:"Rad",   spr:spr_rad,      cost:6 }, // 5
    { name:"Med",   spr:spr_med,      cost:6 }  // 6
];

// ---- PLANETS defaults (used if menu didn’t set them) ----
var SPR_MARS = asset_get_index("spr_bg_mars");
var SPR_EURO = asset_get_index("spr_bg_europa");

if (!variable_global_exists("planets") || !is_array(global.planets) || array_length(global.planets) < 2) {
    global.planets = [
        { // 0: Mars (Training)
          name:"Mars", diff:"Training", start_credits:20,
          mult:{ solar:0.90, water:0.55, heating:0.90 },
          drains:{ power:0.012, o2:0.018, water:0.022, cold:0.010, rad:0.004 },
          bg: SPR_MARS
        },
        { // 1: Europa (Hard)
          name:"Europa", diff:"Hard", start_credits:18,
          mult:{ solar:0.25, water:1.40, heating:1.40 },
          drains:{ power:0.016, o2:0.020, water:0.006, cold:0.020, rad:0.012 },
          bg: SPR_EURO
        }
    ];
}

// ---- Ensure a selected planet ----
if (!variable_global_exists("planet") || !is_struct(global.planet)) {
    global.planet = global.planets[0];
}
global.planet_name = global.planet.name;
if (!variable_global_exists("bg_spr")) global.bg_spr = global.planet.bg;

// ---- Credits / resources (safe starting values) ----
if (!variable_global_exists("credits")) global.credits = global.planet.start_credits;

if (!variable_global_exists("res_power"))  global.res_power  = 0.60;
if (!variable_global_exists("res_o2"))     global.res_o2     = 0.60;
if (!variable_global_exists("res_water"))  global.res_water  = (global.planet.name=="Mars") ? 0.45 : 0.35;
if (!variable_global_exists("res_temp"))   global.res_temp   = 0.50;
if (!variable_global_exists("res_rad"))    global.res_rad    = 0.20;
if (!variable_global_exists("res_morale")) global.res_morale = 0.50;

// ---- Selection default ----
if (!variable_global_exists("sel")) global.sel = 0;

// ---- Grid + placeable ----
grid      = array_create(gw*gh, -1);
placeable = array_create(gw*gh, true);

// ---- Timers / progress ----
_accum = 0;
if (!variable_global_exists("progress"))       global.progress = 0;
if (!variable_global_exists("win_goal_ticks")) win_goal_ticks = 300; // ~5 min of stability to win
