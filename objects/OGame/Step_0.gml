/// OGame — Step

// animation clock
global.anim_time  += delta_time / 1000000.0;
global.anim_frame  = floor(global.anim_time * global.anim_fps);

// planet safety
var P = (variable_global_exists("planet") && is_struct(global.planet)) ? global.planet : {
    name:"Mars", diff:"Training", start_credits:24,
    mult:{ solar:0.90, water:0.65, heating:0.90 },
    drains:{ power:0.012, o2:0.018, water:0.020, cold:0.010, rad:0.004 }
};
if (!variable_struct_exists(P,"mult"))   P.mult   = {solar:1,water:1,heating:1};
if (!variable_struct_exists(P,"drains")) P.drains = {power:0.012,o2:0.018,water:0.022,cold:0.010,rad:0.004};

var m_solar   = variable_struct_exists(P.mult,   "solar")   ? P.mult.solar   : 1;
var m_water   = variable_struct_exists(P.mult,   "water")   ? P.mult.water   : 1;
var m_heating = variable_struct_exists(P.mult,   "heating") ? P.mult.heating : 1;

var d_power = variable_struct_exists(P.drains, "power") ? P.drains.power : 0.012;
var d_o2    = variable_struct_exists(P.drains, "o2")    ? P.drains.o2    : 0.018;
var d_water = variable_struct_exists(P.drains, "water") ? P.drains.water : 0.022;
var d_cold  = variable_struct_exists(P.drains, "cold")  ? P.drains.cold  : 0.010;
var d_rad   = variable_struct_exists(P.drains, "rad")   ? P.drains.rad   : 0.004;

// number keys select
var nkeys = min(9, array_length(global.catalog));
for (var i=0; i<nkeys; i++) if (keyboard_check_pressed(ord("1")+i)) global.sel = i;

// consume drop requests from the UI (drag & drop)
if (variable_global_exists("drop_request") && is_struct(global.drop_request)) {
    var req  = global.drop_request;
    var item = req.item;
    var mxw  = req.mx;  // room coords
    var myw  = req.my;

    var gx_d = (mxw - floor_x) div floor_cell; // snap to inner floor
    var gy_d = (myw - floor_y) div floor_cell;

    if (gx_d >= 0 && gx_d < gw && gy_d >= 0 && gy_d < gh) {
        var k_d = scr_idx(gx_d, gy_d, gw);
        if (grid[k_d] == -1 && placeable[k_d]) {
            var price_d = global.catalog[item].cost;
            if (global.credits >= price_d) {
                global.credits -= price_d;
                grid[k_d] = item;
                global.drop_result = "ok";
            } else global.drop_result = "no_credits";
        } else global.drop_result = "blocked";
    } else global.drop_result = "outside";

    global.drop_request = undefined;
}

// click place/remove (still supported)
var gx = clamp((mouse_x - floor_x) div floor_cell, 0, gw-1);
var gy = clamp((mouse_y - floor_y) div floor_cell, 0, gh-1);
var k  = scr_idx(gx, gy, gw);

if (mouse_check_button_pressed(mb_left) && grid[k] == -1 && placeable[k]) {
    var price = global.catalog[global.sel].cost;
    if (global.credits >= price) { global.credits -= price; grid[k] = global.sel; }
}
if (mouse_check_button_pressed(mb_right) && grid[k] != -1) {
    global.credits += max(1, global.catalog[grid[k]].cost div 2);
    grid[k] = -1;
}

// ----- 1 second sim -----
_accum += delta_time / 1000000.0;
while (_accum >= 1.0) {
    _accum -= 1.0;

    var cnt = array_create(7,0);
    for (var j=0; j<gw*gh; j++) { var m = grid[j]; if (m >= 0 && m < 7) cnt[m]++; }

    // production
    var prod_power  = 0.070 * cnt[1] * m_solar;
    var prod_o2     = 0.055 * cnt[0];
    var prod_water  = 0.060 * cnt[3] * m_water;
    var prod_temp   = 0.070 * cnt[4] * m_heating;
    var prod_rad    = 0.080 * cnt[5];
    var prod_morale = 0.018 * cnt[2] + 0.028 * cnt[6];

    // ensure vitals exist
    if (!variable_global_exists("res_power"))  global.res_power  = 0.60;
    if (!variable_global_exists("res_o2"))     global.res_o2     = 0.60;
    if (!variable_global_exists("res_water"))  global.res_water  = 0.50;
    if (!variable_global_exists("res_temp"))   global.res_temp   = 0.50;
    if (!variable_global_exists("res_rad"))    global.res_rad    = 0.22;
    if (!variable_global_exists("res_morale")) global.res_morale = 0.50;

    // apply production & drains
    global.res_power  = clamp(global.res_power  + prod_power  - d_power, 0, 1);
    global.res_o2     = clamp(global.res_o2     + prod_o2     - d_o2,    0, 1);
    global.res_water  = clamp(global.res_water  + prod_water  - d_water, 0, 1);
    global.res_temp   = clamp(global.res_temp   + prod_temp   - d_cold,  0, 1);
    global.res_rad    = clamp(global.res_rad    - prod_rad    + d_rad,    0, 1);
    global.res_morale = clamp(global.res_morale + prod_morale - 0.002,    0, 1);

    // ----- score-based progress -----
    // ---------- PROGRESS (weighted stability -> progress) ----------
if (!variable_global_exists("progress"))       global.progress = 0;
if (!variable_global_exists("win_goal_ticks")) win_goal_ticks = 120; // faster while tuning

// targets / bands
var tgt_power  = 0.55;
var tgt_o2     = 0.50;
var tgt_water  = 0.50;
var temp_mid   = 0.575;
var temp_band  = 0.275; // half-width
var rad_max    = 0.35;
var tgt_morale = 0.50;

// 0..1 scores for each vital
var s_power  = clamp((global.res_power  - tgt_power) / (1 - tgt_power), 0, 1);
var s_o2     = clamp((global.res_o2     - tgt_o2)    / (1 - tgt_o2),    0, 1);
var s_water  = clamp((global.res_water  - tgt_water) / (1 - tgt_water), 0, 1);
var s_temp   = 1 - clamp(abs(global.res_temp - temp_mid) / temp_band,   0, 1);
var s_rad    = 1 - clamp(global.res_rad / rad_max,                          0, 1);
var s_morale = clamp((global.res_morale - tgt_morale) / (1 - tgt_morale), 0, 1);

// make early-game less punitive: morale counts half, threshold is 0.45 (was 0.50)
var w_power=1, w_o2=1, w_water=1, w_temp=1, w_rad=1, w_morale=0.5;
var stability = (w_power*s_power + w_o2*s_o2 + w_water*s_water + w_temp*s_temp + w_rad*s_rad + w_morale*s_morale)
                / (w_power + w_o2 + w_water + w_temp + w_rad + w_morale);

var threshold = 0.45;                      // move sooner
var gain      = 1.0 / win_goal_ticks;      // fill speed
var delta     = clamp((stability - threshold) * 3.5 * gain, -0.02, 0.03);

global.progress = clamp(global.progress + delta, 0, 1);

}
