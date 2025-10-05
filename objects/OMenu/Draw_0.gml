/// OMenu — Draw (background only, full screen)
// Chosen planet BG; if not set, fall back to menu BG; otherwise gradient
var bg_idx = -1;
if (variable_global_exists("bg_spr") && sprite_exists(global.bg_spr)) bg_idx = global.bg_spr;
else {
    var SPR_MENU = asset_get_index("spr_menu_bg");
    if (SPR_MENU != -1) bg_idx = SPR_MENU;
}

if (bg_idx != -1) {
    draw_sprite_stretched(bg_idx, 0, 0, 0, room_width, room_height);
    draw_set_alpha(0.35); draw_set_color(c_black);
    draw_rectangle(0,0,room_width,room_height,true);
    draw_set_alpha(1);
} else {
    var cTop = make_color_rgb(14,18,30), cBot = make_color_rgb(4,6,12);
    draw_rectangle_color(0,0, room_width,room_height, cTop,cTop,cBot,cBot, true);
}

var RW = room_width;
var RH = room_height;

// Safe lookups by name (returns -1 if missing)
var SPR_MENU = asset_get_index("spr_bg_menu");

// Always draw the menu BG. If it doesn't exist, draw a gradient fallback.
if (SPR_MENU != -1) {
    draw_sprite_stretched(SPR_MENU, 0, 0, 0, RW, RH);
} else {
    var cTop = make_color_rgb(14,18,30), cBot = make_color_rgb(4,6,12);
    draw_rectangle_color(0,0, RW,RH, cTop,cTop,cBot,cBot, true);
}
