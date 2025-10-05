/// OMenu — Draw GUI (hover + click; DO NOT draw background here)

var GW = display_get_gui_width();
var GH = display_get_gui_height();

// Planet circle geometry (matches your art layout)
var Lcx = GW * 0.285, Lcy = GH * 0.55; // Mars (left)
var Rcx = GW * 0.715, Rcy = GH * 0.55; // Europa (right)
var R   = GH * 0.23;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// Hover rings
if (point_distance(mx,my,Lcx,Lcy) <= R) { draw_set_color(c_white); draw_set_alpha(0.12); draw_circle(Lcx,Lcy,R*1.05,true); draw_set_alpha(1); }
if (point_distance(mx,my,Rcx,Rcy) <= R) { draw_set_color(c_white); draw_set_alpha(0.12); draw_circle(Rcx,Rcy,R*1.05,true); draw_set_alpha(1); }

// Click to choose planet
if (mouse_check_button_pressed(mb_left)) {
    var pick = -1;
    if (point_distance(mx,my,Lcx,Lcy) <= R) pick = 0;
    else if (point_distance(mx,my,Rcx,Rcy) <= R) pick = 1;

    if (pick != -1) {
        // Safe background sprite lookups
        var SPR_MARS = asset_get_index("spr_bg_mars");
        var SPR_EURO = asset_get_index("spr_bg_jupiter");

        // Difficulty presets the game Step expects
        global.planets = [
            { // 0: Mars
              name:"Mars", diff:"Training", start_credits:20,
              mult:{solar:0.90, water:0.55, heating:0.90},
              drains:{power:0.012, o2:0.018, water:0.022, cold:0.010, rad:0.004},
              bg: SPR_MARS
            },
            { // 1: Europa
              name:"Europa", diff:"Hard", start_credits:18,
              mult:{solar:0.25, water:1.40, heating:1.40},
              drains:{power:0.016, o2:0.020, water:0.006, cold:0.020, rad:0.012},
              bg: SPR_EURO
            }
        ];

        var P = global.planets[pick];
        global.planet      = P;
        global.planet_name = P.name;
        global.credits     = P.start_credits;
        global.bg_spr      = P.bg; // game-room background

        // starting resources (tweak freely)
        global.res_power  = 0.60;
        global.res_o2     = 0.60;
        global.res_water  = (pick==0) ? 0.45 : 0.35;
        global.res_temp   = 0.50;
        global.res_rad    = (pick==0) ? 0.20 : 0.30;
        global.res_morale = 0.50;

        room_goto(rm_game);
    }
}


